# AT-RWT-* acceptance gates — suite: physics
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
# AT-RWT-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-RWT-*` | rider weight | 3 | fork compresses, CoM untouched; recentre 0.4 s; dab once |
# Defined at docs/05_PHYSICS.md:447
#   | AT-RWT-01 | Full forward weight input for 0.5 s compresses the fork ≥ 8 mm more than neutral, with `center_of_mass` unchanged from its `_ready()` va
# Tier: physics
func test_at_rwt_01_full_forward_weight_input_s_compresses():
	pending("AT-RWT-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-RWT-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-RWT-*` | rider weight | 3 | fork compresses, CoM untouched; recentre 0.4 s; dab once |
# Defined at docs/05_PHYSICS.md:448
#   | AT-RWT-02 | Releasing weight input returns `weight_input` to `Vector2.ZERO` within 0.4 s and the CoM never moves (assert the property is untouched) 
# Tier: physics
func test_at_rwt_02_releasing_weight_input_returns_weight_input():
	pending("AT-RWT-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-RWT-03
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-RWT-*` | rider weight | 3 | fork compresses, CoM untouched; recentre 0.4 s; dab once |
# Defined at docs/05_PHYSICS.md:449
#   | AT-RWT-03 | Dab at ≤ 3.5 m/s applies 180 Nm of uprighting torque exactly once; `dab_count` increments exactly once |
# Tier: physics
func test_at_rwt_03_dab_m_s_applies_nm_uprighting():
	pending("AT-RWT-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
