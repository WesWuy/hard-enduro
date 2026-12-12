# AT-SUR-* acceptance gates — suite: physics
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
# AT-SUR-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SUR-*` | surfaces | 3 | scree decay; wet-root 0.35 μ_lat; gummy +14% |
# Defined at docs/05_PHYSICS.md:540
#   | AT-SUR-01 | Over-throttle on `LOOSE_SCREE` at 2× ground speed: effective μ_long ≤ 0.15·μ within 1 s (≥ 70% loss) |
# Tier: physics
func test_at_sur_01_over_throttle_loose_scree_ground_speed():
	pending("AT-SUR-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SUR-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SUR-*` | surfaces | 3 | scree decay; wet-root 0.35 μ_lat; gummy +14% |
# Defined at docs/05_PHYSICS.md:541
#   | AT-SUR-02 | 35° oblique wet-root crossing reduces lateral grip to 0.35·μ_lat ± 0.03, no NaN |
# Tier: physics
func test_at_sur_02_oblique_wet_root_crossing_reduces_lateral():
	pending("AT-SUR-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SUR-03
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SUR-*` | surfaces | 3 | scree decay; wet-root 0.35 μ_lat; gummy +14% |
# Defined at docs/05_PHYSICS.md:542
#   | AT-SUR-03 | Gummy compound on granite: exactly +14% μ_long vs intermediate |
# Tier: physics
func test_at_sur_03_gummy_compound_granite_exactly_long_vs():
	pending("AT-SUR-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
