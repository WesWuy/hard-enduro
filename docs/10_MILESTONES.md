# 10 — Milestones

Every exit criterion is a test ID from `09_QUALITY.md`. If a milestone has no test ID, it is not done.

---

## M0 — Feasibility gate (4 days)

Detail in `02_M0_GATE.md`. Blocks Phase One.

| ID | Deliverable | Exit |
|---|---|---|
| M0.1 | Control variant prototype | Winner recorded, ≥ 60% clean completion, or halt |
| M0.2 | Gyro orientation table | Frozen table + `test_gyro_mapping.gd` green |
| M0.3 | Export template alignment audit | `llvm-objdump` result recorded above |
| M0.4 | Kill gates | Signed acknowledgement |

**M0.1 protocol (v1.3.3):** clean = finish reached, 0 resets, no crash (D-027); the 60% rule counts `pop_used = Y` attempts only, with `n_min = 2 × testers` (D-028). `02_M0_GATE.md` is the authority.

**M0.3 result: `________________` (fill in before Phase One).**

---

## Phase One — Physics gym and core loop

### M1.1 — Project config, input map, collision matrix, test gym

| Item | Spec |
|---|---|
| `project.godot` | Jolt, 60 Hz, CCD, Mobile renderer, 1920×1080 `canvas_items`/`expand` |
| Input Map | 8 digital actions (`01_DECISIONS.md` D9) |
| Collision layers | 5 (`06_WORLD.md` §3) |
| `tests/test_gym.tscn` | all elements in `06_WORLD.md` §3, metadata complete |
| `config/tuning.json` → `.tres` | `tools/gen_tres.py` runs, output committed |
| Repo hygiene (v1.2.2) | `.gitattributes` at root per `04_PLATFORM.md` §2.1; LFS configured for binary assets |

**Exit:** headless import with zero errors; `AT-SPL-03` passes on every gym obstacle; layer matrix verified by a unit test; `gen_tres.py` reproducible (`git diff --exit-code`); **`.gitattributes` and LFS config present, and `gen_tres.py` output is byte-identical when regenerated on a Linux runner** (v1.2.2 — a CRLF/LF mismatch fails this line, not a content diff).

### M1.2 — Chassis, suspension, pipeline, balance

| Item | Spec |
|---|---|
| `wheel_state.gd` | the §05 §2.3 contract |
| `bike_physics_pipeline.gd` | fixed 7-step order |
| `suspension.gd` | derived spring/damper/bump-stop, 0.35 strut blend |
| `bike_controller.gd` | balance presets, contact-normal roll reference, degenerate guard |
| `bike.tscn` | CoM at origin, `contact_monitor`, probes |

**Accepted amendments, build inputs (v1.3.3).** Those touching the pop and friction are built here and gated at M1.3.

| Deviation | Amendment | Spec |
|---|---|---|
| D-019 | `pop_rev_scale` floor 0.8 | `05_PHYSICS.md` §7.2 |
| D-020 | pitch limiter at 25.3°, bound 28.3° | §7.2 |
| D-021 | gravity sign and feed-forward | §3.2 |
| D-022 | front steering angle | §6 |
| D-023 | rider weight as a pure couple | §8 |
| D-024 | six typed inputs; `WheelState.steer_angle` | §2.2, §2.3 |
| D-025 | rear lateral cap on lock | §11.2 |

**Exit:** `AT-SUS-01..04`, `AT-BAL-01..04`, `AT-REF-01..04`.

### M1.3 — Drivetrain, clutch pop, surfaces, friction budget

| Item | Spec |
|---|---|
| `drivetrain.gd` | 6-speed, throttle shaping, flywheel, two-part pop, brakes |
| `surface_types.gd` | 6 profiles, slip decay, root angle penalty |
| lateral solver | scalar friction budget clamp |

**Exit:** `AT-WHL-01..03`, `AT-DRV-01..03`, `AT-FRC-01..03`, `AT-SUR-01..03`, `AT-STE-01..02`.

### M1.4 — HUD, camera, run state, verification suite

| Item | Spec |
|---|---|
| `hud.tscn` | Essential layout; safe area; slide-off tolerance; 48 dp |
| `trail_camera.gd` | 3-probe predictive, deadzones, obstruction |
| `run_manager.gd` | state machine, contact-impulse crash, respawn, scoring |
| test suite | A/B/C/D/E green |
| latency | boot probe, pop-window cue |

**Exit:** `AT-CAM-01..04`, `AT-RUN-01..05`, `AT-SCR-01`, `AT-LAT-01..02`, **`AT-PERF-WARM-START`** (v1.2); full suite green; 0 orphans; < 1.5 MB growth over 10 cycles; physics p95 ≤ 5.0 ms relative.

**Phase One sign-off unlocks Phase Two.** Not before the M0.4 gates are instrumented — instrumentation is an M1.1/M1.4 deliverable, not a launch-week scramble.

---

## Phase Two — Surfaces, trails, feedback

### M2.1 — Surface calibration and tire compounds
`tire_setup.tres`, compound multipliers, pressure modifiers, root-angle solver verified.
**Exit:** `AT-SUR-01..03`, `AT-FRC-01..03` on real trails.

### M2.2 — Spline generator and collision ribbon

| Item | Spec |
|---|---|
| `trail_spline.gd` | spacing, curvature clamp, terrain snap, checkpoints |
| ribbon cross-section | **design task first** — vertex layout, rut, berms, terrain blend |
| `whitebox_trail.tscn` | 2–3 min, 4 sections |
| **persistent trail interaction (v1.2, Directive 7)** | pooled decal system, mud-rut wear texture, chalk accumulation — `06_WORLD.md` §5 |

**Exit:** `AT-SPL-01..05`, **`AT-WORLD-DECAL-POOL`**, **`AT-WORLD-RUT-01..02`**, **`AT-WORLD-CHALK-01`**, **`AT-WORLD-MARKS-01`**. The cross-section diagram must exist and be reviewed before extrusion code is written; v1.0 left this undefined and it is the most likely source of an unrideable trail. The rut displacement cost (`AT-WORLD-RUT-02`) decides whether the baked-normal fallback ships.

### M2.3 — Obstacle spawner and vertical slice
Deterministic placement, clearances, apex exclusion, 4-section slice assembled. **Trial 1 (the FTUE trail, `13_FTUE.md`) is assembled here**, because onboarding needs a real trail, not a greybox.
**Exit:** `AT-SPL-01..03` on 20 seeds; a bot traverses the slice without dead-ends (`AT-SPL-04`); trial 1 beats match the §2 beat sheet.

### M2.4 — Rider IK, VFX, audio, haptics, accessibility, art standard
Procedural posture, substrate roost, four-layer engine audio with latency probe and the **sampled flagship exhaust (`08_FEEDBACK.md` §1.4)**, haptic bus, full accessibility pass (`03_CONTROLS.md` §6), and the **art standard (`12_ART_STANDARD.md`) applied to the whitebox trail** — LUT, per-pixel lighting, biome boards in place before Phase Three content.
**Exit:** `AT-HAP-01..03`, `AT-LAT-01..02`, **`AT-AUD-MIX-01`**, **`AT-ONB-POP-45S`**, **`AT-ONB-NO-TEXT`**, **`AT-ONB-CAMERA-01`**; accessibility checklist complete; Phase Two suite green.

**R10 must be decided by the end of M1 or the default is stylization downgrade** (`11_RISKS.md` §1.1). The art standard is written for the winning option, so M2.4 cannot be planned until that answer exists.

---

## Phase Three — Content and launch

### M3.1 — Three biomes, twelve trials
Pacific-Northwest wet roots, alpine granite, high-desert scree. Difficulty 0.20–0.95. Par times validated on 125/250/300.
**Blocking precondition (v1.2):** reference boards for all three biomes signed off per `12_ART_STANDARD.md` §3, and R10 decided. No biome art production starts without both.
**Exit:** all twelve clearable by a scripted bot; no collision holes; par times within ±10% of the bot's best; `AT-ART-VALUE-01`, `AT-ART-READ-01`, `AT-ART-MAT-01`, `AT-ART-LIGHT-01` green per biome.

### M3.2 — Android 16 KB, PAD, store bridges, iOS parity

**M0.3 result, 2026-12-12: FAIL.** The stock Godot 4.4.1-stable Android export templates are 4 KB aligned. Per `02_M0_GATE.md` M0.3, the 16 KB item of this milestone is rewritten as **rebuild the Godot export template with `-Wl,-z,max-page-size=16384`** and NDK r27+ (D-032), and that work moves into Phase Two.

- **Input:** `Godot_v4.4.1-stable_export_templates.tpz` from the official release, SHA-512 matching the release's `SHA512-SUMS.txt`.
- **Method:** `PT_LOAD` `p_align` read from the ELF program headers of every `.so` in `android_release.apk`, `android_debug.apk` and both `.aar` files of `android_source.zip`. `llvm-objdump` was not used.
- **Result:** 32 of 32 libraries have every `LOAD` segment at 2^12; none reaches 2^14.
- **GDExtension libraries:** none vendored (D1).

Output for the shipped ABI, release template:

```
LOW 2^12,2^12,2^12      android_release.apk!lib/arm64-v8a/libc++_shared.so
LOW 2^12,2^12,2^12,2^12 android_release.apk!lib/arm64-v8a/libgodot_android.so
```
Apply the M0.3 result. PAD packs declared in the console. RevenueCat + Play Games + Game Center wired. iOS single bundle.
**Exit:** alignment audit passes on the shipped `.so`; base AAB ≤ 200 MB; pack download and mount verified on internal track; four SKUs fulfil with idempotent transaction IDs; `AT-SAV-04..05`.

### M3.3 — Leaderboards, ghosts, garage, retention
Bracket submission, ghost recording and playback, garage UI, daily seeded trial, rival ghosts, and the **v1.2 clip export** (`07_PROGRESSION.md` §8: 15 s rolling buffer, local share sheet, burned-in overlay).
**Exit:** `AT-RET-01..03`, **`AT-SOC-CLIP-01..04`**; ghost ≤ 35 KB; bracket validation rejects an edited run.

### M3.4 — Device profiling, soft launch, compliance
Min-tier soak, closed testing ≥ 200 sessions, M0.4 gate measurement, store compliance checklist.
**Exit:** `09_QUALITY.md` §6 complete; M0.4 gates measured and reported; go/no-go decision recorded in `11_RISKS.md`.

---

## Dependency order — what actually blocks what

```
M0.1 ─┬─ M1.1 ─ M1.2 ─ M1.3 ─ M1.4 ─┬─ M2.1 ─ M2.2 ─ M2.3 ─ M2.4 ─┬─ M3.1 ─ M3.2 ─ M3.3 ─ M3.4
M0.2 ─┘                             │                              │
M0.3 ───────────────────────────────┴──────────────────────────────┘   (M0.3 feeds M3.2)
```

Hard rules:
- **M0.1 gates everything.** If the control variant changes, M1.2's input layer changes; the physics subsystems do not.
- **M1.2 before M1.3.** Drivetrain reads `WheelState.normal_load`, which does not exist until suspension does.
- **M1.4 before M2.x.** Without the golden-replay suite, Phase Two is unregression-testable.
- **M2.2 before M2.3.** Obstacles spawn on a spline.
- **M0.4 instrumentation ships in M1.4**, not M3.4. You cannot measure a retention gate you started instrumenting at launch.

---

## Sequencing principles for agents

1. **One milestone per branch.** No PR spans M1.2 and M1.3.
2. **Exit criteria before implementation.** If a milestone's test does not exist, write the test first; it is the specification.
3. **Tuning changes are their own PR.** Changing `tuning.json` values is a distinct commit from changing behavior, so a physics regression is attributable.
4. **Never re-baseline a golden replay in a feature PR.** Dedicated commit, reported delta, reviewer sign-off.
5. **Delete before adding.** If a milestone can be satisfied by removing a system, propose that.
6. **One milestone, one exit block (standing rule, v1.2.1).** A second `**Exit:**` line in the same milestone is a defect class, not a formatting slip: it means an edit added a stronger criterion and left the weaker one in place, so two reviewers can sign off against different contracts. `tools/audit_spec.py` counts `Exit:` lines per milestone and fails on more than one. When superseding an exit block, replace it — never append beneath it.
