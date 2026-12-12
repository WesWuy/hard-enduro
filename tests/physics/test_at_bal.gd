# AT-BAL-* acceptance gates — suite: physics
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
# AT-BAL-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-BAL-*` | balance loop | 4 | holds 42°; settles from 8°; clamp respected; under-gain falls |
# Defined at docs/05_PHYSICS.md:138
#   | AT-BAL-01 | With `assist` preset, controller output applied, bike holds `target_roll = 42°` on 0% grade for 10 s with `|θ − θ_target| < 3°` steady-s
# Tier: physics
func test_at_bal_01_assist_preset_controller_output_applied_bike():
	pending("AT-BAL-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-BAL-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-BAL-*` | balance loop | 4 | holds 42°; settles from 8°; clamp respected; under-gain falls |
# Defined at docs/05_PHYSICS.md:139
#   | AT-BAL-02 | With `sim` preset and zero input, bike settles upright from 8° and does not oscillate for > 3 s |
# Tier: physics
func test_at_bal_02_sim_preset_zero_input_bike_settles():
	pending("AT-BAL-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-BAL-03
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-BAL-*` | balance loop | 4 | holds 42°; settles from 8°; clamp respected; under-gain falls |
# Defined at docs/05_PHYSICS.md:140
#   | AT-BAL-03 | `max_roll_torque` is never exceeded; clamp engages cleanly with no NaN |
# Tier: physics
func test_at_bal_03_max_roll_torque_never_exceeded_clamp():
	pending("AT-BAL-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-BAL-04
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-BAL-*` | balance loop | 4 | holds 42°; settles from 8°; clamp respected; under-gain falls |
# Defined at docs/05_PHYSICS.md:141
#   | AT-BAL-04 | At `Kp = 0.98·G` (deliberate under-gain, test only) the bike falls. This proves the derivation is live and the gain is not cargo-culted.
# Tier: physics
func test_at_bal_04_kp_g_deliberate_under_gain_test():
	pending("AT-BAL-04 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
