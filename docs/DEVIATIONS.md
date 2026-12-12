# DEVIATIONS — post-freeze change register

**Opened:** 2026-12-12, at set version **1.3.1**.
**Register version:** 1.3.2.

The specification set is FROZEN (`00_HANDOVER.md`). A post-freeze change is authorised only when it is

1. recorded in this file,
2. accompanied by a set version bump, and
3. hash-regenerated in `docs/FREEZE_MANIFEST.md` by `tools/freeze_manifest.py`.

A change that skips this register is unauthorised drift. `python tools/freeze_manifest.py --check` detects it as a hash mismatch and exits non-zero. That check is the enforcement; this file is the explanation.

**Entry format — three fields, always in this order:**

| Field | Meaning |
|---|---|
| **Behavior** | What changed, or what was found and deliberately not changed. Concrete: file, old text, new text. |
| **Reason** | Why the change is sanctioned rather than scope creep. Cite the rule it serves. |
| **Date** | ISO date the change was made. |

An entry that cannot fill all three fields is not a deviation; it is an opinion, and it belongs in `BACKLOG.md`.

---

## D-001 — Decisions header said "Seven", the page defines nine

**Behavior:** `01_DECISIONS.md` opened with "Seven decisions." and now reads "Nine decisions, **D1–D9**." The same stale count appeared in the reading-order table of `00_HANDOVER.md` §1 ("Binding. Seven decisions…") and was corrected there too. No decision text, gain, clamp or gate value was touched.
**Reason:** D6 (centre of mass **is** the body origin) and D9 (analog vs digital input separation) were added at v1.2, after the header was written. This page is the binding authority and it is read first; a header that understates its own scope invites a reader to stop at D7 and miss the two decisions that close the v1.0 force-frame and input-transport defects. Found by census, not by taste: the page contains D1 … D9.
**Date:** 2026-12-12

## D-002 — `.gitattributes` did not cover `*.txt`, nor itself

**Behavior:** Added `.gitattributes text eol=lf` and `*.txt text eol=lf`. Before this, both paths were matched only by `* text=auto`, so a Windows checkout wrote them CRLF while a Linux checkout wrote them LF.
**Reason:** `04_PLATFORM.md` §2.1 makes byte-identical artifacts on both operating systems a rule and lists the explicit text types; `tools/requirements-docs.txt` is a hashed normative source, and `.gitattributes` is the file that enforces every other rule. `git add` printed "LF will be replaced by CRLF the next time Git touches it" for exactly these two paths — the failure mode §2.1 exists to prevent, and the same CRLF defect class recorded at v1.2.1. Found by the C0 `git check-attr` verification, not by inspection.
**Date:** 2026-12-12

## D-003 — The engine patch is named nowhere in the frozen set

**Behavior:** `CLAUDE.md` §1, `01_DECISIONS.md` D1 and `04_PLATFORM.md` §1 require "Godot 4.4.x-stable, **exact patch pinned**", and no file in the set states which patch. Resolved to **4.4.1-stable**: declared in `project.godot` (`config/features`), in the `FREEZE_MANIFEST.md` environment table, and in CI as container image `barichello/godot-ci:4.4.1` pinned by digest.
**Reason:** D1's whole point is reproducibility — "4.4.x" is a range, and a range re-pins itself silently on the next image pull. 4.4.1 is the patch for which the official export template and a digest-pinnable CI image both exist, and the container digest was resolved from the registry at the time of writing rather than copied from a tag. The baseline `tests/perf/` metrics re-baseline rule (D1 upgrade policy) applies to any later patch bump.
**Date:** 2026-12-12

## D-004 — Two register locations were named; none existed on disk

**Behavior:** Created `docs/DEVIATIONS.md` as the live post-freeze register. `docs/FREEZE_MANIFEST.md` and `00_HANDOVER.md` previously said a post-freeze change requires "a deviations entry in `14_CHANGELOG_v1.2.md`". That chapter is the historical v1.2 record and is not amended by this pass. `DEVIATIONS.md` is deliberately **not** added to the builder's chapter order, so it is not rendered into the DOCX artifact.
**Reason:** a register that lives inside a version-named changelog cannot accept new entries without rewriting history, which is the opposite of what a deviation register is for. Keeping it out of the DOCX keeps the artifact's chapter list identical to the frozen set. Filed rather than absorbed because the set does not name this file.
**Date:** 2026-12-12

## D-005 — The freeze-manifest generator asserted a false fact once the repository existed

**Behavior:** `tools/freeze_manifest.py` emitted an unconditional "⚠ Standing blocker: this workspace is NOT a git repository" section. It now emits that section only when `git rev-parse --is-inside-work-tree` fails; with git present it lists the repository's tags and states the blocker closed. `PASS_ID` bumped to v1.3.1, and the environment row names the pinned patch instead of "4.4.x-stable (not installed in this workspace)".
**Reason:** `docs/FREEZE_MANIFEST.md` is a generated document that would otherwise ship a claim the repository contradicts. The regeneration is mandated by the freeze rule anyway; leaving known-false prose inside it would make the manifest a worse integrity reference than no manifest.
**Date:** 2026-12-12

## D-006 — Two of the three `resources/*.tres` files have no normative source

**Behavior:** `04_PLATFORM.md` §2 lists `default_bike_tuning.tres`, `tire_setup.tres` and `trail_catalog.tres` under `resources/`. `tools/gen_tres.py` generates **one** file — `resources/default_bike_tuning.tres` — because it is the only one whose every value exists in `config/tuning.json`. The other two are not generated and not committed.
**Reason:** tire pressure modifiers and the trail catalogue exist in the set only as prose (`05_PHYSICS.md`, `06_WORLD.md`) and as surface-behaviour tables, not as `tuning.json` entries. Emitting them would require typing constants that no authority in the set owns — precisely what invariant 1 and D8 forbid. A generator that invents values is worse than a generator that refuses to.
**Date:** 2026-12-12

## D-007 — The generated `.tres` cannot be typed `BikeSpecResource` before M1

**Behavior:** `gen_tres.py` emits `[gd_resource type="Resource" format=3]` and carries every parameter as a `metadata/<path>` entry. When `src/resources/bike_spec_resource.gd` exists (M1.1), the emitter switches the resource type to that script and keeps the same deterministic serialiser.
**Reason:** a `.tres` whose `script = ExtResource(...)` points at a file that does not exist is an import error, and `godot --headless --import` is a required gate. This pass may not write implementation code: M0 is unexecuted (`02_M0_GATE.md`), so `BikeSpecResource` does not exist yet. A script-free payload imports clean and is still the same single source of truth.
**Date:** 2026-12-12

## D-008 — The frozen prose still reports `gen_tres.py` as MISSING

**Behavior:** `00_HANDOVER.md` §5 item 7 and `09_QUALITY.md` §4.1 still read "`tools/gen_tres.py` does not exist yet" / "MISSING → blocker 7". They are not edited in this pass. The tool now exists, runs in CI, and its `--check` gate fails on drift; this entry is the record of closure.
**Reason:** this pass is scoped to errata — one header, this register, and the version bump. Rewriting two chapters of frozen specification to close an administrative blocker would exceed that scope, and the set's own convention (blocker 6 was marked CLOSED in place at v1.3.0) shows the edit that is needed, not whether it is authorised. Queued for the next sanctioned revision.
**Date:** 2026-12-12

## D-009 — `continuous_cd` has no project setting to pin

**Behavior:** `CLAUDE.md` §1 and `01_DECISIONS.md` D2 require `BikeRoot.continuous_cd = true`. `project.godot` cannot express it: continuous collision detection is a per-`RigidBody3D` property, and there is no project-wide default. Recorded here as a scene-level obligation for the `BikeRoot` node at M1.1.
**Reason:** the requirement is real and binding; the medium named for it ("pinned in `project.godot`") does not exist. `project.godot` pins what it can — 60 Hz tick, `physics_jitter_fix`, single-threaded physics, Jolt — and the remainder is a scene invariant, which is exactly where `01_DECISIONS.md` D6's "written exactly once in `_ready()`" class of obligation also lives.
**Date:** 2026-12-12

## D-010 — The scaffold tree has no entry-point scene

**Behavior:** `project.godot` requires `run/main_scene`; the tree in `04_PLATFORM.md` §2 defines no scenes directory and no main scene. Added `main.tscn` at the repository root: one `Node3D`, no script, no bike, no world.
**Reason:** an empty main scene is the smallest thing that satisfies the engine without inventing structure the set has not specified — this pass may not write gameplay, and M1.1 owns the real entry scene. Root placement is chosen because §2 defines no other home for it; if M1.1 introduces `scenes/`, this file moves and the move is a deviation.
**Date:** 2026-12-12

## D-011 — Catalogue rows are not all automatable in this repository

**Behavior:** `09_QUALITY.md` §3 declares 94 gates and all 94 exist as executable test ids, but their tiers include `process`, `biometric`, `device`, and `render`. The 94 placeholders are created as pending; the `process`/`biometric` rows can never turn green from a headless CI run and need a human sign-off recorded against the same id.
**Reason:** the catalogue is correct — a gate without a measurement is a wish, and those rows name their measurement. The repository's CI can only execute the `unit`, `physics`, `perf` and `static` tiers. Recording the split here prevents a later reader from treating a permanently-pending test as a broken suite.
**Date:** 2026-12-12

---

## D-012 — The vendored test addon is not LFS-tracked

**Behavior:** `.gitattributes` gains a final rule, `addons/gut/** -filter -diff -merge -text`. GUT's PNG icons and TTF fonts therefore enter version control as ordinary blobs instead of LFS objects. Every other binary asset type keeps its LFS rule.
**Reason:** three reasons, in order of force. (1) The alternative to the exemption is stripping the binary assets out of the vendored tree, which stops it being verbatim — the GUI theme resources reference those fonts and icons, and a deleted asset is an import error, not a slimming. (2) LFS is for authored binary assets whose history is worth streaming; a pinned third-party payload is replaced wholesale on upgrade, so LFS buys nothing and adds a pointer indirection to every code review of the addon. (3) In the environment this repository was imported from, git cannot execute LFS filters at all — `git-lfs filter-process` is spawned through `sh`, which the sandbox denies — so every LFS-tracked path is uncommittable and the choice is between an explicit exemption and an addon that cannot be committed. Recorded rather than worked around silently.
**Date:** 2026-12-12

---

## D-013 — Engine-generated text metadata was outside the LF rule

**Behavior:** `.gitattributes` gains `*.uid`, `*.import` and `.gitignore` as explicit `text eol=lf` types. Before this, all three matched only `* text=auto` and therefore took the native line ending on checkout.
**Reason:** this is the same defect class as D-002, found the same way — `git add` warning that LF "will be replaced by CRLF". It matters more here: a `.uid` file *is* the resource UID, so a stray CR on a Windows checkout is not cosmetic, it is a corrupted identifier for every script and asset in the tree. Godot 4.4 generates a `.uid` per script and a `.import` per imported resource, which makes these the two most numerous text files in the repository after `src/` lands.
**Date:** 2026-12-12

---

## D-014 — `--check-only` is not a project-wide parse gate

**Behavior:** `09_QUALITY.md` §4 and §5.1 name `godot --headless --check-only` as a static gate. CI uses `godot --headless --import --quit` and fails on parse-error lines in its log. The frozen chapter is not edited.
**Reason:** measured on 4.4.1: without `--script`, `--check-only --quit` exits 0 on a tree containing a script that does not parse. `--import` also exits 0, so the log match is the gate.
**Date:** 2026-12-12

## D-015 — `audit_spec.py` reports failure with exit code 0

**Behavior:** `tools/audit_spec.py --gates` and `--summary` exit 0 whatever their verdict. CI asserts on the verdict text (`MISMATCH`, `FAIL`). The tool is not changed.
**Reason:** `tools/` is outside this pass except for errata and `gen_tres.py`. A CI step that trusted the exit code could never fail.
**Date:** 2026-12-12

## D-016 — `gdlint` is not wired into CI

**Behavior:** `09_QUALITY.md` §4 lists `gdlint` as a hard-fail lint gate. CI does not run it. To be added when `src/` first holds GDScript (M1.1).
**Reason:** `gdlint` comes from `gdtoolkit`, a new dependency, and this milestone allows GUT only.
**Date:** 2026-12-12

---

## D-017 — M0.3 failed: the stock export template is not 16 KB aligned

**Behavior:** `10_MILESTONES.md` M3.2 now records the M0.3 result and output, and the consequence defined in `02_M0_GATE.md`: rebuild the export template, moved into Phase Two. `11_RISKS.md` R3 and Q2 are updated to match. Set bumped 1.3.1 -> 1.3.2. No tuning value or gate changed.
**Reason:** M0.3 acceptance requires the result and command output to be recorded in `10_MILESTONES.md` M3.2 before Phase One begins.
**Date:** 2026-12-12

---

## Open deviations carried forward

None. Everything found in this pass is either fixed above or explicitly deferred to a named milestone (D-008 → next sanctioned revision; D-014, D-015 → next sanctioned revision; D-016 → M1.1; D-009, D-010 → M1.1; D-006 → when tire and trail data acquire a normative owner).
