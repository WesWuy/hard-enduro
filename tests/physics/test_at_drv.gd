# AT-DRV-* acceptance gates — suite: physics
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
# AT-DRV-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-DRV-*` | drivetrain | 3 | scree loses ≥ 70%; pivot 45° in 1.5 s; no stall in Essential |
# Defined at docs/05_PHYSICS.md:420
#   | AT-DRV-01 | On `LOOSE_SCREE`, sustained over-throttle drops effective drive force ≥ 70% within 1.2 s |
# Tier: physics
func test_at_drv_01_loose_scree_sustained_over_throttle_drops():
	pending("AT-DRV-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-DRV-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-DRV-*` | drivetrain | 3 | scree loses ≥ 70%; pivot 45° in 1.5 s; no stall in Essential |
# Defined at docs/05_PHYSICS.md:421
#   | AT-DRV-02 | Rear brake ≥ 0.85 at 2 m/s initiates a pivot: heading changes ≥ 45° within 1.5 s |
# Tier: physics
func test_at_drv_02_rear_brake_m_s_initiates_pivot():
	pending("AT-DRV-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-DRV-03
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-DRV-*` | drivetrain | 3 | scree loses ≥ 70%; pivot 45° in 1.5 s; no stall in Essential |
# Defined at docs/05_PHYSICS.md:422
#   | AT-DRV-03 | Rear brake ≥ 0.85 at `rpm < stall_rpm` does not stall the engine in Essential mode |
# Tier: physics
func test_at_drv_03_rear_brake_rpm_stall_rpm_does():
	pending("AT-DRV-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
