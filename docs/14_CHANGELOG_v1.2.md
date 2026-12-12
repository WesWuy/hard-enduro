# 14 — Changelog v1.1 → v1.2

**Doc set version:** 1.2.0 · **Date:** 2026-12-11 · **Supersedes within this set:** v1.1.0
Every change below carries its directive number. Conflicts are flagged, not merged.

> **Correction pass:** four of the counts and one parameter in this record were wrong. They are corrected in §9 ("v1.2.1 corrections") rather than rewritten here, so the v1.2.0 record remains an honest account of what was believed at v1.2.0. Read §9 before quoting any figure from this document.

---

## 1. Directive status

| # | Directive | Authority | Status | Landed in |
|---|---|---|---|---|
| 1 | Contact-point pitch inertia correction | CRITICAL | **Applied**, 3 conflicts flagged | `05_PHYSICS.md` §7.2; `tuning.json → balance_derivation`, `drivetrain` |
| 2 | Crank-side torque model | HIGH | **Applied**, 1 conflict flagged | `05_PHYSICS.md` §7.1; `07_PROGRESSION.md` §1; `11_RISKS.md` §3.1 |
| 3 | Friction budget seam | MEDIUM | Applied | `05_PHYSICS.md` §11.2, §11.4 |
| 4 | Unity motion ratio note | LOW | Applied | `05_PHYSICS.md` §9.3 |
| 5 | Torque budget table + `pitch_torque_clamp_nm` | HIGH | Applied | `05_PHYSICS.md` §5.2; `tuning.json → torque_budget` |
| 6 | New Section 12 — Art Direction & Rendering Standard | HIGH | Applied | `12_ART_STANDARD.md` (new) |
| 7 | Terrain persistence & decal system | HIGH | Applied | `06_WORLD.md` §5 (new) |
| 8 | FTUE specification | CRITICAL | Applied | `13_FTUE.md` (new) |
| 9 | Audio direction addendum | MEDIUM | Applied | `08_FEEDBACK.md` §1.4–§1.6 |
| 10 | Social share / clip export | MEDIUM (Phase 3) | Applied | `07_PROGRESSION.md` §8 |
| 11 | Monetization decision register | MEDIUM | Applied | `07_PROGRESSION.md` §9 |
| 12 | Risk register updates | HIGH | Applied | `11_RISKS.md` §1, §1.1; `01_DECISIONS.md` D4.1; `08_FEEDBACK.md` §4 |
| 13 | Warm-start performance gate | MEDIUM | Applied | `09_QUALITY.md` §3.1; `tuning.json → quality_gates` |

**13 of 13 applied.** Three directives (1, 2, 12) required flagging a conflict rather than a clean merge; all three are recorded in §3.

---

## 2. Changed values

| Parameter | v1.1 | v1.2 | Directive | Derivation |
|---|---|---|---|---|
| `inertia_pitch_contact_kgm2` (derived) | 118.6 | **173.09** | 1 | `42 + 180·(0.6525² + 0.55²)` — the v1.1 value omitted the horizontal parallel-axis term |
| `clutch_pop_pitch_couple_nm` | 900 | **1800** | 1 | Band top that passes AT-WHL-01 *and* AT-WHL-02; lift time 0.41 s |
| `pop_lift_duration_s` | 0.35 | **0.45** | 1 | At 0.35 s the lift needs 2153 Nm, within 2% of the clamp |
| `max_drive_torque_nm` (rear wheel) | 420 | **removed** | 2 | Replaced by the crank-side chain |
| `crank_torque_nm` (300cc) | — | **55.0** | 2 | 1530.8 Nm rear wheel in 1st = 3.65× traction |
| `crank_torque_nm_250cc` | — | **48.0** | 2 | — |
| `crank_torque_nm_125cc` | — | **42.0** | 2 | — |
| `gear_ratios_*` | one list | **per class** | 2 | 3.00 / 2.55 / 2.65 for 1st |
| `throttle_curve_exponent` | 1.65 | **2.60** | 2 | Preserves 25%-travel torque: 42.3 → 41.7 Nm |
| `pitch_torque_clamp_nm` | — | **2200.0** | 5 | 1.22× the couple; ≥ 20% headroom as directed |
| `yaw_torque_clamp_nm` | — | **300.0** | 5 | 3× the ~100 Nm steady-state demand |
| `roll_clamp_nm` | 1400 (as `max_roll_torque`) | **1400.0** | 5 | Unchanged; moved into `torque_budget` for the channel table |
| `motion_ratio` | — | **1.0** | 4 | Explicit, not implicit |
| `warm_start_budget_s` | — | **1.5** | 13 | — |
| `friction_budget_tolerance` | — | **1.001** | 3 | Was `1.01` in prose |

Full registry with unit, owner and authority class: `tuning.json → _parameter_registry`, rendered in Appendix A.4.

---

## 3. Conflicts flagged (not silently merged)

### C1 — v1.1's pop couple was physically inert, and its band floor was wrong (Directive 1)

| Position | Claim |
|---|---|
| **v1.1 text** | "the answer is in the 900–1500 Nm band"; `clutch_pop_pitch_couple_nm = 900` |
| **v1.2 arithmetic** | Mean resisting gravity moment over the lift is **904.2 Nm**; peak is **1152.2 Nm**. A 900 Nm couple produces *negative* net torque at every point. The front never leaves the ground, at any duration. The physical floor is ≈ **1300 Nm**. |

**Resolution:** v1.1's value is wrong and its band floor was wrong. The corrected band is **1300–2200 Nm**; the chosen value is 1800 Nm. Directive 1's expectation ("~1.46×, expected ~1300–2200") is confirmed, but the *reason* is stronger than scaling: v1.1's floor was below the physical floor, not merely under-scaled.

**Not resolved, deliberately:** the AT-WHL-01 threshold (0.62 m within 0.6 s) was **not** changed. The chosen couple passes it with 0.19 s margin. But the band floor (1300 Nm) *fails* it at 0.62 s, so the gate binds inside the band. If anyone later tunes down to the band floor, the gate fails — and that is the correct outcome. Recorded in `05_PHYSICS.md` §7.2.

### C2 — Directive 2's gear path names `2.65` as primary; the registry says `3.10` (Directive 2)

| Position | Claim |
|---|---|
| **Directive 2 text** | "propagated through the gear path (primary 2.65 × gearbox ratio × final 3.85)" |
| **Registry** | `primary_reduction = 3.10` since v1.0; `2.65` is the 300cc **1st gear** ratio |

**Resolution:** `3.10` applied. `2.65` read as a conflation of the primary with the 1st gear ratio. Both readings are documented in `05_PHYSICS.md` §7.1.

**Bounded consequence:** at primary 2.65, 1st-gear wheel torque would be 1308.9 Nm instead of 1530.8 — still 3.1× traction, so gameplay is unaffected; only top speed moves (−14.5%, to ~104 km/h). If the directive's 2.65 was intentional, it is a one-value edit in `tuning.json` with no other consequence.

### C3 — Lift duration vs. the "no threshold change" constraint (Directive 1)

**Position:** Directive 1 permits changing derived values and forbids silently adjusting acceptance thresholds. It did not authorise changing the pop *duration*.

**Resolution:** `pop_lift_duration_s` raised 0.35 → 0.45. This is a parameter, not a threshold (AT-WHL-01 is untouched), but it is a value the directive did not name, so it is flagged here rather than buried in the diff. Justification: at 0.35 s the corrected arithmetic requires 2153 Nm, which is within 2% of the 2200 Nm clamp and leaves no transient headroom.

### C4 — Directive 6 asked for v1.0 §5 art references to be routed into §12

**Position:** v1.0 §5 was a **competitor mechanics** chapter (Trials, MX Simulator, Descenders), not art direction. The routing request assumed art content that does not exist in that chapter.

**Resolution:** the three items in v1.0 §5 that *were* art-relevant are routed and made normative (`12_ART_STANDARD.md` §8). The remaining ~90% is not restored. Recorded rather than quietly satisfied by inventing three pseudo-references.

### C5 — Directive 5 targets a "§7 Torque budget table"; this doc set has no such table at §7

**Position:** the torque budget spans three chapters (roll §3, pitch §7.2, yaw §6). Directive section references assume a different chapter layout.

**Resolution:** created a single authoritative table at `05_PHYSICS.md` **§5.2**, cross-referenced from §3, §6 and §7.2. Other section-reference mismatches in the directives are mapped in §6 below.

---

## 4. New sections and documents

| Item | Type | Directive | Notes |
|---|---|---|---|
| `12_ART_STANDARD.md` | New chapter | 6 | (a)–(g) all covered; readability derivation in §7; vertex lighting deleted document-wide |
| `13_FTUE.md` | New chapter | 8 | 90-second beat sheet; one concept per obstacle; instant-cut fail transition |
| `06_WORLD.md` §5 | New section | 7 | Pooled decals, mud rut wear texture, chalk accumulation |
| `07_PROGRESSION.md` §8 | New section | 10 | Rolling 15 s buffer; local-only capture; watermark rules |
| `07_PROGRESSION.md` §9 | New section | 11 | Six-row decision register including three explicit "none" decisions |
| `08_FEEDBACK.md` §1.4–§1.6 | New subsections | 9 | Sampled-vs-synthesised asset plan; headphone/speaker mix targets; music posture |
| `05_PHYSICS.md` §5.2 | New subsection | 5 | Channel allocation and arbitration rule |
| `11_RISKS.md` §1.1 | New subsection | 12 | R10 decision structure: contract artists / asset packs / stylization downgrade |
| `01_DECISIONS.md` D4.1 | New subsection | 12 | iOS 17 floor stated in decision format, symmetric to the Vulkan call |
| `14_CHANGELOG_v1.2.md` | This file | — | — |

---

## 5. New acceptance gates

All enter the `09_QUALITY.md` §3.1 catalogue with ID, tier and measurement method.

| ID | Directive |
|---|---|
`AT-PHB-FRIC-EDGE`, `AT-TRQ-ENV-01`, `AT-TRQ-ENV-02`, `AT-WHL-04`, `AT-WHL-05` | 1, 3, 5 |
`AT-WORLD-DECAL-POOL`, `AT-WORLD-RUT-01`, `AT-WORLD-RUT-02`, `AT-WORLD-CHALK-01`, `AT-WORLD-MARKS-01` | 7 |
`AT-ONB-POP-45S`, `AT-ONB-NO-TEXT`, `AT-ONB-RESPAWN-2S`, `AT-ONB-CAMERA-01`, `AT-ONB-GRADIENT-01` | 8 |
`AT-ART-LUT-01`, `AT-ART-VALUE-01`, `AT-ART-READ-01`, `AT-ART-POST-01`, `AT-ART-LIGHT-01`, `AT-ART-MAT-01` | 6 |
`AT-SOC-CLIP-01` … `AT-SOC-CLIP-04` | 10 |
`AT-AUD-SPK-01`, `AT-AUD-MIX-01`, `AT-AUD-LIC-01` | 9 |
`AT-BIZ-TM-01`, `AT-BIZ-IAP-01` | 11 |
`AT-PERF-WARM-START` | 13 |

**Total: 31 new gates** (5 + 5 + 5 + 6 + 4 + 3 + 2 + 1). ~~Catalogue coverage rises from 56 to 90.~~

> **Corrected at v1.2.1 (§9.2).** The stated total of 34 was wrong; the eight rows above sum to 31 and the `09_QUALITY.md` §3.1 table has always held exactly 31 rows. The "56 to 90" coverage claim was also wrong: the written catalogue held **57** gates before this pass and **88** after it. `AT-LAT-02`, `AT-PRG-01` and `AT-PERF-01..04` were declared by the prefix table but never written; v1.2.1 backfills them, taking the written total to **94**.

---

## 6. Directive section references → actual location

The directives reference a chapter layout that differs from this doc set. Mapped, so nothing was applied in the wrong place:

| Directive reference | Actual location | Note |
|---|---|---|
| "§7.2 Wheelie Physics" | `05_PHYSICS.md` §7.2 (clutch pop / lift) | correct by intent |
| "§7.1 Suspension" | `05_PHYSICS.md` §9.3 (suspension) | drivetrain occupies §7 here |
| "§7 Torque budget table" | `05_PHYSICS.md` §5.2 (new) | no table existed at §7 |
| "§7/§8 Drivetrain" | `05_PHYSICS.md` §7 | §8 is rider weight |
| "§11.2 Friction budget" | `05_PHYSICS.md` §11.2 | correct |
| "§8, §11" worked examples using 420 | §7.1, §11.2, §12 summary, `07_PROGRESSION.md` §1, `11_RISKS.md` R6 | all updated |
| "§2.3 pooled-allocation discipline" | `06_WORLD.md` §5.1 (restated normatively) | §2.3 is the spawner fix; the discipline is now stated where it is enforced |
| "AT catalogue" | `09_QUALITY.md` §3 / §3.1 | — |

---

## 7. Interpretation notes

1. **Colour tokens are not tuning parameters.** `12_ART_STANDARD.md` specifies palettes as value/chroma/hue relationships and LUT resources. Hex values live in the LUT asset, not `tuning.json`, because they have no unit and no tuning semantics. Every *numeric* art parameter (fog density, exposure, bloom cap, readability distance) is registered.
2. **The parameter registry is required for new parameters only.** Registering all ~200 existing parameters is a larger job than this pass and would have consumed the diff. The CI rule (`09_QUALITY.md` §4) blocks *unregistered new* parameters from v1.2 onward.
3. **`clutch_pop_impulse_torque` remains a wheel-frame value** while everything else in the drivetrain became crank-side. Stated explicitly in `05_PHYSICS.md` §7.2 and `07_PROGRESSION.md` §1, because mixing the frames is a 30× error.
4. **Deferred on purpose:** mud-rut handling effect (`06_WORLD.md` §5.3) — the sample hook exists, no physics constant invented. Combined-slip tire model remains deferred.

---

## 8. Verification of this revision

| Check | Result |
|---|---|
| All physics constants that survived v1.1 verification unchanged | ✅ suspension arithmetic, balance PD chain, friction budget *structure* untouched |
| Exception, as authorised | friction budget *tolerance* 1.01 → 1.001 (Directive 3) |
| Every new numeric parameter registered with unit/owner/authority | ✅ `_parameter_registry`, 44 entries |
| Every new gate has ID, tier, measurement | ✅ `09_QUALITY.md` §3.1 — **31 rows, not 34** (§9.2) |
| Version footer | ✅ v1.2.0 at the time of this revision; now v1.2.1 |
| Changelog regenerated | ✅ this file |
| Conflict log | ✅ §3, five entries |
| Gate census reconciled against written ids | ❌ at v1.2.0 — corrected at v1.2.1 (§9.2); 6 claimed gates had no id |
| Parameter uniqueness swept | ❌ not performed at v1.2.0 — became a standing step at v1.2.1 (Directive 18) |

---

## 9. v1.2.1 corrections

**Scope: internal consistency only.** No physics derivation, gate threshold, or control constant was changed in this pass. The external review verified every v1.2 derivation as correct; this pass repairs four internal-consistency defects the v1.2 pass introduced or carried forward, plus one precision repair set.

| # | Directive | Authority | Status |
|---|---|---|---|
| 14 | Unify `pitch_clamp_nm` to 2200 Nm | CRITICAL | Applied |
| 15 | Reconcile the acceptance-gate census | HIGH | Applied, 6 gates backfilled and flagged |
| 16 | Deduplicate M3.3 exit criteria | MEDIUM | Applied |
| 17 | Precision repairs (a/b/c) | LOW | Applied |
| 18 | Parameter-uniqueness self-audit | HIGH (standing) | Applied; tool committed |

### 9.1 Directive 14 — `pitch_clamp_nm` 2400 → 2200

| Position | Claim |
|---|---|
| **v1.2.0 `05_PHYSICS.md` §5.2 table** | `pitch_clamp_nm = 2400` |
| **Every other authority** | `05` §7.2, `tuning.json` A.2, `14` §2, `CLAUDE.md` invariant 20 all say **2200** |

**Root cause, named:** the §5.2 justification was written against a *working* value of 2000 Nm that existed between Directive 1's inertia correction and its final couple selection (1800 Nm). When the couple changed, the clamp's justification did not. This is precisely the class of defect D8 (single-source constants) exists to prevent: two numbers that were consistent at authoring time and diverged on the next edit, with no mechanism to notice.

**Corrected arithmetic:**

```
max steady-state pop demand = clutch_pop_pitch_couple_nm = 1800 Nm
required headroom (Directive 5, >= 20%):  1800 x 1.20 = 2160 Nm
rounded up to the band top:                            2200 Nm
```

2200 Nm coincides with the top of the corrected feasibility band (`05` §7.2: 1300–2200 Nm), so the clamp and the band now agree by construction rather than by coincidence.

**Sweep result:** a file-scoped scan of all sixteen files plus `config/tuning.json` finds **zero** occurrences of `2000 Nm` outside this changelog, and **zero** occurrences of `2400` in any torque-clamp context in the specification prose. Two `2400` strings survive, and both are correct:

| Survivor | Location | Why it stays |
|---|---|---|
| `2400–6800` | `08_FEEDBACK.md` §1.1 | the `mid_burble` layer's **RPM band** — an audio frequency range, unrelated to any torque clamp |
| `1.2.1 (2400 -> 2200, Directive 14)` | `tuning.json → _parameter_registry` | the registry's own change record; deleting it would erase the audit trail for this very directive |

### 9.2 Directive 15 — gate census reconciliation

**Recounted from the source of truth** (`tools/audit_spec.py --gates`, which extracts every `AT-*` id written in the chapters and compares against the declared prefix table).

| Figure | v1.2.0 claim | Actual | Delta |
|---|---|---|---|
| v1.2 additions | 34 | **31** | −3 |
| Pre-v1.2 written | 56 | **57** | +1 |
| Post-v1.2 written | 90 | **88** | −2 |
| v1.1 declared in prefix table | — | 62 | — |
| v1.1 actually written | — | 57 | **−5 deficit** |

**The claim's own arithmetic was wrong.** The eight grouped rows in §5 sum to 31, and `09_QUALITY.md` §3.1 has always contained exactly 31 rows. No gate was mis-filed; the total was simply never added up.

**But the recount also found a real gap, which is why it was worth doing.** Five v1.1 gates were *declared* by the prefix table and *never written*: `AT-LAT-02`, `AT-PRG-01`, `AT-PERF-01`, `AT-PERF-02`, `AT-PERF-03`. A sixth, `AT-PERF-04`, came from the v1.2 decision to raise the `AT-PERF-*` count from 3 to 5. This is not a counting slip: **M1.4's exit criteria already cite `AT-LAT-01..02`**, so a reviewer would have looked for a test that did not exist.

**Backfilled, and flagged as backfill** (§3.2 of `09_QUALITY.md`), not passed off as v1.2 work:

| Corrected figure | Value |
|---|---|
| Written before v1.2 | 57 |
| Added at v1.2 | 31 |
| Backfilled at v1.2.1 | 6 |
| **Written total at v1.2.1** | **94** |

The prefix table is now machine-reconciled: declared counts equal written counts for all 27 prefixes, and `tools/audit_spec.py --gates` fails the build otherwise.

### 9.3 Directive 16 — M3.3 duplicate exit criteria

`10_MILESTONES.md` M3.3 carried two `**Exit:**` lines: the superset including `AT-SOC-CLIP-01..04`, and the v1.2 pre-edit line beneath it. The weaker duplicate is deleted.

**Standing rule added** to `10_MILESTONES.md` §"Sequencing principles" (principle 6): one milestone, one exit block. A second `Exit:` line means an edit added a stronger criterion and left the weaker one in place, so two reviewers can sign off against different contracts.

### 9.4 Directive 17 — precision repairs

| Item | Change |
|---|---|
| 17a | `05` §5.2 yaw justification relabelled: "0.719 rad/s target yaw rate at maximum lean with the speed clamp engaged" — a demand estimate, not a servo error. The servo error is `target_yaw_rate − current_yaw_rate`, which is smaller once the bike is turning. |
| 17b | `11_RISKS.md` §3.1: added the caveat that the rear normal load is the *static* 0.55 share; on a 30° grade, load transfer raises it, so every margin shown is a conservative lower bound. Verdicts unchanged in direction. |
| 17c | `00_HANDOVER.md` §5: added blocker 6, `_parameter_registry` backfill for pre-v1.2 parameters, with deadline and owner. Converts a silent footnote in §7.2 into a tracked obligation. |

**Additional item found while sweeping (not directed):** `00_HANDOVER.md` described the v1.2 pass as "three flagged conflicts" while §3 of this file lists five. Corrected to five. This is the same defect class as the gate census — a count in prose that its own table contradicts.

### 9.5 Directive 18 — parameter-uniqueness self-audit

The sweep is now a required closing stage of every revision pass, implemented as `tools/audit_spec.py` and committed.

**Method.** For every numeric leaf in `tuning.json`, find every occurrence of its name across the sixteen files (excluding this changelog, which records historical values by design), extract the value *bound* to the name (`name = N`, `name: N`, or a table cell), and classify:

| Status | Meaning |
|---|---|
| `unique` | exactly one value bound, and it matches `tuning.json` |
| `rounded` | bound value matches within 0.5% (legitimate prose rounding of a derived figure) |
| `name-only` | the parameter is named but never bound to a number (referenced by another name) |
| `not-mentioned` | never referenced outside `tuning.json` (normal for art/decal/FTUE constants) |
| `CONFLICT` | a value bound in prose that differs from the registry |

**Result:** full table in `docs/generated/param_audit.md`. Headline figures are in the pass report. Two genuine ambiguities were found and fixed; the rest of the initial hit list was heuristic noise from grabbing the next number on the same line, which the committed tool no longer does.

### 9.6 Conflicts flagged by the sweep

**C6 — duplicate roll-clamp authority (real; fixed).**

| Position | Claim |
|---|---|
| `tuning.json → torque_budget.roll_clamp_nm` | **1400** (one value) |
| `tuning.json → balance_presets.{assist,sim}.max_roll_torque` | **1400 / 700** (per preset) |
| `05_PHYSICS.md` §5.2 arbitration table | read 1400 |

The roll clamp existed twice. `sim` requires 700, so a single key can never be correct for both presets: the moment a player selected `sim`, the arbitration table would have described a clamp that was not in force, and would have kept describing it silently. Fixed by deleting `torque_budget.roll_clamp_nm` and making the active preset's `max_roll_torque` the single authority; `torque_budget.roll_clamp_source` records the indirection and §5.2 now names both values.

This is the same defect class as Directive 14 itself, and as C1 before it: a second number for one quantity, written at a moment when the two happened to agree.

**C7 — registry keys not greppable in prose (flagged, not fixed).**

Three drivetrain parameters are never referenced by their registry key anywhere in the set: `throttle_curve_exponent` (prose says "exponent 2.60"), `crank_torque_nm_250cc` and `crank_torque_nm_125cc` (prose says "250cc = 48.0"). The values are correct; the *keys* are not discoverable by grep, which weakens D8's premise that a reader can find the single authority. Not fixed here because renaming prose identifiers is a larger edit than an internal-consistency pass should carry. The audit tool now resolves the `_nm` alias and the D8 per-class override pattern explicitly, so these report as `unique` rather than as conflicts. Tracked alongside blocker 6.

**Sweep limitations, stated rather than hidden.** Table headers that word a parameter differently are not bound — the surfaces table's "optimal slip" column carries the six `optimal_slip` values, but the parameter names only appear in the header, so those rows report `name-only`. This is a known blind spot of the matcher, not a clean bill of health for that table.

### 9.7 What this pass did *not* change

- No physics derivation, gate threshold, or control constant touched.
- `max_roll_torque` 1400, the balance PD chain, suspension arithmetic and the friction-budget structure are unchanged from v1.2.0.
- The v1.2.0 record above is left intact, including its wrong counts, so the error is auditable rather than quietly erased.

### 9.8 New standing obligations

1. Every revision pass ends with `tools/audit_spec.py` (gates + parameters) and reports both.
2. A changelog may not claim a count its own table contradicts.
3. One milestone, one exit block.
4. `_parameter_registry` backfill (blocker 6) is tracked, not forgotten, and carries the C7 naming debt.

---

## 10. v1.2.2 — language & stack clarity

**Scope: documentation hardening plus one CI addition.** No constant, gate threshold, or derivation changed. The engine, the language of the game, and every verified value are exactly as they were at v1.2.1.

**Why this pass exists.** An external stakeholder read the Python under `tools/` and concluded the game is built in Python, then proposed building it in Rust. The misunderstanding is a documentation defect, not a reader error: the stack table listed `tools/` tooling in the same column as runtime choices, with no statement of what runs where.

| # | Directive | Authority | Status |
|---|---|---|---|
| 19 | Language map in `04_PLATFORM.md` §1 | HIGH | Applied |
| 20 | Native-code escape hatch policy | MEDIUM | Applied |
| 21 | Registry backfill, tranche 1 | MEDIUM | Applied — 70 entries added, 0 values changed |
| 22 | Windows hygiene | LOW | Applied — **and it found a live defect** |

### 10.1 Directive 19 — language map

New `04_PLATFORM.md` §1.1: a six-row table separating *runs where* from *ships in APK/IPA*, with the normative sentence:

> No Python executes on any player device. The Python in `tools/` exists solely to generate and audit this specification; it is not part of the game.

Plus §1.3, which states the conclusion a stakeholder needs in one paragraph: the Python generates these tables and audits the constants; it ships nothing; replacing the engine would discard the verified physics and acceptance gates without touching the one risk that is fatal.

**Flagged (C8):** the directive requires `tools/*.py` to be stdlib-only, but `tools/build_docs.py` imports `python-docx` to render the DOCX. Rather than weaken the rule to fit, the exception is declared explicitly and narrowly: pinned in `tools/requirements-docs.txt`, documentation-only, never imported at package time, never shipped. Every tool CI gates on is stdlib-only.

### 10.2 Directive 20 — native-code policy

`04_PLATFORM.md` §1.2 records the sanctioned escape hatch (Rust via `gdext` GDExtension) with three mandatory preconditions — a ≥ 3.0 ms single-subsystem profile, conformance to the pure `step_*` contract so the swap sits behind `WheelState`, and a written spike report — and records the engine replacement as **rejected as policy** until after M0.4.

Rationale is stated where the decision is, not buried: the physics specification, harness, CI and export pipeline are engine-bound assets, and the dominant risk (control ergonomics) is orthogonal to language choice.

`11_RISKS.md` §2 gains the matching deferred-decision row.

### 10.3 Directive 21 — registry tranche 1

| Figure | Value |
|---|---|
| Trees backfilled | `balance_derivation`, `chassis`, `suspension`, `surfaces` |
| Numeric leaves in those trees | **71** |
| Already registered | 1 (`suspension.motion_ratio`) |
| **Entries added** | **70** |
| Registry size | 43 → **113** |
| **Parameter values changed** | **0** — asserted by a before/after numeric snapshot, not by inspection |
| Tranche 2 remaining | **143** parameters, explicitly *not* touched |

Each entry carries unit, owner (`physics`), authority class (`CRITICAL` for `chassis`, `HIGH` for `suspension` and `surfaces`, `MEDIUM` for `balance_derivation` as derivation documentation) and `since` set to the earliest attestation in the changelog history: `1.0` for masses, inertia, suspension rates and every surface coefficient; `1.1` for the derivation apparatus, static sag fractions, drop gate and contact plumbing; `1.2` for the four parameters added by Directive 1's inertia correction (`com_horizontal_offset_from_rear_contact_m`, `inertia_com_pitch_kgm2`, `inertia_about_contact_line_pitch_kgm2`, `gravity_pitch_moment_at_level_nm`).

Blocker 6 in `00_HANDOVER.md` now reads tranche 1 done / tranche 2 pending with the count, and states that tranche 2 must be scheduled explicitly rather than absorbed by whichever pass next edits those trees.

**Flagged (C10):** `balance_derivation.total_mass_kg` and `chassis.total_mass_kg` both hold 180 with different purposes (derivation input vs operative value). This is the C6 pattern at tree scale. Not fixed here — moving derived documentation out of the operative tree is a restructuring, and this pass is metadata-only. Recorded for the tranche-2 cleanup.

### 10.4 Directive 22 — Windows hygiene, and the defect it exposed

`04_PLATFORM.md` §2.1 specifies `.gitattributes` (`* text=auto`, explicit `eol=lf` for `*.gd`/`*.tscn`/`*.tres`/`*.md`/`*.json`/`*.py`, LFS for binaries), stdlib-only tooling, and the line-ending discipline required for byte-identical artifacts. `.gitattributes` and `tools/requirements-docs.txt` are committed to this repository. M1.1 gains both a checklist row and the exit line: `.gitattributes` and LFS present, and `gen_tres.py` output byte-identical when regenerated on a Linux runner.

**The requirement immediately found a live bug.** `docs/generated/tuning.md` was CRLF (344 CRLF / 344 LF — every line), while every hand-authored source was LF. Python's default text write translates `\n` to `os.linesep`, so the generator produced different bytes on Windows than on Linux. Any "byte-identical when regenerated on a Linux runner" gate would have failed on the first CI run, for a reason with nothing to do with content. Fixed with an explicit `newline="\n"` in `tools/build_docs.py` and `tools/audit_spec.py`; regenerated artifacts are now pure LF.

**Flagged (C9):** the directive proposes `newline=""` semantics "where reading spec text". `newline=""` *disables* translation on read and leaves `\r` on every line, which breaks line-anchored markdown parsing — it would cause the class of defect it is meant to prevent. The invariant is identical bytes and identical audit results; implemented as universal-newline reads (the default) plus explicit `newline="\n"` writes. Both positions stated; the mechanism differs, the intent is met.

### 10.5 What this pass did not change

- Zero parameter **values** changed (asserted by snapshot).
- No gate threshold, derivation, or formula touched.
- No gate census change: 94 written = 94 declared, 31 v1.2 additions, 6 backfills.
- Tranche 2 of the registry (143 parameters) deliberately untouched.

### 10.6 Standing obligations added

5. A revision pass may not grow an explicitly-scoped backfill tranche. Tranche 2 is 143 parameters and is scheduled, not opportunistic.

---

## 11. v1.3.0 — tooling completion and freeze

**Scope: tooling, registry completion, and the freeze.** Zero physics, gate-threshold, or control-constant changes. Every value in `tuning.json` is identical to v1.2.2 except where this section says otherwise — and §11.3 records the one structural change (C10) with its zero-effective-value proof.

| # | Directive | Authority | Status |
|---|---|---|---|
| 23 | Tool-inventory reconciliation | HIGH (standing) | Applied — 4 missing found, 3 implemented, 1 → blocker 7 |
| 24 | `tools/lint_constants.py` | HIGH | Applied — 9 self-tests pass, live check PASS |
| 25 | `tools/derive_tuning.py` v1 | HIGH | Applied — 7 annotations evaluated, 9 prose skipped visibly |
| 26 | `tools/economy_sim.py` v0 | MEDIUM | Applied — report only, prices untouched |
| 27 | Registry tranche 2 + C10 + C7 + lint closure | HIGH | Applied — 103 added, blockers 6 closed |
| 28 | Pass-report reconciliation hygiene | MEDIUM | Applied — `--summary`, buckets proven to sum |
| 29 | Handover freeze | CRITICAL | Applied — manifest, FROZEN status, git blocker recorded |

### 11.1 Directive 23 — tool inventory

Four `tools/*.py` were referenced by hard rules and did not exist:

| Tool | Referenced by | Outcome |
|---|---|---|
| `lint_constants.py` | `09_QUALITY.md` §4 | **implemented** (§11.2) |
| `derive_tuning.py` | `05_PHYSICS.md`, `tuning.json` `_meta` | **implemented** |
| `economy_sim.py` | `00_HANDOVER`, `06_WORLD`, `07_PROGRESSION`, `11_RISKS` | **implemented** |
| `gen_tres.py` | `04_PLATFORM`, `10_MILESTONES`, `CLAUDE.md`, `tuning.json` | **→ blocker 7** |

`gen_tres.py` is not an oversight: its output (`resources/*.tres`) belongs to the game repository, which does not exist at freeze, and M1.1 names it a deliverable. It is now tracked in `00_HANDOVER.md` §5 with owner and deadline instead of dangling.

Standing obligation 6 added: the inventory check joins every pass. The table lives in `09_QUALITY.md` §4.1 and the rule is "no reference may point at a script that cannot execute".

### 11.2 Directive 24 — `lint_constants.py`

Both rules from `09_QUALITY.md` §4 implemented: stray-literal warnings (3 per diff fails) and registry-completeness hard fail.

**The empty-tree behaviour is deliberate and documented in the tool's docstring:** `src/` does not exist, so rule (a) inspects zero files and reports zero warnings. That is a PASS, not a disabled check — the tool prints `scanned .gd files: 0  (src/ not present — armed, inert)`. Rule (a) is proven live by `--selftest`, which builds fixture trees:

```
PASS  true positive: bare literal
PASS  true positive: typed declaration
PASS  true positive: matches a price
PASS  false positive A: unrelated values
PASS  false positive B: inside a comment
PASS  false positive C: inside a string literal
PASS  false positive D: trivial values
PASS  rule (b) fires on an unregistered parameter
PASS  fully registered tree passes
PASS  3 warnings at limit 3 does not fail
PASS  3 warnings over limit 2 fails
```

Three false-positive shapes are covered beyond the required two: comments, string literals, and unrelated decimals. Trivial values (0, 1, 2) are excluded as noise.

### 11.3 Directive 25 — `derive_tuning.py`, and the C10 change it required

The tool evaluates every machine-parseable derived annotation against sibling values and fails on > 1% drift.

| Result | Count |
|---|---|
| Annotations found | 16 |
| Evaluated | **7** (max observed drift **0.28%**, on the rear spring rate) |
| Skipped as prose, with reason | **9** |

Prose skips are printed, never silently passed: `torque_budget.pitch_clamp_derived` (contains `;`), `drivetrain.throttle_curve_derived` (contains ` = `), the suspension damper and bump-stop annotations (multi-statement / inline units), and others.

**The drift gate is proven, not assumed.** Perturbing `gravity_destabilising_stiffness_nm_per_rad` from 971.19 to 1200 yields:

```
19.07%  DRIFT  (that annotation)
23.57%  DRIFT  (static_hold_torque_at_max_lean_nm, which consumes it)
RESULT: FAIL   exit 1
```

The cascade is the point: one wrong input now fails the annotations that depend on it, which is exactly the v1.2 failure mode this tool exists to prevent.

**C10 closed by deletion, not by reference.** `balance_derivation.total_mass_kg` is deleted; `chassis.total_mass_kg` is the single operative authority; the five affected formulas were rewritten to reference `chassis.total_mass_kg` directly. Deleting the annotation's duplicate made the formulas evaluable — the two changes reinforced each other. Effective-value proof: every computed value is unchanged (971.19, 80.45, 173.09, 1152.16, 649.85), and the parameter sweep now shows one bound authority for mass.

### 11.4 Directive 26 — `economy_sim.py` v0

Report only. No price changed in this pass; the tool never writes to `tuning.json` and exits 0 by design.

| Milestone | Cost | Simulated hours | Target | Verdict |
|---|---|---|---|---|
| 250cc | 28,000 cr | 3.9 h | 5–7 h | too fast |
| 300cc | 65,000 cr | 12.9 h | 12–16 h | hits |
| Full unlock | 268,500 cr | 37.3 h | 18–22 h | too slow |

Expected yield: 960.6 credits per attempt, **7,205 credits/hour** at an 8-minute attempt cycle.

**The finding is structural, not scalar.** Full-unlock cost is 9.59× the 250cc cost; the targets imply 2.57×–4.40×. No uniform multiplier satisfies all three — 0.5× hits the full-unlock target while putting the 250cc at 1.9 h. Upgrades are 65% of the total (175,500 vs 93,000 cr). Recorded as open question Q9 and as a human decision requiring its own PR (sequencing principle 3).

### 11.5 Directive 27 — registry tranche 2 and closure

**The tranche-2 count was wrong in v1.2.2 and the new lint tool caught it (C11).** The pass report said 143 pending; that figure was `214 total keys − 71 tranche-1 keys`, which double-counted parameters already covered by the 43 v1.2 registry entries. The true figure, computed by `lint_constants.py`, was **106 unregistered numeric values / 103 keys**.

| Figure | Value |
|---|---|
| Entries before | 113 |
| Entries added | **103** |
| Entries after | **216** |
| Numeric values snapshotted before/after | 214 |
| **Values changed** | **0** (asserted in the migration, aborts on any diff) |
| Tranche 2 completed in full | yes — no partial absorption |

`since` was resolved per key to earliest attestation: 1.0 for drivetrain, steering, scoring, camera and most rider-input; 1.1 for balance presets, tilt-filter and recenter groups, quality gates; 1.2 for art, decal, ftue, social, economy targets and the audio-latency gate.

**C7 closed.** `05_PHYSICS.md` §7 now names the exact registry keys (`throttle_curve_exponent`, `crank_torque_nm`, `crank_torque_nm_250cc`, `crank_torque_nm_125cc`, `gear_ratios_*`), so every key is greppable.

**Lint closure.** The "v1.2 or later" carve-out is removed: an unregistered numeric parameter of any vintage is now a hard fail. `lint_constants.py --check` exits 0 on the complete registry. **Blocker 6 is CLOSED.**

### 11.6 Directive 28 — reporting hygiene, and two matcher defects it exposed

The v1.2.2 pass report listed four buckets summing to 213 against 214 scanned — the `override-only` bucket was omitted. `audit_spec.py --summary` now machine-sums every bucket present in the generated table and asserts the total equals the scanned count. Standing rule 2 extended: a pass report's status buckets must sum to the scanned count.

Writing C7's exact keys into a table then exposed **two genuine matcher defects**, both fixed in this pass:

1. **Identifier tails parsed as values.** `gear_ratios_125cc` was read as the number 125. `as_numbers()` now skips digits glued to a letter or underscore.
2. **List parameters bound from scalar cells.** A list-valued parameter could be "bound" to whatever number sat in the next cell. `bound_values(allow_scalar=False)` now restricts lists to bracketed spans.

Without these fixes, C7's greppable keys would have produced four false conflicts. The sweep now reports **0 conflicts across 213 parameters**, and `--summary` proves the buckets sum.

### 11.7 Directive 29 — freeze

- Version stamped **v1.3.0** in `tuning.json`, the title page, and the generated appendix.
- `docs/FREEZE_MANIFEST.md` generated: SHA-256 over every normative source (docs, generated tables, tooling, `tuning.json`, `.gitattributes`), with environment facts and a `--check` mode.
- `00_HANDOVER.md` status set to **FROZEN v1.3.0** with the deviations requirement.
- **Git: this workspace is not a repository**, so no `v1.3.0` tag exists. Recorded prominently at the top of the manifest as the standing blocker it has been since v1.2.1, with the consequence spelled out: the `.gitattributes` mandate and every `git diff --exit-code` gate are unenforceable until a repo is initialised. That is the first action of Phase One.

### 11.8 Standing obligations (cumulative)

1. Every pass ends with `tools/audit_spec.py --gates --write --summary`.
2. A pass report's status buckets must sum to the scanned count.
3. One milestone, one exit block.
4. Backfill tranches are scheduled, never opportunistically grown.
5. A revision pass may not grow an explicitly-scoped tranche.
6. **The tool inventory check joins every pass. A rule referencing a missing tool fails the pass.**
7. **A derived annotation that can be mechanically evaluated must be, before the pass closes.** Prose skips are listed, never silently passed.
