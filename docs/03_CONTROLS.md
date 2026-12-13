# 03 — Controls, HUD & Accessibility

> **Status: M0.1 unexecuted.** The control variant below is the *starting hypothesis*, not a finding. M0.1 replaces this paragraph with the winner, the numbers, and the date.

---

## 1. Design pillars (unchanged in substance, tightened)

| Pillar | Meaning for implementation |
|---|---|
| **Slow-speed technique, not speed** | The interesting decisions happen below 6 m/s. Every system is tuned for crawl-speed resolution: throttle curve, suspension compliance, traction decay. Top speed is irrelevant. |
| **Traction is the resource** | Grip is finite per contact patch and decays with slip. The player's skill is managing a budget, not memorising a line. |
| **Failure is cheap, mastery is long** | Checkpoint respawn within 2 s, no load screen, no death penalty beyond a point deduction. The mastery curve is the retention mechanism. |
| **One thumb per hand, no more** | Any mechanic that needs a third simultaneous channel is cut or automated. See §2. |
| **Readable at arm's length** | Landscape, chase cam, 68° base FOV, trail sightline never occluded by HUD. |

Camera perspective: 3D trailing chase cam for Gen 1. Helmet/first-person is out of scope and must not appear in backlog grooming.

---

## 2. Channel budget — the constraint that outranks the feature list

**Rule: no more than 3 continuous analog channels and 2 discrete actions at any time in Essential mode.**

| Mode | Continuous | Discrete | Player |
|---|---|---|---|
| **Essential** (default, recommended ship) | 2: lean, throttle (brake folds into lean-stick Y) | 1: POP | everyone |
| **Advanced** (unlocked at first trial completion, or in Settings) | 4: lean, throttle, brake, weight | 2: clutch, dab | enthusiasts |
| **Sim** (Settings only) | 6: full v1.0 surface | 2 | nobody, but it exists for the people who will post about it |

The mode gate is also the difficulty ramp. A player who cannot finish the first climb in Essential mode has a lever to pull that is not "buy a better bike". This is the cheapest onboarding mechanism available and it costs one settings toggle.

### Essential mode channel mapping

| Input | Transport | Effect |
|---|---|---|
| Left thumb X | analog `lean_input` [-1,1] | `target_roll`; also drives automatic rider weight shift |
| Left thumb Y | analog `brake_input` [0,1] | pull back to brake; auto front/rear split at `front_brake_bias = 0.65` |
| Right thumb Y | analog `raw_throttle` [0,1] | progressive throttle |
| POP tile | digital `clutch_pop` | one tap: the game spools RPM into the pop band and releases. Handles `clutch_pop_min_rpm` timing for the player. |
| — | automatic | foot dab, rider weight shift, clutch-at-idle stall prevention |

**Foot dab by mode (v1.3.3, D-024).** `dab_pressed` is one input with a per-mode source, inside the budget above:

| Mode | Source of `dab_pressed` | Adds a channel? |
|---|---|---|
| Essential | automatic; no button | no: stays at 2 continuous + 1 discrete |
| Advanced | dab button (one of its 2 discrete) | no |
| Sim | dab button (one of its 2 discrete) | no |

**What POP removes:** the hardest input in v1.0 was hold-clutch → sweep throttle into a rev window → release at the right instant, with the throttle slider physically inboard of the clutch button so one thumb could not do both. POP is one tap that performs the sequence. The judged skill moves from timing to *positioning* — where and when you pop — which is the more interesting decision anyway.

**What automatic weight shift removes:** the 2-axis pad. CoM target becomes `f(lean, longitudinal acceleration, speed)`. The player's weight is behind the bike's weight, which is a smaller expressive loss than losing the ability to hold throttle and clutch at once.

---

## 3. Control variants to test (M0.1)

See `02_M0_GATE.md` M0.1 for the protocol and decision rule. Summary:

- **A** — v1.0 spec, gyro + 6 channels
- **B** — thumbstick + 6 channels
- **C** — thumbstick + Assist, 4 channels
- **D₁** — POP + merged brake + auto weight + auto dab + **gyro** steer, 3 channels
- **D₂** — as D₁ with **thumbstick** steer

Ship the winner. Tie-break toward fewer channels.

---

## 4. Gyro / tilt input contract

This subsection is the *only* permitted description of the tilt curve. Implementations elsewhere are deleted.

### 4.1 Orientation remap — frozen table from M0.2

```
gravity_screen = _remap_device_gravity_to_screen(Input.get_gravity())
```

`_remap_device_gravity_to_screen()` is generated from the frozen M0.2 table, which must be pasted here before implementation. It may be an identity function — that is a valid and useful result, and must be *recorded*, not assumed.

The table covers the five reachable attitudes of `02_M0_GATE.md` §M0.2 for each platform (Android and iOS). The game locks to one landscape (v1.3.5, D-033), so attitude 6 — the other landscape rotation — is unreachable in play and is recorded as evidence only. Attitude 5 (right edge 45° down) fixes the lateral axis and its sign (v1.3.3, D-029).

**No agent may implement a remap from first principles.** The table is the contract; `tests/unit/test_gyro_mapping.gd` reproduces every row.

### 4.2 Recentering

- `_neutral_lateral` is captured as the mean lateral component over `recenter_sample_duration_s = 0.5 s`.
- Capture on: first frame of an active run, the Recenter button, and automatically after `recenter_auto_idle_s = 20 s` with no touch input.
- Without this, a player who holds the device at 12° leans permanently and cannot tell why.

### 4.3 Tilt curve

```
lateral   = gravity_screen · lateral_axis                 # m/s², sign toward rider's right
span      = maxf(9.81 - absf(_neutral_lateral), 6.0)      # remaining travel, floored
n         = clampf((lateral - _neutral_lateral) / span, -1.0, 1.0)

theta     = asin(n)                                        # physical tilt, radians
input_raw = theta / deg_to_rad(tilt_full_scale_deg)        # 0 .. 1 at 58° of tilt

dz        = deg_to_rad(gyro_deadzone_deg) / deg_to_rad(tilt_full_scale_deg)
input_dz  = 0.0 if absf(input_raw) < dz else signf(input_raw) * (absf(input_raw) - dz) / (1.0 - dz)

speed     = lerpf(tilt_filter_speed_low, tilt_filter_speed_high,
                  clampf(forward_speed / tilt_filter_speed_threshold_mps, 0.0, 1.0))
input_f   = lerpf(input_f, input_dz, 1.0 - exp(-speed * delta))   # exponential, not k*delta

target_roll = input_f * deg_to_rad(max_lean_angle_deg)
```

Values: `max_lean_angle_deg = 42.0`, `tilt_full_scale_deg = 58.0`, `gyro_deadzone_deg = 2.0`, filter 12/s at crawl → 22/s above 6 m/s.

### 4.4 Why this shape, and not v1.0's

| v1.0 | v1.1 |
|---|---|
| `target_roll = (gravity.x / 9.81) * max_lean_rad` | `asin` of the normalized lateral component |
| `gravity.x = 9.81·sin θ`, so a 42° tilt produced a 28° lean and full lean needed a **90° phone** | full lean reached at 58° of tilt, a comfortable wrist position |
| sensitivity fell as tilt increased | uniform sensitivity across the range |
| zero reference was world-vertical | zero reference is the player's own captured neutral |
| no filtering | speed-adaptive low-pass, because hand tremor at crawl speed reads as lean command |
| no `delta`-independent smoothing | `1 - exp(-k·delta)` everywhere in the input path |

### 4.5 Noise and gesture hygiene

| Problem | Requirement |
|---|---|
| Hand tremor at 1 m/s | low-pass at 12/s, deadzone 2° |
| Vibration from grip tension and excitement | same filter; the sensor cannot distinguish intent from tension, so smooth aggressively at low speed and accept the lag at high speed |
| Palm-edge contact | reject touches within 12 dp of the screen edge unless inside an enabled zone rect |
| Thumb slides off its zone mid-corner | retain finger identity; keep the channel alive in a 24 px edge tolerance band; release only on finger-up. Abrupt dropout mid-corner is a defect, not a player error. |
| Multi-touch focus stealing | per-finger `active_touches: Dictionary` keyed by `event.index`; no zone may capture a second finger while owning one |
| Minimum target | 48 dp equivalent at the 1920×1080 reference, or 9 mm physical, whichever is larger |

---

## 5. HUD layout

Base resolution 1920×1080. Stretch mode `canvas_items`, aspect `expand`. All rects are normalized fractions of the safe-area-adjusted viewport.

### 5.1 Essential layout (3 zones)

| Node | Anchor rect (x0,y0 → x1,y1) | Transport | Notes |
|---|---|---|---|
| `SteerStick` | 0.02, 0.24 → 0.30, 0.80 | `InputEventScreenDrag`, 2-axis | X = lean, Y = brake. 28% × 56% of screen; the largest target because it carries the most channels. |
| `ThrottleSlider` | 0.78, 0.16 → 0.98, 0.90 | vertical drag → [0,1] | Right thumb column. 20% wide, full usable height. |
| `PopTile` | 0.62, 0.52 → 0.76, 0.78 | `TouchScreenButton` | Inboard of the throttle, inside the right thumb arc, reachable without releasing the throttle. Verified in M0.1. |
| `TelemetryOverlay` | 0.40, 0.00 → 0.60, 0.10 | `mouse_filter = IGNORE` | Timer, dab count, RPM gauge. |

`x 0.40–0.60` and `y < 0.30` is the **sightline corridor**. No interactive control, no opaque panel, no VFX flare.

### 5.2 Advanced layout (5 zones)

| Node | Anchor rect | Transport |
|---|---|---|
| `WeightShiftPad` | 0.00, 0.20 → 0.30, 0.80 | 2-axis drag |
| `FrontBrakeSlider` | 0.32, 0.15 → 0.44, 0.52 | vertical drag |
| `RearBrakeSlider` | 0.32, 0.55 → 0.44, 0.92 | vertical drag |
| `DabButton` | 0.02, 0.84 → 0.14, 0.96 | `TouchScreenButton` |
| `ThrottleSlider` | 0.72, 0.18 → 0.98, 0.92 | vertical drag |
| `ClutchButton` | 0.56, 0.45 → 0.69, 0.88 | `TouchScreenButton` |

**Overlap fix (v1.0 bug):** v1.0 placed `DabButton` at `y 0.82–0.96` inside `WeightShiftPad` at `y 0.20–0.92` — two overlapping touch targets with a raw-drag pad, i.e. ambiguous hit tests on every dab. The pad now ends at `y = 0.80`, giving a 0.04 clear band.

**Unresolved and must be answered by M0.1:** in Advanced mode the throttle (right edge) and clutch (inboard) are 0.03 apart horizontally and both belong to the right thumb. Holding throttle at 0.4 while pressing clutch is not physically possible with one thumb. Either the clutch moves inside the throttle column as a sub-region, or Advanced mode loses the double-blip. Do not ship an unverified Advanced layout.

### 5.3 Safe area

- Query `DisplayServer.get_display_safe_area()` in `_ready()` and on `get_tree().root.size_changed`.
- Convert window-pixel insets to canvas coordinates via the window→viewport scale ratio.
- Apply as symmetric left/right padding on `SafeAreaMargin`; never rescale zone *proportions*.
- iPad Stage Manager / Split View resize must not shift the sightline corridor off centre.
- **iPad reach:** on a 12.9″ iPad the Essential steer stick starts 0.02 from the left edge, which is ~9 cm inboard of the bezel — unreachable one-handed in a lap. iPad requires either a 0.10 minimum inset or a one-handed mode (`03` §6). Verify on hardware; do not estimate.

### 5.4 Pop-window visual cue

`RpmClutchGauge` highlights (accent colour, 120 ms ease) while `current_rpm ∈ [clutch_pop_min_rpm, clutch_pop_min_rpm + 1200]`.

This is not decoration. It is the fallback path for the audio-latency budget in `04_PLATFORM.md` §4: on a device with > 60 ms audio output latency, the double-blip cannot be learned by ear, so it must be learnable by eye. In Essential mode, POP does the timing for the player and the cue becomes feedback rather than instruction.

---

## 6. Accessibility — launch-blocking, not a later pass

| Requirement | Spec |
|---|---|
| Remappable zones | Every zone rect editable in Settings; persisted via `ConfigFile` to `user://controls.cfg` |
| Resizable zones | Per-zone scale 0.8–1.5×; layout validated at both extremes |
| One-handed mode | All controls within one thumb arc from the bottom-right; steer stick mirrors to the right; POP moves to the left edge as a large tile |
| Tilt alternatives | Stick steer always available, never gated behind a setting |
| Colour independence | No mechanic is signalled by colour alone. Traction loss uses gauge *shape* + haptics; rim strike uses a distinct haptic pattern |
| Haptic redundancy | Every audio cue that carries gameplay information has a haptic twin (`08_FEEDBACK.md` §3) |
| Hold vs toggle | Every continuous button supports a toggle mode |
| Text | UI scale 100/115/130%; no text baked into textures |
| Motion | Screen-shake amplitude slider, 0 = off; no camera roll beyond ±3.5° |
| Deadline | Accessibility pass is a Phase Two gate, not a Phase Three polish item |

**Rationale:** the v1.0 scheme had a hard lockout for anyone who cannot tilt a device — which includes everyone playing on a tablet in a stand, everyone with a tremor, and every tablet in a lap. Since iPad is a Phase-B target platform, the tilt-only scheme excluded the platform it was expanding to.
