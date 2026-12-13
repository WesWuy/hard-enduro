# 02 — M0: Feasibility Gate

**Execute before Phase One. Everything here is throwaway code.** Nothing in M1–M3 starts until M0.1 reports a winner and M0.4 is signed.

Total budget: **3 days of engineering + 1 day of testing.** This is the cheapest four days in the project and the only place where a wrong answer is still free to fix.

---

## M0.1 — Control ergonomics prototype (3 days) — **BLOCKING**

### The problem M0.1 answers

The v1.0 scheme demands eight concurrent channels on two thumbs:

| Channel | Kind | Thumb |
|---|---|---|
| Gyro lean | continuous | device |
| Fore/aft weight | continuous | left |
| Lateral weight | continuous | left |
| Throttle | continuous | right |
| Clutch hold → release | continuous + timing | right |
| Front brake | continuous | left |
| Rear brake | continuous | left |
| Foot dab | discrete | left |

That is six continuous channels. Shipped touchscreen trials-adjacent games converge on two to three. **No amount of physics work rescues a control surface a human cannot operate on a bumpy trail.**

### The build

One scene. Flat plane, one 12″ log, one 22° sidehill. Placeholder bike. No art, no audio, no menu. Reuse the same physics pipeline for all variants — only the input layer swaps (`BikePhysicsPipeline` takes an `InputProvider` interface, so this is a one-line substitution; prove that abstraction now or you never will).

### The variants

| Variant | Steering | Throttle | Brake | Clutch | Weight shift | Dab | Continuous channels |
|---|---|---|---|---|---|---|---|
| **A — v1.0 spec** | gyro | slider | 2 sliders | hold + release | 2-axis pad | button | 6 |
| **B — thumb** | left virtual stick | slider | 2 sliders | hold + release | 2-axis pad | button | 6 |
| **C — thumb + assist** | left stick | slider | 1 merged | hold + release | auto | auto + button | 4 |
| **D — reduced-channel** | left stick *or* gyro | slider | 1 merged | **single POP button** (auto-spools to the pop window, then releases) | auto | auto + button | **3** |

Variant **D** is the one both v1.0 and the prior review missed. It drops the hardest thing to learn — hold the clutch while sweeping throttle into a rev band, then release at the right instant — into one tap that performs the whole sequence, with the rev-band timing handled by the game. It keeps the *feel* of a clutch pop and removes a channel.

Test D with gyro steering **and** stick steering as D₁ and D₂. That is five variants total.

### Protocol

- 3–5 testers. At least one who has never played a trials game.
- Each tester plays all variants in a Latin-square order (counterbalance learning).
- Per variant, per obstacle, record: clean completion (boolean), attempts to first clean, `time_to_clean`, `pop_used`, 1–5 comfort rating, abandoned-run count.
- **Clean completion (v1.3.3, D-027):** the finish is reached with 0 resets and no crash.
- **`pop_used` (v1.3.3, D-028):** Y if clutch or POP was fired before the front tyre touched the log. The 12″ log and the course are unchanged.
- **`time_to_clean`** is the secondary metric.
- **Both ways:** every tester attempts the log once rolling and once popping, per variant, and at least two attempts on every other obstacle.
- **Minimum n:** `n_min = 2 × testers` attempts per variant per obstacle (3 testers: 6). A log cell is scored only if at least 3 of its attempts have `pop_used = Y`; otherwise record INSUFFICIENT.
- Video-screen record one run per variant so the timing failures are visible afterwards.
- **Run on physical hardware, on both an iPhone and a mid-tier Android.** Not the editor, not a simulator.

### Decision rule — commit to this before testing

1. Score each variant by a composite clean rate: the log rate is clean ÷ attempts counted only over attempts with `pop_used = Y`; the sidehill rate is clean ÷ attempts over all attempts; the composite is the mean of the two rates. Ship the variant with the highest composite.
2. Tie-break on fewest continuous channels.
3. If variant A (gyro) wins outright and D₁ is within 10 percentage points of A's composite, ship **D₁** anyway — fewer channels is worth 10 points because it lowers the skill floor for the store funnel.
4. If no variant exceeds **60% clean completion** on the 12″ log with untrained testers, counting only attempts with `pop_used = Y` (clean ÷ attempted), the control problem is unsolved. Halt. Do not proceed to M1. Rework controls.
5. Record the winner, the numbers, and the date at the top of `03_CONTROLS.md`.

**What gets substituted:** the input layer only. `05_PHYSICS.md` is written so that every physics subsystem consumes `target_roll`, `raw_throttle`, `brake_input`, `weight_input` — not device sensors. A gyro→stick swap must not touch balance, suspension, drivetrain, or surfaces. If it does, the abstraction is leaking and that is itself a finding.

---

## M0.2 — Gyro orientation frame spike (2 hours)

**Order:** M0.2 runs before the M0.1 tester session; the gyro variants cannot steer without its table.

**Question:** what coordinate frame does `Input.get_gravity()` report in, on each platform, at each screen orientation, with the app locked to landscape?

**Method:** minimal Godot 4.4 project. Log `Input.get_gravity()`, `Input.get_accelerometer()`, `DisplayServer.screen_get_orientation()`, and `DisplayServer.window_get_size()` once per second. Hold the device at six known attitudes on a table with a protractor shim:

| # | Attitude |
|---|---|
| 1 | Landscape-left, flat on table |
| 2 | Landscape-left, tilted 45° toward the user |
| 3 | Landscape-right, flat on table |
| 4 | Portrait, flat on table |
| 5 | Landscape-left, right edge 45° down |
| 6 | Landscape-right, right edge 45° down |

Attitudes 1 to 4 give no sideways roll, so they cannot show the lateral axis; 5 and 6 do (v1.3.3, D-029). The game locks to one landscape (v1.3.5, D-033): attitude 6 (the other landscape rotation) is unreachable in play. Record it as evidence, do not assert it; the frozen table is five attitudes per platform.

Run on one Android device and one iPhone. Also test with auto-rotate locked both ways.

**Deliverable:** a frozen lookup table, pasted into `03_CONTROLS.md` §4, of the form "on Android, with orientation `SCREEN_LANDSCAPE` and positive gravity.x → lateral axis is …". Agents implement `_remap_device_gravity_to_screen()` from that table literally. **Do not improvise a remap. Do not assume `gravity.x` is lateral.**

If the platform already pre-rotates (so the remap is identity), record that — an identity map is a valid, valuable answer.

**Acceptance:** `tests/unit/test_gyro_mapping.gd` reproduces every row of the frozen table.

---

## M0.3 — Export template 16 KB page alignment audit (1 hour)

**Question:** is the stock Godot 4.4 Android export template already 16 KB aligned, so that Gradle flags are unnecessary, or is a source rebuild required?

**Method:**

```
# from an exported APK/AAB, or the template directly
llvm-objdump -p libgodot_android.so | grep -A1 LOAD
```

Assert every `LOAD` segment has `align 2^14` (16384).

Also record the same for any GDExtension `.so` you intend to ship. If you end up vendoring none — which D1 makes the default — say so.

**Outcomes:**

| Result | Consequence |
|---|---|
| All segments align 2^14 | M3.2 needs no engine rebuild. Gradle flags are belt-and-braces. Record and move on. |
| Any segment below 2^14 | **M3.2 is rewritten as "rebuild the Godot export template with `-Wl,-z,max-page-size=16384`"** and that work moves into Phase Two, not Phase Three. Discovering this at M3.2 is a multi-week schedule break. |
| Cannot determine | Treat as failure. Assume rebuild required. |

**Acceptance:** result and command output recorded in `10_MILESTONES.md` M3.2 before Phase One begins.

---

## M0.4 — Product kill gate (numeric, binding) — **BLOCKING at closed testing**

The project needs a written condition under which it stops. Two prior drafts of this document had none, which is how a project spends eighteen months building a physics engine for a game nobody plays twice.

**Gates, measured at closed testing on a cohort of ≥ 200 first-session installs:**

| Gate | Threshold | Measurement |
|---|---|---|
| Tutorial completion | ≥ 40% of first-session players complete the tutorial obstacle set | analytics funnel event |
| Voluntary repeat | ≥ 60% of sessions are non-forced restarts | session-start event with cause |
| D1 retention | ≥ 25% | standard |
| D7 retention | ≥ 8% | standard |
| Crash-free sessions | ≥ 99.0% | Crashlytics / Play Vitals |
| Session length median | ≥ 4 min | standard |

**Rule:** two consecutive failed iterations on any gate halts feature work and returns the team to the control loop and the onboarding, not to content. This gate takes precedence over every content milestone in `10_MILESTONES.md`. Record it in the risk register and in the store-release checklist.

**Anti-rule:** do not add content to fix a retention failure. Adding trials to a game whose controls frustrate people multiplies the frustration.

---

## M0 exit checklist

- [ ] M0.1 winner recorded in `03_CONTROLS.md` with numbers
- [ ] M0.1 clean-completion ≥ 60% (or halt)
- [ ] M0.2 frozen orientation table in `03_CONTROLS.md` §4
- [ ] M0.2 `test_gyro_mapping.gd` green
- [ ] M0.3 alignment result recorded in `10_MILESTONES.md`
- [ ] M0.4 gates copied into the store-release checklist and acknowledged in writing
- [ ] `tuning.json` balance preset selected (assist or sim) per M0.1 variant
- [ ] Device fleet: at least one Min-tier Android and one Min-tier iPhone in hand
