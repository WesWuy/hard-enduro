# AT-TRQ-* acceptance gates — suite: unit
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
# AT-TRQ-ENV-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-TRQ-ENV-01` | 5 | torque arbitration | unit | Pure-function test: synthetic stacked demands, assert `d ≤ 1.0` and roll preserved to ±1% |
# Defined at docs/05_PHYSICS.md:235
#   | AT-TRQ-ENV-01 | `d ≤ 1.0` on every tick of a 60 s mixed replay; when `d` would exceed 1.0 (synthetic stacked input), roll demand is preserved to `±1
# Tier: unit
func test_at_trq_env_01_pure_function_test_synthetic_stacked_demands():
	pending("AT-TRQ-ENV-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
