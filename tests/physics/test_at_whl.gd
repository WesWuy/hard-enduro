# AT-WHL-* acceptance gates — suite: physics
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
# AT-WHL-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-WHL-*` | wheelie / pop | 5 | front axle ≥ 0.62 m in 0.6 s on dirt and granite; below-window pop lifts nothing; corrected-band lift; inert-couple proof |
# Defined at docs/05_PHYSICS.md:375
#   | Couple `M` (Nm) | Net (Nm) | Lift time `t` (s) | Passes AT-WHL-01 (≤ 0.6 s)? |
# Tier: physics
func test_at_whl_01_couple_m_nm_net_nm_lift():
	pending("AT-WHL-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-WHL-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-WHL-*` | wheelie / pop | 5 | front axle ≥ 0.62 m in 0.6 s on dirt and granite; below-window pop lifts nothing; corrected-band lift; inert-couple proof |
# Defined at docs/05_PHYSICS.md:383
#   | 2200 | 1295.8 | 0.344 | yes, but loop-out risk (AT-WHL-02) |
# Tier: physics
func test_at_whl_02_yes_but_loop_out_risk():
	pending("AT-WHL-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-WHL-03
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-WHL-*` | wheelie / pop | 5 | front axle ≥ 0.62 m in 0.6 s on dirt and granite; below-window pop lifts nothing; corrected-band lift; inert-couple proof |
# Defined at docs/05_PHYSICS.md:419
#   | AT-WHL-03 | Clutch popped below `clutch_pop_min_rpm` produces no lift — the rev window still matters |
# Tier: physics
func test_at_whl_03_clutch_popped_below_clutch_pop_min():
	pending("AT-WHL-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-WHL-04
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-WHL-04` | 1 | pop lift | physics | Lift ≤ 0.45 s on `PACKED_DIRT`; overshoot past `θ_lift` ≤ 3° |
# Defined at docs/05_PHYSICS.md:401
#   | AT-WHL-04 | Lift completes in ≤ 0.45 s at the stated couple on `PACKED_DIRT`; overshoot past `θ_lift` ≤ 3° |
# Tier: physics
func test_at_whl_04_lift_s_packed_dirt_overshoot_past():
	pending("AT-WHL-04 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-WHL-05
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-WHL-05` | 1 | pop lift | physics | At 900 Nm couple, front axle never exceeds 0.05 m rise — proves the derivation is live |
# Defined at docs/05_PHYSICS.md:402
#   | AT-WHL-05 | At `clutch_pop_pitch_couple_nm = 900` (deliberate under-power, test only) the front axle does not rise above 0.05 m at any duration. Thi
# Tier: physics
func test_at_whl_05_nm_couple_front_axle_never_exceeds():
	pending("AT-WHL-05 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
