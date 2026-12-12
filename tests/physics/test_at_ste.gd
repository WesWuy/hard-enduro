# AT-STE-* acceptance gates — suite: physics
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
# AT-STE-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-STE-*` | steering | 2 | yaw rate within 15%; 10 m switchback clean |
# Defined at docs/05_PHYSICS.md:259
#   | AT-STE-01 | At 3 m/s on `PACKED_DIRT`, 20° of lean produces a steady yaw rate within 15% of the analytic `target_yaw_rate` |
# Tier: physics
func test_at_ste_01_m_s_packed_dirt_lean_produces():
	pending("AT-STE-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-STE-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-STE-*` | steering | 2 | yaw rate within 15%; 10 m switchback clean |
# Defined at docs/05_PHYSICS.md:260
#   | AT-STE-02 | A 10 m radius switchback is traversable without the bike washing out at ≤ 4 m/s |
# Tier: physics
func test_at_ste_02_m_radius_switchback_traversable_without_bike():
	pending("AT-STE-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
