#!/usr/bin/env python3
"""
build_docs.py — render docs/*.md + config/tuning.json into a handover DOCX.

The DOCX is an ARTIFACT. Never edit it. Edit docs/*.md or config/tuning.json.

Usage:
    python tools/build_docs.py                  # build + write docs/generated/tuning.md
    python tools/build_docs.py --check          # fail if generated output is stale
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

from docx import Document
from docx.enum.section import WD_ORIENT
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
OUT = ROOT / "out"
TUNING = ROOT / "config" / "tuning.json"
GENERATED = DOCS / "generated"

DOC_ORDER = [
    "00_HANDOVER.md",
    "01_DECISIONS.md",
    "02_M0_GATE.md",
    "03_CONTROLS.md",
    "04_PLATFORM.md",
    "05_PHYSICS.md",
    "06_WORLD.md",
    "07_PROGRESSION.md",
    "08_FEEDBACK.md",
    "09_QUALITY.md",
    "10_MILESTONES.md",
    "11_RISKS.md",
    "12_ART_STANDARD.md",
    "13_FTUE.md",
    "14_CHANGELOG_v1.2.md",
]

VERSION = "v1.3.5"

MONO = "Consolas"
BODY = "Calibri"
ACCENT = RGBColor(0x1F, 0x3A, 0x5F)
MUTED = RGBColor(0x5A, 0x5A, 0x5A)


# --------------------------------------------------------------------------- #
# tuning.json -> markdown
# --------------------------------------------------------------------------- #

def _fmt(value) -> str:
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, float):
        return f"{value:g}"
    return str(value)


def flatten(node, prefix="") -> list[tuple[str, object]]:
    rows: list[tuple[str, object]] = []
    for key, value in node.items():
        if key.startswith("_"):
            continue
        path = f"{prefix}.{key}" if prefix else key
        if isinstance(value, dict):
            if "value" in value and len([k for k in value if not k.startswith("_")]) == 1:
                rows.append((path, value["value"]))
            elif "derived" in value and "value" in value:
                rows.append((path, value["value"]))
            else:
                rows.extend(flatten(value, path))
        elif isinstance(value, list) and value and not isinstance(value[0], (dict, list)):
            rows.append((path, ", ".join(_fmt(v) for v in value)))
        else:
            rows.append((path, value))
    return rows


def collect_notes(node, prefix="") -> list[tuple[str, str]]:
    notes: list[tuple[str, str]] = []
    SKIP = {"_meta", "_parameter_registry", "_note"}
    for key, value in node.items():
        path = f"{prefix}.{key}" if prefix else key
        if isinstance(value, dict):
            if key in SKIP:
                continue
            for k in ("consequence", "derived", "note", "feel", "spring_derived",
                      "bump_stop_derived", "damper_derived", "center_of_mass_note",
                      "inertia_note", "max_drive_torque_note", "crank_torque_note",
                      "throttle_curve_derived", "clutch_pop_pitch_couple_derived",
                      "pop_lift_duration_derived", "pitch_clamp_derived",
                      "yaw_clamp_derived", "gear_ratios_note", "lut_override_policy",
                      "allocation_policy"):
                if k in value and isinstance(value[k], str):
                    notes.append((f"{path}.{k}", value[k]))
            notes.extend(collect_notes(value, path))
    return notes


def build_tuning_markdown(tuning: dict) -> str:
    meta = tuning.get("_meta", {})
    version = meta.get("version", "?")
    lines = [
        "# A — Generated Parameter Tables",
        "",
        f"Generated from `config/tuning.json` **v{version}** by `tools/build_docs.py`. DO NOT EDIT.",
        "",
        "`tuning.json` is the only authority for every constant in this project. "
        "If a value appears in prose anywhere in this document set, the value in "
        "this appendix wins.",
        "",
        "## A.1 Balance derivation",
        "",
    ]

    bal = tuning.get("balance_derivation", {})
    for key in (
        "gravity_destabilising_stiffness_nm_per_rad",
        "inertia_about_contact_line_kgm2",
        "static_hold_torque_at_max_lean_nm",
    ):
        entry = bal.get(key)
        if isinstance(entry, dict):
            lines.append(f"- **{key}** = {_fmt(entry.get('value'))}  ")
            lines.append(f"  `{entry.get('derived', '')}`  ")
            if entry.get("consequence"):
                lines.append(f"  {entry['consequence']}  ")
            lines.append("")

    lines += ["## A.2 Parameter values", "", "| Path | Value |", "| --- | --- |"]
    for path, value in flatten(tuning):
        if isinstance(value, (dict, list)):
            continue
        text = _fmt(value).replace("|", "\\|")
        if len(text) > 110:
            text = text[:107] + "..."
        lines.append(f"| `{path}` | {text} |")

    notes = collect_notes(tuning)
    if notes:
        lines += ["", "## A.3 Derivation and rationale notes", ""]
        for path, note in notes:
            clean = " ".join(str(note).split())
            if len(clean) > 60:
                lines.append(f"- **`{path}`** — {clean}")
        lines.append("")

    registry = tuning.get("_parameter_registry", {})
    entries = {k: v for k, v in registry.items() if not k.startswith("_") and isinstance(v, dict)}
    if entries:
        lines += [
            "",
            "## A.4 Parameter registry",
            "",
            "Required for every parameter added at v1.2 or later. CI fails on an unregistered new "
            "numeric parameter (`tools/lint_constants.py`).",
            "",
            "| Parameter | Unit | Owner | Authority | Since | Note |",
            "| --- | --- | --- | --- | --- | --- |",
        ]
        for path, meta in entries.items():
            note = meta.get("changed") or meta.get("supersedes") or ""
            lines.append(
                f"| `{path}` | {meta.get('unit', '')} | {meta.get('owner', '')} | "
                f"{meta.get('authority', '')} | {meta.get('since', '')} | {note} |"
            )
        lines.append("")

    return "\n".join(lines)


# --------------------------------------------------------------------------- #
# DOCX helpers
# --------------------------------------------------------------------------- #

CODE_SPAN = re.compile(r"`([^`]+)`")
BOLD_SPLIT = re.compile(r"\*\*")
LINK = re.compile(r"\[([^\]]+)\]\([^)]+\)")
SLOT = re.compile("\u0000(\\d+)\u0000")


def split_row(line: str) -> list[str]:
    """Split a markdown table row on pipes that are NOT inside a code span."""
    line = line.strip()
    if line.startswith("|"):
        line = line[1:]
    if line.endswith("|"):
        line = line[:-1]

    spans: list[str] = []

    def stash(match: re.Match) -> str:
        spans.append(match.group(1))
        return f"\u0001{len(spans) - 1}\u0001"

    masked = CODE_SPAN.sub(stash, line).replace("\\|", "\u0001P\u0001")
    cells: list[str] = []
    for raw in masked.split("|"):
        cell = raw.strip().replace("\u0001P\u0001", "|")
        cell = re.sub("\u0001(\\d+)\u0001", lambda m: "`" + spans[int(m.group(1))] + "`", cell)
        cells.append(cell)
    return cells


def add_runs(paragraph, text: str, size=None, base_bold=False, color=None) -> None:
    """Render inline markdown: `code` inside **bold** must survive nesting."""
    slots: list[str] = []

    def stash(match: re.Match) -> str:
        slots.append(match.group(1))
        return f"\u0000{len(slots) - 1}\u0000"

    protected = CODE_SPAN.sub(stash, text)
    bold = base_bold

    for idx, segment in enumerate(BOLD_SPLIT.split(protected)):
        if idx > 0:
            bold = not bold
        for pos, part in enumerate(SLOT.split(segment)):
            if pos % 2 == 1:
                run = paragraph.add_run(slots[int(part)])
                run.font.name = MONO
                run.font.size = Pt((size or 10.5) - 1.0)
                run.bold = bold
            else:
                plain = LINK.sub(r"\1", part)
                if not plain:
                    continue
                run = paragraph.add_run(plain)
                run.bold = bold
                if size:
                    run.font.size = Pt(size)
            if color is not None:
                run.font.color.rgb = color


def shade(cell, hex_fill: str) -> None:
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), hex_fill)
    tc_pr.append(shd)


def table_borders(table) -> None:
    tbl = table._tbl
    tbl_pr = tbl.tblPr
    borders = OxmlElement("w:tblBorders")
    for edge in ("top", "left", "bottom", "right", "insideH", "insideV"):
        el = OxmlElement(f"w:{edge}")
        el.set(qn("w:val"), "single")
        el.set(qn("w:sz"), "4")
        el.set(qn("w:space"), "0")
        el.set(qn("w:color"), "C8D0DA")
        borders.append(el)
    tbl_pr.append(borders)


def repeat_header(row) -> None:
    tr_pr = row._tr.get_or_add_trPr()
    el = OxmlElement("w:tblHeader")
    el.set(qn("w:val"), "true")
    tr_pr.append(el)


def add_page_number_footer(section) -> None:
    paragraph = section.footer.paragraphs[0]
    paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = paragraph.add_run()
    fld = OxmlElement("w:fldSimple")
    fld.set(qn("w:instr"), "PAGE")
    run._r.addnext(fld)


# --------------------------------------------------------------------------- #
# Markdown -> DOCX
# --------------------------------------------------------------------------- #

def render_markdown(doc: Document, markdown: str) -> None:
    lines = markdown.split("\n")
    i = 0
    pending_bullet: list[str] = []

    def flush() -> None:
        pending_bullet.clear()

    while i < len(lines):
        raw = lines[i]
        line = raw.rstrip()
        stripped = line.strip()

        # fenced code
        if stripped.startswith("```"):
            i += 1
            block: list[str] = []
            while i < len(lines) and not lines[i].strip().startswith("```"):
                block.append(lines[i].rstrip())
                i += 1
            i += 1
            para = doc.add_paragraph(style="Code Block")
            para.paragraph_format.space_before = Pt(4)
            para.paragraph_format.space_after = Pt(8)
            para.paragraph_format.line_spacing = 1.0
            for line_idx, code_line in enumerate(block):
                if line_idx:
                    br_run = para.add_run()
                    br_run.font.name = MONO
                    br_run.font.size = Pt(8.5)
                    br_run.add_break()
                run = para.add_run(code_line if code_line.strip() else " ")
                run.font.name = MONO
                run.font.size = Pt(8.5)
            flush()
            continue

        # table
        if stripped.startswith("|") and i + 1 < len(lines) and re.match(
            r"^\|[\s:\-\|]+\|$", lines[i + 1].strip()
        ):
            header = split_row(stripped)
            i += 2
            rows: list[list[str]] = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                rows.append(split_row(lines[i]))
                i += 1
            count = len(header)
            table = doc.add_table(rows=1, cols=count)
            table.alignment = WD_TABLE_ALIGNMENT.CENTER
            table.autofit = True
            table_borders(table)
            head = table.rows[0]
            repeat_header(head)
            for idx, text in enumerate(header):
                cell = head.cells[idx]
                cell.text = ""
                para = cell.paragraphs[0]
                para.paragraph_format.space_before = Pt(1)
                para.paragraph_format.space_after = Pt(1)
                add_runs(para, text, size=8.5, base_bold=True, color=RGBColor(0xFF, 0xFF, 0xFF))
                shade(cell, "1F3A5F")
            for row in rows:
                cells = table.add_row().cells
                for idx in range(count):
                    text = row[idx] if idx < len(row) else ""
                    cell = cells[idx]
                    cell.text = ""
                    para = cell.paragraphs[0]
                    para.paragraph_format.space_before = Pt(1)
                    para.paragraph_format.space_after = Pt(1)
                    add_runs(para, text, size=8.0)
            doc.add_paragraph().paragraph_format.space_after = Pt(2)
            flush()
            continue

        # headings
        if stripped.startswith("### "):
            para = doc.add_paragraph(style="Heading 3")
            add_runs(para, stripped[4:].strip())
            flush()
        elif stripped.startswith("## "):
            para = doc.add_paragraph(style="Heading 2")
            add_runs(para, stripped[3:].strip())
            flush()
        elif stripped.startswith("# "):
            para = doc.add_paragraph(style="Heading 1")
            add_runs(para, stripped[2:].strip())
            flush()
        # horizontal rule
        elif stripped in ("---", "***", "___"):
            para = doc.add_paragraph()
            para.paragraph_format.space_before = Pt(2)
            para.paragraph_format.space_after = Pt(2)
            p_pr = para._p.get_or_add_pPr()
            pbdr = OxmlElement("w:pBdr")
            bottom = OxmlElement("w:bottom")
            bottom.set(qn("w:val"), "single")
            bottom.set(qn("w:sz"), "6")
            bottom.set(qn("w:color"), "C8D0DA")
            pbdr.append(bottom)
            p_pr.append(pbdr)
            flush()
        # blockquote / callout
        elif stripped.startswith("> "):
            para = doc.add_paragraph(style="Callout")
            add_runs(para, stripped[2:].strip(), size=9.5)
        # bullet
        elif re.match(r"^[-*] ", stripped):
            para = doc.add_paragraph(style="List Bullet")
            para.paragraph_format.space_after = Pt(1)
            add_runs(para, stripped[2:].strip(), size=9.5)
        # ordered item
        elif re.match(r"^\d+\.\s", stripped):
            number = re.match(r"^(\d+)\.\s", stripped).group(1)
            para = doc.add_paragraph()
            para.paragraph_format.left_indent = Cm(0.6)
            para.paragraph_format.first_line_indent = Cm(-0.6)
            para.paragraph_format.space_after = Pt(1)
            run = para.add_run(f"{number}.  ")
            run.bold = True
            run.font.size = Pt(9.5)
            add_runs(para, re.sub(r"^\d+\.\s", "", stripped), size=9.5)
        # blank
        elif not stripped:
            flush()
        # paragraph
        else:
            para = doc.add_paragraph()
            para.paragraph_format.space_after = Pt(4)
            add_runs(para, stripped, size=9.5)
        i += 1


# --------------------------------------------------------------------------- #
# Document assembly
# --------------------------------------------------------------------------- #

def configure_styles(doc: Document) -> None:
    normal = doc.styles["Normal"]
    normal.font.name = BODY
    normal.font.size = Pt(9.5)
    normal.paragraph_format.space_after = Pt(4)
    normal.paragraph_format.line_spacing = 1.12

    for name, size, colour in (
        ("Heading 1", 20, ACCENT),
        ("Heading 2", 13.5, ACCENT),
        ("Heading 3", 11, RGBColor(0x33, 0x44, 0x55)),
    ):
        style = doc.styles[name]
        style.font.name = BODY
        style.font.size = Pt(size)
        style.font.bold = True
        style.font.color.rgb = colour
        style.paragraph_format.space_before = Pt(14 if name == "Heading 1" else 9)
        style.paragraph_format.space_after = Pt(6)
        style.paragraph_format.keep_with_next = True

    if "Code Block" not in [s.name for s in doc.styles]:
        from docx.enum.style import WD_STYLE_TYPE

        code = doc.styles.add_style("Code Block", WD_STYLE_TYPE.PARAGRAPH)
        code.base_style = doc.styles["Normal"]
        code.font.name = MONO
        code.font.size = Pt(8.5)

    if "Callout" not in [s.name for s in doc.styles]:
        from docx.enum.style import WD_STYLE_TYPE

        callout = doc.styles.add_style("Callout", WD_STYLE_TYPE.PARAGRAPH)
        callout.base_style = doc.styles["Normal"]
        callout.font.italic = True
        callout.font.size = Pt(9.5)
        callout.font.color.rgb = MUTED
        callout.paragraph_format.left_indent = Cm(0.6)
        callout.paragraph_format.space_before = Pt(4)
        callout.paragraph_format.space_after = Pt(6)


def build(report_stale: bool) -> int:
    tuning = json.loads(TUNING.read_text(encoding="utf-8"))
    generated_md = build_tuning_markdown(tuning)

    GENERATED.mkdir(parents=True, exist_ok=True)
    target_md = GENERATED / "tuning.md"
    stale = True
    if target_md.exists():
        stale = target_md.read_text(encoding="utf-8") != generated_md

    if report_stale:
        tuning_version = tuning.get("_meta", {}).get("version", "?")
        if f"v{tuning_version}" != VERSION:
            print(
                f"STALE: tuning.json version v{tuning_version} != builder VERSION {VERSION}"
            )
            return 1
        if stale:
            print("STALE: docs/generated/tuning.md does not match config/tuning.json")
            return 1
        print("OK: generated docs are current")
        return 0

    # newline="\n" is mandatory: without it Python translates to os.linesep on
    # write, so this artifact would be CRLF on Windows and LF on Linux CI and
    # would stop being byte-identical across runners (Directive 22).
    target_md.write_text(generated_md, encoding="utf-8", newline="\n")

    doc = Document()
    configure_styles(doc)

    section = doc.sections[0]
    section.orientation = WD_ORIENT.LANDSCAPE
    section.page_width, section.page_height = section.page_height, section.page_width
    for attr in ("left_margin", "right_margin"):
        setattr(section, attr, Cm(2.0))
    section.top_margin = Cm(1.8)
    section.bottom_margin = Cm(1.6)
    add_page_number_footer(section)

    # ---- title page
    for _ in range(3):
        doc.add_paragraph()
    title = doc.add_paragraph()
    title.alignment = WD_ALIGN_PARAGRAPH.LEFT
    run = title.add_run("HARD ENDURO")
    run.font.size = Pt(54)
    run.font.bold = True
    run.font.name = BODY
    run.font.color.rgb = ACCENT

    sub = doc.add_paragraph()
    run = sub.add_run("Design & Technical Specification")
    run.font.size = Pt(22)
    run.font.color.rgb = RGBColor(0x44, 0x55, 0x66)

    ver = doc.add_paragraph()
    run = ver.add_run(f"{VERSION}  ·  Agent Handover Edition")
    run.font.size = Pt(14)
    run.font.bold = True
    run.font.color.rgb = RGBColor(0x88, 0x99, 0xAA)

    doc.add_paragraph()
    for line in (
        "Godot 4.4.x  ·  Jolt  ·  Mobile renderer  ·  Android first, iOS single-bundle",
        "",
        "Supersedes: Hard Enduro Game — GDD & Technical Architecture (v1.0)",
        "v1.2 revision: 13 directives applied, 5 conflicts flagged, 31 gates added.",
        "v1.2.1 correction pass: 5 directives, internal consistency only — no physics changes.",
        "v1.2.2 clarity pass: language map, native-code policy, registry tranche 1.",
        "v1.3.0 tooling pass: three tools implemented, registry completed, set frozen.",
        "v1.3.1 errata pass: decisions-count header corrected, deviation register opened.",
        "v1.3.2 record: M0.3 16 KB alignment audit failed; template rebuild moved to Phase Two.",
        "v1.3.3 amendments: M0.1 findings D-018 to D-030 accepted; no tuning value changed.",
        "v1.3.4 tuning: wheelbase and front steering clamp registered (D-031).",
        "",
        "The game is GDScript on Godot 4.4. The Python in tools/ generates and",
        "audits this document; it ships nothing and runs nowhere near a device.",
        "",
        f"FROZEN {VERSION} — any post-freeze change requires a deviations entry in docs/DEVIATIONS.md.",
        "",
        "This document is a BUILD ARTIFACT. The canonical source is docs/*.md.",
        "All numeric parameters are generated from config/tuning.json.",
        "Do not edit this file. Edit the source, then run tools/build_docs.py.",
    ):
        para = doc.add_paragraph()
        run = para.add_run(line)
        run.font.size = Pt(10.5)
        run.font.color.rgb = MUTED

    doc.add_paragraph()
    warn = doc.add_paragraph()
    run = warn.add_run("STATUS: HANDOVER-READY.")
    run.font.size = Pt(12)
    run.font.bold = True
    run.font.color.rgb = RGBColor(0x1B, 0x6B, 0x3A)
    para = doc.add_paragraph()
    run = para.add_run(
        "Phase One construction is gated on Milestone M0. Control ergonomics, the gyro "
        "orientation frame, and export-template 16 KB alignment are unresolved spikes, not "
        "open design questions. Read docs/02_M0_GATE.md before your first commit."
    )
    run.font.size = Pt(10)
    run.font.color.rgb = MUTED

    # ---- contents
    doc.add_paragraph().add_run().add_break(WD_BREAK.PAGE)
    heading = doc.add_paragraph(style="Heading 1")
    heading.add_run("Contents")
    table = doc.add_table(rows=1, cols=3)
    table_borders(table)
    table.autofit = True
    head = table.rows[0]
    repeat_header(head)
    for idx, text in enumerate(("File", "Chapter", "")):
        cell = head.cells[idx]
        cell.text = ""
        para = cell.paragraphs[0]
        add_runs(para, text, size=8.5, base_bold=True, color=RGBColor(0xFF, 0xFF, 0xFF))
        shade(cell, "1F3A5F")

    for name in DOC_ORDER:
        path = DOCS / name
        if not path.exists():
            continue
        first = next(
            (ln.lstrip("# ").strip() for ln in path.read_text(encoding="utf-8").splitlines() if ln.startswith("# ")),
            name,
        )
        row = table.add_row().cells
        add_runs(row[0].paragraphs[0], f"`{name}`", size=8.5)
        add_runs(row[1].paragraphs[0], first, size=8.5)
        row[2].paragraphs[0].text = ""

    # ---- chapters
    for name in DOC_ORDER:
        path = DOCS / name
        if not path.exists():
            print(f"WARN: missing {name}")
            continue
        doc.add_paragraph().add_run().add_break(WD_BREAK.PAGE)
        render_markdown(doc, path.read_text(encoding="utf-8"))

    # ---- generated appendix
    doc.add_paragraph().add_run().add_break(WD_BREAK.PAGE)
    render_markdown(doc, generated_md)

    audit = GENERATED / "param_audit.md"
    if audit.exists():
        doc.add_paragraph().add_run().add_break(WD_BREAK.PAGE)
        render_markdown(doc, audit.read_text(encoding="utf-8"))

    # ---- agent contract appendix
    claude = ROOT / "CLAUDE.md"
    if claude.exists():
        doc.add_paragraph().add_run().add_break(WD_BREAK.PAGE)
        doc.add_paragraph(style="Heading 1").add_run("B — Agent Contract (CLAUDE.md)")
        para = doc.add_paragraph()
        run = para.add_run(
            "Canonical source: CLAUDE.md at the repository root. Rendered here for review only."
        )
        run.italic = True
        run.font.size = Pt(9)
        run.font.color.rgb = MUTED
        body = claude.read_text(encoding="utf-8")
        if body.lstrip().startswith("# "):
            body = body.split("\n", 1)[1] if "\n" in body else ""
        render_markdown(doc, body)

    OUT.mkdir(parents=True, exist_ok=True)
    out_path = OUT / f"Hard-Enduro-Spec-{VERSION}.docx"
    doc.save(out_path)

    print(f"WROTE {target_md.relative_to(ROOT)}")
    print(f"WROTE {out_path.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(build(report_stale="--check" in sys.argv))
