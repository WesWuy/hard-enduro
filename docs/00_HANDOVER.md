# 00 — Handover Guide

**Project:** Hard Enduro — mobile technical trail climbing (Godot 4.4.x)
**Doc set version:** 1.3.4
**Status:** **FROZEN v1.3.4** — Phase One construction may proceed upon M0 closure (`docs/02_M0_GATE.md`). Any post-freeze change requires a deviations entry in `DEVIATIONS.md` and a version bump.
**Supersedes:** `Hard Enduro Game - GDD & Technical Architecture.docx` (v1.0); this set (v1.1, v1.2.0, v1.2.1, v1.2.2, v1.3.0)
**Freeze manifest:** `docs/FREEZE_MANIFEST.md` — SHA-256 of every file in the set.
**v1.2 changes:** see `14_CHANGELOG_v1.2.md` — thirteen directives, five flagged conflicts, one question answered.
**v1.2.1 corrections:** see `14_CHANGELOG_v1.2.md` §9 — internal-consistency repair only, no physics changes.
**v1.2.2 clarity pass:** see §10 — the stack's language map, the native-code policy, and registry tranche 1.
**v1.3.0 tooling & freeze:** see §11 — three tools implemented, registry completed, C7/C10 closed.
**v1.3.1 errata:** see `DEVIATIONS.md` — decisions-count header corrected, deviation register opened, repository under version control. No physics, tuning or gate value changed.
**v1.3.2 record:** see `DEVIATIONS.md` D-017 — M0.3 failed; export template rebuild moved to Phase Two.
**v1.3.3 amendments:** see `DEVIATIONS.md` D-018 to D-030 — M0.1 findings accepted: balance feed-forward, pop floor and pitch limiter, front steering, rider couple, input contract, rear lock cap, M0.1 and M0.2 protocol, lint carve-out. No tuning value or AT gate changed.
**v1.3.4 tuning:** see `DEVIATIONS.md` D-031 — `chassis.wheelbase_m` and `steering.max_front_steer_deg` registered with the values the spec already states. No existing value or AT gate changed.
**The game is GDScript on Godot 4.4. The Python under `tools/` generates and audits this document and never ships.** See `04_PLATFORM.md` §1.1.

---

## 1. How to read this set

This is a specification, not a tutorial. Read in this order:

| Order | File | Why |
|---|---|---|
| 1 | `01_DECISIONS.md` | Binding. Nine decisions (D1–D9) that override any conflicting text anywhere else. Read before writing code. |
| 2 | `02_M0_GATE.md` | Nothing gets built until M0 closes. Four spikes, four days, discardable code. |
| 3 | `03_CONTROLS.md` | The control scheme is the product. Channel budget lives here. |
| 4 | `04_PLATFORM.md` | Engine, renderer, device tiers, latency and thermal budgets. |
| 5 | `05_PHYSICS.md` | The largest chapter. Pipeline, balance, suspension, drivetrain, surfaces, steering. |
| 6 | `06_WORLD.md` | Camera, trails, spawner, test gym, run state, scoring. |
| 7 | `07_PROGRESSION.md` | Economy, IAP, retention, saves. |
| 8 | `08_FEEDBACK.md` | Audio, haptics, VFX, rider IK, compliance. |
| 9 | `09_QUALITY.md` | Acceptance gates and CI. |
| 10 | `10_MILESTONES.md` | M0–M3 with numeric exit criteria. |
| 11 | `11_RISKS.md` | Open questions and kill gates. |
| 12 | `12_ART_STANDARD.md` | Rendering standard, biome colour scripts, material and post budgets. |
| 13 | `13_FTUE.md` | The first 90 seconds, gated. |
| 14 | `14_CHANGELOG_v1.2.md` | Every v1.2 change, with its directive number. |

`CLAUDE.md` at the repository root is the agent contract. It is canonical; this doc set renders it, it does not duplicate it.

---

## 2. The four rules of this documentation

1. **No implementation code lives in the docs.** v1.0 was ~40% GDScript. Code inside prose is a defect generator: it copy-drifts, it diverges from the repo the day the first agent implements from it, and every reviewer then has to reconcile three copies of the same constant. What lives here instead: parameter tables, behavioural contracts written as formulas and preconditions, and acceptance tests that are executable.
2. **One authority per constant.** `config/tuning.json`. Every table in this set is generated from it. Every `.tres` is generated from it. If a number is in two places, one of them is a bug.
3. **Every exit criterion is falsifiable.** "Reliably lofts the front wheel" is not a criterion. `front_wheel_y > log_top_y + 0.05 within 0.6 s` is.
4. **The DOCX is a build artifact.** Source is `docs/*.md`. `tools/build_docs.py` renders `out/…docx`. Never edit the DOCX.

If you find yourself writing a code block in markdown here, stop and write an acceptance test instead.

---

## 3. What changed from v1.0 — changelog

### 3.1 Eleven blocking defects, closed

| # | v1.0 defect | Where | Closed by |
|---|---|---|---|
| 1 | Lean and crash angles referenced to world up. The controller actively low-sides the bike on any off-camber trail — including the gym's own 22° sidehill. | §6, §16 | `05_PHYSICS.md` §6 — contact-normal reference + degenerate guard |
| 2 | Gyro mapping was sine-linear: 42° physical tilt yielded 28° of lean, and full lean needed a 90° phone. Sensitivity fell as tilt increased. | §6 | `03_CONTROLS.md` §4 — `asin` domain mapping, decoupled full-scale tilt |
| 3 | Device→screen gravity frame was never specified while the entire control scheme depended on it. | §6 | `02_M0_GATE.md` M0.2 — frozen orientation table |
| 4 | Longitudinal and lateral tire forces clamped independently: √2 (41%) more grip than the surface has. | §8, §14 | `05_PHYSICS.md` §14 — scalar friction budget |
| 5 | `apply_force` offsets mixed body-origin and centre-of-mass frames, mis-arming every suspension and lateral moment by 0.55 m. | §11, §14 | `01_DECISIONS.md` D6 — origin *is* the CoM |
| 6 | Inertia tensor implied a 0.28 m roll radius of gyration for a 180 kg bike with the CoM 0.55 m up. | §7 | `05_PHYSICS.md` §7 — derived tensor + lean-over test |
| 7 | Roll extraction degenerated to zero-length vectors near vertical pitch. | §6, §16 | `05_PHYSICS.md` §6 — explicit fallback branch |
| 8 | Rider weight modelled by teleporting `center_of_mass` every tick — non-physical, momentum-destroying, jitters Jolt. | §9 | `05_PHYSICS.md` §9 — force at offset, constant CoM |
| 9 | No per-tick orchestrator. Five systems raced for `_physics_process`; `step_suspension` and `step_drivetrain` were never called at all. | §6, §8, §11 | `05_PHYSICS.md` §2 — `BikePhysicsPipeline`, ordered, pure steps |
| 10 | `obstacle_spawner` created `StaticBody3D` with no `CollisionShape3D`, on the wrong collision layer. Spawned obstacles were invisible no-ops. | §19 | `06_WORLD.md` §19 |
| 11 | IAP "validation" checked `receipt_token.is_empty()`. Anyone could grant themselves 380,000 credits. | §17 | `07_PROGRESSION.md` §17 — RevenueCat entitlements, idempotent ledger |

### 3.2 Three defects neither prior review caught

| # | Defect | Evidence | Closed by |
|---|---|---|---|
| 12 | **The balance loop could not hold the bike up at any angle.** Gravity generates `m·g·h = 180 × 9.81 × 0.55 = 971 Nm/rad` of destabilising roll stiffness. v1.0's `lean_sensitivity = 250` is 3.9× too small for neutral stability, and `max_roll_torque = 320 Nm` saturates at 18.4° of lean. The bike falls over. The whole "gyro sets a lean target, PD tracks it" concept is non-functional as specified. | Derivation in `tuning.json → balance_derivation` | `05_PHYSICS.md` §3 — torque budget derived first, then gains; two declared presets (`assist` Kp 1600 / Kd 248 / clamp 1400, and `sim` Kp 1100 / Kd 143 / clamp 700) |
| 13 | **Suspension rates contradicted the doc's own sag gate.** `18500 N/m` rear with 971 N of rear load gives 2.2 cm of sag = 7.4% of travel, not the 26–32% that M1.2 asserted. The bump stops were also ~3× too soft for the 2.2 m drop gate. | Re-derived from first principles | `05_PHYSICS.md` §11 + `tuning.json → suspension` (6800/5000 N/m wheel rates, 141k/136k N/m bump stops) |
| 14 | **The control scheme demands 8 concurrent channels on 2 thumbs.** Gyro, fore/aft weight, lateral weight, throttle, clutch hold-then-release, two brakes, dab. Successful touch trials games ship 3. | Ergonomics | `03_CONTROLS.md` §2 — a 3-continuous-channel default and a 3 presets model, gated on M0.1 |

### 3.3 Structural changes

- New `M0` gate before Phase One (`02_M0_GATE.md`). Nothing else starts until it closes.
- New binding-decisions page (`01_DECISIONS.md`): engine 4.4.x, Mobile renderer, 60 Hz + CCD, single-bundle iOS, buy-don't-build backend, CoM-at-origin, constants precedence.
- Device tier matrix is now first-class (`04_PLATFORM.md`), not a CI footnote.
- Input/audio latency and thermal budgets are specified as gameplay dependencies.
- Haptics specified as launch-blocking (`08_FEEDBACK.md` §3), not polish.
- Retention loop specified (daily seeded trial + rival ghosts) and wired to the existing ghost infrastructure.
- Every milestone gate converted to a numeric assertion (`09_QUALITY.md`, `10_MILESTONES.md`).
- All reference GDScript removed. That is intentional and permanent.

### 3.4 Section mapping (v1.0 → v1.1)

| v1.0 | v1.1 |
|---|---|
| §1 pillars, controls, input map | `03_CONTROLS.md` |
| §2 stack, export, safe area | `04_PLATFORM.md` |
| §3 scaffolding | `04_PLATFORM.md` §5 |
| §4 roadmap | `10_MILESTONES.md` |
| §5 comparative references | **Deleted.** Competitor analysis is not a build input. Keep it in a separate design journal. |
| §6 balance physics | `05_PHYSICS.md` §3–6 |
| §7 tuning constants | `config/tuning.json` (tables generated) |
| §8 drivetrain | `05_PHYSICS.md` §7 |
| §9 rider weight | `05_PHYSICS.md` §8 |
| §10 HUD | `03_CONTROLS.md` §5 |
| §11 suspension | `05_PHYSICS.md` §9 |
| §12 surfaces | `05_PHYSICS.md` §10 |
| §13 camera | `06_WORLD.md` §1 |
| §14 steering / lateral | `05_PHYSICS.md` §11 |
| §15 test gym | `06_WORLD.md` §3 |
| §16 run state / scoring | `06_WORLD.md` §4 |
| §17 progression / IAP | `07_PROGRESSION.md` |
| §18 CI/CD | `09_QUALITY.md` |
| §19 splines / spawner | `06_WORLD.md` §2 |
| §20 audio / VFX / IK | `08_FEEDBACK.md` |
| §21–23 phase plans | `10_MILESTONES.md` |
| §24 agent prompts | `CLAUDE.md` + `10_MILESTONES.md` |
| — (new at v1.2) | `12_ART_STANDARD.md` — art direction is normative from v1.2, not a journal |
| — (new at v1.2) | `13_FTUE.md` — onboarding is a CRITICAL section, not a settings screen |
| — (new at v1.2) | `06_WORLD.md` §5 — persistent trail interaction (decals, ruts, chalk) |
| — (new at v1.2) | `07_PROGRESSION.md` §8–§9 — clip export, monetization decision register |

---

## 4. Working agreement with the agent

- **Do not implement M1.x before M0.1 reports a winning control variant.** If asked to, stop and cite `02_M0_GATE.md`.
- **Prefer deleting to adding.** If a task can be closed by removing a system, propose that first.
- **Cite the acceptance test ID** in every PR description (`AT-*` from `09_QUALITY.md`).
- **Report drift, do not absorb it.** If a doc and `tuning.json` disagree, `tuning.json` wins and the doc gets regenerated. If a test and a doc disagree, the test wins and the doc is wrong.
- **Never edit generated tables or `*.tres` by hand.** Edit `tuning.json`, then run the generator.

---

## 5. Current blockers, in order

1. **M0.1 — control ergonomics.** Unanswered. Blocks everything.
2. **M0.3 — export template 16 KB alignment.** Unverified. If it fails, M3.2 needs an engine rebuild.
3. **M0.2 — gyro orientation frame.** Unverified. Blocks the entire input layer.
4. **Backend selection.** RevenueCat + Play Games Services / Game Center is decided; account provisioning is not done.
5. **Economy repricing.** `tools/economy_sim.py` now exists and reports the placeholder economy as structurally wrong (see §6). Prices are unchanged; the repricing decision is the human's, in its own PR (sequencing principle 3).
6. **`_parameter_registry` backfill — CLOSED (v1.3.0).** Tranche 1 (71) at v1.2.2, tranche 2 (103) at v1.3.0. Registry holds **216 entries** covering every numeric parameter; the lint carve-out for legacy parameters is removed, so an unregistered parameter of any vintage now fails CI.
7. **`tools/gen_tres.py` does not exist yet.** Referenced by a hard rule (hand-editing a `.tres` fails CI) and by M1.1. It is a M1.1 deliverable because its output belongs to the game repository, which does not exist at freeze. **Owner: Phase One / M1.1. Deadline: M1.1 exit.** Until then, that rule is inert — recorded rather than hidden.

---

## 6. Simulation findings carried into Phase One

`tools/economy_sim.py` (v1.3.0) reports the placeholder economy without changing it. Headline figures, from the tool's own output:

| Milestone | Cost | Simulated hours | Target | Verdict |
|---|---|---|---|---|
| 250cc | 28,000 cr | 3.9 h | 5–7 h | **too fast** |
| 300cc | 65,000 cr | 12.9 h | 12–16 h | hits |
| Full unlock | 268,500 cr | 37.3 h | 18–22 h | **too slow** |

**The important line is not any single verdict, it is that the three cannot all be met by scaling.** The full-unlock cost is 9.59× the 250cc cost, while the stated targets imply 2.57×–4.40×. No uniform price multiplier satisfies all three; 0.5× hits the full-unlock target while putting the 250cc at 1.9 h. The price *structure* is wrong, not the scale — upgrades are 65% of the total (175,500 cr vs 93,000 cr of bikes).

**Repricing is a human decision in its own PR** (sequencing principle 3). The sim is evidence, not the decision. If the targets are the real intent, the part-cost curve changes shape; if the part prices are the real intent, the published targets should be revised. Those are different products, and the document cannot choose between them.

`tools/derive_tuning.py` additionally evaluates every machine-parseable derivation on each pass: 7 of 16 annotations are now computed and compared (all within 0.28%), and 9 prose annotations are printed as skipped with reasons so they remain visibly hand-audited.
