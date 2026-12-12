# 06 — World, Camera, Test Gym, Run State

---

## 1. Chase camera

### 1.1 Rig

```
TrailCamera (Node3D, top_level = true)
└── YawPivot          — smoothed heading, deadzone 6°
    └── PitchPivot    — predictive slope framing, deadzone 4.5°
        └── SpringArm3D  — 3.60 m, sphere-cast radius 0.25 m
            └── Camera3D — FOV 68° + up to 6° at speed
```

`top_level = true` so the rig tracks position in world space instead of inheriting rigid-body rotation. Without it, a 42° lean or a rock strike yaws the whole horizon and produces motion sickness on a 6″ screen.

**Camera pitch is a framing control, not a physical angle.** `PitchPivot.rotation.x` sets the boom angle; it does not attempt to keep the bike horizontal in frame. Converging those two would fight the lean input.

### 1.2 Predictive slope

Three downward rays at 2.0 m, 4.0 m, `look_ahead_distance = 5.50 m`, weighted `0.20 / 0.35 / 0.45`. Each sample: `θ_i = atan2(hit.y − bike.y, d_i)`; a miss (cliff) reads `−25°`.

```
pitch_base = clamp(slope_deg − 12.0, −38.0, 22.0)

slope >  15°:  target = lerp(pitch_base, slope + climb_bias(−10°), 0.5)
slope < −15°:  target = lerp(pitch_base, slope + descent_bias(−18°), 0.65)
otherwise:     target = pitch_base
```

Deadzone 4.5° absorbs wheelie blips and shock rebound; smoothing is `1 − exp(−3.6·delta)`.

Boom height: `base_height_offset + clamp(|slope|/35, 0, 1) · 0.55`, reaching 2.10 m at ≥ 35° grade.

### 1.3 Speed adaptivity

```
spring_length = base_follow_distance + clamp((speed − 4)/8, 0, 1) · 0.85
fov           = fov_base + clamp((speed − 4)/10, 0, 1) · 6.0
```

If the spring compresses below 1.4 m, alpha-dither the rider model rather than clipping the camera into the frame.

### 1.4 Gates

| Gate | Assertion |
|---|---|
| AT-CAM-01 | A 42° commanded lean on flat ground does not roll the camera horizon beyond ±3.5° |
| AT-CAM-02 | At 12 m/s on `PACKED_DIRT`, FOV reaches ≥ 72° and the spring pulls back ≥ 0.6 m |
| AT-CAM-03 | Camera never intersects terrain across a 60 s replay (raycast from camera to bike, zero hits) |
| AT-CAM-04 | 4:3 iPad aspect: the trail corridor is fully visible; the sightline band `x 0.40–0.60` contains no HUD control |

---

## 2. Procedural singletrack

### 2.1 Spline

| Constraint | Value |
|---|---|
| Waypoint spacing | 8.0 m (5.0–14.0) |
| Ribbon step | 0.50 m |
| Min turn radius | 2.2 m switchback, 4.5 m flowing |
| Tangent handle clamp | 0.35 × segment length (prevents self-intersecting S-kinks) |
| Max climb | 34° |
| Max descent | −38° |
| Cross-slope | ±24° with Hermite banking |
| Tread width | 1.35 m (0.75 m on ridge sections) |
| Rut depth | 0.08–0.16 m concave, 0.35 m berm shoulders |
| Terrain conform | downward raycast to `terrain_collision_mask`, +0.04 m clearance |

**Known gap, carried forward and still open:** v1.0 specified ribbon extrusion as a function of the spline but never defined the ribbon's *cross-section topology* — how many vertices per step, how the rut and berms are triangulated, and how the ribbon blends into Terrain3D at its edges. That is the difference between a trail you can ride and a trail with invisible lips. M2.2 must produce a cross-section diagram before writing extrusion code. Treat this as a design task, not an implementation detail.

### 2.2 Obstacle spawner

Deterministic: `rng.seed = trail_seed` (1337 in CI, `yyyyddd` for daily trials).

| Rule | Value |
|---|---|
| Base density | 0.28 obstacles/m, scaled by `0.8 + difficulty·0.4`, clamped [0.05, 0.55] |
| Checkpoint clearance | 6.0 m before and after |
| Start/finish clearance | 10.0 m |
| Inter-obstacle gap | 3.5 m, 5.5 m after a high-technicality feature or `difficulty ≥ 0.75` |
| Apex exclusion | no step-up > 0.35 m where turn radius < 3.0 m |
| Checkpoint interval | 65.0 m, or immediately after any feature with `difficulty ≥ 0.75` |

### 2.3 v1.0 spawner defect, fixed

v1.0's `_instantiate_obstacle_at` created a `StaticBody3D`, set metadata, and added it to the tree **with no `CollisionShape3D` and no collision layer**. Every spawned obstacle was invisible, intangible, and on layer 1 instead of layer 2. The procedural trail would have produced a perfectly flat ride with no explanation.

**Required construction, in order:**

1. `StaticBody3D`, `collision_layer = 2` (TechnicalObstacles), `collision_mask = 1 | 2`
2. child `CollisionShape3D` with a shape from the obstacle profile (convex polygon for rocks, cylinder for logs, box for slabs)
3. child `MeshInstance3D` from the same profile
4. metadata: `surface_type`, and `root_axis` for logs
5. transform from `sample_baked_with_rotation` at the spawn offset

**Rule: no obstacle prefab may ship without a collision shape.** Add a unit test that instantiates every profile and asserts a non-null shape and `collision_layer == 2`.

### 2.4 Gates

| Gate | Assertion |
|---|---|
| AT-SPL-01 | Fixed seed produces byte-identical obstacle transforms across two runs, and across two machines |
| AT-SPL-02 | Zero obstacles inside any checkpoint exclusion zone, across 20 seeds |
| AT-SPL-03 | Every spawned obstacle has a `CollisionShape3D` and `collision_layer == 2` |
| AT-SPL-04 | No collision dead-end: a bot following the spline centreline at 3 m/s traverses the whole whitebox trail without reversing |
| AT-SPL-05 | Wheel probes report zero facet catches on the ribbon at 120 Hz-equivalent sampling over a 60 s run |

---

## 3. Test gym — `tests/test_gym.tscn`

Single scene, deliberately ugly, no art. This is the acceptance harness for almost every gate in `05_PHYSICS.md`.

| Element | Spec | Used by |
|---|---|---|
| `FlatCalibrationPad` | 40 × 40 m, `PACKED_DIRT`, layer 1 | AT-SUS-01, AT-BAL-*, AT-REF-04 |
| `DirtApproachRamp` | 30°, 4 × 10 m | AT-WHL-01 |
| `SteppedRockSlab` | 45°, 0.35 m risers, `GRIPPY_GRANITE`, layer 2 | AT-DRV-02, AT-FRC-02, AT-SUS-03 |
| `LogSmall12in` | cylinder Ø 0.305 m × 3.5 m, `root_axis = (1,0,0)` | AT-WHL-01 |
| `LogLarge24inWet` | cylinder Ø 0.610 m × 3.5 m, `SLICK_WET_ROOTS` | AT-WHL-01, AT-SUR-02 |
| `BalanceBeam` | 0.61 m × 12 m, elevated 0.50 m | AT-BAL-02 |
| `ScreeLane` | 22° cross-slope × 16 m, `LOOSE_SCREE`, layer 1 | AT-REF-02, AT-SUR-01 |
| `LoamLane` | 22° cross-slope × 16 m, `TACKY_LOAM`, layer 1 | AT-FRC-03 |
| Spawn markers | flat, `(0,0.8,0)`, slab `(18,0.8,0)`, logs `(32,0.8,0)`, sidehill `(48,0.8,0)` | harness |

### Collision matrix (5 layers)

| ID | Layer | Collides with | Contents |
|---|---|---|---|
| 1 | `TerrainGround` | 3, 4 | Terrain3D, calibration pad, ramps, sidehills |
| 2 | `TechnicalObstacles` | 3, 4 | logs, slabs, beams, spawned obstacles |
| 3 | `BikeChassis` | 1, 2, 5 | frame, skidplate |
| 4 | `WheelProbes` | 1, 2 | front/rear ShapeCast3D |
| 5 | `CheckpointTriggers` | 3 | Area3D gates |

**`BikeRoot` must set `contact_monitor = true` and `max_contacts_reported = 8`.** Without this there are no contact impulses and AT-RUN-03 (impact-based crash) is unmeasurable. v1.0 assumed impulses it never plumbed for.

---

## 4. Run state machine and scoring

### 4.1 States

```
READY → ACTIVE → { CRASHED → ACTIVE (respawn) | FINISHED → READY (restart) }
```

`start_run()` is idempotent. `respawn_at_checkpoint()` restores the last checkpoint transform, zeros `linear_velocity` and `angular_velocity`, resets engine RPM to idle, re-centres the camera yaw and pitch, increments `crash_count`, and adds `checkpoint_reset_penalty_s = 5.0`.

**Respawn budget: ≤ 2 s from crash detection to playable.** Gate AT-RUN-02.

### 4.2 Crash criteria — all referenced to `ref_up` (§05 §4)

| Criterion | Threshold |
|---|---|
| Extreme tilt | `|roll| > 88°` immediate |
| Sustained tilt | `|roll| > 78°` while `speed < 1.5 m/s` for `> 0.45 s` |
| Inverted | `basis.y · ref_up < 0.15` |
| Impact | contact impulse > `450 N·s` (raised to 750 N·s by protection parts) |
| Abyss | `position.y < trail_min_y − 12 m` |

**The v1.0 bug this closes:** with world-up references, a legitimate 42° lean on flat ground read as 42° of "crash approach" and a 22° sidehill lean read as 22° of safety — inverted from the truth.

Impact detection reads `PhysicsDirectBodyState3D.get_contact_impulse(idx)` inside `_integrate_forces`, summed over reported contacts. `body_entered` does not give impulses; v1.0 implied it did.

### 4.3 Scoring

```
score = max(0, base_points
               − elapsed · time_weight
               − dabs · dab_penalty
               − crashes · crash_penalty
               + clean_run_bonus  if dabs == 0 and crashes == 0)
```

`base_points = 10000`, `time_weight = 15`, `dab_penalty = 120`, `crash_penalty = 800`, `clean_run_bonus = 2500`.

A clean 3-minute run scores ~7,300; a sloppy run with 2 crashes and 4 dabs scores ~6,100. Time is the dominant term at 15 pts/s, which is correct for a timed trial — but check the intent: **at 15 pts/s, time is worth more than a crash after 53 seconds.** If dabs and crashes are meant to matter more than pace, the answer is a *lower* `time_weight` — the alternative weighting is an open question for the economy sim, **not a second value**: `time_weight` is 15.0 and only 15.0 until `tools/economy_sim.py` returns a recommendation that updates `tuning.json`. Decide with the sim, not by feel.

### 4.4 Gates

| Gate | Assertion |
|---|---|
| AT-RUN-01 | State transitions occur exactly once each per event; no double-fire from a single crash |
| AT-RUN-02 | Crash → playable ≤ 2.0 s wall clock on Min-tier hardware |
| AT-RUN-03 | 2.2 m drop onto flat pad registers an impact crash above 450 N·s and not below 300 N·s |
| AT-RUN-04 | 89° roll triggers immediately; 76° at 0.3 s does not |
| AT-RUN-05 | Respawn zeros both velocities and restores RPM to idle ±50 |
| AT-SCR-01 | Unit test over 100 synthetic score tuples matches the reference formula exactly |

---

## 5. Persistent trail interaction — decals, rut carving, chalk

**New section at v1.2 (Directive 7). Authority: HIGH.**
The trail should remember that you rode it. Three systems, one allocation discipline. Parameters: `config/tuning.json → decal`.

### 5.1 The pooling discipline (normative for all three systems)

Everything below obeys one rule, which is the same discipline that governs particles (`08_FEEDBACK.md` §2.3) and obstacles (`06_WORLD.md` §2.3):

> **No runtime mesh, decal or node instantiation inside the update loop. All allocation happens in the loading/parking phase.**

Concretely:
- Each decal system prewarms its full pool during level load and reports the allocation count to analytics once.
- The update loop may only **reposition, resize and re-age** instances that already exist. It may not call `new()`, `instantiate()`, `duplicate()`, or `add_child()`.
- A full pool drops the **oldest** instance by age, not the newest. New marks are always accepted; the trail is a rolling history, not a queue.
- The pool is one `MultiMeshInstance3D` per decal family (roost, chalk), so a full pool is one draw call regardless of count.

`AT-WORLD-DECAL-POOL` enforces this by instrumenting the pool during a 60 s replay: allocation count must be zero after load.

### 5.2 Roost and skid decals

| Tier | Pool capacity | Roost instances | Skid instances |
|---|---|---|---|
| Min | **64** | 40 | 24 |
| Target | **192** | 128 | 64 |
| High | **384** | 256 | 128 |

Mirrors the particle budget table's structure so a tier toggle changes one number, not six.

| Parameter | Value | Behaviour |
|---|---|---|
| `fade_start_s` | 45.0 | a mark is fully opaque for 45 s of trail time |
| `fade_duration_s` | 15.0 | then fades to zero over 15 s and its slot returns to the pool |
| Emission rate | tied to `slip_ratio` | same signal that drives the roost particles, so a mark and its particles appear together |

**Decal emission is not a new event stream.** It reads the same `slip_ratio` and `surface_type` the VFX system already consumes (`08_FEEDBACK.md` §2.1). Two independent emitters would drift apart and produce marks with no particles.

### 5.3 Mud rut carving (DEEP_MUD)

Successive laps deepen a rut in the mud. The requirement is real trail memory, not a texture swap.

**Approach: a per-trail wear texture, sampled in the ribbon shader.**

```
one R8 texture per trail, 256x256, allocated at load       (no runtime allocation)
depth_m = wear_texture(u,v).r * mud_rut_max_depth_m
ribbon vertex offset = -contact_normal * depth_m           (in the vertex shader)
```

| Parameter | Value | Meaning |
|---|---|---|
| `mud_rut_max_depth_m` | 0.05 | deepest the rut can get |
| `mud_rut_laps_to_max` | 4 | laps of sustained rear-wheel slip to reach `max` |

Why a texture and not Terrain3D deformation: Terrain3D's macro heightmap is shared across the biome and rebuilt on the main thread. Writing to it per lap is a multi-millisecond stall and an allocation. The wear texture is 256² = 64 KB, allocated once, and displaced in the vertex shader — Terrain3D-compatible because the rut lives on the **custom trail ribbon** (§2.1), which sits on top of the macro terrain by design.

**Handling effect is deferred, deliberately.** In v1.2 the rut is geometric and visual only. The sample function `rut_depth_at(world_xz) -> float` exists from M2.2 so the effect can be added later without re-architecture, but no physics constant is invented now — a rut that changes grip is a handling feature that needs its own gates and its own playtest, not a rider in an art directive.

**Stated cost:** the vertex displacement is per-frame work in the ribbon shader on every visible trail segment. On Min-tier the ribbon is the single largest visible mesh, so this must be measured at M2.4 and, if it costs more than 0.3 ms, the rut moves to a baked-normal-only version (visual depth without displacement).

### 5.4 Chalk accumulation (GRIPPY_GRANITE)

Tire rubber deposits on granite contact edges where the tire actually scrapes.

| Parameter | Value | Meaning |
|---|---|---|
| `chalk_opacity_max` | 0.60 | a heavily used edge caps at 60% opacity, never 100% |
| `chalk_edges_per_lap` | 12 | at most 12 new chalk marks per lap per trail |

Rules:
- Chalk is placed **only** where the wheel probe recorded contact with `GRIPPY_GRANITE` at `slip_ratio` above the optimal threshold. A tire that rolls cleanly leaves nothing.
- Opacity accumulates per mark on the same edge, up to `chalk_opacity_max`, then stops growing. Unbounded accumulation turns the rock white in three laps and destroys the granite value structure from `12_ART_STANDARD.md` §3.
- Chalk is a `MultiMeshInstance3D` with a projected-quad family, one draw call, pool-capped. It is not a projected decal node.
- Chalk resets when the trial restarts from a fresh session. It persists across laps **within** a session, which is the point — the player should be able to see that a rock is the one they have been failing on.

### 5.5 Gates

| Gate | Assertion |
|---|---|
| **AT-WORLD-DECAL-POOL** | During a 60 s replay, zero mesh/decal/node allocations occur after the load phase; pool instance counts never exceed the tier caps; new marks evict the oldest slot |
| **AT-WORLD-RUT-01** | 4 laps of sustained `DEEP_MUD` slip produce `rut_depth_at >= 0.04 m`; lap 5 does not exceed `0.05 m` |
| **AT-WORLD-RUT-02** | Rut displacement costs ≤ 0.3 ms on Min-tier over the whitebox trail; above that the baked-normal fallback is used and recorded |
| **AT-WORLD-CHALK-01** | Chalk opacity on a single edge saturates at `0.60 ± 0.02` and does not exceed it after 10 laps |
| **AT-WORLD-MARKS-01** | Marks appear only where `slip_ratio > optimal_slip`; a clean 20 s roll at constant speed emits zero decals |
