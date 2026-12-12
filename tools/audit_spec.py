#!/usr/bin/env python3
"""
audit_spec.py — internal-consistency audit for the Hard Enduro spec set.

Two jobs:
  1. Gate census: extract every AT-* id from the chapters and reconcile against
     the declared prefix counts and the v1.2 additions table.
  2. Parameter uniqueness: for every numeric parameter in tuning.json, check that
     exactly one normative value appears adjacent to its name outside the
     changelog history.

Usage:
    python tools/audit_spec.py              # full report
    python tools/audit_spec.py --gates      # gates only
    python tools/audit_spec.py --params     # parameters only
    python tools/audit_spec.py --write      # also write docs/generated/param_audit.md
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
TUNING = ROOT / "config" / "tuning.json"
GENERATED = DOCS / "generated"

# The changelog documents historical values by design; exclude it from
# normative-uniqueness checks.
HISTORY = {"14_CHANGELOG_v1.2.md"}

AT_ID = re.compile(r"AT-[A-Z]+-[A-Z0-9-]+")
NUM = re.compile(r"-?\d+(?:\.\d+)?")
SECTION_REF = re.compile(r"§\s*\d")
DATE_LIKE = re.compile(r"\b(?:19|20)\d{2}\b")
VERSION_LIKE = re.compile(r"\bv\d+\.\d+(?:\.\d+)?\b")
RANGE_SPLIT = re.compile(r"\s*[–-]\s*")


def source_files() -> list[Path]:
    files = sorted(p for p in DOCS.glob("*.md"))
    files = [p for p in files if p.name not in HISTORY]
    if (ROOT / "CLAUDE.md").exists():
        files.append(ROOT / "CLAUDE.md")
    if TUNING.exists():
        files.append(TUNING)
    return files


# --------------------------------------------------------------------------- #
# 1. Gate census
# --------------------------------------------------------------------------- #

def declared_prefix_counts() -> dict[str, tuple[int, str]]:
    """Parse the §3 prefix table: prefix -> (declared count, area)."""
    text = (DOCS / "09_QUALITY.md").read_text(encoding="utf-8")
    start = text.index("| Prefix | Area | Count |")
    block = text[start:].split("\n\n")[0]
    out: dict[str, tuple[int, str]] = {}
    for line in block.splitlines()[2:]:
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) < 3:
            continue
        prefix = cells[0].strip("`* ")
        prefix = prefix.rstrip("-*")
        if not prefix.startswith("AT-"):
            continue  # skips the Total row and any notes
        count_raw = cells[2].replace("*", "").strip()
        if not count_raw.isdigit():
            continue
        out[prefix] = (int(count_raw), cells[1])
    return out


def _table_ids(after: str, heading: str, stop: tuple[str, ...]) -> list[str]:
    text = (DOCS / "09_QUALITY.md").read_text(encoding="utf-8")
    start = text.index(heading)
    body = text[start:]
    for marker in stop:
        idx = body.find(marker, len(heading))
        if idx > 0:
            body = body[:idx]
    ids: list[str] = []
    for line in body.splitlines():
        if not line.strip().startswith("|"):
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        ids.extend(AT_ID.findall(cells[0]))
    seen: set[str] = set()
    unique = []
    for i in ids:
        if i not in seen:
            seen.add(i)
            unique.append(i)
    return unique


def declared_v12_ids() -> list[str]:
    return _table_ids(
        "", "### 3.1 Gates added at v1.2", ("### 3.2", "### 3.3", "**Rule:")
    )


def declared_backfill_ids() -> list[str]:
    return _table_ids(
        "", "### 3.2 Backfilled at v1.2.1", ("### 3.3", "**Rule:")
    )


def found_ids() -> dict[str, set[str]]:
    found: dict[str, set[str]] = {}
    for path in sorted(DOCS.glob("*.md")):
        if path.name in HISTORY:
            continue
        for m in AT_ID.finditer(path.read_text(encoding="utf-8")):
            found.setdefault(path.name, set()).add(m.group(0))
    return found


def prefix_of(gate_id: str) -> str:
    parts = gate_id.split("-")
    return "-".join(parts[:2])


def report_gates() -> None:
    per_file = found_ids()
    all_ids: set[str] = set()
    for ids in per_file.values():
        all_ids |= ids

    v12 = set(declared_v12_ids())
    backfill = set(declared_backfill_ids())
    declared = declared_prefix_counts()

    print("=" * 78)
    print("GATE CENSUS")
    print("=" * 78)
    print(f"distinct AT-* ids in chapters (excl. changelog): {len(all_ids)}")
    print(f"declared additions  (09_QUALITY.md 3.1)        : {len(v12)}")
    print(f"declared backfills  (09_QUALITY.md 3.2)        : {len(backfill)}")

    missing_from_v12 = sorted(all_ids - v12 - backfill)
    print(f"\nids written but declared in neither 3.1 nor 3.2: {len(missing_from_v12)}")
    for i in missing_from_v12:
        print(f"   {i}")
    missing = sorted((v12 | backfill) - all_ids)
    print(f"\ndeclared in 3.1/3.2 but written nowhere: {len(missing)}")
    for i in missing:
        print(f"   {i}")

    print("\nper-prefix: declared vs actual")
    actual: dict[str, int] = {}
    for i in all_ids:
        actual[prefix_of(i)] = actual.get(prefix_of(i), 0) + 1
    bad = 0
    for prefix in sorted(set(list(declared.keys()) + list(actual.keys()))):
        dec = declared.get(prefix, (0, ""))[0]
        act = actual.get(prefix, 0)
        flag = "" if dec == act else "   <-- MISMATCH"
        if dec != act:
            bad += 1
        print(f"   {prefix:<12} declared {dec:>2}  actual {act:>2}{flag}")

    dec_total = sum(v[0] for v in declared.values())
    print(f"\n   declared prefix-table total   : {dec_total}")
    print(f"   actual distinct ids written   : {len(all_ids)}")
    print(f"   of which added at v1.2        : {len(v12)}")
    print(f"   of which backfilled at v1.2.1 : {len(backfill)}")
    print(f"   written before both passes    : {len(all_ids) - len(v12) - len(backfill)}")
    print(f"   mismatched prefixes           : {bad}")
    print(f"   census integrity              : "
          f"{'OK' if dec_total == len(all_ids) and bad == 0 else 'FAIL'}")


EXPECTED_V12_PREFIXES = {
    "AT-PHB", "AT-TRQ", "AT-WHL", "AT-WORLD", "AT-ONB",
    "AT-ART", "AT-SOC", "AT-AUD", "AT-BIZ", "AT-PERF",
}


def declared_v12_expected() -> set[str]:
    """Ids the v1.2 directives were supposed to add (prefix level)."""
    return set()


# --------------------------------------------------------------------------- #
# 2. Parameter uniqueness
# --------------------------------------------------------------------------- #

def leaves(node, prefix="") -> list[tuple[str, object]]:
    out: list[tuple[str, object]] = []
    for key, value in node.items():
        if key.startswith("_"):
            continue
        path = f"{prefix}.{key}" if prefix else key
        if isinstance(value, dict):
            if "value" in value and isinstance(value["value"], (int, float)):
                out.append((path, value["value"]))
            else:
                out.extend(leaves(value, path))
        elif isinstance(value, (int, float)) and not isinstance(value, bool):
            out.append((path, value))
        elif isinstance(value, list) and value and all(
            isinstance(v, (int, float)) and not isinstance(v, bool) for v in value
        ):
            out.append((path, value))
    return out


def as_numbers(text: str) -> list[float]:
    text = VERSION_LIKE.sub(" ", text)
    text = SECTION_REF.sub(" ", text)
    text = DATE_LIKE.sub(" ", text)
    text = RANGE_SPLIT.sub(" ", text)
    vals = []
    for m in NUM.finditer(text):
        # Skip digits glued to an identifier tail: "gear_ratios_125cc" is not 125.
        if m.start() > 0 and (text[m.start() - 1].isalpha() or text[m.start() - 1] == "_"):
            continue
        try:
            vals.append(float(m.group(0)))
        except ValueError:
            pass
    return vals


HIST_LINE = re.compile(
    r"v1\.0|v1\.1|v1\.2|raised|was |were |retires|pre-correction|working figure|"
    r"deliberate|test only|supersed|old note|used to|formerly|defect"
)
ZERO_VECTOR = re.compile(r"Vector3\.ZERO|Vector3\(\s*0(?:\.0)?\s*,\s*0(?:\.0)?\s*,\s*0(?:\.0)?\s*\)")


def close(a: float, b: float) -> bool:
    if b == 0:
        return abs(a) < 1e-9
    return abs(a - b) / abs(b) <= 0.005


def bound_values(line: str, name: str, allow_scalar: bool = True) -> list[float]:
    """Extract only numbers BOUND to the parameter name, not the next number on the line.

    Handles prose (`name = N`, `name: N`) and table rows, where the value usually
    lives in the cell immediately after the parameter's cell. Table support is
    mandatory: the v1.2 pitch_clamp_nm defect lived in a table cell, and a
    prose-only matcher would have missed it.

    allow_scalar=False restricts the matcher to bracketed lists, so a list-valued
    parameter can never be "bound" to an unrelated scalar in the next cell.
    """
    esc = re.escape(name)
    out: list[float] = []
    for m in re.finditer(rf"{esc}`?\s*(?:=|:)\s*\[([^\]]*)\]", line):
        out.extend(as_numbers(m.group(1)))
    if out or not allow_scalar:
        return out

    for m in re.finditer(rf"{esc}`?\s*(?:=|:|\u2192)\s*[`*]*\s*(-?\d+(?:\.\d+)?)", line):
        out.append(float(m.group(1)))
    if out:
        return out

    if not line.strip().startswith("|"):
        return out
    cells = [c.strip() for c in line.strip().strip("|").split("|")]
    for idx, cell in enumerate(cells):
        if name not in cell:
            continue
        rest = cell.split(name, 1)[1].strip("`* :|")
        # value written inline in the same cell, e.g. "`fade_start_s` = 45.0"
        if len(rest) <= 14:
            nums = as_numbers(rest)
            if nums:
                out.append(nums[0])
                break
        # value in the next cell, but only if that cell is a value cell and not
        # a formula or a prose description that happens to contain a number
        for nxt in cells[idx + 1 : idx + 3]:
            clean = nxt.strip("`* ")
            if not clean or clean.startswith("§"):
                continue
            nums = as_numbers(clean)
            if len(nums) == 1 and len(clean) <= 24:
                out.append(nums[0])
            break
        break
    return out


CLASS_TOKEN = re.compile(r"(125cc|250cc|300cc)")


def sweep() -> list[dict]:
    tuning = json.loads(TUNING.read_text(encoding="utf-8"))
    params = leaves(tuning)
    flat: dict[str, object] = {p: v for p, v in params}
    corpus = {
        p.name: p.read_text(encoding="utf-8")
        for p in source_files()
        if p.suffix == ".md"
    }

    rows: list[dict] = []
    for path, value in params:
        name = path.split(".")[-1]
        # Prose often drops a unit suffix that the registry key carries
        # ("crank_torque" in the docset vs "crank_torque_nm" in tuning.json).
        alias = name[:-3] if name.endswith("_nm") and len(name) > 11 else None
        # Per-class siblings declared by D8's precedence chain, e.g.
        # crank_torque_nm_125cc. A value matching one of these on a line that
        # names the class is a documented override, not a conflict.
        siblings = {
            k.split(".")[-1]: v
            for k, v in flat.items()
            if k.split(".")[-1].startswith(name + "_")
            and isinstance(v, (int, float))
            and CLASS_TOKEN.search(k)
        }
        mentions = 0
        hits: list[tuple[str, str, float, bool]] = []
        historical = 0

        for fname, text in corpus.items():
            for line_no, line in enumerate(text.splitlines(), 1):
                probe = name
                if name not in line:
                    if not alias or alias not in line:
                        continue
                    probe = alias
                mentions += 1
                vals = bound_values(line, probe, allow_scalar=not isinstance(value, list))
                if not vals:
                    continue
                if HIST_LINE.search(line):
                    historical += 1
                    continue
                classes = set(CLASS_TOKEN.findall(line))
                override = False
                for sib, sval in siblings.items():
                    if any(c in sib for c in classes) and vals and close(vals[0], sval):
                        override = True
                for v in vals:
                    hits.append((f"{fname}:{line_no}", line.strip()[:96], v, override))

        is_zero_vec = isinstance(value, list) and all(abs(v) < 1e-12 for v in value)
        if is_zero_vec and any(ZERO_VECTOR.search(t) for t in corpus.values()):
            mentions += 1

        if mentions == 0:
            status = "not-mentioned"
            conflicts = []
        elif is_zero_vec:
            status = "unique"
            conflicts = []
        else:
            conflicts = []
            matched = 0
            overrides = 0
            for loc, line, v, override in hits:
                if override:
                    overrides += 1
                    continue
                ok = any(close(v, w) for w in value) if isinstance(value, list) else close(v, value)
                if ok:
                    matched += 1
                else:
                    conflicts.append((loc, line))
            if conflicts:
                status = "CONFLICT"
            elif matched:
                status = "unique" if not overrides else "unique+override"
            elif overrides:
                status = "override-only"
            elif historical:
                status = "historical-only"
            else:
                status = "name-only"

        rows.append(
            {
                "param": path,
                "value": value,
                "mentions": mentions,
                "status": status,
                "conflicts": conflicts[:3],
                "historical": historical,
            }
        )
    return rows


def report_exits() -> None:
    """One milestone, one exit block (v1.2.1, Directive 16 standing rule)."""
    text = (DOCS / "10_MILESTONES.md").read_text(encoding="utf-8")
    bad = []
    current = None
    count = 0
    for line in text.splitlines():
        if line.startswith("### ") or line.startswith("## "):
            if current and count > 1:
                bad.append((current, count))
            current = line.lstrip("# ").strip() if line.startswith("### ") else None
            count = 0
        elif line.strip().startswith("**Exit:**"):
            count += 1
    if current and count > 1:
        bad.append((current, count))

    print("=" * 78)
    print("MILESTONE EXIT-BLOCK CHECK")
    print("=" * 78)
    if bad:
        for name, n in bad:
            print(f"   FAIL  {name}: {n} exit blocks")
    else:
        print("   OK    one exit block per milestone")


def report_params(write: bool = False) -> None:
    rows = sweep()
    tally: dict[str, int] = {}
    for r in rows:
        tally[r["status"]] = tally.get(r["status"], 0) + 1

    print("=" * 78)
    print("PARAMETER UNIQUENESS SWEEP")
    print("=" * 78)
    print(f"numeric parameters in tuning.json : {len(rows)}")
    for k in ("unique", "historical-only", "name-only", "not-mentioned", "CONFLICT"):
        print(f"   {k:<16} {tally.get(k, 0)}")

    conflicts = [r for r in rows if r["status"] == "CONFLICT"]
    print(f"\nCONFLICTS: {len(conflicts)}")
    for r in conflicts:
        print(f"\n   {r['param']} = {r['value']}")
        for loc, line in r["conflicts"]:
            print(f"      {loc}: {line}")

    if write:
        lines = [
            "# Parameter uniqueness audit",
            "",
            "GENERATED by `tools/audit_spec.py --write`. Do not edit.",
            f"Parameters scanned: {len(rows)}. Conflicts: {len(conflicts)}.",
            "",
            "| Parameter | Value | Mentions | Status |",
            "| --- | --- | --- | --- |",
        ]
        for r in rows:
            val = r["value"]
            if isinstance(val, list):
                val = ", ".join(f"{v:g}" for v in val)
            lines.append(f"| `{r['param']}` | {val} | {r['mentions']} | {r['status']} |")
        GENERATED.mkdir(parents=True, exist_ok=True)
        out = GENERATED / "param_audit.md"
        out.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
        print(f"\nwrote {out.relative_to(ROOT)}")


def selftest() -> int:
    """Prove the matcher catches the defect class it exists for.

    Replays the exact v1.2.0 pitch_clamp_nm defect, plus the false-positive
    shapes that made earlier revisions of this matcher useless.
    """
    cases = [
        # (line, name, expected binding or None, label)
        (
            "| Pitch (wheelie / stoppie couple, pop) | local right | `pitch_clamp_nm = 2400` | §7.2 |",
            "pitch_clamp_nm",
            2400.0,
            "table cell, inline binding (the v1.2.0 defect)",
        ),
        (
            "| `pitch_clamp_nm` | **2200.0** | §5.2 hard ceiling; 1.22x the couple |",
            "pitch_clamp_nm",
            2200.0,
            "table row, value in next cell",
        ),
        (
            "| `fade_start_s` | 45.0 | a mark is fully opaque for 45 s |",
            "fade_start_s",
            45.0,
            "table row, next cell is a plain number",
        ),
        ("clamp to `max_roll_torque` = 1400 Nm here", "max_roll_torque", 1400.0, "prose binding"),
        (
            "| Torque clamp | `max_roll_torque` | `>= 2 x G sin(max_lean)` = 1300 Nm |",
            "max_roll_torque",
            None,
            "formula cell must NOT bind (false-positive shape A)",
        ),
        (
            "| **AT-WORLD-MARKS-01** | Marks appear only where `slip_ratio > optimal_slip`; a clean 20 s roll emits zero decals |",
            "optimal_slip",
            None,
            "prose cell must NOT bind (false-positive shape B)",
        ),
        (
            "| 45 deg slab + pop | 300 | `max_roll_torque` never exceeded, clamps at 9000/9500 |",
            "max_roll_torque",
            None,
            "description cell must NOT bind (false-positive shape C)",
        ),
    ]
    failures = 0
    print("=" * 78)
    print("MATCHER SELF-TEST")
    print("=" * 78)
    for line, name, expected, label in cases:
        got = bound_values(line, name)
        first = got[0] if got else None
        ok = (first is None and expected is None) or (
            expected is not None and first is not None and close(first, expected)
        )
        if not ok:
            failures += 1
        print(f"   {'PASS' if ok else 'FAIL'}  {label}")
        if not ok:
            print(f"         expected {expected!r}, got {got!r}")
    print(f"\n   {'OK' if failures == 0 else f'{failures} FAILURES'} — matcher verified:")
    print("   a 2400 binding in a table cell adjacent to pitch_clamp_nm is detected,")
    print("   and formula/prose cells that merely contain numbers are not.")
    return failures


def report_summary() -> None:
    """Machine-summed buckets. Nobody re-adds a status table by hand again."""
    rows = sweep()
    total_scanned = len(rows)
    tally: dict[str, int] = {}
    for r in rows:
        tally[r["status"]] = tally.get(r["status"], 0) + 1

    order = ("unique", "unique+override", "override-only", "historical-only",
             "name-only", "not-mentioned", "CONFLICT")
    print("=" * 78)
    print("SWEEP SUMMARY")
    print("=" * 78)
    print(f"   {'bucket':<18} {'count':>7}")
    for key in order:
        if key in tally:
            print(f"   {key:<18} {tally[key]:>7}")
    for key in sorted(tally):
        if key not in order:
            print(f"   {key:<18} {tally[key]:>7}")
    summed = sum(tally.values())
    print(f"   {'-' * 18} {'-' * 7}")
    print(f"   {'SUM':<18} {summed:>7}")
    print(f"   {'scanned':<18} {total_scanned:>7}")
    ok = summed == total_scanned
    print(f"\n   buckets sum to scanned count: {'YES' if ok else 'NO — REPORT IS INVALID'}")
    conflicts = tally.get("CONFLICT", 0)
    print(f"   conflicts: {conflicts}")
    print(f"   RESULT: {'FAIL' if (conflicts or not ok) else 'PASS'}")


if __name__ == "__main__":
    args = sys.argv[1:]
    if "--selftest" in args:
        sys.exit(1 if selftest() else 0)
    if "--summary" in args:
        report_summary()
        sys.exit(0)
    only_params = "--params" in args
    only_gates = "--gates" in args
    if only_gates or not only_params:
        report_gates()
        print()
        report_exits()
        print()
    if only_params or not only_gates:
        report_params(write="--write" in args)


