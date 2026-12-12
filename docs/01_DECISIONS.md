# 01 — Binding Engineering Decisions

Nine decisions, **D1–D9**. Each one resolves an ambiguity that would otherwise let an agent choose wrongly. **These override any conflicting text in this doc set or in the v1.0 GDD.** If you find a conflict, this page wins and the conflicting text is a bug to be reported.

---

## D1 — Engine pin

**Decision:** Godot **4.4.x-stable**, exact patch pinned in `project.godot` and in CI.

**Consequence:** Jolt Physics is built into the engine (Project Settings → Physics → 3D → Physics Engine = `Jolt Physics`). Do **not** install or vendor the `godot-jolt` GDExtension. Any instruction to do so is v1.0 residue.

**Why not "4.3+":** "4.3+" is not a version. On 4.3 Jolt is a GDExtension, which changes the Android export path, the 16 KB alignment audit, and the AAR packaging. That is a different project.

**Upgrade policy:** one minor version per phase boundary maximum. Re-baseline `tests/perf/baseline_metrics.json` after any engine minor bump; physics behaviour is not stable across minors.

---

## D2 — Physics tick: 60 Hz baseline, CCD on

| Setting | Value |
|---|---|
| `physics/common/physics_ticks_per_second` | `60` |
| `physics/3d/run_on_separate_thread` | `false` |
| Jolt worker threads | `1` |
| `BikeRoot.continuous_cd` | `true` |
| `physics/common/physics_jitter_fix` | `0.5` |

**120 Hz is a contingency, not a baseline.** It may only be adopted if M0.3 measures ≤ 5.0 ms 95th-percentile physics step at 60 Hz *and* the 120 Hz variant measures ≤ 5.0 ms on the min-spec device with CCD disabled. Record the measurement in `06_WORLD.md` §3 before changing anything.

**Rationale:** v1.0 demanded 120 Hz for contact stability while also clamping suspension forces to hide impulse spikes. 60 Hz + CCD + correct bump-stop tuning solves the actual problem (tunnelling) at half the CPU cost. On a mid-tier Android SoC, 120 Hz physics is a battery and thermal decision, not a free one.

**Tick budget:** 95th-percentile physics step ≤ **5.0 ms** at 60 Hz (30% of the 16.67 ms tick). Gate is relative on CI and absolute on device farm — see `09_QUALITY.md`.

---

## D3 — Renderer

**Decision:** Godot **Mobile** renderer (Vulkan). No Forward+, no Compatibility/GL fallback in v1.

| Constraint | Value |
|---|---|
| Renderer | Mobile (Vulkan) |
| SDFGI | Forbidden |
| Volumetric fog | Forbidden |
| Lighting | Baked lightmaps; per-pixel forward lighting on the Mobile renderer; one directional light with shadows. **Vertex lighting is not authorized** (removed at v1.2, Directive 6g). |
| Real-time GI | Approximate only (no GI probes) |
| Max dynamic lights per object | 4 |
| Screen-space effects | SSAO on High tier only |

**v1.0 said "Forward+ / Mobile renderer parity". That is not a decision, and an agent implementing it will produce something neither fast nor pretty.**

**Risk accepted:** Mobile renderer requires Vulkan. This excludes GL-only Android devices older than the min-spec floor (SD695 / Adreno 619 and up support Vulkan 1.1). The device matrix below is therefore a hard sales floor, not a soft target. Revisit only if store telemetry shows > 8% of installs are on non-Vulkan hardware.

---

## D4 — Device tier matrix

First-class table, not a CI footnote. Every performance number in this doc is stated against a tier.

| Tier | Reference devices | SoC floor | RAM | Resolution scale | Target | Physics tier |
|---|---|---|---|---|---|---|
| **Min** | Redmi Note 12, Galaxy A54, iPhone 11, iPad 9th gen | SD 695 / Apple A13 | 4 GB | 0.85 | 60 FPS, quality `Low` | 60 Hz, no SSAO, reduced VFX |
| **Target** | Pixel 7a, Galaxy S23, iPhone 13, iPad Air M1 | SD 7 Gen 1 / Apple A15 | 6 GB | 1.00 | 60 FPS, quality `Medium` | 60 Hz, full VFX |
| **High** | 2024+ flagships | SD 8 Gen 2 / Apple A17 | 8 GB | 1.00 | 60 FPS, quality `High` | 60 Hz, SSAO, max particles |

Rules:
- **Min tier is the gate for every acceptance test.** If it runs on Target but not Min, it does not ship.
- Quality tier auto-selects at first run from `OS.get_processor_name()` + `OS.get_memory_info()`, then is user-overridable.
- Adaptive render scale: step down 1.00 → 0.85 → 0.70 on two consecutive 30-second windows with > 15% frame-time overrun. Never step back up within a session.
- iPad is Min-tier-equivalent for touch-reach purposes (see `03_CONTROLS.md` §6), High-tier for GPU.

### D4.1 Sales floor — a decision, in decision format

**Two floors ship in v1.2, and both are deliberate.** They are stated together because they are the same kind of choice: a capability floor that trades install base for a tractable engineering target.

| Floor | Excludes | Rationale | Revisit trigger |
|---|---|---|---|
| **Vulkan** (D3) | Pre-SD695 GL-only Android; devices without Vulkan 1.1 | Mobile renderer is the only renderer we will maintain. A GL fallback doubles the shader and testing surface for hardware that cannot hold 60 FPS on this content anyway. | > 8% of installs on non-Vulkan hardware |
| **iOS 17** | iPhone 8/X and older; anything not upgradeable to iOS 17 | iOS 17 is the minimum that gives a consistent Metal feature set, `NSMotionUsageDescription` behaviour we have tested, CoreHaptics with amplitude control, and a stable `UIScene` lifecycle under the current Xcode. Supporting iOS 15/16 means maintaining two motion-permission paths and two haptics fallbacks for a segment that is already below the Min-tier SoC floor. | Play/App Store telemetry shows > 8% of iOS revenue on iOS 16 or below |

**Symmetry is the point.** The Vulkan call was made because maintaining a second renderer is not affordable; the iOS 17 call is made because maintaining a second permission-and-haptics path is not affordable. Both accept a smaller install base in exchange for one code path. Neither is revisited on sentiment — only on the stated trigger, measured.

**Recorded consequence:** the iOS 17 floor sits *above* the A13/iOS-17 hardware line, so the iOS Min tier is effectively iPhone 11 (A13, iOS 17-capable). The device matrix row is correct as written; this note exists so nobody later "discovers" that an iPhone 8 is out of scope and treats it as a regression.

---

## D5 — iOS delivery: single bundle, no ODR

**Decision:** iOS and iPadOS ship **one bundle**. On-Demand Resources are dropped.

**Delete from all prior text:** `request_odr_tag`, `_request_ios_odr_pack`, the iOS ODR column in the asset-pack table, and every "mapped to iOS ODR" phrase.

**Rationale:** ODR needs Xcode asset-tag configuration at archive time plus a native plugin that v1.0 invented. It is a multi-week native task with a small payoff. Android keeps Play Asset Delivery (install-time base + fast-follow + on-demand); iOS ships everything in the main bundle and manages size by using ASTC textures and trimming the audio stems.

**Consequence:** iOS `.ipa` must be re-audited against the App Store size ceiling at M3.4. If it overshoots, the answer is texture compression, not ODR.

---

## D6 — Centre of mass **is** the body origin

**Decision:** `BikeRoot.center_of_mass = Vector3.ZERO` and `center_of_mass_mode = CENTER_OF_MASS_MODE_CUSTOM`. The node origin **is** the centre of mass. All chassis geometry, wheel probes, and rider offsets are authored relative to it.

**Why this matters:** v1.0 applied forces at `contact_point - bike_body.global_position`, which is an offset from the *origin*, while the CoM sat 0.55 m above it. Every suspension and lateral force had a moment arm wrong by 0.55 m — roughly 30% error on wheelie, stoppie and preload response. Worse, the error is smooth, so it presents as "needs tuning" and gets masked by gain tweaking instead of being fixed.

**Contract:**
- `center_of_mass` is written exactly once, in `_ready()`, and never again.
- Geometry authored in the editor places the rear axle at `y = -0.55` relative to the body origin.
- **All** force application uses the helper `com_relative(point) -> Vector3`. No raw subtraction against `global_position` anywhere.
- `tests/unit/test_force_offset_frame.gd` empirically pins the engine's offset convention on the pinned version and fails if it changes. Do not rely on the documentation's wording; rely on the test.

---

## D7 — Backend: buy, do not build

| Need | Decision |
|---|---|
| IAP validation + entitlements | **RevenueCat** (server-side Play Developer API / App Store Server API, idempotent transaction IDs, offline-cached entitlements) |
| Leaderboards | **Google Play Games Services v2** (Android) + **Game Center** (iOS) |
| Cloud saves | Play Games Saved Games + iCloud Keychain. Credits, entitlements, owned parts. |
| Custom leaderboard server | **Out of scope. Removed.** |

`src/network/leaderboard_service.gd` is deleted from the architecture. `ProgressionManager.process_iap_fulfillment()` becomes a thin RevenueCat callback shim (`07_PROGRESSION.md` §3).

**Rationale:** a solo/small team cannot build and operate receipt validation, anti-cheat, and leaderboard moderation. RevenueCat is free under the relevant revenue threshold and solves integrity in days. v1.0's hand-rolled `process_iap_fulfillment` validated nothing.

**Non-negotiable:** entitlements are authoritative **server-side**. The local save is a cache. A user who reinstalls, upgrades devices, or wipes the app gets their purchases back, or the store rating is decided for you.

---

## D8 — Constant precedence chain

Every physics and economy parameter exists in exactly one authority, resolved in this order:

```
config/tuning.json                 <- generated: resources/*.tres     (baseline: 300cc flagship)
        ↓
BikeSpecResource                    (per displacement class: mass, torque, flywheel, inertia)
        ↓
UpgradePartResource.modifiers       (multiply/add ONLY; never absolute replacement)
        ↓
debug overlay                       (dev builds only; never shipped)
```

**Rules:**
- Part upgrades are **modifiers**, not values. `clutch_pop_impulse_torque_final = 580.0 × Π(part_multipliers)`. v1.0 mixed both models and produced three different values for the same parameter.
- `clutch_pop_min_rpm` is **5500.0** globally. The "4600" in v1.0 §17 is an upgrade multiplier result, not a competing default. That value is deleted.
- Numeric literals in prose are non-normative illustrations. `tuning.json` is normative.
- **CI lint:** any numeric literal in `src/**/*.gd` whose value matches a named parameter in `tuning.json` produces a warning; three warnings in one PR is a failure. See `09_QUALITY.md` §4.

---

## D9 — Analog vs digital input separation

v1.0 mixed the two: it declared `throttle`, `front_brake`, `rear_brake` as Input Map actions, then read them with `Input.get_action_strength()`, which cannot produce an analog touch value.

**Decision:**

| Kind | Transport |
|---|---|
| Digital actions (8) | Godot Input Map: `lean_left`, `lean_right`, `weight_shift_toggle`, `clutch_pop`, `foot_dab`, `brake_toggle`, `camera_recenter`, `pause` |
| Analog values | Properties written by `hud.gd` touch handlers (or gamepad axes), read by `BikePhysicsPipeline`: `raw_throttle`, `brake_input`, `weight_input: Vector2`, `target_roll`, `touch_drag_x` |

**Rule:** `Input.get_action_strength()` is used for digital actions only. Analog magnitude never travels through the Input Map. Keyboard bindings write the same analog properties as step values so editor testing works without hardware.
