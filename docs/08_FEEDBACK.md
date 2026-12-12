# 08 — Feedback: Audio, Haptics, VFX, Rider IK, Compliance

---

## 1. Audio

### 1.1 Engine layers

Four synchronous layers crossfaded on `rpm_norm`:

| Layer | Range (RPM) | Purpose |
|---|---|---|
| `idle` | 1200–2800 | presence at crawl |
| `mid_burble` | 2400–6800 | the workhorse range |
| `powerband_scream` | 5800–11500 | top-end |
| `engine_bog` | 1100–4200, high load only | near-stall lugging cue |

Pitch: `lerp(0.75, 1.65, rpm_norm)`, smoothed at 14/s. Volume per layer from the crossfade weights, `linear_to_db`, floor −80 dB.

`engine_bog` is the most gameplay-relevant layer: it is the player's only continuous cue that they are about to stall. It gets priority 0 in the mixer and may not be ducked by music.

One-shot `clutch_chatter` on pop release, pitch randomised ±5%.

### 1.2 Audio latency is a mechanic dependency

The double-blip is timed by ear on the rev rise. Android output latency runs 45–150 ms depending on device and path. If audible pitch lags the 0.12 s window, the mechanic cannot be learned by sound.

**Requirements (from `04_PLATFORM.md` §4):**

| Requirement | Value |
|---|---|
| Touch → audio | ≤ 80 ms |
| Boot latency probe | measured, recorded, logged |
| Above 60 ms | pop-window **visual** cue enabled unconditionally (`03_CONTROLS.md` §5.4) |
| Driver | `audio/driver/output_latency` tuned at M1.4; low-latency Android path |

**Rule: no gameplay cue may exist only in audio.** Every such cue has a visual or haptic twin (`§3`). This is an accessibility requirement as much as a latency one.

### 1.3 Mixer

| Bus | Contents | Ducking |
|---|---|---|
| `Engine` | four layers + chatter | none |
| `World` | tire, wind, debris | ducked 3 dB under `Engine` |
| `UI` | taps, confirmation | — |
| `Music` | optional, off by default | ducked 6 dB under `Engine` |

Tire audio: filtered noise keyed on `slip_ratio` and substrate — grip is quiet, breakaway is loud. This is informational, not decorative.

### 1.4 Identity assets — sampled vs synthesised (v1.2, Directive 9)

The exhaust is the game's voice. Budget follows that.

| Layer | Approach | Why |
|---|---|---|
| `idle`, `mid_burble`, `powerband_scream`, `engine_bog` | **Sampled** — licensed field recording of a 300cc two-stroke | The flagship identity. A synthesised two-stroke always reads as a placeholder, and this layer is 80% of what the player hears |
| `clutch_chatter` | **Sampled** one-shot | Short, cheap, high character |
| Transmission whine | **Synthesised** | It is a tone, not a texture. Pitch-shifting a recording across an 11,500 RPM sweep produces artefacts that a band-limited oscillator does not |
| Tire / roost | **Synthesised** filtered noise | Must be driven continuously by `slip_ratio`; recordings cannot be parameterised that way |
| Wind, ambience beds | **Sampled** | Loops cleanly, cheap |

**Recording spec for the exhaust:** one controlled session, 300cc flagship, three mic positions (1 m front, 1 m side, onboard at the rider's helmet) plus a close-mic engine capture for the bog layer. Sweep 1,200 → 11,500 RPM in 250 RPM steps, steady-state at each, plus load steps. Deliver as 48 kHz 24-bit stems; the game consumes Ogg Vorbis, the `hd_audio_stems` pack carries the uncompressed set (`04_PLATFORM.md` §6).

**Licensing posture:** buyout — perpetual, worldwide, all media, explicitly including **marketing and user-generated clips**. This last clause is not optional: `07_PROGRESSION.md` §8 exports gameplay video with audio, and a field-recording licence that covers "the game" but not "derived video" is a claim waiting to happen. No revenue-share music, no per-stream licence.

### 1.5 Mix targets — headphone and speaker

| Output | Integrated loudness | True peak | Processing |
|---|---|---|---|
| Headphones (default) | **−16 LUFS** | −1 dBTP | full range; World bus gets stereo width, Engine stays centred |
| Phone speaker | **−14 LUFS** | −1 dBTP | high-pass World and UI at `200 Hz`; LF fold-down below `300 Hz` |
| Music (if enabled) | −22 LUFS under Engine | −1 dBTP | ducked 6 dB |

**The bog cue must survive the worst output path, and this is a gameplay requirement, not a mix preference.** A phone speaker rolls off steeply below roughly 300 Hz, which is exactly where a lugging two-stroke's fundamental sits. §1.2 already requires that no gameplay cue exists in audio alone; the bog layer additionally gets a **band-split duplicate at 500–900 Hz** so the near-stall warning is audible on a speaker at arm's length. Without it, a player on speaker learns they are stalling only after they have stalled.

Detection switches automatically on route change (`AudioServer` output device change), not on a settings guess.

### 1.6 Music direction

| Context | Decision |
|---|---|
| On-trail | **No music.** The engine is the soundtrack; a melody competes with the bog and powerband cues that carry information |
| Results screen | 3–5 s percussive sting, one per outcome tier (`clean`, `pass`, `fail`) |
| Storefront / garage | Low dark ambient pad, loopable, no melody |
| Genre | Dark percussive ambient; industrial percussion, no orchestral swell, no dubstep-adjacent |
| Licensing | Buyout library or commissioned work. No revenue share, no in-game radio, no licensed commercial tracks — a track licence that expires is a game whose soundtrack breaks |
| **Default** | **Off.** Reaffirmed from `04_PLATFORM.md`; music is opt-in, persisted, and never auto-enables on first launch |

| Gate | Assertion |
|---|---|
| AT-AUD-SPK-01 | Bog cue is detectable on a Min-tier phone speaker: A/B a near-stall event against silence, blind, 10 trials, ≥ 8 correct for 3 listeners |
| AT-AUD-MIX-01 | Integrated loudness within ±1 LU of the target per output; true peak ≤ −1 dBTP on every measured capture |
| AT-AUD-LIC-01 | Every audio asset has a licence record covering game **and** derived marketing/UGC video; asserted against the asset manifest |


---

## 2. VFX

### 2.1 Substrate-keyed roost

Rear-wheel particles scaled by `slip_ratio`:

| Surface | Particle |
|---|---|
| TACKY_LOAM | dark clods, 6–12 m/s, steep ballistic arc |
| LOOSE_SCREE | dry dust billow + angular pebbles |
| DEEP_MUD | viscous splatter, short-lived, sticks transiently |
| GRIPPY_GRANITE | white rubber smoke on spin; orange sparks on rim strike |

### 2.2 Impact cues

| Event | VFX | Haptic |
|---|---|---|
| Bottom-out (> 0.88 stroke) | chassis vibration pulse | double-thump |
| Skidplate scrape > 300 N·s | spark ribbon along the cradle | pulse, 80 ms |
| Rim strike | spark burst + screen shake | sharp knock |

### 2.3 Mobile particle budget

| Tier | Max GPUParticles3D emitters | Max concurrent particles | Screen shake |
|---|---|---|---|
| Min | 3 | 400 | amplitude × 0.5 |
| Target | 5 | 1,200 | full |
| High | 8 | 2,500 | full + spark ribbons |

Emitters are pooled and recycled. Creating a `GPUParticles3D` per slip event is an allocation storm; it will show up as frame-time spikes on Min-tier, and the CI orphan-node gate will catch it as a leak.

**Colour independence:** granite sparks are orange and scree dust is pale grey — two events distinguished primarily by hue. Give them distinct particle *shapes* (sparks: long streaks; dust: soft billows) so the cue survives deuteranopia.

---

## 3. Haptics — launch-blocking

This was absent from every prior draft. It is the highest leverage-per-day feedback system on a mobile sim: it transmits traction loss through a channel that costs no frame budget and no screen real estate.

### 3.1 Events

| Event | Pattern | Priority | Amplitude source |
|---|---|---|---|
| Traction loss | sustained low hum, 30–45 Hz | 2 | `clamp(slip_ratio − optimal, 0, 1)` |
| Clutch pop engagement | single sharp transient, 40 ms | 1 | `pop_rev_scale` |
| Rim strike | knock, 2 pulses 30 ms apart | 1 | impact impulse / 1000 |
| Suspension bottom-out | double-thump, 60 ms apart | 1 | 1.0 |
| Dab contact | soft tap, 25 ms | 3 | 0.6 |
| POP-window entry | single light tick | 3 | 0.4 |

### 3.2 Implementation

- **v1:** `Input.vibrate_handheld(duration_ms, amplitude)`. Godot maps this to amplitude-controlled `VibrationEffect` on Android API 26+ and `UIImpactFeedbackGenerator`-class feedback on iOS.
- **Rate limit:** max one event per 60 ms, except the sustained traction hum which is a duty-cycled repeating short pulse, not a continuous buzz.
- **Priority:** higher priority pre-empts lower within the limit window. Two simultaneous rim strikes must not queue — they must collapse to one louder event.
- **Settings:** master toggle + intensity slider (0–100%). Persisted with the other control settings.
- **Fallback:** if `OS.has_feature("no_vibrate")` or the user disabled system haptics, everything degrades to audio + visual with no error path.

### 3.3 Gates

| Gate | Assertion |
|---|---|
| AT-HAP-01 | Sustained traction loss produces ≥ 3 discrete pulses over a 1 s slide, not a single long buzz |
| AT-HAP-02 | Rate limiter never exceeds 16 events/s under worst-case trigger spam |
| AT-HAP-03 | Disabling haptics in Settings produces zero calls to `vibrate_handheld` (assert on a mock) |

---

## 4. Rider IK
Visual only. **`rider_ik.gd` applies no forces** (`05_PHYSICS.md` §8).

| Parameter | Value | Role |
|---|---|---|
| `hip_fore_aft_travel_m` | 0.32 | pelvis follow of `weight_input.y` |
| `hip_lateral_shift_m` | 0.18 | pelvis follow of lean |
| `torso_lean_counter_factor` | 0.45 | keeps torso upright under roll |
| `ik_blend_speed` | 12.0 | smoothing |
| `dab_trigger_roll_deg` | 24.0 | context dab reach |
| `dab_ray_length_m` | 0.85 | terrain probe for foot placement |

Dab logic: `can_dab = forward_speed ≤ dab_max_speed_mps (3.5)`; the reach is visual, the physics dab torque comes from `bike_controller`. The IK emits `dab_requested`; the controller owns the impulse and the counter.

**Pre-committed fallback (v1.2, Directive 12).** `SkeletonIK3D` was deprecated in Godot 4.x in favour of per-bone `Node3D` manipulation. If the pinned 4.4.x build warns on it, the accepted fallback is a **manual two-bone limb solve** driving the pelvis and foot targets directly — analytic two-bone IK, computed in `rider_ik.gd`, with no scene-graph IK node. **This decision is made now, in writing, so M2.4 cannot reopen it.** The fallback is not a downgrade: the pelvis and feet are the only two chains the visual needs, and a two-bone solve is roughly 20 lines of maths with better control over the blend speed than the deprecated node provided.

If *both* paths fail — which would mean the skeleton cannot be driven per-frame at cost — the escalation is to bake the attack-stance and dab poses as two blended animation clips. That is a worse visual and a recorded last resort, not an option to be chosen at M2.4.

---

## 5. Analytics and compliance

### 5.1 Analytics events — must map to the M0.4 gates

If an event does not feed a gate, it does not ship. This is the difference between telemetry and a data landfill.

| Event | Fields | Feeds |
|---|---|---|
| `session_start` | `cause: cold \| resume \| restart` | voluntary-repeat gate |
| `tutorial_step` | `step_id, completed, attempts, t_since_start` | tutorial-completion gate (≥ 40%) |
| `trial_start` / `trial_end` | `trial_id, score, dabs, crashes, duration` | retention, economy sim validation |
| `crash` | `cause: tilt \| impact \| abyss, obstacle_id, speed` | difficulty tuning, per-obstacle clear rate |
| `control_mode` | `mode: essential \| advanced \| sim` | validates the channel-budget decision |
| `settings_change` | `key, from, to` | accessibility adoption, control complaints |
| `iap_purchase` | `sku, result, source` | monetization funnel |
| `quote_perf` | `fps_p50, fps_p05, physics_ms_p95, tier` | thermal and budget regressions in the wild |

No PII. No advertising identifier. No third-party ad SDK in v1.

### 5.2 Crash reporting

Firebase Crashlytics or Sentry. Native crashes (a Jolt assertion, a Vulkan driver fault) are the ones that matter and GDScript logging will not catch them. Wire natively at M1.1, not at M3.4.

### 5.3 Privacy

| Requirement | Detail |
|---|---|
| iOS ATT | Prompt only if analytics is enabled; analytics off by default until consent |
| Play Data Safety | Declare: device identifiers (no), crash logs (yes), app interactions (yes) |
| Consent | Explicit, revocable, and honoured immediately |
| Data deletion | Account-free design; cloud save is user-scoped, deletion via platform |
| COPPA/GDPR-K | No behavioural advertising, no chat, no UGC — keeps the game out of child-directed data collection entirely |

### 5.4 Store compliance checklist (M3.4)

- [ ] Play Data Safety form submitted and consistent with the analytics event list
- [ ] iOS privacy manifest (`PrivacyInfo.xcprivacy`) declaring required-reason APIs
- [ ] `NSMotionUsageDescription` present and explanatory
- [ ] Restore Purchases flow tested on a clean install
- [ ] Pre-launch report: zero crashes, 16 KB alignment confirmed
- [ ] Age rating: no violence, no purchases-loot-box (credits are direct, not randomised)
- [ ] Cloud save opt-out exists
