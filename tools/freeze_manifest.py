#!/usr/bin/env python3
"""
freeze_manifest.py — hash the frozen document set.

Writes docs/FREEZE_MANIFEST.md containing SHA-256 for every normative source
file, plus environment facts (git presence, toolchain versions). The manifest
is the answer to "has anything changed since freeze?" — a single hash diff.

Hashes SOURCES, not build artifacts. out/ and docs/generated/ are deterministic
products of the sources and are listed separately for information only.

Usage:
    python tools/freeze_manifest.py            # write docs/FREEZE_MANIFEST.md
    python tools/freeze_manifest.py --check    # exit 1 if any hash drifted
"""

from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import platform
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs" / "FREEZE_MANIFEST.md"
PASS_ID = "v1.3.4"

SOURCES = [
    *sorted(p for p in (ROOT / "docs").glob("*.md") if p.name != OUT.name),
    *sorted((ROOT / "docs" / "generated").glob("*.md")),
    *sorted((ROOT / "tools").glob("*.py")),
    *sorted((ROOT / "tools").glob("*.txt")),
    ROOT / "CLAUDE.md",
    ROOT / "config" / "tuning.json",
    ROOT / ".gitattributes",
]


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    h.update(path.read_bytes())
    return h.hexdigest()


def git_present() -> bool:
    try:
        r = subprocess.run(
            ["git", "rev-parse", "--is-inside-work-tree"],
            cwd=ROOT,
            capture_output=True,
            text=True,
            timeout=10,
        )
        return r.returncode == 0 and r.stdout.strip() == "true"
    except Exception:  # noqa: BLE001
        return False


def git_tags() -> list[str]:
    """Annotated and lightweight tags in this repository, newest first by name."""
    try:
        r = subprocess.run(
            ["git", "tag", "--list"],
            cwd=ROOT,
            capture_output=True,
            text=True,
            timeout=10,
        )
        if r.returncode != 0:
            return []
        tags = [line.strip() for line in r.stdout.splitlines() if line.strip()]
        return sorted(tags, reverse=True)
    except Exception:  # noqa: BLE001
        return []


def tool_version(cmd: list[str]) -> str:
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=10)
        return (r.stdout or r.stderr).strip().splitlines()[0]
    except Exception:  # noqa: BLE001
        return "unavailable"


def build_manifest() -> str:
    rows = []
    for p in SOURCES:
        if not p.exists():
            continue
        rows.append((str(p.relative_to(ROOT)).replace("\\", "/"), p.stat().st_size, sha256(p)))

    docx = sorted((ROOT / "out").glob("*.docx"))
    docx_rows = [
        (str(p.relative_to(ROOT)).replace("\\", "/"), p.stat().st_size, sha256(p)) for p in docx
    ]

    lines = [
        f"# FREEZE MANIFEST — Hard Enduro Spec {PASS_ID}",
        "",
        f"**Pass ID:** {PASS_ID}",
        "",
        f"**Frozen:** {dt.date.today().isoformat()}",
        "",
        f"**Files hashed:** {len(rows)} normative sources",
        "",
        f"**Algorithm:** SHA-256",
        "",
        "This is the reference point for post-freeze change. Any difference between a",
        "listed hash and the file on disk is either a sanctioned change (which requires",
        "a deviations entry in `docs/DEVIATIONS.md` and a version bump) or unauthorised",
        "drift (which is a defect).",
        "",
        "---",
        "",
        "## Version control",
        "",
    ]

    if git_present():
        tags = git_tags()
        lines += [
            "**The standing blocker recorded at v1.2.1–v1.3.0 is CLOSED.** This workspace",
            "is a git repository: `git rev-parse --is-inside-work-tree` succeeds, the frozen",
            "set is history, and the freeze is tagged.",
            "",
            "| Tag | Meaning |",
            "| --- | --- |",
        ]
        for tag in tags:
            meaning = "frozen import of the set" if tag == "v1.3.0" else "post-freeze errata + register"
            lines.append(f"| `{tag}` | {meaning} |")
        if not tags:
            lines.append("| *(none)* | repository has no tags — the freeze is not marked |")
        lines += [
            "",
            "The `.gitattributes` mandate (`04_PLATFORM.md` §2.1) is now enforceable, and the",
            "`git diff --exit-code` reproducibility gates in `09_QUALITY.md` §4 can run.",
            "This manifest remains the second, independent integrity check: a hash mismatch",
            "means a normative source changed without a `docs/DEVIATIONS.md` entry.",
            "",
        ]
    else:
        lines += [
            "`git rev-parse --is-inside-work-tree` fails: this workspace is **not** under",
            "version control. Consequences, stated plainly:",
            "",
            "- **No tag exists**, because there is nothing to tag.",
            "- There is no history, so the changelog is the *only* record of how this",
            "  specification reached its current state.",
            "- The `.gitattributes` mandate (`04_PLATFORM.md` §2.1) is written but",
            "  **unenforceable here**: line-ending normalisation, LFS tracking and",
            "  the `git diff --exit-code` reproducibility gates all assume a repo.",
            "- `git diff --exit-code` checks in `09_QUALITY.md` §4 cannot run.",
            "",
            "**The freeze manifest is the mitigation:** it provides a hash-based integrity",
            "check that survives the absence of history. Initialising a repo and creating",
            "the tag is the first action of Phase One, before any `src/` file is written.",
            "",
        ]

    lines += [
        "---",
        "",
        "## Environment at freeze",
        "",
        "| Fact | Value |",
        "| --- | --- |",
        f"| OS | {platform.system()} {platform.release()} |",
        f"| Python | {sys.version.split()[0]} |",
        f"| git repository | {'yes' if git_present() else 'NO'} |",
        f"| Documented engine pin | Godot 4.4.1-stable — project.godot + CI image digest |",
        "",
        "---",
        "",
        "## Normative sources",
        "",
        "| File | Bytes | SHA-256 |",
        "| --- | --- | --- |",
    ]
    for name, size, digest in rows:
        lines.append(f"| `{name}` | {size:,} | `{digest}` |")

    if docx_rows:
        lines += [
            "",
            "## Build artifacts (informational — deterministic products of the sources)",
            "",
            "| File | Bytes | SHA-256 |",
            "| --- | --- | --- |",
        ]
        for name, size, digest in docx_rows:
            lines.append(f"| `{name}` | {size:,} | `{digest}` |")

    lines += [
        "",
        "---",
        "",
        "## Verification",
        "",
        "```",
        "python tools/freeze_manifest.py --check",
        "```",
        "",
        "Exits 1 if any normative source differs from this manifest. Run it as the",
        "first step of any pass, and again before delivering.",
        "",
    ]
    return "\n".join(lines)


def check() -> int:
    if not OUT.exists():
        print("no manifest yet — run without --check first")
        return 1
    text = OUT.read_text(encoding="utf-8")
    import re

    listed = dict(re.findall(r"\| `([^`]+)` \| [\d,]+ \| `([0-9a-f]{64})` \|", text))
    drift = []
    missing = []
    for name, digest in listed.items():
        p = ROOT / name
        if not p.exists():
            missing.append(name)
            continue
        if sha256(p) != digest:
            drift.append(name)

    print("=" * 78)
    print("FREEZE MANIFEST CHECK")
    print("=" * 78)
    print(f"files listed : {len(listed)}")
    print(f"drifted      : {len(drift)}")
    for n in drift:
        print(f"   DRIFT   {n}")
    print(f"missing      : {len(missing)}")
    for n in missing:
        print(f"   MISSING {n}")
    ok = not drift and not missing
    print(f"\nRESULT: {'PASS — set matches freeze' if ok else 'FAIL — post-freeze change without a deviations entry'}")
    return 0 if ok else 1


def main() -> int:
    ap = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    ap.add_argument("--check", action="store_true", help="verify against existing manifest")
    args = ap.parse_args()

    if args.check:
        return check()

    OUT.write_text(build_manifest(), encoding="utf-8", newline="\n")
    print(f"wrote {OUT.relative_to(ROOT)}")
    print(f"hashed {len(SOURCES)} source paths")
    return 0


if __name__ == "__main__":
    sys.exit(main())
