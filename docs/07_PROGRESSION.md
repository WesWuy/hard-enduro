# 07 — Progression, Economy, Monetization, Retention

---

## 1. Displacement ladder

| Tier | Wet mass | Crank torque | Gearbox (1–6) | Flywheel inertia | Unlock | Character |
|---|---|---|---|---|---|---|
| 125cc 2-stroke | 96 kg | **42 Nm** | 3.00, 2.30, 1.80, 1.45, 1.18, 0.98 | 0.032 kg·m² | Free | Lowest roll inertia; demands momentum and clutch discipline; stalls easily |
| 200/250cc 2-stroke | 102 kg | **48 Nm** | 2.55, 1.98, 1.60, 1.32, 1.10, 0.94 | 0.039 kg·m² | 28,000 cr | Balanced; tractable mid-range for scree and slabs |
| 300cc 2-stroke | 105 kg | **55 Nm** | 2.65, 2.05, 1.65, 1.35, 1.12, 0.95 | 0.045 kg·m² | 65,000 cr | Baseline in `tuning.json`; maximum lugging and pop energy |

**Torque is stated crank-side from v1.2 (Directive 2).** The rear-wheel figures this table used to carry (260 / 365 / 420 Nm) were the values that caused the crank/wheel frame ambiguity resolved in `05_PHYSICS.md` §7.1. Per-class **gearbox ratios are now parameters**, because the crank-side model makes wheel torque a function of the gear.

**Frame note — pop values are not crank-side.** `clutch_pop_impulse_torque` (580 baseline / 420 on the 125cc) and `clutch_pop_pitch_couple_nm` model *stored flywheel energy*, not engine torque. They are applied at the rear wheel and the chassis respectively and are **not** multiplied by the gear path. Mixing them into the crank-side chain would make the pop 30× too large.

**125cc pop values are not a second default.** 125cc uses `clutch_pop_min_rpm = 6200` and `clutch_pop_impulse_torque = 420` as `BikeSpecResource` overrides. The global default stays 5500 / 580 (D8). v1.0 had 5500, 6200, 4600 and 630 all claiming to be the value.

**125cc gearing — resolved at v1.2.** The old note here asked whether the starter bike could clear the 30° ramp and warned that its gearing must not be copied from the 300cc. Both are now answered by the crank-side model (`11_RISKS.md` §3.1): with `gear_ratios_125cc[0] = 3.00` the 125cc clears 30° on `PACKED_DIRT` by 4.4% and on `GRIPPY_GRANITE` by 48%, and **cannot** climb 30° `LOOSE_SCREE` at all. The 3.00 first gear is load-bearing; normalising it to the 300cc's 2.65 erases the dirt margin. Content rule: no `LOOSE_SCREE` section at ≥ 30° before the 250cc unlock.

---

## 2. Upgrades — modifiers, never replacements

Four categories × three tiers per bike:

| Category | T1 Trail-Prep | T2 Competition | T3 Factory |
|---|---|---|---|
| Protection | skid plate | pipe + rad guards | full HDPE cradle |
| Suspension | cartridge front | bladder rear | factory valving |
| Transmission | 12T/52T gearing | X-ring chain, efficiency | full close-ratio set |
| Clutch / flywheel | +9 oz flywheel | +12 oz + basket | diaphragm + hydraulic |

**Mechanism:** `UpgradePartResource.modifiers: Array[TuningModifier]`, each `{ target: StringName, op: MULTIPLY | ADD, value: float }`. Applied in tier order after the `BikeSpecResource` override.

Worked example — the T3 clutch set on a 300cc:
`clutch_pop_impulse_torque = 580.0 × 1.05 × 1.08 = 657.7 Nm`; `clutch_pop_min_rpm = 5500 × 0.92 × 0.91 = 4604`. The "4600" in v1.0 was this result, presented as if it were a default. It is not.

**Rules:**
- No `SET` operator. Absolute replacement is how v1.0 produced four values for one parameter.
- Modifiers must be commutative within a tier, or ordering must be pinned and tested.
- The effective parameter set is dumped to the debug overlay on demand; AT-PRG-02 compares it against the expected chain.

---

## 3. IAP — buy the integrity, do not build it

### 3.1 v1.0's failure

```
func process_iap_fulfillment(product_id, receipt_token) -> bool:
    if receipt_token.is_empty(): return false
    ...add_credits(380000)...
```

This validates nothing. It is a function that grants 380,000 credits to anyone who calls it with any non-empty string. In a shipped build it is a one-line cheat, and it is also the shape of code that passes review because it *looks* like validation.

### 3.2 Replacement

| Concern | Owner |
|---|---|
| Receipt validation | **RevenueCat** — server-side Play Developer API / App Store Server API |
| Entitlements | RevenueCat, cached locally, re-verified on boot and on foreground |
| Granting credits | `StoreBridge` listener → `grant_credits(sku, transaction_id)` |
| Idempotency | local ledger keyed on `transaction_id`; a replayed transaction grants once |
| Restore purchases | RevenueCat `restorePurchases()`; required by both stores |

**Server-side entitlements are non-negotiable.** A local `credits` counter is a cache. A user who reinstalls, migrates devices, or clears data gets their purchases back or the store rating is decided by that review.

### 3.3 SKUs

| Pack | Price | Credits | Bonus |
|---|---|---|---|
| Starter | $2.99 | 15,000 | — |
| Trail Rider | $9.99 | 55,000 | +10% |
| Factory Team | $19.99 | 125,000 | +25% |
| Pro Paddock | $49.99 | 380,000 | +52% |

**Pricing is a placeholder pending the economy sim and soft-launch elasticity data.** Do not build UI copy around these numbers.

---

## 4. Economy — make it falsifiable

### 4.1 The v1.0 gap

v1.0 scored points and spent credits but never defined the conversion, so `28,000` and `65,000` were unfalsifiable.

### 4.2 Conversion

```
credits = max(min_credits_per_completed_trial, round(score × credits_per_point))
credits_per_point = 0.12   →  clean 10,000-point run = 1,200 cr
```

### 4.3 Targets (binding; prices are not)

| Milestone | Target hours |
|---|---|
| 250cc unlocked | 5–7 |
| 300cc unlocked | 12–16 |
| All bikes + all parts | 18–22 |

**Method:** `tools/economy_sim.py` simulates a median player — 55% clean, 30% one-crash, 15% two-crash, 8 min average attempt-to-clear including retries — and reports hours to each milestone. Tune prices until the targets are met. The sim is a required Phase One deliverable because it is the only thing standing between the economy and vibes.

Sanity check on the current placeholders: 1,200 cr per clean run means 250cc at 28,000 needs ~23 clean-equivalent runs ≈ 3.5–4 h before parts. That lands below the 5–7 h target, so prices will likely rise ~40% or the conversion should drop to 0.09. **Let the sim decide.**

### 4.4 Brackets

Leaderboards partition by displacement **and installed tier signature**:

| Bracket | Entry |
|---|---|
| 125cc Lightweight Cup | 125cc, any parts |
| 250cc Midweight Trophy | 200–250cc, any parts |
| 300cc Open Championship | 300cc, any parts |
| **Stock** subgroups | each class, zero upgrade parts |

**v1.0's guardrail was insufficient.** Partitioning by displacement does not stop a T3-factory 300cc beating a stock 300cc — that gap is larger than 125 vs 250. Stock subgroups are what actually preserve a skill comparison, and they cost one extra filter on a leaderboard query. Call the claim what it is: a bracket system, not a "Fair Competition Guarantee".

---

## 5. Retention — the loop beneath the monetization

v1.0 had a content plan and a monetization plan with no retention mechanism between them. Twelve trials at ~3 min is ~40 minutes of content; a $49.99 ladder sits on top of it. That is a launch-day problem, not a content-volume one.

### 5.1 Daily seeded trial

- One procedure-generated trial per day from the catalog: `seed = yyyyddd`. Deterministic across clients and platforms.
- Same brackets, same leaderboards, resets at local midnight.
- Reward: `×2` credits for the first completion, `×1.5` for the best-of-three.
- Why: it converts "no content left" into "come back tomorrow", and it exercises the procedural generator instead of requiring hand-made content.

### 5.2 Rival ghosts

- Ghost infrastructure already exists for leaderboards (`§6`). Reuse it: race the ghost of the player directly above you, and of any friend.
- On daily trials, one ghost is always the *median* of yesterday's cohort — so a player sees "typical" and "better than me" simultaneously.
- Why: hard enduro is fail-repeat. A rival ghost turns a retry from a chore into a duel. It is the cheapest social mechanic available because the replay system is already paid for.

### 5.3 Skill progression independent of credits

| Signal | Purpose |
|---|---|
| Dab count per run | mastery measure, already scored |
| Clean-run streak | the actual skill ladder; feeds a cosmetic title |
| Bracket percentile | social proof without pay-gating |
| Per-obstacle clear rate | analytics input for difficulty tuning (`08_FEEDBACK.md`) |

Credits measure time; these measure competence. A game where the only progression is currency is a game where skill does not pay.

### 5.4 Gates

| Gate | Assertion |
|---|---|
| AT-RET-01 | Daily trial seed resolves to identical obstacle transforms on two devices |
| AT-RET-02 | Ghost replay ≤ 35 KB for a 3-minute run and interpolates without visible jitter at 60 FPS |
| AT-RET-03 | Bracket submission rejects a run whose bike spec or elapsed time fails hash validation |

---

## 6. Ghost replay format

- **Input-and-state delta stream at 15 Hz**, not full transforms: `{t, pos(3×int16), yaw(int16), roll(int8), speed(int8), flags}`.
- 180 s × 15 Hz = 2,700 keyframes × 13 B ≈ 35 KB before compression. **This is tight and unproven.** Measure at M3.3; if it overshoots, drop to 10 Hz or quantize yaw to int8.
- Records **player inputs as well as state**, so a run can be re-simulated for validation. State alone cannot be validated — it can only be compared.
- Validation is a hash over `(bike_spec_id, parts_signature, total_time, checkpoint_count)`. It catches naive editing, not a determined attacker. Say so; do not overclaim anti-cheat.

---

## 7. Saves

### 7.1 v1.0 failures

- Non-atomic write; an Android kill mid-write loses credits and purchases.
- No schema version, so any future field addition breaks every existing save.
- `Array[String](parsed.get("unlocked", ...))` throws at runtime on a non-String element.
- Category keys serialized via `str()` as `"0"`, `"1"` while the type is `int` — asymmetric round-trip.

### 7.2 Contract

| Requirement | Detail |
|---|---|
| Location | `user://save_data.json` (cache) + platform cloud save (authority for entitlements) |
| Atomicity | write `save_data.json.tmp` → `flush()` → `close()` → `rename` over the target |
| Versioning | `"version": 2`; unknown versions run a migration chain; unknown *future* versions load read-only and refuse to write |
| Defensive parse | `typeof()` checks on every field; per-element coercion with a default; never a hard cast |
| Keys | category as `int` in JSON, matching the enum |
| Cloud | Play Games Saved Games + iCloud Keychain, syncing credits, entitlements, owned parts |
| Conflict | last-write-wins on credits, union on owned parts and entitlements (never lose a purchase) |

### 7.3 Ownership model

v1.0's `equip_part` charged `part.credit_cost` on **every** call and recorded ownership nowhere. Re-equipping a part billed again; the UI could not show what was owned.

```
owned_parts[bike_id][category] = part_id
```

- `acquire_part` charges once; re-equipping an owned part is free.
- Swapping within a category refunds 50% of the outgoing part.
- UI reads `owned_parts`, not charges.
- `installed_upgrades` is derived from `owned_parts` + selection, not stored separately.

### 7.4 Gates

| Gate | Assertion |
|---|---|
| AT-SAV-01 | Save → kill the process mid-write (simulated) → reload: file is either the old version or the new one, never truncated |
| AT-SAV-02 | v1 save file loads through the migration chain and preserves credits and entitlements |
| AT-SAV-03 | Corrupt JSON, wrong types, and missing keys each load to a safe default without a crash |
| AT-SAV-04 | Re-equipping an owned part costs 0 credits |
| AT-SAV-05 | Cloud restore on a fresh install returns all purchases and parts |

---

## 8. Clip export and social share

**New section at v1.2 (Directive 10). Authority: MEDIUM. Phase 3 (M3.3).**

### 8.1 Scope boundary — zero new networking

This feature is **local capture plus the platform share sheet**. No upload endpoint, no account system, no server-side clip storage, no deep links that require a backend. If a future requirement needs any of those, it is a separate decision with its own cost, not an extension of this one.

### 8.2 Rolling replay buffer

| Parameter | Value | Notes |
|---|---|---|
| `clip_buffer_s` | 15.0 | a continuously overwritten 15-second ring buffer |
| `clip_bitrate_mbps` | 8.0 | 15 s ≈ 15 MB resident — acceptable, but it is a real memory cost on Min-tier |
| `clip_max_resolution_height` | 1080 | capped; Min-tier captures at render scale, not upscaled |

Implementation: the platform encoder writes to a ring of preallocated chunks from session start. **Prewarm at load, never allocate at capture time** — same discipline as `06_WORLD.md` §5.1. Capturing must not drop frames: if the encoder misses a chunk, the clip is short rather than stuttered.

**Min-tier decision:** the buffer is allocated at full length only on Target and High. On Min-tier it is 8 s. A 15 s buffer at 8 Mbps on a 4 GB device competing with a Jolt physics step is how you get an ANR report that cannot be reproduced.

### 8.3 Export and overlay

On capture, the last 15 s (or the last 8 s on Min) is muxed with a burned-in overlay and handed to the OS share sheet.

| Overlay element | Placement | Rule |
|---|---|---|
| Score | top-left, `24 px` safe margin | the score **at capture time**, frozen |
| Trial name + bracket | under the score | e.g. `Granite Staircase · 300cc Open` |
| Deaths/dabs | under the trial name | `0 dabs · 0 crashes` — the flex is the clean run, so show it |
| Watermark | bottom-right, `watermark_margin_px = 24` | `watermark_opacity = 0.55` |
| Duration badge | bottom-left | `0:47` |

**Watermark rules:**
- Never in the top-centre or the middle third — that is where the trail sightline and the rider are.
- Never animated. Never over the HUD's POP tile region.
- Opacity capped at `0.55` so it survives recompression on Instagram but does not become the subject.
- The watermark is a **text mark in v1**, not a logo asset. A logo needs trademark clearance (`§9`) and that has not happened yet.

### 8.4 Why this is a retention feature and not marketing

The clip exists so a player can show a friend the specific rock that beat them. That is a fail-repeat social loop, and it costs no networking. Route it through the same insight as rival ghosts (`§5.2`): the interesting unit of content is *one hard section*, not a whole trial.

### 8.5 Gates

| Gate | Assertion |
|---|---|
| AT-SOC-CLIP-01 | Buffer never allocates after session load; zero allocations during a 60 s capture |
| AT-SOC-CLIP-02 | Capture adds ≤ 5% frame-time on Min-tier, measured over 30 consecutive captures |
| AT-SOC-CLIP-03 | Export duration 14.0–15.0 s on Target, 7.0–8.0 s on Min; short clips are truncated, never padded |
| AT-SOC-CLIP-04 | Watermark and overlay never intersect the centre 10% sightline corridor in the exported frame |

---

## 9. Monetization decision register

**New section at v1.2 (Directive 11). Authority: MEDIUM.**

A decision register exists so that "we haven't decided" is a recorded state with an owner and a date, rather than an absence. Every row below is a decision, including the negative ones.

| Item | Decision | Rationale | Owner | Deadline |
|---|---|---|---|---|
| **Rewarded video ads** | **No in v1.** Revisit on soft-launch data. | v1 ships four IAP SKUs on a skill-first economy with a bracket system. An ad loop on a fail-repeat game changes the retry calculus — a player can buy an attempt instead of earning one. That is a different game. | product | soft-launch readout (post-M0.4) |
| **Cosmetics economy** | **Phase 3, design pending.** | Livery/fender/helmet cosmetics are the least coercive monetization available and fit the bracket system. Not designed, not scoped, not costed. | design | M3.1 kickoff |
| **Brand-partnership liveries** | **Investigation ticket open.** | Real-bike OEM licensing (KTM/Husqvarna-adjacent look-alikes are a legal hazard) may be a revenue line *or* a liability. Investigation only; no deal, no timeline. | business | investigation complete by M2 |
| **Trademark clearance on "The Hard Enduro Game"** | **REQUIRED before storefront listing design.** Blocking. | The working title contains two generic terms and one widely used genre label. Whether it is registrable, or whether it collides with an existing mark, is unknown. Store listing assets, app name, bundle ID and domain must not be commissioned until clearance returns. A rename after listing design is a full asset rebuild. | business + legal | **M2** |
| **Loot boxes / randomised purchases** | **No. Permanently.** | Randomised paid rewards invite regulation (Belgium, Netherlands) and store policy review for a game with no content that needs gating. Not revisiting. | product | n/a |
| **Subscription** | **No in v1.** | A 40-minute launch content base cannot support a subscription promise. | product | n/a |

**Blocking dependency, stated plainly:** the trademark row gates store listing design, which gates the M3.2 store submission, which gates launch. It is a legal task on a short clock and it is the only row here that can delay the project by itself.

### 9.1 Gates

| Gate | Assertion |
|---|---|
| AT-BIZ-TM-01 | Trademark clearance report filed before any store listing asset is commissioned; recorded in the release checklist |
| AT-BIZ-IAP-01 | Exactly four SKUs live at v1; no rewarded-video SDK present in the build manifest |

