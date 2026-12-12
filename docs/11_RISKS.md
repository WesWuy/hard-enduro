# 11 — Risks, Open Questions, Kill Gates

---

## 1. Ordered risk register

Ranked by *cost if wrong* × *probability*, not by how interesting the engineering is.

| # | Risk | P | Impact | Mitigation | Status |
|---|---|---|---|---|---|
| R1 | **Control ergonomics fail.** No variant is playable for 3 minutes on a bumpy trail. | M | Fatal | M0.1 with 5 variants and a numeric decision rule; halt if < 60% | **Open, blocking** |
| R2 | **Retention never materialises.** Physics demo, not a game. | M | Fatal | M0.4 gates; daily trial; rival ghosts; no content-only fixes | Open |
| R3 | **16 KB alignment requires an engine rebuild** discovered at M3.2. | M | Severe | M0.3 audit before Phase One | **Materialised 2026-12-12: M0.3 failed. Template rebuild moved to Phase Two** |
| R4 | Gyro frame is not what anyone assumed; input layer needs rework. | M | High | M0.2 frozen table | **Open, 2 h to resolve** |
| R5 | 60 FPS on Min-tier is unreachable with 180 kg Jolt bodies + 2 shapecasts. | M | High | Tier ladder; 60 Hz physics; M1.4 device profile before content | Open |
| R6 | Front-wheel loft is untunable — the pop couple does not produce a controllable arc. | M | High | **v1.2:** corrected band is 1300–2200 Nm (was 900–1500). Chosen 1800 Nm / 0.45 s gives a 0.41 s lift. AT-WHL-01/04 at M1.3 decides. | Open |
| R7 | Android audio latency makes the blip unlearnable by ear. | M | Medium | Boot probe + visual cue fallback | Mitigated by design |
| R8 | Economy mispriced; players hit the 300cc wall in 4 h or 30 h. | H | Medium | `tools/economy_sim.py` before any price ships | Open |
| R9 | Ghost replay exceeds 35 KB and needs a format change. | M | Low | Measure at M3.3; drop to 10 Hz if needed | Open |
| R10 | **Art cost for 3 biomes.** Unity-class artists may be unavailable or unaffordable; terrain art, not code, is the real production cost. | H | High | **v1.2: owner `art_lead` (TBD by name), decision deadline end of M1.** Decision structure in §1.1 below. | **Open, owned, deadline set** |
| R11 | **Crank-side torque model changes feel.** 3.6× more wheel torque in 1st, re-tuned throttle curve. | M | Medium | `AT-DRV-01..03` re-run at M1.3; the 2.60 exponent is a starting point validated by playtest | Open |
| R12 | **Trademark clearance on the working title blocks store listing design.** | M | Severe | `07_PROGRESSION.md` §9. Filed at M2; rename after listing assets is a full rebuild | **Open, blocking at M3.2** |
| R13 | **Warm start regresses** — the 1.5 s resume budget is missed because the checkpoint restore re-instantiates the trail. | M | Medium | `AT-PERF-WARM-START` on Min-tier at M1.4; the fix is checkpoint state, not preloading more | Open |
| R14 | **Art standard vs Min-tier perf.** Per-pixel lighting and the post budget are authorized on trust; the device farm has not measured them. | M | Medium | M3.4 measurement; fallback is a documented quality tier, not vertex lighting | Open |

`P` = probability, `M` = medium, `H` = high.

### 1.1 R10 decision structure (Directive 12)

R10 is not "hire artists". It is a choice between three options, each of which changes what `12_ART_STANDARD.md` must say.

| Option | What it means | Effect on the art standard | Cost signal |
|---|---|---|---|
| **A — Contract artists** | 1–2 external environment artists, 3 biomes, 4–6 months | Standard as written is viable: full PBR, lightmaps, boards required | Highest cash, lowest schedule risk |
| **B — Asset packs** | Licensed terrain/rock libraries, re-textured to the biome scripts | Standard gains a "source assets may be re-graded but not re-authored" clause; value/chroma compliance becomes a filtering job, not a painting job | Moderate cash, high integration and consistency risk |
| **C — Stylization downgrade** | Deliberately reduced fidelity: flat tonal bands, less normal detail, stronger silhouettes | Standard must be **rewritten** — the PBR ranges in §5 become optional, and §7 readability becomes the primary art mechanism rather than a gate on top of it | Lowest cost, largest product change |

**The art standard is written FOR whichever answer wins.** Option C is not a failure mode; it is a legitimate answer that produces a coherent-looking game for a fraction of the cost. What is not legitimate is choosing C and keeping a spec that demands lightmapped PBR granite — that produces a game that looks like a failed attempt at A.

**Decision deadline: end of M1.** By then the greybox trail exists, and the board-versus-greybox gap is measurable rather than argued. If no decision is made by end of M1, the default is **C**, because an undecided art budget becomes option C by accident and by then it will look like a downgrade instead of a choice.

---

## 2. Decisions deliberately deferred

| Decision | Deferred to | Why |
|---|---|---|
| Full combined-slip tire model | post-playtest | The scalar budget fixes the exploit; feel iteration needs players, not physics |
| 120 Hz physics | M1.4 measurement | Doubles cost for a benefit CCD may already deliver |
| CoreHaptics custom waveforms (iOS GDExtension) | post-launch | `vibrate_handheld` covers v1 |
| Custom leaderboard backend | never, unless D7 fails | RevenueCat + platform leaderboards |
| Multiplayer / asynchronous races | post-launch | Ghosts give most of the social value for a fraction of the cost |
| iOS ODR | dropped | D5 |
| Native (sub-)subsystems in Rust | post-M1.4 profiling | gated on the three preconditions in `04_PLATFORM.md` §1.2; sanctioned only as a GDExtension behind `WheelState`, never as an engine replacement |

---

## 3. Open questions — each needs an owner and a date

| # | Question | Blocks | Owner | Status |
|---|---|---|---|---|
| Q1 | Which control variant ships? | everything | — | open |
| Q2 | Does the stock 4.4 export template meet 16 KB alignment? | M3.2 | — | **ANSWERED 2026-12-12: no, 4 KB.** See `10_MILESTONES.md` M3.2 |
| Q3 | What frame does `Input.get_gravity()` report in landscape? | input layer | — | open |
| Q4 | Is a 125cc two-stroke rideable on the 30° ramp with realistic gearing? | first-hour experience | physics | **ANSWERED at v1.2** — see §3.1 |
| Q5 | Does the ribbon cross-section produce a trail, or a surface with invisible lips? | M2.2 | — | open |
| Q6 | What is the real art production cost for 3 biomes? | schedule, budget | art_lead | open — folds into R10 |
| Q7 | At what grade does 60 Hz + CCD stop tunnelling, and does 0.35 m risers at 8 m/s pass? | D2 | — | open |
| Q8 | Does the `sim` balance preset hold 42° at all, or only 30°? | the "simulation" claim | — | open |
| Q9 | **Does the economy get repriced, or do the published hour targets change?** The sim proves the placeholder prices cannot satisfy all three targets by scaling (`00_HANDOVER.md` §6). Repricing is a human decision requiring its own PR. | M3 progression content, IAP copy | economy | **open — blocked on human** |
| Q10 | Does the reference-board policy survive contact with an art budget of unknown size? | M3.1 art production | art_lead | open — folds into R10 |

### 3.1 Q4 answered — 125cc gearing under the crank-side model (Directive 2)

Answered by the new model rather than by opinion. 125cc: `crank_torque = 42 Nm`, `gear_ratios_125cc[0] = 3.00` (taller than the 300cc's 2.65, to compensate for the lower crank torque).

**Tractive capacity.** Combined mass `96 + 75 = 171 kg`, weight `1677 N`, rear share 0.55 → `normal_load = 922 N`.

| Surface | μ | Rear capacity `N·μ` | Force needed to hold 30° (`m·g·sin30°`) | Verdict |
|---|---|---|---|---|
| GRIPPY_GRANITE | 1.35 | 1245 N | 839 N | **clears, 48% margin** |
| PACKED_DIRT | 0.95 | 876 N | 839 N | **clears, 4.4% margin** — marginal |
| LOOSE_SCREE | 0.72 | 664 N | 839 N | **fails, −21%** |

**Answer: yes on the gym's `DirtApproachRamp` (packed dirt, 30°), by 4.4%.** Granite is comfortable. Scree is not climbable at 30° on the starter bike, which is the correct design outcome: it gives the 125cc a real limitation and gives the 250cc a reason to exist.

**Caveat on the rear normal load (added at v1.2.1, Directive 17b).** The figures above take the rear normal load as the *static* 0.55 weight share (`922 N`). On a 30° grade, longitudinal load transfer shifts additional normal load onto the rear contact patch, so the real capacity on every row is somewhat higher than shown — these margins are **conservative lower bounds**, not exact predictions. The direction of every verdict is unchanged: dirt still only just clears, and scree still fails by a margin wide enough that load transfer cannot rescue it. The numbers are left conservative on purpose, because a gate that passes only when you assume favourable load transfer is a gate that will fail on a device.

**Consequences recorded:**
1. `gear_ratios_125cc[0] = 3.00` is **load-bearing and must not be "normalised"** to the 300cc's 2.65. At 2.65 the 125cc's 1st-gear wheel torque falls to `1168.6 Nm = 3652 N`, and the dirt margin collapses from 4.4% to under 1% once rolling resistance (`35 N`) is included.
2. `M2.3` must not place any `LOOSE_SCREE` section at ≥ 30° before the 250cc unlock. This is now a content rule, not a tuning note.
3. The 4.4% packed-dirt margin is thin enough that `AT-WHL-01`-style grip variance (tire compound, pressure psi) can erase it. If M1.3 testing shows the 125cc stalling out on the approach ramp, the fix is the compound, not the gear ratio — the gear ratio is already at the limit of what "realistic gearing" allows.

---

## 4. Kill gates

Written conditions under which the project stops or changes shape. A project without kill gates does not make decisions; it accumulates work.

| Gate | Threshold | Consequence |
|---|---|---|
| **K1 — Control** | no M0.1 variant reaches 60% clean completion on the 12″ log with untrained testers | halt; redesign controls; do not build content |
| **K2 — Tutorial** | < 40% first-session tutorial completion at ≥ 200 closed-test installs | halt feature work; redo onboarding |
| **K3 — Repeat** | < 60% voluntary repeat sessions | halt content; the loop is not a loop |
| **K4 — Retention** | D1 < 25% after two iterations | stop; the genre premise is wrong for this market |
| **K5 — Performance** | Min-tier cannot hold 58 FPS p95 at 0.70 render scale | cut systems until it does; physics does not expand |
| **K6 — Cost** | 16 KB rebuild exceeds schedule by > 4 weeks | descope to `minSdk` where alignment is not enforced, document the ceiling |

**Rule:** two consecutive failed iterations on a gate halts feature work. Iterations are counted, not vibes.

---

## 5. What this document deliberately is not

| Not included | Why |
|---|---|
| Competitor analysis | v1.0 §5 was a reading list. It does not build anything. Keep it in a design journal. |
| Millisecond budget per subsystem at 120 Hz | measured, not declared (D2) |
| Full reference GDScript | the defect vector. See `00_HANDOVER.md` §2. |
| Marketing copy or positioning | not a build input; belongs in the store listing |
| A 5-year roadmap | a 12-month roadmap you will rewrite in month 3 is more honest |
