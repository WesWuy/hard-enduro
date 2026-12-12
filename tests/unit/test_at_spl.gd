# AT-SPL-* acceptance gates — suite: unit
#
# One pending placeholder per AT-* id. The ids, their declared counts and their
# assertions come from the frozen catalogue in docs/09_QUALITY.md: section 3
# (prefix table), section 3.1 (gates added at v1.2) and section 3.2 (backfills).
# `python tools/audit_spec.py --gates` reconciles those tables against every id
# written in the chapters; it currently reports 94 = 94, census OK.
#
# Every test in this file is PENDING on purpose. M0 is unexecuted
# (docs/02_M0_GATE.md): there is no pipeline, no BikeRoot and no scene to assert
# against, and writing an assertion that cannot run is worse than naming the
# obligation. Pending is not failure — GUT exits 0 — and removing a placeholder
# is a specification change, not a cleanup.

extends GutTest


# --------------------------------------------------------------------------
# AT-SPL-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SPL-*` | splines / spawner | 5 | deterministic; clearances; **every obstacle has a shape and layer 2**; no dead-end; no facet catch |
# Defined at docs/06_WORLD.md:107
#   | AT-SPL-01 | Fixed seed produces byte-identical obstacle transforms across two runs, and across two machines |
# Tier: unit
func test_at_spl_01_fixed_seed_produces_byte_identical_obstacle():
	pending("AT-SPL-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SPL-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SPL-*` | splines / spawner | 5 | deterministic; clearances; **every obstacle has a shape and layer 2**; no dead-end; no facet catch |
# Defined at docs/06_WORLD.md:108
#   | AT-SPL-02 | Zero obstacles inside any checkpoint exclusion zone, across 20 seeds |
# Tier: unit
func test_at_spl_02_zero_obstacles_inside_any_checkpoint_exclusion():
	pending("AT-SPL-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SPL-03
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SPL-*` | splines / spawner | 5 | deterministic; clearances; **every obstacle has a shape and layer 2**; no dead-end; no facet catch |
# Defined at docs/06_WORLD.md:109
#   | AT-SPL-03 | Every spawned obstacle has a `CollisionShape3D` and `collision_layer == 2` |
# Tier: unit
func test_at_spl_03_every_spawned_obstacle_has_collisionshape3d_collision():
	pending("AT-SPL-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SPL-04
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SPL-*` | splines / spawner | 5 | deterministic; clearances; **every obstacle has a shape and layer 2**; no dead-end; no facet catch |
# Defined at docs/06_WORLD.md:110
#   | AT-SPL-04 | No collision dead-end: a bot following the spline centreline at 3 m/s traverses the whole whitebox trail without reversing |
# Tier: unit
func test_at_spl_04_collision_dead_end_bot_following_spline():
	pending("AT-SPL-04 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SPL-05
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SPL-*` | splines / spawner | 5 | deterministic; clearances; **every obstacle has a shape and layer 2**; no dead-end; no facet catch |
# Defined at docs/06_WORLD.md:111
#   | AT-SPL-05 | Wheel probes report zero facet catches on the ribbon at 120 Hz-equivalent sampling over a 60 s run |
# Tier: unit
func test_at_spl_05_wheel_probes_report_zero_facet_catches():
	pending("AT-SPL-05 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
