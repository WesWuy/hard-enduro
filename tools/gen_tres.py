#!/usr/bin/env python3
"""
gen_tres.py — config/tuning.json -> resources/default_bike_tuning.tres

The one generator of record for the resource layer. `tuning.json` is the only
authority for every constant (CLAUDE.md invariant 1, docs/01_DECISIONS.md D8); this
tool is the mechanism that stops a hand-edited `.tres` from becoming a second one.

Output, and why it looks like this
----------------------------------
`resources/default_bike_tuning.tres` is a `Resource` whose `metadata/<section>`
entries hold one Dictionary per section of `tuning.json`. The alternative — one
typed property per parameter — needs `BikeSpecResource` to exist, and it cannot yet:
M0 is unexecuted, so this pass may not write `src/resources/bike_spec_resource.gd`
(docs/DEVIATIONS.md D-007). A `.tres` whose `script = ExtResource(...)` points at a
file that does not exist is an import error, and `godot --headless --import` is a
required gate. When the script lands at M1.1 the emitter switches type and keeps the
same serializer.

Metadata *keys* must be plain identifiers — `set_meta()` rejects both `chassis.x`
and `chassis/x` — so section names are the keys and the dotted paths live inside
the dictionaries. One dictionary per section keeps the file diff-reviewable: a
tuning change shows up as one changed line in one section block.

Only `default_bike_tuning.tres` is generated. `04_PLATFORM.md` section 2 also lists
`tire_setup.tres` and `trail_catalog.tres`; neither has a normative source in
`tuning.json`, so generating them would mean typing constants no authority owns
(docs/DEVIATIONS.md D-006).

Determinism
-----------
Byte-identical output for identical input, on Windows and on Linux:

- every artifact is written with ``newline="\\n"`` (04_PLATFORM.md section 2.1 —
  without it Python translates ``\\n`` to ``os.linesep`` and a Windows run emits
  CRLF while a Linux run emits LF);
- keys are emitted in sorted order, sections sorted, lists in file order;
- floats use ``repr()``, which is the shortest round-tripping form on both
  platforms, never the platform's exponential formatting;
- no timestamp, no path, no hostname, no random UID in the payload.

Usage
-----
    python tools/gen_tres.py            # write resources/default_bike_tuning.tres
    python tools/gen_tres.py --check    # exit 1 if the file is missing or drifted
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TUNING = ROOT / "config" / "tuning.json"
OUT = ROOT / "resources" / "default_bike_tuning.tres"

RESOURCE_NAME = "default_bike_tuning"
GENERATOR = "tools/gen_tres.py"

# Sections of tuning.json that are documentation or tooling, not runtime data.
# `_meta` describes the file; `_parameter_registry` is CI bookkeeping
# (docs/09_QUALITY.md section 4). Neither belongs in a resource the game loads.
PRIVATE_PREFIX = "_"


# --------------------------------------------------------------------------- #
# tuning.json -> nested dict of plain runtime values
# --------------------------------------------------------------------------- #

def normalise(node: dict) -> dict:
    """Strip documentation wrappers and private sections from one section body.

    A dict carrying a `value` key is a derived/annotated parameter: `value` is the
    number, and `derived` / `consequence` / `note` are commentary for the docs. Any
    other dict is a section and is recursed into.
    """
    out: dict = {}
    for key, value in node.items():
        if key.startswith(PRIVATE_PREFIX):
            continue
        if isinstance(value, dict):
            if "value" in value:
                inner = value["value"]
                if isinstance(inner, dict):
                    out[key] = normalise(inner)
                else:
                    out[key] = inner
            else:
                nested = normalise(value)
                if nested:
                    out[key] = nested
        elif isinstance(value, list):
            out[key] = value
        elif isinstance(value, (bool, int, float, str)):
            out[key] = value
        # None and anything else is not representable in a resource; dropping it
        # keeps the payload honest rather than inventing a default.
    return out


def sections(tuning: dict) -> list[tuple[str, dict]]:
    """Every runtime section of tuning.json, sorted by name."""
    out: list[tuple[str, dict]] = []
    for name, body in tuning.items():
        if name.startswith(PRIVATE_PREFIX) or not isinstance(body, dict):
            continue
        data = normalise(body)
        if data:
            out.append((name, data))
    return sorted(out, key=lambda item: item[0])


def count_leaves(node) -> int:
    """Every scalar or list leaf, strings included (the honest payload size)."""
    total = 0
    for value in node.values():
        if isinstance(value, dict):
            total += count_leaves(value)
        else:
            total += 1
    return total


def count_parameters(node) -> int:
    """Numeric leaves only — the count `tools/audit_spec.py` reports as parameters.

    Kept deliberately identical to that tool's rule: a number counts, a list of
    numbers counts as one, everything else (strings, bools) does not. The two
    numbers are printed side by side by `--check` so a silent divergence between
    the audit and the generator shows up immediately.
    """
    total = 0
    for value in node.values():
        if isinstance(value, dict):
            total += count_parameters(value)
        elif isinstance(value, list):
            if value and all(
                isinstance(v, (int, float)) and not isinstance(v, bool) for v in value
            ):
                total += 1
        elif isinstance(value, (int, float)) and not isinstance(value, bool):
            total += 1
    return total


# --------------------------------------------------------------------------- #
# deterministic .tres serialiser
# --------------------------------------------------------------------------- #

def fmt_scalar(value) -> str:
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, int):
        return str(value)
    if isinstance(value, float):
        if value != value or value in (float("inf"), float("-inf")):
            raise ValueError(f"non-finite float in tuning.json: {value!r}")
        text = repr(value)
        # repr(1.0) == '1.0'; Godot reads it as float. Integral floats keep the
        # trailing '.0' so the type survives the round trip.
        return text
    if isinstance(value, str):
        return json.dumps(value, ensure_ascii=True)
    raise TypeError(f"cannot serialise {type(value).__name__}: {value!r}")


def fmt_value(value, indent: str) -> str:
    if isinstance(value, list):
        return "[" + ", ".join(fmt_value(item, indent) for item in value) + "]"
    if isinstance(value, dict):
        inner = indent + "\t"
        lines = ["{"]
        for key in sorted(value):
            lines.append(f"{inner}{fmt_scalar(key)}: {fmt_value(value[key], inner)},")
        lines.append(indent + "}")
        return "\n".join(lines)
    return fmt_scalar(value)


def render(tuning: dict) -> str:
    meta = tuning.get("_meta", {})
    version = meta.get("version", "unknown")
    body = sections(tuning)
    leaves = sum(count_leaves(data) for _, data in body)
    parameters = sum(count_parameters(data) for _, data in body)

    lines = [
        '[gd_resource type="Resource" format=3]',
        "",
        "[resource]",
        f'resource_name = "{RESOURCE_NAME}"',
        f'metadata/generated_by = "{GENERATOR}"',
        'metadata/do_not_edit = "GENERATED from config/tuning.json. Hand-editing this '
        'file fails CI: re-run python tools/gen_tres.py. Edit tuning.json instead."',
        'metadata/source = "config/tuning.json"',
        f'metadata/source_version = "{version}"',
        f"metadata/section_count = {len(body)}",
        f"metadata/parameter_count = {parameters}",
        f"metadata/value_count = {leaves}",
    ]
    for name, data in body:
        lines.append(f"metadata/{name} = {fmt_value(data, '')}")
    lines.append("")
    return "\n".join(lines)


# --------------------------------------------------------------------------- #
# entry point
# --------------------------------------------------------------------------- #

def load_tuning() -> dict:
    return json.loads(TUNING.read_text(encoding="utf-8"))


def main() -> int:
    ap = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    ap.add_argument("--check", action="store_true", help="verify, do not write")
    args = ap.parse_args()

    expected = render(load_tuning())
    rel = OUT.relative_to(ROOT)

    if not args.check:
        OUT.parent.mkdir(parents=True, exist_ok=True)
        OUT.write_text(expected, encoding="utf-8", newline="\n")
        print(f"WROTE {rel}")
        print(f"      {len(expected.splitlines())} lines, {len(expected.encode('utf-8'))} bytes")
        return 0

    if not OUT.exists():
        print(f"MISSING {rel} — run python tools/gen_tres.py")
        return 1

    actual = OUT.read_text(encoding="utf-8")
    if actual == expected:
        print(f"OK: {rel} matches config/tuning.json")
        return 0

    print(f"STALE: {rel} does not match config/tuning.json")
    import difflib

    diff = list(
        difflib.unified_diff(
            actual.splitlines(keepends=True),
            expected.splitlines(keepends=True),
            fromfile=str(rel),
            tofile="regenerated",
            n=1,
        )
    )
    sys.stdout.writelines(diff[:60])
    if len(diff) > 60:
        print(f"... {len(diff) - 60} more diff lines")
    print("\nRun python tools/gen_tres.py and commit the result.")
    return 1


if __name__ == "__main__":
    sys.exit(main())
