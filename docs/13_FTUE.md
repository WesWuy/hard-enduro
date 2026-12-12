# 13 — First-Time User Experience (FTUE)

**New section at v1.2 (Directive 8). Authority: CRITICAL.**
The first 90 seconds decide whether the M0.4 tutorial gate (≥ 40% completion) is reachable at all. Everything here is gated by acceptance tests, not by taste.

Parameters: `config/tuning.json → ftue`.

---

## 1. Design constraints

| Constraint | Value | Why |
|---|---|---|
| Time to first POP | ≤ **45 s** | The clutch pop is the identity mechanic. A player who has not popped by 45 s has not seen the game. |
| Words per tutorial screen | ≤ **12** | Above 12, players read instead of playing, and the timer-driven trial punishes reading. |
| Concepts per obstacle | exactly **1** | A berm that also teaches POP teaches neither. |
| Intro camera state | ≤ **8 s** before player control | Longer reads as a cutscene on a game the player already installed. |
| Camera ramp-in | **6 s** from intro framing to full chase | A hard cut to chase cam is a disorientation spike on first contact. |
| Respawn | ≤ **2 s** | Inherited from AT-RUN-02. The FTUE must not spend this budget on a death cam. |
| Text walls | **zero** | No modal, no popup, no scroll. |

---

## 2. The 90-second beat sheet

| t (s) | On screen | Teaching | Text (≤ 12 words) | Pass condition |
|---|---|---|---|---|
| 0–6 | Bike stationary at trailhead, low wide intro framing, slow push in | orientation | — | — |
| 6–8 | Camera begins ramp-in; steer input accepted | — | — | input latency ≤ 50 ms measured from t=6 |
| 8–20 | Wide packed-dirt berm, gentle S | **steer** | "Lean to steer. Follow the trail." (6) | player completes the berm within 12 s |
| 20–30 | Straight climb, 12° | **throttle** | "Hold throttle to climb." (5) | player reaches the top |
| 30–45 | Flat approach, one 12″ log centred | **POP** | "Tap POP at the log." (5) | **first successful pop ≤ 45 s** |
| 45–60 | Second 12″ log, slightly tighter approach | POP repetition | — (prompt already dismissed) | 2 of 2 logs cleared |
| 60–75 | 12° descent with one rut | **brake** | "Pull back to slow down." (5) | descent completed without a crash |
| 75–90 | Short climb, mixed log + rut | synthesis | — | finish gate reached |

**One obstacle per concept, in order:** berm (steer), climb (throttle), log (POP), rut-descent (brake), mixed (synthesis). Five obstacles, five distinct lessons, no overlap.

**Why POP arrives at 30 s and not earlier:** the player needs a working steer and throttle before a pop technique means anything. Moving POP earlier produces a player who pops randomly and concludes the control is unresponsive. 30 s launch, 45 s hard deadline, 15 s of tolerance for fumbling.

---

## 3. Prompt presentation

| Rule | Spec |
|---|---|
| Position | Top-centre, inside the sightline corridor's **exclusion band** (`y < 0.18`, `x 0.30–0.70`) so it never occludes the trail |
| Form | One line, no box, 85% white, 1 px dark outline for legibility over any biome |
| Entry | Fade in 200 ms |
| Dismissal | Fades out 300 ms after the associated action succeeds, or after 12 s of no progress, whichever comes first |
| Repetition | A dismissed prompt never returns. A failed prompt re-shows **once**, then stops — nagging is worse than missing |
| Localization | String keys from day one; German and Portuguese run 30–40% longer, so the layout must tolerate 16 words |

**Hard rule:** no screen may exceed 12 words. The gate is automated (`AT-ONB-NO-TEXT`), scanning every string in the tutorial flow.

---

## 4. Camera ramp-in

```
t 6–8 s    intro state: height 2.4 m, distance 5.0 m, pitch −8°, no look-ahead
t 8–12 s   interpolate to chase: distance 5.0 → 3.6 m, height 2.4 → 1.55 m
t 12+ s    full chase cam, §06 §1 behaviour, predictive slope enabled
```

Look-ahead slope probing is **disabled until t = 12 s**. On first contact the player is on a flat berm, and a predictive camera that pitches for a 30° climb it can see but the player has not yet reached reads as a camera fault.

Roll follow stays at the normal `0.08` factor throughout. Never introduce an intro cinematics roll — it is the fastest way to make a first-time player motion sick before they have learned the controls.

---

## 5. Failure and retry presentation

**Decision: instant cut. No death camera in v1.**

| Stage | Duration | Presentation |
|---|---|---|
| Crash detected | 0 ms | screen desaturates over 120 ms, audio cuts to a single low thud |
| Cut | 120 ms | hard cut to the last checkpoint. No orbit, no slow-mo, no zoom to the rider |
| Fade in | 180 ms | from black over the respawned bike |
| Control returned | **≤ 2.0 s from crash detection** | |

**Why no death cam:** a death cam costs 1–2 s of the 2 s budget and, in a fail-repeat genre, the player will see it 200 times. The 201st time is not drama, it is latency. Hard Enduro is a game about the next attempt, so the next attempt starts immediately.

**Consequence for the 2 s budget:** AT-RUN-01's 2.0 s stays intact *because* the death cam was cut, not in spite of it. If anyone reintroduces a crash animation, the budget breaks and the gate will say so.

**Retry honesty:** the respawn puts the player at the checkpoint with velocity zeroed and RPM at idle, exactly as the spec says. No "helpful" forward nudge, no auto-throttle. A player who respawns into motion they did not command learns the wrong lesson about the controls.

---

## 6. Trial 1–3 difficulty gradient

| Trial | Grade | Obstacles | New mechanic introduced | Target clear rate (first session) |
|---|---|---|---|---|
| **1 — Trailhead** | 0° | 5 | steer, throttle, POP, brake | ≥ 80% |
| **2 — First Climb** | 12° | 7 | sustained climb, off-camber entry | ≥ 55% |
| **3 — Step Up** | 30° | 9 | consecutive pops, weight shift matters | ≥ 30% |

Each trial adds **at most one** new mechanic. Trial 3 is where Essential mode's POP automation is expected to start failing for players who have not learned timing — that is the intended difficulty wall, and it is the point at which Advanced mode becomes attractive.

**Do not add a fourth mechanic before trial 6.** The tutorial teaches four things in 90 seconds; the next two trials are for practising them, not for adding more.

---

## 7. Analytics hooks

Every beat emits a `tutorial_step` event (`08_FEEDBACK.md` §5.1) with `step_id`, `completed`, `attempts`, `t_since_start`. These feed the M0.4 tutorial gate directly. If instrumentation is missing, the gate cannot be measured and Phase Three cannot be released — so instrumentation ships in M1.4, not M3.

| Event field | Values |
|---|---|
| `step_id` | `steer`, `throttle`, `pop`, `brake`, `synthesis` |
| `completed` | bool |
| `attempts` | int |
| `t_since_start` | float, seconds |
| `control_mode` | `essential`, `advanced`, `sim` |

---

## 8. Gates

| Gate | Assertion |
|---|---|
| **AT-ONB-POP-45S** | From first input accepted, a successful clutch pop occurs at `t ≤ 45.0 s` for ≥ 80% of first-session testers (n ≥ 20), measured from analytics, not from a scripted run |
| **AT-ONB-NO-TEXT** | Every tutorial string ≤ 12 words; zero modal/popup/scroll screens; asserted by scanning the tutorial string table |
| **AT-ONB-RESPAWN-2S** | Crash → control returned ≤ 2.0 s wall clock on Min-tier, with the death-cam removal in place |
| **AT-ONB-CAMERA-01** | Camera reaches full chase framing by `t = 12 s`; no roll is applied during 8–12 s; look-ahead probing is inactive before `t = 12 s` |
| **AT-ONB-GRADIENT-01** | Trial 1–3 clear rates on a 20-tester first session satisfy the §6 targets; a trial missing its target by > 10 points is re-tuned before M3.1 content expands |
