# 05 — Physics

This chapter is the build contract for the bike. It replaces v1.0 §6–§12 and §14.

**No GDScript appears here, by design.** Mechanisms are specified as ordering, state contracts, and formulas. Implementation lives in `src/bike/`. Numbers live in `config/tuning.json`; tables in this chapter are generated from it.

---

## 1. What this chapter owns

| Concern | Owner |
|---|---|
| Tick ordering and data flow between subsystems | `BikePhysicsPipeline` (§2) |
| Balance torque budget, gain derivation, presets | §3 |
| Roll reference frame | §4 |
| Force application and frame conventions | §5 |
| Actuator torque budget and roll/pitch/yaw arbitration | §5.2 |
| Steering / yaw coupling | §6 |
| Engine, gearbox, clutch, brakes (crank-side torque model) | §7 |
| Rider weight and dab | §8 |
| Spring-damper, bump stop, contact probes | §9 |
| Surface grip lookup and slip decay | §10 |
| Lateral force and the combined friction budget | §11 |
| Parameter values | `config/tuning.json` §12 summary |

---

## 2. The per-tick pipeline — the architecture fix

**v1.0 defect:** five subsystems each claimed `_physics_process`, the required order was left to scene-tree node order, and `step_suspension()` / `step_drivetrain()` were never called by anything at all. The subsystem code in v1.0 was unreachable.

### 2.1 Rule

Exactly one node — `BikePhysicsPipeline` — owns `_physics_process` for the bike. It calls the subsystems in a fixed order. Subsystems are **pure step functions**:

```
fn step_<system>(delta, <inputs from WheelState>) -> <updated WheelState / force output>
```

They do not read the physics body, do not call `apply_force`, and do not own timers. They return data. The pipeline applies forces.

**Consequence:** every subsystem is unit-testable with no scene, no physics server, and no hardware. That is what makes the acceptance gates in `09_QUALITY.md` executable.

### 2.2 Order (fixed; do not reorder)

| # | Step | Consumes | Produces |
|---|---|---|---|
| 1 | `read_inputs` | input provider | `target_roll`, `raw_throttle`, `brake_input`, `weight_input`, `clutch_pop_pressed`, `dab_pressed` |
| 2 | `step_suspension` ×2 (front, rear) | body transform, probes | `WheelState` per wheel **and** applies normal force |
| 3 | `step_controller` | `target_roll`, `weight_input`, `dab_pressed`, `WheelState.rear.contact_normal`, body angular velocity | `roll_torque`, `pitch_torque`, `WheelState.front.steer_angle` |
| 4 | `step_drivetrain` | `raw_throttle`, `brake_input`, `clutch_pop_pressed`, gear, `WheelState.rear.normal_load`, surface μ_long | `longitudinal_force`, `engine_rpm`, `wheel_omega`, `clutch_pop_active` |
| 5 | `step_lateral` | slip angle per wheel, `WheelState.normal_load`, surface μ_lat, `longitudinal_force` | `lateral_force` per wheel (budget-clamped) |
| 6 | `apply_forces` | all of the above | one `apply_force` / `apply_torque` batch |
| 7 | `publish` | final state | telemetry for camera, HUD, audio, haptics, run manager |

**Note on ordering semantics:** all forces applied during one tick are integrated together at tick end, so steps 2–6 are an *ordering of data dependencies*, not an ordering of impulses. Suspension may apply its force in step 2; the controller in step 3 still sees the resulting `normal_load`. What must never happen is step 5 reading a `longitudinal_force` that step 4 has not yet produced.

**Input contract (v1.3.3, D-024).** Step 1 produces exactly six typed values. Nothing downstream reads a device.

| Input | Type | Meaning |
|---|---|---|
| `target_roll` | float (rad) | lean demand |
| `raw_throttle` | float [0,1] | unshaped throttle |
| `brake_input` | Vector2 [0,1] | (front, rear). A merged brake is split by `front_brake_bias = 0.65` in the input provider |
| `weight_input` | Vector2 [-1,1] | (lateral, fore/aft) |
| `clutch_pop_pressed` | bool, held level | true while the clutch is held in; the release is the pop |
| `dab_pressed` | bool | foot dab requested (manual or automatic, `03_CONTROLS.md` §2) |

### 2.3 `WheelState` — the only data contract between subsystems

| Field | Type | Meaning |
|---|---|---|
| `is_grounded` | bool | probe found contact |
| `contact_point` | Vector3 (world) | contact patch |
| `contact_normal` | Vector3 (world, unit) | terrain normal at the patch |
| `normal_load` | float (N) | total suspension force, clamped |
| `compression_ratio` | float [0,1] | stroke fraction |
| `slip_ratio` | float [0,4] | longitudinal slip |
| `slip_angle` | float (rad) | lateral slip, measured against the steered wheel heading |
| `steer_angle` | float (rad) | front wheel steering angle (§6); always 0 on the rear |
| `longitudinal_force` | float (N, signed) | allocated drive/brake force this tick |
| `effective_mu_long` | float | post-slip-decay, post-compound μ |
| `effective_mu_lat` | float | post-slip-decay, post-angle-penalty μ |
| `wheel_omega` | float (rad/s) | wheel spin rate |

Rider inputs are not `WheelState` fields; they are the six values of §2.2. Any subsystem needing data not on this list is a contract change and requires a doc update. Do not reach into another subsystem's internals.

---

## 3. Balance: derive the torque budget **before** the gains

### 3.1 The v1.0 error

A motorcycle is an inverted pendulum. Roll away from vertical and the centre of mass drops, so gravity *increases* the lean. The destabilising roll stiffness is:

```
G = m · g · h        = 180 kg · 9.81 · 0.55 m = 971.2 Nm/rad
```

Any proportional controller with `Kp < G` is unstable: the closed-loop stiffness `(Kp − G)` is negative. v1.0 used `lean_sensitivity = 250.0 Nm/rad`, which is **3.9× below neutral stability**. Its `max_roll_torque = 320 Nm` also saturates at `asin(320/971) = 18.4°` of lean, less than half the 42° the design called for.

**Conclusion: the v1.0 balance loop could not hold the bike upright at any angle.** It is not a tuning problem; the sign of the closed-loop stiffness is wrong. Every gain in v1.0 was derived against an inertia (`14.5 kg·m²`) that was itself impossible for a 180 kg body whose CoM sits 0.55 m above the contact patch.

### 3.2 Derivation

Closed loop about the contact line, with the controller torque applied at the CoM:

```
I_c · θ̈  =  Kp·(θ_target − θ) − Kd·θ̇  +  G·sin θ  +  τ_ff
τ_ff     =  −G·sin θ_target
```

**Sign (v1.3.3, D-021).** The gravity term is `+ G·sin θ`: it is positive feedback, pushing the bike further from upright.

**PD alone is biased.** Without `τ_ff` the small-angle steady state is `θ_ss = Kp/(Kp − G) · θ_target`. For `assist`, `1600 / (1600 − 971.2) = 1600/628.8 = 2.545 ×` the commanded lean (derived), so AT-BAL-01 (`|θ − θ_target| < 3°` at 42°) cannot pass on PD alone.

**Feed-forward.** The controller adds `τ_ff`, so the net torque at `θ = θ_target` with `θ̇ = 0` is zero:

```
I_c·θ̈ = τ_ff + G·sin θ_target = −G·sin θ_target + G·sin θ_target = 0
```

`τ_ff` is part of the roll channel and is clamped with it (§5.2). The invariant `Kp > G = 971.2` is unchanged. Linearised about `θ_target` the stiffness is `Kp − G·cos θ_target`, so the local threshold relaxes to about 721.7 Nm/rad at 42°; the conservative invariant is retained.

Upright, small-angle, `sin θ ≈ θ` (`τ_ff = 0`):

```
I_c·θ̈ + Kd·θ̇ + (Kp − G)·θ = Kp·θ_target

I_c = I_com,roll + m·h²  = 26.0 + 180·0.55² = 80.45 kg·m²
```

**Mass is not duplicated (v1.3.0, C10 closed).** `chassis.total_mass_kg` is the single operative authority for `m`. `balance_derivation` carried its own `total_mass_kg` copy until v1.3.0; that key is deleted and every formula above references `chassis.total_mass_kg` directly. `tools/derive_tuning.py` evaluates those formulas on every pass, so a divergence between the stated and computed value now fails CI instead of being caught by hand.

| Quantity | Formula | Stability requirement |
|---|---|---|
| Proportional gain | `Kp` | `Kp > G = 971.2` |
| Natural frequency | `ωn = √((Kp − G)/I_c)` | — |
| Damping ratio | `ζ = Kd / (2·√((Kp − G)·I_c))` | target 0.5–0.7 |
| Torque clamp | `max_roll_torque` | `≥ 2 × G·sin(max_lean)` = 1300 Nm |

### 3.3 The two presets

| Preset | Kp | Kp/G | Kd | ζ | clamp | Feel |
|---|---|---|---|---|---|---|
| **assist** (default) | 1600 | 1.65 | 248 | 0.55 | 1400 Nm | `θ_target` is tracked. This is an assist. |
| **sim** | 1100 | 1.13 | 143 | 0.70 | 700 Nm | Barely stable; the player balances. |

Both are in `tuning.json → balance_presets`. The preset is chosen by the Balance Assist slider in Settings; M0.1 picks which is the shipped default.

### 3.4 Own the design, do not hide it

**The `assist` preset means the bike follows `target_roll`.** That is a declared arcade concession, and it is the only way a tilt-driven lean target can work. v1.0 wanted "natural low-speed self-correction without artificial rail-locking" — with `Kp = 250` it got neither: no correction and no stability.

Do not describe this as emergent physics. Describe it as a balance assist with a `sim` option. Players forgive an honest assist and resent a dishonest simulation.

**`sim` is not a shipped default.** At `Kp = 1100`, `ζ = 0.70`, the bike is stable at zero input but cannot be held at 42° by a player using a phone — clamp 700 Nm is 1.08× the static hold torque, so there is no margin for terrain input. Expect 5–10% of players to select it and post about it. That is the point.

### 3.5 Gates

| Gate | Assertion |
|---|---|
| AT-BAL-01 | With `assist` preset, controller output applied, bike holds `target_roll = 42°` on 0% grade for 10 s with `|θ − θ_target| < 3°` steady-state |
| AT-BAL-02 | With `sim` preset and zero input, bike settles upright from 8° and does not oscillate for > 3 s |
| AT-BAL-03 | `max_roll_torque` is never exceeded; clamp engages cleanly with no NaN |
| AT-BAL-04 | At `Kp = 0.98·G` (deliberate under-gain, test only) the bike falls. This proves the derivation is live and the gain is not cargo-culted. |

---

## 4. Roll reference frame — the defect that breaks off-camber

**v1.0 measured roll against `Vector3.UP`.** On the gym's 22° off-camber sidehill the bike must sit 22° from world vertical to be perpendicular to the ground. The controller therefore commanded it 22° *into* the hill and low-sided it. The crash detector used world up too, so a legitimate 42° lean on flat ground read as 42° of "crash approach" while a 22° sidehill lean read as 22° of safety.

### 4.1 Reference

```
ref_up = rear_wheel.contact_normal   if rear_wheel.is_grounded
         Vector3.UP                  otherwise (airborne fallback)
```

Every roll, lean, yaw-rate and crash angle in the project references `ref_up`. `Vector3.UP` appears exactly twice in the codebase: as the airborne fallback above, and inside the camera horizon lock.

### 4.2 Degenerate guard

Projecting `ref_up` onto the plane perpendicular to the forward axis collapses when the bike pitches near vertical (nose-down on a −38° descent combined with a wheelie, or any near-90° pitch). `normalized()` of a near-zero vector returns zero and the angle becomes noise.

```
projected_ref = ref_up − forward_axis · (ref_up · forward_axis)

if projected_ref.length_squared() < 0.0035:      # ≈ 3.4° from degenerate
    current_roll = forward_axis_euler_yxz.z      # branch to Euler decomposition
else:
    current_roll = projected_ref.normalized().signed_angle_to(up_axis, forward_axis)
```

The threshold `0.0035` corresponds to a `|ref_up · forward|` above ~0.998, i.e. within 3.4° of the singularity. Above that the Euler branch is stable because the singularity there is on the forward axis, which the Euler order YXZ does not put in the denominator.

### 4.3 Gate

| Gate | Assertion |
|---|---|
| AT-REF-01 | Parked, zero input, on the 22° `OffCamberSidehill`: `current_roll ≈ 0 ± 1°` and the bike does not slide or fall for 5 s |
| AT-REF-02 | Same, on the 24° cross-slope `ScreeLane`: no low-side within 5 s at `assist` |
| AT-REF-03 | Nose-down 80° pitch on a ramp: `current_roll` finite, `|current_roll| < 45°`, no NaN in the torque path |
| AT-REF-04 | Flat ground, 42° commanded lean: crash detector does not fire |

---

## 5. Force application conventions

### 5.1 Conventions

| Rule | Detail |
|---|---|
| CoM at origin | `center_of_mass = Vector3.ZERO`, written once in `_ready()` (D6) |
| One helper | `com_relative(point)` returns the offset to pass to `apply_force`. No raw `- global_position` subtraction anywhere |
| Frame is pinned by test | `tests/unit/test_force_offset_frame.gd` applies a known offset force and asserts the resulting angular velocity on the pinned engine build. Documentation wording is not authoritative; the test is. |
| Nothing writes `center_of_mass` after `_ready()` | CI greps for it |
| All smoothing is exponential | `lerp(a, b, 1 − exp(−k·delta))`. Never `k·delta`, which overshoots on a hitch. v1.0 mixed both forms in the same file. |

### 5.2 Actuator torque budget and arbitration

**Added at v1.2 (Directive 5).** The bike has three actuator channels that spend torque on the same rigid body. Each is clamped independently; the clamps are not independent in effect, because all three act through the same two contact patches.

| Channel | Axis | Clamp | Source |
|---|---|---|---|
| Roll (balance PD + gravity feed-forward) | local forward | **1400** (`assist`) / **700** (`sim`) — the active preset's `max_roll_torque` | `balance_presets`, §3 |
| Pitch (wheelie / stoppie couple, pop) | local right | `pitch_clamp_nm = 2200` | §7.2, justified below |
| Yaw (steering coupling) | contact normal | `yaw_clamp_nm = 300` | §6 |

**The roll clamp is not a separate constant (v1.2.1, flagged C6).** It is the active balance preset's `max_roll_torque` — 1400 on `assist`, 700 on `sim`. v1.2.0 also carried a `torque_budget.roll_clamp_nm = 1400` key, which duplicated the `assist` value and would have silently disagreed with the table the moment a preset changed. That key is deleted; `torque_budget.roll_clamp_source` names the single authority.

**Pitch clamp justification (corrected at v1.2.1, Directive 14).** The maximum steady-state pop demand is `clutch_pop_pitch_couple_nm = 1800 Nm` — the value selected in §7.2 after Directive 1's inertia correction, not the pre-correction working figure that Directive 14 retires. Directive 5 requires ≥ 20% headroom above the demand:

```
1800 × 1.20 = 2160 Nm   →  rounded up to 2200 Nm
```

2200 Nm coincides with the top of the corrected feasibility band (§7.2: 1300–2200 Nm), so the clamp and the band agree — a stacked transient can never ask the pitch channel for more than the band says the chassis can survive. The clamp is not a tuning knob: it exists so that pop + terrain impact + pitch pump cannot inject a non-physical impulse.

**Yaw clamp justification.** Steady-state yaw demand at maximum lean and 3 m/s is `(0.719 rad/s target yaw rate at maximum lean with the speed clamp engaged) × 140 Nm/(rad/s) ≈ 100 Nm`. That is a *demand estimate*, not a servo error — the servo error is `target_yaw_rate − current_yaw_rate`, which is smaller once the bike is already turning. 300 Nm is 3× the demand estimate and is only reachable during a tank-slapper transient, which is exactly when it should saturate.

**Arbitration rule when demand exceeds the envelope.** The clamps bound each channel; they do not bound the total. Normalised demand:

```
d = |roll|/roll_clamp + |pitch|/pitch_clamp + |yaw|/yaw_clamp

d <= 1.0 : apply all three as computed
d >  1.0 : roll is satisfied first (balance is not negotiable)
           residual = 1.0 - |roll|/roll_clamp
           pitch and yaw are scaled by residual / (|pitch|/pitch_clamp + |yaw|/yaw_clamp)
```

**Priority order is roll → pitch → yaw, and it is deliberate.** Losing balance ends the run; failing to lift the front wheel over a log costs one attempt. A controller that sacrifices roll authority to preserve a wheelie is optimising the wrong failure.

The arbitration is per tick and stateless, so it is testable as a pure function.

| Gate | Assertion |
|---|---|
| AT-TRQ-ENV-01 | `d ≤ 1.0` on every tick of a 60 s mixed replay; when `d` would exceed 1.0 (synthetic stacked input), roll demand is preserved to `±1%` and pitch/yaw are scaled into the residual |
| AT-TRQ-ENV-02 | No channel exceeds its clamp on any tick, including the pop + 2.2 m drop + full-lean stacked scenario |

---

## 6. Steering and yaw coupling

Lean produces yaw through fork rake. With `ref_up` from §4:

```
forward_speed   = linear_velocity · forward_axis
speed_scale     = clamp(forward_speed / min_steer_speed_mps, 0.25, 2.2)
target_yaw_rate = −(target_roll · sin(steering_rake_deg)) · speed_scale
current_yaw_rate = angular_velocity · ref_up
yaw_torque      = (target_yaw_rate − current_yaw_rate)·yaw_turn_gain
                  − current_yaw_rate · yaw_angular_damping
```

Applied about `ref_up`. `steering_rake_deg = 26.5`, `yaw_turn_gain = 140`, `yaw_angular_damping = 38`, `min_steer_speed_mps = 0.35`.

**Front steering angle (v1.3.3, D-022).** A yaw torque alone is cancelled by the lateral tyre forces, so the front wheel is also turned toward the commanded path:

```
v       = max(forward_speed, min_steer_speed_mps)
δ_front = clamp(atan(wheelbase · target_yaw_rate / v), −35°, +35°)
```

`δ_front` rotates the front contact axes about the contact normal before step 5 solves slip. It is 0 when the front wheel is airborne. `wheelbase` is a `tuning.json` parameter, never a literal. It is not in the registry at v1.3.3; a tuning-only PR adds it and the steering clamp before M1.2 (`DEVIATIONS.md` D-031).

Below `min_steer_speed_mps` the yaw response fades to a floor of 0.25× rather than zero, so a stationary pivot is still possible with the rear brake locked.

| Gate | Assertion |
|---|---|
| AT-STE-01 | At 3 m/s on `PACKED_DIRT`, 20° of lean produces a steady yaw rate within 15% of the analytic `target_yaw_rate` |
| AT-STE-02 | A 10 m radius switchback is traversable without the bike washing out at ≤ 4 m/s |

---

## 7. Drivetrain, clutch and brakes

### 7.1 Engine and transmission — crank-side torque model (v1.2)

**Changed at v1.2 (Directive 2).** v1.1 specified `max_drive_torque = 420 Nm` **at the rear wheel**, which conflated the engine with the gearbox and hard-coded a traction saturation into a torque constant. The drivetrain now models crank torque and propagates it through the gear path:

```
wheel_torque = crank_torque_nm × curve(rpm_norm) × primary_reduction × gear_ratio × final_drive_ratio × drivetrain_efficiency
contact_force = wheel_torque / wheel_radius
```

| Stage | Contract |
|---|---|
| Throttle shaping | `shaped = raw^throttle_curve_exponent` with `throttle_curve_exponent = 2.60` (25% travel → 2.72% of peak, see the before/after table) |
| Clutch held | wheel torque 0; RPM moves toward `lerp(idle, max, shaped)` at a rate ∝ `1/flywheel_inertia` |
| Clutch engaged | RPM = max(wheel-coupled RPM, smoothed throttle-following RPM), clamped `[idle, max]` |
| Wheel torque | `crank_torque_nm · curve(rpm_norm) · primary_reduction(3.10) · gear_ratio · final_drive_ratio(3.85) · drivetrain_efficiency(0.88)` |
| Curve | peak 1.0 at ~7200 RPM; 0.55–0.72 between 2200–4500; tapers above 9800 |

#### Per-class crank torque and gearing

Gearbox ratios are now explicit per-class parameters because they are load-bearing: the crank-side model makes the rear-wheel torque a function of the gear, so a copied ratio set silently mis-tunes a class.

| Class | `crank_torque_nm*` | `gear_ratios_*` (1–6) | 1st-gear rear-wheel torque | Contact force | vs own granite traction |
|---|---|---|---|---|---|
| 125cc | `crank_torque_nm_125cc` = 42 Nm | `gear_ratios_125cc` | **1323.4 Nm** | 4135 N | **3.32×** |
| 250cc | `crank_torque_nm_250cc` = 48 Nm | `gear_ratios_250cc` | **1285.5 Nm** | 4017 N | **3.12×** |
| 300cc | `crank_torque_nm` = 55 Nm | `gear_ratios_300cc` | **1530.8 Nm** | 4784 N | **3.65×** |

Registry keys are named explicitly (v1.3.0, C7 closed) so a reader can grep the authority. The per-class torque parameters are `crank_torque_nm_125cc`, `crank_torque_nm_250cc` and `crank_torque_nm` (the 300cc baseline).

Worked example, 300cc 1st: `55 × 3.10 × 2.65 × 3.85 × 0.88 = 1530.8 Nm` → `1530.8 / 0.32 = 4784 N`, against a granite capacity of `971.2 × 1.35 = 1311 N`.

**Traction saturation is now emergent, not encoded.** Every class exceeds its own grip in 1st gear by 3.1–3.7×, so the rear tire is traction-limited at every throttle setting above ~53% on dirt and ~61% on granite. That is the correct behaviour for a hard enduro machine and it is exactly the behaviour v1.1's constant could not represent. Top gear is not exempt either: the 300cc in 6th makes `549.0 Nm = 1716 N` at low RPM, still 1.31× its granite limit.

Sanity check on gearing: 6th gear total ratio `3.10 × 0.95 × 3.85 = 11.34`; at `max_engine_rpm = 11500` the wheel turns `11500/11.34 = 1014 RPM = 106.2 rad/s`, giving `34 m/s ≈ 122 km/h` at the 0.32 m radius. The gear set is coherent.

#### Throttle curve re-tune — before and after

Raising the rear-wheel torque ceiling by 3.6× would have made the bottom of the throttle unusably aggressive (the entire point of the 1.65 exponent was crawl resolution). The exponent is re-tuned to preserve **absolute** rear-wheel torque at 25% travel, not the shaped fraction:

| | Exponent | Shaped at 25% travel | Rear-wheel torque at 25% | Non-spinning travel on dirt / granite |
|---|---|---|---|---|
| v1.1 | 1.65 | 10.06% | `0.1006 × 420 = 42.3 Nm` | 81% / ~100% (a 420 Nm ceiling means granite is at the grip limit from the first millimetre of travel) |
| v1.2 | **2.60** | **2.72%** | `0.0272 × 1530.8 = 41.7 Nm` (−1.4%) | **53% / 61%** |

The feel at the bottom of the throttle is preserved to within 1.4%. What changes is the *shape of the top*: above ~61% travel on granite the rear spins, and that is the design — "over-throttling digs in" is a documented mechanic on `LOOSE_SCREE` (§10). The upper 40% of the slider is now a traction-loss dial rather than a redundant torque reserve.

**Note on the primary reduction.** Directive 2 specified the gear path as "primary 2.65 × gearbox ratio × final 3.85". The registry has `primary_reduction = 3.10` since v1.0, and `2.65` is the 300cc **1st gear** ratio. Both readings are retained here: 3.10 is applied (it is the unmodified, verified constant), and the directive's 2.65 is flagged in the changelog rather than silently merged. The consequence is bounded — primary 2.65 would lower 1st-gear wheel torque from 1530.8 to 1308.9 Nm, still 3.1× traction, so gameplay is unaffected; only top speed moves (−14.5%).

### 7.2 The clutch pop: two components, not one


**v1.0 defect:** the pop added `580 Nm` to the rear wheel only. The traction clamp then discarded everything above `normal_load · μ_long` — on packed dirt, 922 N of force, i.e. `295 Nm` at the wheel. **The impulse was ~50% eaten by the traction limit and the remaining force could not lift the front wheel.** Arithmetic: front-wheel unload requires `F_drive · h ≥ m·g·b`, so `F ≥ 1765.8 × 0.6525 / 0.55 = 2094 N`. Traction caps you at 922 N on dirt. The bike spins. Nothing lifts.

**Correct model — the pop has two physically distinct parts:**

| Component | Magnitude | Traction-limited? | Produces |
|---|---|---|---|
| Rear-wheel torque dump | `clutch_pop_impulse_torque × Π(modifiers)` for `0.12 s` | **yes** | wheelspin, roost, forward shove |
| Chassis pitch couple | `clutch_pop_pitch_couple_nm` for `pop_lift_duration` | **no** | front-wheel lift |

The pitch couple is the reaction to the flywheel energy dump acting on the chassis — the same couple that lifts the front on a real bike when the clutch pops and the rear shock unloads. It is not a cheat; it is the term v1.0 omitted.

**Frame note (v1.2).** `clutch_pop_impulse_torque` and `clutch_pop_pitch_couple_nm` model *stored flywheel energy*, not engine torque. They are applied directly at the rear wheel and the chassis and are **not** multiplied by the gear path from §7.1. Every other torque in the drivetrain is crank-side and must be. Mixing the two is a 30× error.

New parameters (v1.2 values):

| Parameter | Default | Meaning |
|---|---|---|
| `clutch_pop_pitch_couple_nm` | **1800.0** | peak chassis pitch couple during the pop |
| `pop_lift_duration_s` | **0.45** | sustain of the couple |
| `pitch_clamp_nm` | **2200.0** | §5.2 hard ceiling; 1.22× the couple |
| `pop_rev_scale` | `clamp((rpm − min_rpm)/(max_rpm − min_rpm), 0.8, 1.0)` | retains the rev-window skill |

**Floor (v1.3.3, D-019).** The floor was 0.5, giving `0.5 × 1800 = 900 Nm` near `clutch_pop_min_rpm`, which §7.2 and AT-WHL-05 show cannot lift the front. At 0.8 the minimum couple is `0.8 × clutch_pop_pitch_couple_nm = 1440 Nm`, inside the band that passes AT-WHL-01 at 5500 RPM and above.

#### Derivation (Directive 1) — corrected contact-point pitch inertia

**Step 1. The inertia.** v1.1 used `I_pitch,contact ≈ 118.6 kg·m²`, from `42 + 180 × 0.6525²`. That omits the vertical term in the parallel-axis transfer. The correct expression, using this document's own mass model:

```
I_contact = I_com,pitch + m·(b² + h²)
          = 42 + 180·(0.6525² + 0.55²)
          = 42 + 180·(0.42576 + 0.30250)
          = 42 + 180·0.72826
          = 42 + 131.086
          = 173.09 kg·m²          (v1.1: 118.6 → +1.46×)
```

**Step 2. The geometry.** Lift target 0.62 m at the front axle over a 1.45 m wheelbase:

```
θ_lift = asin(0.62 / 1.45) = asin(0.42759) = 0.4418 rad = 25.3°
```

**Step 3. The gravity moment that resists the lift.** With the CoM at `(b, h) = (0.6525, 0.55)` from the rear contact patch:

```
M_g(θ) = m·g·(b·cos θ − h·sin θ)          [1765.8 N total weight]

θ = 0            M_g = 1765.8 × 0.6525          = 1152.2 Nm   (maximum, at level)
θ = θ_lift/2     M_g = 1765.8 × 0.51619         =  911.5 Nm
mean over lift                                  =  904.2 Nm
M_g → 0 at       θ = atan(b/h) = atan(1.1864)   =  49.9°
```

**Step 4. Required couple as a function of lift duration.** For a constant couple `M` held for `t`, with `θ = ½·(M − M_g,mean)/I·t²`:

```
t = sqrt(2·θ_lift·I / (M − 904.2)) = sqrt(153.0 / (M − 904.2))
```

| Couple `M` (Nm) | Net (Nm) | Lift time `t` (s) | Passes AT-WHL-01 (≤ 0.6 s)? |
|---|---|---|---|
| 900 (v1.1) | **−4.2** | **infinite** | **no — net torque is negative; the front never leaves the ground** |
| 1300 | 395.8 | 0.62 | no (0.02 s over) |
| 1370 | 465.8 | 0.573 | yes, marginal |
| 1600 | 695.8 | 0.469 | yes |
| **1800 (chosen)** | 895.8 | **0.413** | yes, 0.19 s inside |
| 2000 | 1095.8 | 0.374 | yes |
| 2200 | 1295.8 | 0.344 | yes, but loop-out risk (AT-WHL-02) |

**Step 5. The corrected feasibility band: 1300–2200 Nm** (scaling v1.1's 900–1500 by the 1.46× inertia ratio gives 1314–2189, which rounds to the same band). The band is a *feasibility* window, not a gate window — see the conflict below.

#### Conflict flagged, not silently resolved (Directive 1)

Three conflicts exist between v1.1's published numbers and the corrected arithmetic. All are recorded here rather than absorbed into a quieter threshold:

1. **v1.1's `900 Nm` couple was physically inert, not merely under-scaled.** The mean resisting moment over the lift is 904.2 Nm and the peak is 1152.2 Nm. A couple of 900 Nm produces a *negative* net torque at every point on the lift path. AT-WHL-01 could never have passed at that value, at any duration. v1.1's own band floor (900) was below the physical floor (≈ 1300). The band was mis-derived, not just under-scaled by 1.46×.
2. **The band floor (1300 Nm) fails AT-WHL-01 (0.6 s).** At 1300 Nm the lift takes 0.62 s. The gate therefore binds *inside* the band: the effective operating range is 1370–2200 Nm, and the published band is 1300–2200 only because the lower 5% is physically feasible but too slow to pass. **The AT-WHL-01 threshold is left unmodified** — the chosen couple (1800 Nm) satisfies both, so no threshold change is required. If the band floor is ever used as a tuning target, the gate will fail and that is the correct outcome.
3. **`pop_lift_duration_s` was raised 0.35 → 0.45 s.** This is a parameter change, not a threshold change. At 0.35 s the same lift requires `M = 904.2 + 153.0/0.1225 = 2153 Nm` — inside the band but within 2% of the clamp, leaving no transient headroom. 0.45 s at 1800 Nm costs 0.04 s of extra airtime and buys 22% headroom. The 0.35 s value is retained in the changelog for traceability.

#### Why not simply raise the couple further

`AT-WHL-02` requires the rear wheel to stay grounded. A larger couple shortens the lift but raises peak pitch rate, and the front wheel overshoots `θ_lift` — a loop-out. 1800 Nm is the highest band value that passes both gates; the gate decides, not the prose.

#### Pitch limiter (v1.3.3, D-020)

With no limit the full couple loops the bike. The pitch channel therefore limits the lift at `θ_lift = 25.3°`, measured against `ref_up` (§4):

- when the current pitch plus its short-horizon rate prediction would exceed `θ_lift`, the pop couple is cut and a nose-down correction is applied;
- peak pitch stays at or below `θ_lift + 3° = 28.3°` (AT-WHL-04);
- the correction is clamped by `pitch_clamp_nm` and arbitrated by §5.2, so it never takes roll authority.

The prediction horizon and correction gains are M1.2 tuning parameters; each needs a registry entry. Prototype evidence, not an acceptance bound: peak pitch 29.4° over the 12″ log (1.1° over the bound) and 21.6° from a crawl on flat ground (3.7° short of `θ_lift`). Both are tuning notes for M1.2.

| Gate | Assertion |
|---|---|
| AT-WHL-04 | Lift completes in ≤ 0.45 s at the stated couple on `PACKED_DIRT`; overshoot past `θ_lift` ≤ 3° |
| AT-WHL-05 | At `clutch_pop_pitch_couple_nm = 900` (deliberate under-power, test only) the front axle does not rise above 0.05 m at any duration. This proves the corrected derivation is live and the value is not cargo-culted. |

### 7.3 Brakes

| Brake | Max torque | Behaviour |
|---|---|---|
| Front | 310 Nm | 0.34 m radius → 912 N. Against a braking-transfer front load of ≥ 1590 N × μ 1.15, it cannot lock under normal grade. No instant endo. |
| Rear | 240 Nm | Above `rear_brake_lock_threshold = 0.85` the wheel locks and lateral μ is multiplied by `pivot_slide_mu_mult = 0.38`; the rear lateral force is capped by §11.2 |

Anti-stall: rear lock with `rpm < stall_rpm` engages the auto-clutch slip assist (toggle) or requires a manual pull. In Essential mode this is automatic.

### 7.4 Gates

| Gate | Assertion |
|---|---|
| AT-WHL-01 | From a standing start on `PACKED_DIRT`, POP at ≥ 5500 RPM raises the front axle ≥ 0.62 m within 0.6 s (clears the 24″ log) |
| AT-WHL-02 | Same on `GRIPPY_GRANITE`: front axle ≥ 0.62 m, and the rear remains grounded (no full endo) |
| AT-WHL-03 | Clutch popped below `clutch_pop_min_rpm` produces no lift — the rev window still matters |
| AT-DRV-01 | On `LOOSE_SCREE`, sustained over-throttle drops effective drive force ≥ 70% within 1.2 s |
| AT-DRV-02 | Rear brake ≥ 0.85 at 2 m/s initiates a pivot: heading changes ≥ 45° within 1.5 s |
| AT-DRV-03 | Rear brake ≥ 0.85 at `rpm < stall_rpm` does not stall the engine in Essential mode |

---

## 8. Rider weight: force at offset, never CoM teleporting

**v1.0 defect:** `center_of_mass` was lerped to a new target every physics tick. Moving the CoM relocates the body's momentum reference without applying an impulse — mass teleports — and Jolt recomputes inertia from the shifted reference each frame. Produces jitter, defeats `physics_interpolation`, and makes the mass model unfalsifiable.

**Contract:**

```
rider_offset_world = f(weight_input)        # fore/aft and lateral, unchanged in shape
Δr                 = rider_offset_world(weight_input) − rider_offset_world(0)
F_rider            = Vector3.DOWN · rider_mass · 9.81          # 735.75 N
τ_rider            = Δr × F_rider                              # pure couple, ΣF = 0
```

**Pure couple (v1.3.3, D-023).** `total_mass_kg = 180` already includes the 75 kg rider, so the rider's 735.75 N must not be added a second time. The weight shift is applied as a couple about the contact line: `+F_rider` at `com_relative()` of the shifted position and `−F_rider` at the neutral one. It is zero at neutral input and changes the front/rear and left/right load split without changing the total load. `center_of_mass = Vector3.ZERO` is still written exactly once, in `_ready()`.

Transient pitch pump from rapid fore/aft weight velocity is unchanged in shape:
`pitch_torque = clamp(−d(weight_input.y)/dt · weight_pitch_impulse_gain, −95, 95)`, applied about the bike's right axis.

**Ownership:** `bike_controller.gd` owns rider weight, the pitch pump, and dab torque application. `rider_ik.gd` is a *consumer*: it reads state, drives visual targets, and emits the dab request. It does not apply forces. v1.0 had dab logic in both, with double-counted penalties and duplicated `dab_max_speed_mps`.

| Gate | Assertion |
|---|---|
| AT-RWT-01 | Full forward weight input for 0.5 s compresses the fork ≥ 8 mm more than neutral, with `center_of_mass` unchanged from its `_ready()` value |
| AT-RWT-02 | Releasing weight input returns `weight_input` to `Vector2.ZERO` within 0.4 s and the CoM never moves (assert the property is untouched) |
| AT-RWT-03 | Dab at ≤ 3.5 m/s applies 180 Nm of uprighting torque exactly once; `dab_count` increments exactly once |

---

## 9. Suspension — derived, not guessed

### 9.1 Contact probes

`ShapeCast3D` with a `CylinderShape3D` matching the tire profile, swept along local −Y: front `r = 0.34, h = 0.09`, rear `r = 0.32, h = 0.12`. `force_shapecast_update()` once per tick, in step 2. Reason: a single ray drops into crevices and catches the leading edge of a 12″–24″ log; a disc sweep reports a continuous contact normal.

Raycast fallback (`use_raycast_fallback`) exists for Min-tier only, with a 0.08 m step-smoothing offset. It is not a default and must not be enabled on Target or High.

### 9.2 Why the v1.0 rates were wrong

v1.0 specified front `14500 N/m`, rear `18500 N/m`, and simultaneously asserted in M1.2 that static sag converges to 26–32% of travel. Those two statements are incompatible:

```
rear static load          = 0.55 · 180 · 9.81 = 971.2 N
v1.0 rear sag             = (971.2 − 560) / 18500 = 0.0222 m
as a fraction of travel   = 0.0222 / 0.30 = 7.4%        ≠ 26–32%
```

The bump stops were also undersized for the stated 2.2 m drop gate: at `48000 N/m` over the last 12% of stroke they add ~1600 N, giving a total of ~3600 N against the ~6900 N per wheel that a 2.2 m drop demands (`v = √(2·9.81·2.2) = 6.57 m/s`, `a = v²/(2·0.28) = 77.1 m/s² = 7.86 g`).

### 9.3 Derived values

| | Front | Rear |
|---|---|---|
| Wheel rate | **6800 N/m** | **5000 N/m** |
| Derivation | `(794.6 − 300)/0.0728` | `(971.2 − 550)/0.084` |
| Preload | 300 N | 550 N |
| Static sag | 0.0728 m = **26%** | 0.084 m = **28%** |
| Compression damping | 519 N·s/m (ζ 0.35) | 492 N·s/m (ζ 0.35) |
| Rebound damping | 890 N·s/m (ζ 0.60) | 844 N·s/m (ζ 0.60) |
| `c_crit = 2√(k·m_corner)` | 1484 | 1407 |
| Bump stop threshold | 0.88 | 0.88 |
| Bump stop stiffness | **141000 N/m** | **136000 N/m** |
| Derivation | `(6939 − 300 − 1904)/(0.12·0.28)` | `(6939 − 550 − 1500)/(0.12·0.30)` |
| Force clamp | 9000 N | 9500 N |

These are **starting values derived from the gates, not tuned values.** Each carries its formula in `tuning.json` so it can be re-derived when a gate changes. If you change `total_mass_kg` or `com_height`, re-run `tools/derive_tuning.py`; CI fails on > 1% drift.

**Motion ratio (v1.2, Directive 4).** Wheel rates assume **unity motion ratio** (direct-acting, no linkage). Do not introduce linkage kinematics; leverage ratios are out of scope for v1.2. The consequence, stated so it cannot bite later: because the spring is modelled as direct-acting at the wheel, the derived rates (6800 / 5000 N/m) are *wheel* rates, roughly 4–6× lower than the equivalent *spring* rates on a linkage-equipped bike. Any future decision to model a linkage must re-derive both rates and both damper coefficients together, and re-run AT-SUS-01 and AT-SUS-02.

### 9.4 Force model

```
compression           = clamp(rest_length − rest_length·safe_fraction, 0, rest_length)
compression_velocity  = (compression − prev_compression)/delta
spring_force          = preload + k·compression
                      + max(0, compression − threshold·rest_length) · bump_stop_k
damping_force         = (c_comp if compression_velocity ≥ 0 else c_reb) · compression_velocity
normal_load           = clamp(spring_force + damping_force, 0, max_suspension_force)
```

Applied along `contact_normal.lerp(strut_up, 0.35).normalized()` at `com_relative(contact_point)`.

The 0.35 strut blend is a game-feel choice: it keeps the tire from following every facet exactly, which reads as a compliant carcass. Document it as such; do not claim it is a carcass model.

### 9.5 Gates

| Gate | Assertion |
|---|---|
| AT-SUS-01 | Static sag converges to 26% ± 2% front, 28% ± 2% rear, with `|v_y| < 0.02 m/s` by t = 2.5 s |
| AT-SUS-02 | 2.2 m flat drop: no chassis-collider contact, peak decel ≤ 10 g, bump stops engage above 0.88 stroke, settles by 3 s |
| AT-SUS-03 | 45° granite slab: no probe tunnelling through 0.35 m risers at 8 m/s with CCD on |
| AT-SUS-04 | Airborne: `normal_load = 0`, no NaN, `is_grounded = false` for the whole flight |

---

## 10. Surfaces

Six profiles in `tuning.json → surfaces`. Lookup by `collider.get_meta("surface_type")`, cached per contact (not per tick — a `has_meta` call per wheel per tick at 60 Hz is 120 dictionary probes per second for no reason).

| Surface | μ_long | μ_lat | optimal slip | decay | rolling N |
|---|---|---|---|---|---|
| TACKY_LOAM | 1.15 | 1.10 | 0.18 | 0.35 | 45 |
| GRIPPY_GRANITE | 1.35 | 1.25 | 0.12 | 0.25 | 65 |
| LOOSE_SCREE | 0.72 | 0.68 | 0.10 | 1.45 | 95 |
| SLICK_WET_ROOTS | 0.52 | 0.34 | 0.06 | 1.85 | 20 |
| PACKED_DIRT | 0.95 | 0.92 | 0.15 | 0.55 | 35 |
| DEEP_MUD | 0.64 | 0.58 | 0.22 | 0.85 | 140 |

**Slip decay:** `μ_eff = μ · compound_mult · exp(−decay · (slip − optimal))`, floored at 0.15.

**Wet-root angle penalty:** `alignment = |forward · root_axis|`; `μ_lat_eff = μ_lat · lerp(1.0, 0.35, alignment)`. Perpendicular crossing (alignment 0) keeps grip; parallel (1.0) is near-ice.

**Tire compounds:** gummy ×1.14 on granite and roots, ×0.94 on scree, +12 N rolling. Hard ×1.05 on dirt and scree, ×0.85 on granite and roots. Pressure modifiers per `resources/tire_setup.tres`.

| Gate | Assertion |
|---|---|
| AT-SUR-01 | Over-throttle on `LOOSE_SCREE` at 2× ground speed: effective μ_long ≤ 0.15·μ within 1 s (≥ 70% loss) |
| AT-SUR-02 | 35° oblique wet-root crossing reduces lateral grip to 0.35·μ_lat ± 0.03, no NaN |
| AT-SUR-03 | Gummy compound on granite: exactly +14% μ_long vs intermediate |

---

## 11. Lateral force and the combined friction budget

### 11.1 The √2 defect

v1.0 clamped longitudinal force to `N·μ_long` and lateral force to `N·μ_lat` **independently, on the same contact patch**. A tire can then deliver up to `√2 ≈ 141%` of the surface's total grip. That is why off-camber granite climbs would feel trivially grippy in v1.0 and why the 45° slab test would have passed for the wrong reason.

### 11.2 Canonical ordering and the scalar budget clamp

**Canonical statement (v1.2, Directive 3).** Steps 4 and 5 use the identical budget constant `B`. The longitudinal force is clamped to `B` **first**, and the stored `WheelState.longitudinal_force` is the post-clamp value. The elliptical subtraction in step 5 therefore always operates on a value `≤ B`, so the radicand is non-negative by construction. There is no second tolerance, no "approximately", and no ordering the implementer is free to choose.

```
B          = normal_load · max(effective_mu_long, effective_mu_lat)     # ONE constant
f_req      = requested_longitudinal_force                               # unbounded, from §7
f_long     = clamp(f_req, −B, +B)                                       # step 4; store this back
f_lat_cap  = sqrt(max(B² − f_long², 0.0))                               # step 5
lateral    = clamp(lateral_raw, −f_lat_cap, +f_lat_cap)
```

**Locked rear (v1.3.3, D-025).** `B` uses `max(μ_long, μ_lat)`, so reducing `μ_lat` alone need not reduce the cap. When the rear wheel is locked a second cap is applied after the budget:

```
μ_lat_locked = effective_mu_lat · pivot_slide_mu_mult
lateral      = clamp(lateral, −μ_lat_locked·normal_load, +μ_lat_locked·normal_load)     # rear only
```

It can only lower the force, so AT-FRC-01 is unaffected.

`lateral_raw` comes from the slip-angle solver: `slip_angle = atan2(v_lat, max(|v_long|, 0.25))`, `lateral_raw = −slip_angle · lateral_tire_stiffness`.

**Why this was a seam and not a nitpick.** v1.1's worked example computed `sqrt(1311² − 1312²)` — a *negative* radicand — and reported the answer as `0`. In GDScript, `sqrt()` of a negative float returns `NaN`, not zero. One tick of NaN in `apply_force` corrupts the body transform permanently. The prose was wrong, the code would have been worse, and the 1 N discrepancy was exactly the kind of thing a reviewer reads past.

#### Worked example 1 — saturated (the boundary case)

Granite, 300cc, 1st gear, full throttle. `normal_load = 971.2 N` (static, rear).

| Quantity | Value | Relation to clamp |
|---|---|---|
| `B` | `971.2 × 1.35` = **1311.0 N** | — |
| `f_req` unclamped | `1530.8 Nm / 0.32` = **4784 N** (crank model, §7.1) | 3.65× over |
| `f_long` after step 4 | **1311.0 N** | `= B` exactly, never above |
| `B²` | 1,718,721 N² | — |
| `f_long²` | 1,718,721 N² | ≤ `B²` |
| `B² − f_long²` | **0.0 N²** | non-negative |
| `f_lat_cap` | **0.0 N** | zero lateral reserve |
| `lateral` | **0.0 N** | no NaN |

Full throttle on granite means you cannot steer. That is the intended feel, and it is now reached without a negative square root.

#### Worked example 2 — normal (the ellipse in operation)

Packed dirt, 300cc, 25% throttle. `normal_load = 971.2 N`, `μ = 0.95`.

| Quantity | Value | Relation to clamp |
|---|---|---|
| `B` | `971.2 × 0.95` = **922.6 N** | — |
| Throttle | `0.25^2.60 = 2.72%` of 1530.8 Nm = 41.7 Nm | within the 53% non-spinning travel |
| `f_req` | `41.7 / 0.32` = **130.2 N** | 14% of `B`, no clamping |
| `f_long` after step 4 | **130.2 N** | < `B` |
| `B² − f_long²` | 851,190 − 16,952 = **834,238 N²** | positive |
| `f_lat_cap` | **913.4 N** | 99% of `B` available laterally |

The ellipse is nearly circular at low throttle and collapses to zero at the traction limit. Both ends are correct and neither produces a negative radicand.

Using `max(μ_long, μ_lat)` as the budget keeps the ellipse conservative (μ_long ≥ μ_lat in every profile) and avoids a second tunable.

### 11.3 Explicitly deferred

A full combined-slip / Pacejka solver is **deferred until playtest evidence demands it**. The scalar clamp fixes the exploit in three lines and leaves tire-feel iteration for after the game has proven fun. Do not build a slip solver before M0 has proven the loop.

### 11.4 Gates

| Gate | Assertion |
|---|---|
| AT-FRC-01 | On every tick of a 60 s mixed-terrain replay, `sqrt(f_long² + f_lat²) ≤ B · 1.001` per wheel |
| **AT-PHB-FRIC-EDGE** | Combined force magnitude `≤ μN · 1.001` at **all** ticks, explicitly including boundary cases where `f_long` equals `B` (radicand 0), where `f_long` exceeds `B` before clamping, and where `B = 0` (airborne). No NaN, no `INF`, no negative radicand reaches `sqrt()`. Measured by instrumenting step 5 over the 60 s replay and asserting on the raw radicand, not only on the output. |
| AT-FRC-02 | Granite 45° climb at full throttle in 1st: no lateral grip available, and the bike tracks straight (no phantom cornering) |
| AT-FRC-03 | Scree off-camber at 3 m/s: lateral slide occurs but is recoverable with weight shift — a directional assertion, not a numeric one |

---

## 12. Parameter summary

All values: `config/tuning.json`. Generated table: `docs/generated/tuning.md`.

| Group | Key values |
|---|---|
| Chassis | mass 180, inertia (42, 47, 26), CoM (0,0,0), CCD on |
| Balance `assist` | Kp 1600, Kd 248, clamp 1400 |
| Balance `sim` | Kp 1100, Kd 143, clamp 700 |
| Input | max lean 42°, full-scale tilt 58°, deadzone 2° |
| Suspension front | k 6800, c 519/890, preload 300, bump 141000, clamp 9000, motion ratio 1.0 |
| Suspension rear | k 5000, c 492/844, preload 550, bump 136000, clamp 9500, motion ratio 1.0 |
| Drivetrain | crank 55 / 48 / 42 Nm; throttle exponent 2.60; primary 3.10, final 3.85, η 0.88 |
| Pop | wheel torque 580 Nm × 0.12 s; pitch couple 1800 Nm × 0.45 s |
| Torque budget | roll clamp 1400, pitch clamp 2200, yaw clamp 300; priority roll → pitch → yaw |
| Brakes | front 310 Nm, rear 240 Nm, lock threshold 0.85 |
| Steering | rake 26.5°, yaw gain 140, yaw damping 38 |
