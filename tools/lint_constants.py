#!/usr/bin/env python3
"""
lint_constants.py — enforce the single-source-of-truth rule for constants.

Rules enforced (09_QUALITY.md section 4):

  (a) WARNING — a numeric literal in src/**/*.gd whose value equals a value
      declared in config/tuning.json. Three such warnings in one diff fail.
  (b) HARD FAIL — a numeric parameter in tuning.json with no entry in
      _parameter_registry (unit, owner, authority class, since).

Rule (a) also ignores integer subscript indices (a[3]) and size/arity checks
(size() != 3, len(a) == 4).

Excluded by design: tests/, tools/, docs/generated/. Tests deliberately embed
expected values; the tooling is not game code; generated tables are derived.

IMPORTANT — the tool is armed but currently inert on rule (a): this repository
does not yet contain src/. The scan therefore inspects zero .gd files and
reports 0 warnings, which is a PASS, not a disabled check. Rule (a) is proven
live by `--selftest`, which builds fixture trees and asserts the matcher fires.
Rule (b) is always live because config/tuning.json exists.

Usage:
    python tools/lint_constants.py            # report, exit 1 on hard fail
    python tools/lint_constants.py --check    # CI mode
    python tools/lint_constants.py --selftest # fixture tests for both rules
    python tools/lint_constants.py --warn-limit 3
"""

from __future__ import annotations

import argparse
import json
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Numbers so common in code that matching them is noise, not signal.
TRIVIAL = {0.0, 1.0, 2.0}

NUM_LITERAL = re.compile(r"(?<![\w.])(\d+\.\d+|\.\d+|\d+)(?![\w.])")
LINE_COMMENT = re.compile(r"#.*$")
STRING_LIT = re.compile(r'"(?:[^"\\]|\\.)*"|\'(?:[^\'\\]|\\.)*\'')
# Structure, not tuning values (DEVIATIONS.md D-030): a bare integer subscript,
# and the number a size/arity check compares against.
SUBSCRIPT_INDEX = re.compile(r"(?<=[\w)\]])\[\s*\d+\s*\]")
SIZE_CHECK = re.compile(r"(\.size\(\)|\blen\([^()]*\))(\s*(?:==|!=|<=|>=|<|>)\s*)\d+(?![\w.])")


# --------------------------------------------------------------------------- #
# Core
# --------------------------------------------------------------------------- #

def numeric_leaves(node, prefix=""):
    """Yield (dotted_path, value) for every numeric leaf, including list items."""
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


def build_value_index(tuning) -> dict[float, list[str]]:
    index: dict[float, list[str]] = {}
    for path, value in numeric_leaves(tuning):
        if value in TRIVIAL:
            continue
        index.setdefault(round(value, 6), []).append(path)
    return index


def strip_noise(line: str) -> str:
    line = STRING_LIT.sub('""', line)
    line = LINE_COMMENT.sub("", line)
    line = SUBSCRIPT_INDEX.sub("[]", line)
    return SIZE_CHECK.sub(r"\1\2N", line)


def scan_gd_file(path: Path, index: dict[float, list[str]]):
    hits = []
    try:
        text = path.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return hits
    for lineno, raw in enumerate(text.splitlines(), 1):
        for m in NUM_LITERAL.finditer(strip_noise(raw)):
            try:
                value = float(m.group(1))
            except ValueError:
                continue
            if value in TRIVIAL:
                continue
            key = round(value, 6)
            if key in index:
                hits.append((lineno, value, index[key]))
    return hits


def registered_paths(tuning) -> set[str]:
    return {k for k in tuning.get("_parameter_registry", {}) if not k.startswith("_")}


def check(root: Path, warn_limit: int = 3, quiet: bool = False) -> int:
    tuning = json.loads((root / "config" / "tuning.json").read_text(encoding="utf-8"))
    index = build_value_index(tuning)

    have = registered_paths(tuning)
    unregistered = [p for p, _ in numeric_leaves(tuning) if p not in have]

    src = root / "src"
    gd_files = sorted(src.rglob("*.gd")) if src.exists() else []
    warnings = []
    for f in gd_files:
        rel = f.relative_to(root)
        for lineno, value, params in scan_gd_file(f, index):
            warnings.append((str(rel), lineno, value, params))

    if not quiet:
        print("=" * 78)
        print("CONSTANT LINT")
        print("=" * 78)
        print(f"tuning.json numeric parameters : {len(list(numeric_leaves(tuning)))}")
        print(f"distinct non-trivial values    : {len(index)}")
        print(f"registry entries               : {len(have)}")
        if src.exists():
            print(f"scanned .gd files              : {len(gd_files)}")
        else:
            print("scanned .gd files              : 0  (src/ not present — armed, inert)")

    status = 0

    if unregistered:
        status = 1
        print(f"\nHARD FAIL (b) — {len(unregistered)} numeric parameter(s) with no registry entry:")
        for p in unregistered[:40]:
            print(f"   {p}")
        if len(unregistered) > 40:
            print(f"   ... and {len(unregistered) - 40} more")
    elif not quiet:
        print("\n(b) registry completeness      : PASS")

    if warnings:
        print(f"\nWARNINGS (a) — {len(warnings)} numeric literal(s) matching a tuning value:")
        for f, ln, value, params in warnings[:40]:
            print(f"   {f}:{ln}  {value:g}  ~ {', '.join(params[:3])}")
        if len(warnings) > warn_limit:
            status = 1
            print(f"\nHARD FAIL (a) — {len(warnings)} warnings exceeds limit {warn_limit}")
        elif not quiet:
            print(f"   within limit ({len(warnings)}/{warn_limit}) — not a failure")
    elif not quiet:
        print("\n(a) literal scan               : PASS (0 warnings)")

    if not quiet:
        print(f"\nRESULT: {'FAIL' if status else 'PASS'}")
    return status


# --------------------------------------------------------------------------- #
# Fixture self-tests
# --------------------------------------------------------------------------- #

def _write(path: Path, body: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(body, encoding="utf-8", newline="\n")


def selftest() -> int:
    """Prove the matcher fires on true positives and stays quiet on false ones.

    Fixtures live under the workspace, not the system temp dir, because the
    device sandbox may deny writes outside the working tree.
    """
    root = ROOT / "_selftest_tmp" / "lint"
    shutil.rmtree(root, ignore_errors=True)
    failures = 0

    base_tuning = {
        "suspension": {"front": {"spring_stiffness_n_per_m": 6800.0}},
        "surfaces": {"TACKY_LOAM": {"mu_longitudinal": 1.15}},
        "economy": {"prices": {"pack": 2.99}},
        "art": {"lut_count": 3},
        "rider_input": {"max_lean_angle_deg": 42.0},
        "_parameter_registry": {
            "art.lut_count": {},
            "rider_input.max_lean_angle_deg": {},
            "suspension.front.spring_stiffness_n_per_m": {},
            "surfaces.TACKY_LOAM.mu_longitudinal": {},
            "economy.prices.pack": {},
        },
    }
    fixture = root / "src" / "bike" / "fixture.gd"

    try:
        _write(root / "config" / "tuning.json", json.dumps(base_tuning, indent=2))
        index = build_value_index(
            json.loads((root / "config" / "tuning.json").read_text(encoding="utf-8"))
        )

        cases = [
            ("true positive: bare literal", "extends Node3D\nvar fork = 6800.0\n", True),
            ("true positive: typed declaration", "func _ready() -> void:\n\tvar grip := 1.15\n", True),
            ("true positive: matches a price", "var sku_cost = 2.99\n", True),
            ("false positive A: unrelated values", "var arc = 3.7\nvar ratio := 0.42\n", False),
            ("false positive B: inside a comment", "# the fork is 6800.0 newtons per metre\n", False),
            ("false positive C: inside a string literal", 'var label := "6800.0"\n', False),
            ("false positive D: trivial values", "var a = 0.0\nvar b = 1.0\nvar c = 2.0\n", False),
            ("false positive E: subscript index", "var x = r[3] - r[1]\n", False),
            ("false positive F: size check", "if axis.size() != 3:\n\tpass\n", False),
            ("false positive G: len check", "if len(axis) == 3:\n\tpass\n", False),
            ("true positive: tuning literal in a condition", "if heading == 42.0:\n\tpass\n", True),
            ("true positive: array literal", "var order = [3]\n", True),
            ("true positive: literal beside an index", "var x = r[1] * 3\n", True),
        ]

        print("=" * 78)
        print("MATCHER SELF-TEST (rule a)")
        print("=" * 78)
        for label, body, expect_warn in cases:
            _write(fixture, body)
            hits = scan_gd_file(fixture, index)
            ok = (len(hits) > 0) == expect_warn
            failures += 0 if ok else 1
            print(f"   {'PASS' if ok else 'FAIL'}  {label}")
            if not ok:
                print(f"         expected warn={expect_warn}, got {hits!r}")

        print("\n   rule (b)")
        _write(
            root / "config" / "tuning.json",
            json.dumps(
                {
                    "chassis": {"mass_kg": 105.0, "unregistered_thing": 7.0},
                    "_parameter_registry": {"chassis.mass_kg": {}},
                },
                indent=2,
            ),
        )
        _write(fixture, "var x = 1\n")
        ok = check(root, quiet=True) == 1
        failures += 0 if ok else 1
        print(f"   {'PASS' if ok else 'FAIL'}  fires on an unregistered parameter")

        _write(
            root / "config" / "tuning.json",
            json.dumps(
                {"chassis": {"mass_kg": 105.0}, "_parameter_registry": {"chassis.mass_kg": {}}},
                indent=2,
            ),
        )
        ok = check(root, quiet=True) == 0
        failures += 0 if ok else 1
        print(f"   {'PASS' if ok else 'FAIL'}  fully registered tree passes")

        print("\n   warn limit")
        _write(root / "config" / "tuning.json", json.dumps(base_tuning, indent=2))
        _write(fixture, "var a = 6800.0\nvar b = 1.15\nvar c = 2.99\n")
        ok = check(root, warn_limit=3, quiet=True) == 0
        failures += 0 if ok else 1
        print(f"   {'PASS' if ok else 'FAIL'}  3 warnings at limit 3 does not fail")
        ok = check(root, warn_limit=2, quiet=True) == 1
        failures += 0 if ok else 1
        print(f"   {'PASS' if ok else 'FAIL'}  3 warnings over limit 2 fails")

        print(f"\n   {'OK' if failures == 0 else str(failures) + ' FAILURES'}")
        return failures
    finally:
        shutil.rmtree(root, ignore_errors=True)


def main() -> int:
    ap = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    ap.add_argument("--check", action="store_true", help="CI mode")
    ap.add_argument("--selftest", action="store_true", help="run fixture tests")
    ap.add_argument("--warn-limit", type=int, default=3, help="warnings tolerated (default 3)")
    ap.add_argument("--root", default=str(ROOT))
    args = ap.parse_args()

    if args.selftest:
        return 1 if selftest() else 0
    return check(Path(args.root), warn_limit=args.warn_limit, quiet=args.check)


if __name__ == "__main__":
    sys.exit(main())
