# AT-WORLD-* acceptance gates — suite: physics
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
# AT-WORLD-CHALK-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-WORLD-CHALK-01` | 7 | chalk | physics | Edge opacity saturates at 0.60 ± 0.02 after 10 laps |
# Defined at docs/06_WORLD.md:280
#   | **AT-WORLD-CHALK-01** | Chalk opacity on a single edge saturates at `0.60 ± 0.02` and does not exceed it after 10 laps |
# Tier: physics
func test_at_world_chalk_01_edge_opacity_saturates_after_laps():
	pending("AT-WORLD-CHALK-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-WORLD-MARKS-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-WORLD-MARKS-01` | 7 | decals | physics | Clean 20 s roll at constant speed emits zero decals |
# Defined at docs/06_WORLD.md:281
#   | **AT-WORLD-MARKS-01** | Marks appear only where `slip_ratio > optimal_slip`; a clean 20 s roll at constant speed emits zero decals |
# Tier: physics
func test_at_world_marks_01_clean_s_roll_constant_speed_emits():
	pending("AT-WORLD-MARKS-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-WORLD-RUT-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-WORLD-RUT-01` | 7 | rut carving | physics | 4 laps of sustained slip → `rut_depth_at ≥ 0.04 m`; lap 5 ≤ 0.05 m |
# Defined at docs/06_WORLD.md:278
#   | **AT-WORLD-RUT-01** | 4 laps of sustained `DEEP_MUD` slip produce `rut_depth_at >= 0.04 m`; lap 5 does not exceed `0.05 m` |
# Tier: physics
func test_at_world_rut_01_laps_sustained_slip_rut_depth_m():
	pending("AT-WORLD-RUT-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
