# AT-TRQ-* acceptance gates — suite: physics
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
# AT-TRQ-ENV-02
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-TRQ-ENV-02` | 5 | torque arbitration | physics | Pop + 2.2 m drop + full lean stacked; no channel exceeds its clamp |
# Defined at docs/05_PHYSICS.md:236
#   | AT-TRQ-ENV-02 | No channel exceeds its clamp on any tick, including the pop + 2.2 m drop + full-lean stacked scenario |
# Tier: physics
func test_at_trq_env_02_pop_m_drop_full_lean_stacked():
	pending("AT-TRQ-ENV-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
