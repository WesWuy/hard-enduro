# AT-SUS-* acceptance gates — suite: physics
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
# AT-SUS-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SUS-*` | suspension | 4 | sag 26/28 ± 2; 2.2 m drop ≤ 10 g; no tunnel; airborne clean |
# Defined at docs/05_PHYSICS.md:491
#   **Motion ratio (v1.2, Directive 4).** Wheel rates assume **unity motion ratio** (direct-acting, no linkage). Do not introduce linkage kinematics; leve
# Tier: physics
func test_at_sus_01_motion_ratio_v1_directive_wheel_rates():
	pending("AT-SUS-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SUS-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SUS-*` | suspension | 4 | sag 26/28 ± 2; 2.2 m drop ≤ 10 g; no tunnel; airborne clean |
# Defined at docs/05_PHYSICS.md:491
#   **Motion ratio (v1.2, Directive 4).** Wheel rates assume **unity motion ratio** (direct-acting, no linkage). Do not introduce linkage kinematics; leve
# Tier: physics
func test_at_sus_02_motion_ratio_v1_directive_wheel_rates():
	pending("AT-SUS-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SUS-03
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SUS-*` | suspension | 4 | sag 26/28 ± 2; 2.2 m drop ≤ 10 g; no tunnel; airborne clean |
# Defined at docs/05_PHYSICS.md:514
#   | AT-SUS-03 | 45° granite slab: no probe tunnelling through 0.35 m risers at 8 m/s with CCD on |
# Tier: physics
func test_at_sus_03_granite_slab_probe_tunnelling_through_m():
	pending("AT-SUS-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SUS-04
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SUS-*` | suspension | 4 | sag 26/28 ± 2; 2.2 m drop ≤ 10 g; no tunnel; airborne clean |
# Defined at docs/05_PHYSICS.md:515
#   | AT-SUS-04 | Airborne: `normal_load = 0`, no NaN, `is_grounded = false` for the whole flight |
# Tier: physics
func test_at_sus_04_airborne_normal_load_nan_grounded_false():
	pending("AT-SUS-04 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
