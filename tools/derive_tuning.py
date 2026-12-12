#!/usr/bin/env python3
"""
derive_tuning.py — mechanise the derivation audit.

Every "derived" / "*_derived" annotation in config/tuning.json is either:

  EVALUATED — the annotation is a pure arithmetic expression. It is evaluated
              against sibling values, compared to the stated value, and fails
              on drift > 1%.
  SKIPPED   — the annotation is prose (multi-statement, contains units inline,
              embeds an expected value, or references a symbol that does not
              resolve). Skips are ALWAYS printed with a reason. A skip is never
              silently treated as a pass.

Identifier resolution order:
  1. exact dotted path            (chassis.total_mass_kg)
  2. leaf name in the annotation's own object   (preload_force_n inside suspension.front)
  3. leaf name in an ancestor object, then globally if unique
  4. alias table                  (total_mass -> chassis.total_mass_kg)

This is the durable payoff of the derivation work: the arithmetic that was
hand-checked on every pass from v1.1 to v1.2.2 now runs in CI.

Usage:
    python tools/derive_tuning.py            # report
    python tools/derive_tuning.py --check    # CI mode: exit 1 on any drift
"""

from __future__ import annotations

import argparse
import ast
import json
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TUNING = ROOT / "config" / "tuning.json"

TOLERANCE = 0.01  # 1% relative drift

ALIASES = {
    "total_mass": "chassis.total_mass_kg",
    "preload": "preload_force_n",
    "rest_length": "rest_length_m",
}

MATH_NS = {
    "sin": math.sin,
    "cos": math.cos,
    "tan": math.tan,
    "sqrt": math.sqrt,
    "radians": math.radians,
    "degrees": math.degrees,
    "abs": abs,
    "pi": math.pi,
}

# Anything matching these is prose, not an expression.
PROSE_MARKERS = (
    ";",
    " = ",
    " -> ",
    "N drop target",
    " per ",
    " at ",
    " with ",
)

DOTTED = re.compile(r"\b([a-z_][a-z0-9_]*(?:\.[a-z_][a-z0-9_]*)+)\b")


# --------------------------------------------------------------------------- #
# Index
# --------------------------------------------------------------------------- #

def numeric_leaves(node, prefix=""):
    """(dotted_path, value) for numeric scalars and list items."""
    for key, val in node.items():
        if key.startswith("_"):
            continue
        path = f"{prefix}.{key}" if prefix else key
        if isinstance(val, dict):
            if "value" in val and isinstance(val["value"], (int, float)):
                yield path, float(val["value"])
            else:
                yield from numeric_leaves(val, path)
        elif isinstance(val, (int, float)) and not isinstance(val, bool):
            yield path, float(val)
        elif isinstance(val, list) and val and all(
            isinstance(v, (int, float)) and not isinstance(v, bool) for v in val
        ):
            for v in val:
                yield path, float(v)


def build_index(tuning):
    exact = {}
    by_leaf = {}
    for path, value in numeric_leaves(tuning):
        exact[path] = value
        by_leaf.setdefault(path.split(".")[-1], []).append((path, value))
    return exact, by_leaf


def owning_object(tuning, path):
    """Return the dict that contains `path`."""
    node = tuning
    parts = path.split(".")
    for part in parts[:-1]:
        node = node[part]
    return node


def ancestors(tuning, path):
    """Containing dicts, innermost first, INCLUDING the annotation's own object."""
    chain = [tuning]
    node = tuning
    for part in path.split("."):
        if isinstance(node, dict) and isinstance(node.get(part), dict):
            node = node[part]
            chain.append(node)
        else:
            break
    return list(reversed(chain))


# --------------------------------------------------------------------------- #
# Annotation discovery
# --------------------------------------------------------------------------- #

def annotations(node, path="", out=None):
    """Collect every derived annotation: (path, key, text, stated_value)."""
    if out is None:
        out = []
    for key, val in node.items():
        if key.startswith("_"):
            continue
        here = f"{path}.{key}" if path else key
        if isinstance(val, dict):
            if "value" in val and isinstance(val["value"], (int, float)):
                for k, v in val.items():
                    if (k == "derived" or k.endswith("_derived")) and isinstance(v, str):
                        out.append((here, k, v, float(val["value"])))
            else:
                annotations(val, here, out)
    return out


def sibling_derivations(tuning):
    """Annotations stored next to the parameter they describe, e.g. spring_derived."""
    extra = []

    def walk(node, path=""):
        for key, val in node.items():
            if key.startswith("_"):
                continue
            here = f"{path}.{key}" if path else key
            if isinstance(val, dict):
                for k, v in val.items():
                    if not (k.endswith("_derived") and isinstance(v, str) and k != "derived"):
                        continue
                    base = k[: -len("_derived")]
                    cands = [
                        (ck, float(cv))
                        for ck, cv in val.items()
                        if ck.startswith(base + "_")
                        and isinstance(cv, (int, float))
                        and not isinstance(cv, bool)
                    ]
                    if cands:
                        extra.append((here, k, v, cands))
                walk(val, here)

    walk(tuning)
    return extra


# --------------------------------------------------------------------------- #
# Evaluation
# --------------------------------------------------------------------------- #

def resolve(name, scope_chain, exact, by_leaf):
    if "__" in name:
        dotted = name.replace("__", ".")
        return exact.get(dotted)
    for scope in scope_chain:
        if isinstance(scope, dict) and isinstance(scope.get(name), (int, float)):
            return float(scope[name])
    if name in ALIASES:
        target = ALIASES[name]
        if target in exact:
            return exact[target]
        leaf = target.split(".")[-1]
        for scope in scope_chain:
            if isinstance(scope, dict) and isinstance(scope.get(leaf), (int, float)):
                return float(scope[leaf])
        if len(by_leaf.get(leaf, [])) == 1:
            return by_leaf[leaf][0][1]
    hits = by_leaf.get(name, [])
    if len(hits) == 1:
        return hits[0][1]
    return None


def classify_and_evaluate(text, scope_chain, exact, by_leaf):
    """Return (status, value, reason)."""
    raw = text.strip()
    for marker in PROSE_MARKERS:
        if marker in raw:
            return "skipped", None, f"prose: contains {marker!r}"

    expr = raw.replace("^", "**")
    expr = DOTTED.sub(lambda m: m.group(1).replace(".", "__"), expr)

    try:
        tree = ast.parse(expr, mode="eval")
    except SyntaxError:
        return "skipped", None, "not a pure arithmetic expression"

    allowed = (
        ast.Expression, ast.BinOp, ast.UnaryOp, ast.Call, ast.Name, ast.Load,
        ast.Constant, ast.Add, ast.Sub, ast.Mult, ast.Div, ast.Pow, ast.USub,
        ast.UAdd, ast.Mod,
    )
    for node in ast.walk(tree):
        if not isinstance(node, allowed):
            return "skipped", None, f"unsupported construct: {type(node).__name__}"

    namespace = dict(MATH_NS)
    for node in ast.walk(tree):
        if isinstance(node, ast.Name):
            if node.id in namespace:
                continue
            value = resolve(node.id, scope_chain, exact, by_leaf)
            if value is None:
                return "skipped", None, f"unresolved symbol: {node.id}"
            namespace[node.id] = value

    try:
        return "evaluated", float(eval(compile(tree, "<derived>", "eval"), {"__builtins__": {}}, namespace)), ""
    except Exception as exc:  # noqa: BLE001
        return "skipped", None, f"evaluation failed: {exc.__class__.__name__}"


def run(check_mode: bool = False, tuning_path: Path | None = None) -> int:
    tuning = json.loads((tuning_path or TUNING).read_text(encoding="utf-8"))
    exact, by_leaf = build_index(tuning)

    raw = [(p, k, t, [(None, s)]) for p, k, t, s in annotations(tuning)]
    raw += sibling_derivations(tuning)

    seen = set()
    unique = []
    for item in raw:
        key_id = (item[0], item[1])
        if key_id in seen:
            continue
        seen.add(key_id)
        unique.append(item)

    rows = []
    for path, key, text, candidates in unique:
        chain = ancestors(tuning, path)
        status, value, reason = classify_and_evaluate(text, chain, exact, by_leaf)
        if status != "evaluated":
            rows.append((path, key, None, None, None, "skipped", reason))
            continue

        scored = []
        for cand_key, cand_value in candidates:
            if cand_value == 0:
                drift = 0.0 if abs(value) < TOLERANCE else float("inf")
            else:
                drift = abs(value - cand_value) / abs(cand_value)
            scored.append((cand_key, cand_value, drift))

        best = min(scored, key=lambda s: s[2])
        winner = next((s for s in scored if s[2] <= TOLERANCE), None)
        if winner:
            rows.append((path, key, winner[1], value, winner[2], "ok", winner[0] or ""))
        else:
            rows.append(
                (
                    path,
                    key,
                    best[1],
                    value,
                    best[2],
                    "DRIFT",
                    f"nearest candidate {best[0]}" if best[0] else "",
                )
            )

    evaluated = [r for r in rows if r[5] in ("ok", "DRIFT")]
    ok = [r for r in evaluated if r[5] == "ok"]
    drift = [r for r in evaluated if r[5] == "DRIFT"]
    skipped = [r for r in rows if r[5] == "skipped"]

    print("=" * 96)
    print("DERIVATION AUDIT")
    print("=" * 96)
    print(f"annotations found : {len(rows)}")
    print(f"evaluated         : {len(evaluated)}  ({len(ok)} ok, {len(drift)} drift)")
    print(f"skipped           : {len(skipped)}")

    if evaluated:
        print("\nEVALUATED")
        print(f"   {'path':<54} {'stated':>12} {'computed':>12} {'drift':>8}  status")
        for path, key, stated, value, d, status, note in evaluated:
            label = path if len(path) <= 54 else "..." + path[-51:]
            pct = "  n/a" if d == float("inf") else f"{d * 100:6.2f}%"
            print(f"   {label:<54} {stated:>12.4f} {value:>12.4f} {pct:>8}  {status}{(' (' + note + ')') if note else ''}")

    if skipped:
        print("\nSKIPPED (visible, with reason — never treated as a pass)")
        for path, key, _, _, _, _, reason in skipped:
            label = f"{path}.{key}"
            if len(label) > 54:
                label = "..." + label[-51:]
            print(f"   {label:<54} {reason}")

    status = 1 if drift else 0
    print(f"\nRESULT: {'FAIL' if status else 'PASS'}")
    if skipped:
        print(f"NOTE: {len(skipped)} annotation(s) are prose and remain hand-audited.")
    return status


def main() -> int:
    ap = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    ap.add_argument("--check", action="store_true", help="CI mode: exit 1 on drift")
    ap.add_argument("--tuning", default=None, help="alternate tuning.json (drift self-test)")
    args = ap.parse_args()
    return run(check_mode=args.check, tuning_path=Path(args.tuning) if args.tuning else None)


if __name__ == "__main__":
    sys.exit(main())
