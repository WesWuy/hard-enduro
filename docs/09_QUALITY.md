# 09 — Quality: Tests, Gates, CI

---

## 1. What the test suite is for

Three jobs, in priority order:

1. **Prove the physics is not broken.** NaN, tunnelling, instability, non-physical force.
2. **Prove behaviour did not regress.** A recorded input replay that ends where it used to end.
3. **Prove the game is still shippable.** Memory, frame time, orphan nodes.

v1.0's suite was job 1 and 3 only. Job 2 is the one that actually catches physics regressions, and it was missing.

---

## 2. Suites

| Suite | Location | Trigger | Gate |
|---|---|---|---|
| A — Unit & math | `tests/unit/` | every commit | 100% pass |
| B — Physics stability | `tests/physics/` | every PR | 100% pass, zero NaN, no tunnelling |
| C — Golden replay | `tests/replay/` | every PR | final position within ±0.03 m of baseline |
| D — Memory & orphans | `tests/perf/` | every PR | 0 orphans, < 1.5 MB growth |
| E — Perf regression | `tests/perf/` | PRs touching `src/`, nightly | ≤ +15% vs baseline |
| F — Device budgets | `tests/perf/test_mobile_budgets.gd` | device farm, nightly | Min-tier 60 FPS; cold start ≤ 3.5 s; warm start ≤ 1.5 s |

### Suite C — golden replay (new, highest value)

Record 60 s of player input against a fixed scene with a fixed seed, at a fixed physics rate, single-threaded. Store the input trace in `tests/replay/golden/`. The test re-simulates and asserts:

- final position within **±0.03 m**
- final speed within ±0.05 m/s
- total dabs, crashes, and checkpoint count exactly equal

**Tolerance, not bit-equality.** v1.0 claimed "bit-accurate physics across commits". Jolt's solver ordering varies with threading and float behaviour differs across CPU architectures, so bit-equality is not achievable and the claim would have been quietly abandoned. Bands are honest and still catch every real regression.

Re-record a golden trace only in a dedicated commit that reports the delta to the reviewer. A silent re-baseline is how a physics regression becomes permanent.

### Suite B — stability scenarios

| Scenario | Ticks | Assertion |
|---|---|---|
| Static sag | 150 @ 60 Hz | front 26% ± 2, rear 28% ± 2, `|v_y| < 0.02`, no roll drift |
| 45° slab + pop | 300 | `max_roll_torque` never exceeded, suspension clamps at 9000/9500, no tunnelling through 0.35 m risers |
| Wet root oblique 35° + rear lock | 240 | lateral μ scales to 0.38 ± 0.03, no NaN in `atan2` |
| 2.2 m drop + 89° roll | 180 | bump stop engages, `ACTIVE → CRASHED → ACTIVE`, respawn zeros both velocities |
| Airborne 1.5 s | 90 | `normal_load = 0`, no NaN, `is_grounded = false` throughout |
| Off-camber 22° park | 300 | `current_roll ≈ 0 ± 1°`, no low-side (AT-REF-01) |

---

## 3. Acceptance test catalogue

Every gate named `AT-*` in this doc set is an executable test. They are the contract; the prose is commentary.

| Prefix | Area | Count | Primary assertions |
|---|---|---|---|
| `AT-BAL-*` | balance loop | 4 | holds 42°; settles from 8°; clamp respected; under-gain falls |
| `AT-REF-*` | roll reference | 4 | 22° sidehill reads 0°; 24° cross-slope stable; degenerate pitch finite; flat 42° no crash |
| `AT-SUS-*` | suspension | 4 | sag 26/28 ± 2; 2.2 m drop ≤ 10 g; no tunnel; airborne clean |
| `AT-WHL-*` | wheelie / pop | 5 | front axle ≥ 0.62 m in 0.6 s on dirt and granite; below-window pop lifts nothing; corrected-band lift; inert-couple proof |
| `AT-DRV-*` | drivetrain | 3 | scree loses ≥ 70%; pivot 45° in 1.5 s; no stall in Essential |
| `AT-FRC-*` | friction budget | 3 | combined ≤ budget × 1.001; granite straight-line at limit; scree recoverable |
| `AT-PHB-*` | friction seam | 1 | radicand never negative, including `f_long = B` and `B = 0` |
| `AT-SUR-*` | surfaces | 3 | scree decay; wet-root 0.35 μ_lat; gummy +14% |
| `AT-STE-*` | steering | 2 | yaw rate within 15%; 10 m switchback clean |
| `AT-RWT-*` | rider weight | 3 | fork compresses, CoM untouched; recentre 0.4 s; dab once |
| `AT-TRQ-*` | torque budget | 2 | envelope `d ≤ 1.0`; no channel exceeds its clamp |
| `AT-CAM-*` | camera | 4 | no horizon roll; FOV/zoom; no terrain clip; 4:3 framing |
| `AT-SPL-*` | splines / spawner | 5 | deterministic; clearances; **every obstacle has a shape and layer 2**; no dead-end; no facet catch |
| `AT-WORLD-*` | persistent trail | 5 | pooled decals; rut depth; rut cost; chalk cap; clean roll emits nothing |
| `AT-RUN-*` | run state | 5 | single transition; ≤ 2 s respawn; impact thresholds; tilt thresholds; velocities zeroed |
| `AT-SCR-*` | scoring | 1 | formula matches reference over 100 tuples |
| `AT-SAV-*` | saves | 5 | atomic; migration; defensive parse; free re-equip; cloud restore |
| `AT-PRG-*` | progression | 2 | modifier chain resolves; no `SET` operator |
| `AT-RET-*` | retention | 3 | daily seed stable; ghost ≤ 35 KB; bracket validation rejects edits |
| `AT-ONB-*` | FTUE | 5 | first POP ≤ 45 s; ≤ 12 words; ≤ 2 s respawn; camera ramp; 1–3 gradient |
| `AT-ART-*` | art standard | 6 | one LUT; value separation; 24 px at 40 m; post budget; no baked light; material ranges |
| `AT-HAP-*` | haptics | 3 | ≥ 3 pulses; rate limit; off means off |
| `AT-AUD-*` | audio | 3 | bog survives a phone speaker; loudness target; licence covers UGC |
| `AT-LAT-*` | latency | 2 | touch→visual ≤ 50 ms; audio probe recorded and fallback cue armed |
| `AT-SOC-*` | clip export | 4 | zero alloc in capture; ≤ +5% frame; duration band; overlay clears the sightline |
| `AT-PERF-*` | performance | 5 | cold start ≤ 3.5 s; warm start ≤ 1.5 s; step ≤ 5.0 ms p95; ≤ +15% regression; 0 orphans |
| `AT-BIZ-*` | business/legal | 2 | trademark filed before listing assets; exactly 4 SKUs, no ad SDK |
| **Total** | | **94** | |

**Count integrity (v1.2.1, Directive 15).** This table is machine-reconciled against the ids actually written in the chapters by `tools/audit_spec.py --gates`, which fails on any prefix whose declared count differs from its written count. The v1.1 table claimed 62 gates and wrote 57; the v1.2 additions were 31, not 34. The corrected census is recorded in `14_CHANGELOG_v1.2.md` §9.2.

### 3.1 Gates added at v1.2

Each carries its tier and its measurement method, because a gate without a measurement is a wish.

| ID | Directive | Area | Tier | Measurement method |
|---|---|---|---|---|
| `AT-PHB-FRIC-EDGE` | 3 | friction seam | unit + physics | Instrument step 5 over a 60 s replay; assert on the raw radicand `B² − f_long²`, including `f_long = B` and `B = 0` |
| `AT-TRQ-ENV-01` | 5 | torque arbitration | unit | Pure-function test: synthetic stacked demands, assert `d ≤ 1.0` and roll preserved to ±1% |
| `AT-TRQ-ENV-02` | 5 | torque arbitration | physics | Pop + 2.2 m drop + full lean stacked; no channel exceeds its clamp |
| `AT-WHL-04` | 1 | pop lift | physics | Lift ≤ 0.45 s on `PACKED_DIRT`; overshoot past `θ_lift` ≤ 3° |
| `AT-WHL-05` | 1 | pop lift | physics | At 900 Nm couple, front axle never exceeds 0.05 m rise — proves the derivation is live |
| `AT-WORLD-DECAL-POOL` | 7 | decals | perf | Instrument the pool over 60 s; zero allocations after load; eviction is oldest-first |
| `AT-WORLD-RUT-01` | 7 | rut carving | physics | 4 laps of sustained slip → `rut_depth_at ≥ 0.04 m`; lap 5 ≤ 0.05 m |
| `AT-WORLD-RUT-02` | 7 | rut carving | perf | Vertex displacement ≤ 0.3 ms on Min-tier over the whitebox trail |
| `AT-WORLD-CHALK-01` | 7 | chalk | physics | Edge opacity saturates at 0.60 ± 0.02 after 10 laps |
| `AT-WORLD-MARKS-01` | 7 | decals | physics | Clean 20 s roll at constant speed emits zero decals |
| `AT-ONB-POP-45S` | 8 | FTUE | biometric/analytics | ≥ 80% of n ≥ 20 first-session testers pop at `t ≤ 45 s`, from analytics, not a scripted run |
| `AT-ONB-NO-TEXT` | 8 | FTUE | static | Scan the tutorial string table: every string ≤ 12 words; zero modal screens |
| `AT-ONB-RESPAWN-2S` | 8 | FTUE | device | Crash → control returned ≤ 2.0 s on Min-tier |
| `AT-ONB-CAMERA-01` | 8 | FTUE | unit | Chase framing by `t = 12 s`; no roll 8–12 s; no look-ahead before 12 s |
| `AT-ONB-GRADIENT-01` | 8 | FTUE | biometric | Trial 1–3 first-session clear rates within 10 points of 80 / 55 / 30% |
| `AT-ART-LUT-01` | 6 | art | static | Scan for a second tonemapper or LUT assignment → build error |
| `AT-ART-VALUE-01` | 6 | art | render | Greyscale capture per biome; ≥ 0.25 value separation over ≥ 90% of sampled frames |
| `AT-ART-READ-01` | 6 | art | render | Interactive object ≥ 24 px at 40 m, 720p, per biome |
| `AT-ART-POST-01` | 6 | art | static | ≤ 3 full-screen post passes; forbidden effects absent from all `Environment` resources |
| `AT-ART-LIGHT-01` | 6 | art | render | Sun to 0 → static geometry falls to ambient only (no baked-in lighting) |
| `AT-ART-MAT-01` | 6 | art | static | Albedo 0.02–0.85; metallic 0 or 1; roughness variation on surfaces > 2 m² |
| `AT-SOC-CLIP-01` | 10 | clip export | perf | Zero allocations during a 60 s capture |
| `AT-SOC-CLIP-02` | 10 | clip export | perf | Capture ≤ +5% frame-time on Min-tier over 30 captures |
| `AT-SOC-CLIP-03` | 10 | clip export | device | 14.0–15.0 s on Target, 7.0–8.0 s on Min; truncate, never pad |
| `AT-SOC-CLIP-04` | 10 | clip export | render | Overlay never intersects the centre sightline corridor |
| `AT-AUD-SPK-01` | 9 | audio | biometric | Blind A/B of a near-stall on a Min-tier speaker, ≥ 8/10 correct, 3 listeners |
| `AT-AUD-MIX-01` | 9 | audio | measurement | Integrated loudness ±1 LU of target; true peak ≤ −1 dBTP |
| `AT-AUD-LIC-01` | 9 | audio | static | Every asset has a licence record covering derived UGC/marketing video |
| `AT-BIZ-TM-01` | 11 | business | process | Trademark clearance filed before store listing assets are commissioned |
| `AT-BIZ-IAP-01` | 11 | business | static | Exactly 4 SKUs; no rewarded-video SDK in the build manifest |
| **`AT-PERF-WARM-START`** | 13 | performance | device | **Resume from background to last checkpoint ≤ 1.5 s on Min-tier**, measured cold-boot-excluded, as a gate separate from cold start |

### 3.2 Backfilled at v1.2.1 — claimed but never written

**FLAGGED, per Directive 15(c).** Six gates were declared by the v1.1/v1.2 prefix table but had no id anywhere in the set. Four of them were already referenced by milestone exit criteria (`AT-LAT-01..02` appears in M1.4), so this is a real gap, not a counting slip: a reviewer following M1.4 would have looked for a test that did not exist.

| ID | Area | Tier | Measurement method | Origin |
|---|---|---|---|---|
| `AT-LAT-02` | latency | device | Boot-time audio-latency probe runs and records a per-device value; if measured latency > 60 ms the pop-window visual cue is forced on. Assert both branches. | v1.1 claim, never written |
| `AT-PRG-01` | progression | unit | Modifier chain resolves in declared order; only `MULTIPLY` and `ADD` operators exist; any `SET`-style absolute replacement fails the test | v1.1 claim, never written |
| `AT-PERF-01` | performance | device | Cold start from process launch to playable ≤ 3.5 s on Min-tier | v1.1 claim, never written |
| `AT-PERF-02` | performance | perf | 95th-percentile physics step ≤ 5.0 ms on Min-tier | v1.1 claim, never written |
| `AT-PERF-03` | performance | perf | No physics-step regression > +15% vs `baseline_metrics.json` | v1.1 claim, never written |
| `AT-PERF-04` | performance | perf | `OBJECT_ORPHAN_NODE_COUNT == 0` and static memory growth < 1.5 MB over 10 trial lifecycles | v1.2 count bump, never written |

**Which gate was a counting slip and which was a real omission.** `AT-PERF-04` is the only one that came from the v1.2 decision to raise the `AT-PERF-*` declared count from 3 to 5 (warm start + the orphan gate that was already enforced in CI but never given an id). The other five were v1.1 claims with no implementation behind them. All six are now written; none changes a threshold.

### 3.3 Standing reconciliation rule

The declared counts in §3, the additions in §3.1, and the backfills in §3.2 must equal the ids actually written in the chapters. `tools/audit_spec.py --gates` performs this check and is a required closing step of every revision pass (v1.2.1, Directive 18). A changelog may not claim a count its own table contradicts.

**Rule: a PR that adds a mechanic without adding an `AT-*` gate is incomplete.** Reviewers reject on that basis alone.

---

## 4. Static checks (Stage 1)

| Check | Tool | Failure |
|---|---|---|
| Parse | `godot --headless --check-only` | hard fail |
| Lint | `gdlint` | hard fail on errors, warn on style |
| No `center_of_mass` writes outside `_ready()` | grep | hard fail |
| No numeric literal matching a `tuning.json` parameter name (integer subscript indices such as `a[3]` and size/arity checks such as `size() != 3`, `len(a) == 4` are excluded) | `tools/lint_constants.py` | warning; 3 warnings in one diff = fail |
| Numeric parameter not present in `_parameter_registry` | `tools/lint_constants.py` | hard fail — **all vintages, no carve-out since v1.3.0** |
| Derived annotation drift > 1% | `tools/derive_tuning.py --check` | hard fail |
| Gate census / exit blocks / parameter sweep | `tools/audit_spec.py` | hard fail |
| Tool inventory completeness | `tools/audit_spec.py` + the table below | hard fail |
| No `input.py`-style module shadowing | grep | hard fail |
| Hand-edited `.tres` | regenerate + `git diff --exit-code` | hard fail |
| Generated docs tables stale | regenerate + `git diff --exit-code` | hard fail |

The last two are what make "single source of truth" enforceable rather than aspirational. Without them, an agent will edit the `.tres` because it is closer to hand.

### 4.1 Tool inventory (standing check, v1.3.0)

Every `tools/*.py` referenced by a rule in this doc set must exist and run. A rule that points at a script which cannot execute is a dead rule.

| Tool | Status | Enforces | Invocation |
|---|---|---|---|
| `lint_constants.py` | **EXISTS** | constant literals + registry completeness | `--check`, `--selftest` |
| `derive_tuning.py` | **EXISTS** | derived-annotation arithmetic, ≤ 1% drift | `--check` |
| `economy_sim.py` | **EXISTS** | progression targets — report only, always exit 0 | `--check` |
| `audit_spec.py` | **EXISTS** | gate census, exit blocks, parameter sweep | `--gates`, `--write`, `--summary`, `--selftest` |
| `build_docs.py` | **EXISTS** | DOCX artifact freshness | `--check` |
| `gen_tres.py` | **MISSING → blocker 7** | `.tres` generation and `--check` | scheduled by M1.1 |

`gen_tres.py` is the only missing tool. It is a M1.1 deliverable because its output (`resources/*.tres`) belongs to the game repository, which does not exist yet at freeze. It is tracked as blocker 7 in `00_HANDOVER.md` §5 with an owner and a deadline, not left as a dangling reference.

---

## 5. CI pipeline

### 5.1 Stages

```
[push / PR]
   ↓
S1 Static analysis & lint                       ubuntu, godot 4.4 container
     ├── gdlint + --check-only
     ├── lint_constants.py --check          (literals + registry completeness)
     ├── derive_tuning.py --check           (derived arithmetic, <=1% drift)
     └── build_docs.py --check + audit_spec.py (census, exit blocks, sweep)
   ↓
S2 Verification suite
     ├── unit + physics (GUT headless)
     ├── golden replay (single-threaded, tolerance bands)
     └── memory & orphan gate
   ↓
S3 Perf regression (PRs touching src/, nightly)
   ↓  (main / tags v* only)
S4 Build
     ├── Android AAB        — ubuntu + godot 4.4 container
     └── iOS Xcode project  — ubuntu + godot 4.4 container
   ↓  (tag v* + manual approval)
S5 Archive, sign, upload
     ├── Android → Play internal track (Fastlane)
     └── iOS → TestFlight           — macOS 14 runner, Xcode, ASC API key
```

**v1.0 defect closed:** v1.0 exported the iOS Xcode project and then "uploaded to TestFlight" from the same `ubuntu-latest` container. You cannot archive, sign, or upload an iOS build on Linux. S5 must run on macOS.

### 5.2 Perf gating — relative on CI, absolute on device

| Metric | CI | Device farm |
|---|---|---|
| Physics step | ≤ +15% vs `baseline_metrics.json` | ≤ 5.0 ms p95 on Min-tier |
| Frame time | not measurable headless | ≥ 58 FPS p95 |
| Draw calls | **removed from CI** | ≤ 350, Min-tier, real scene |
| Active collision pairs | ≤ baseline +15% | — |

**Why draw calls left CI:** a `--headless` run has no renderer, so v1.0's "≤ 350 draw calls" gate was unmeasurable in the job that enforced it. It was decorative. Rendering metrics move to the device farm where they are real.

**Why absolute times left CI:** a GitHub x86 runner's millisecond has no relationship to a Snapdragon 7 Gen 1's millisecond. Comparing them produces a gate that is either trivially passable or constantly red. Relative regression on CI catches *your* regressions; absolute budgets on real hardware catch *the game's* problems. Use each for its own job.

### 5.3 Determinism

- `physics/3d/run_on_separate_thread = false`
- Jolt worker threads `1`
- Fixed seeds (`1337`) for every spawner and test scene
- Recorded-input replays, not recorded transforms
- Tolerance bands, never equality

### 5.4 Secrets

- Signing material via encrypted secrets only.
- Decode to the runner workspace with `umask 077`, `rm` in an `always()` cleanup step.
- Never `echo` a secret into a file that is uploaded as an artifact.
- Pin `actions/*` by SHA and container images by digest.
- App Store Connect API key, not an Apple ID password + 2FA.

---

## 6. Release checklist (M3.4)

- [ ] All `AT-*` gates green on the release branch
- [ ] Device farm: Min-tier 60 FPS, ≤ 5.0 ms physics p95, 20-minute thermal soak clean
- [ ] 16 KB ELF alignment confirmed on the shipped binary (M0.3 result honoured)
- [ ] Cold start ≤ 3.5 s on Min-tier
- [ ] Warm start (resume to last checkpoint) ≤ 1.5 s on Min-tier
- [ ] Art standard gates green: LUT single-assignment, post budget, readability at 40 m/720p
- [ ] FTUE gates green: first POP ≤ 45 s, ≤ 12-word screens, respawn ≤ 2 s
- [ ] Trademark clearance filed before listing assets (blocking)
- [ ] Android: targetSdk 35, AAB base ≤ 200 MB, PAD packs declared in console
- [ ] iOS: single bundle, `NSMotionUsageDescription`, privacy manifest, ATT flow
- [ ] Restore Purchases verified on a clean install
- [ ] Cloud save restore verified on a second device
- [ ] Crash-free sessions ≥ 99.0% over 50 closed-test sessions
- [ ] M0.4 gates instrumented and reporting
- [ ] Pre-launch report: zero crashes, zero ANRs
