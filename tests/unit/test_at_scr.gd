# AT-SCR-* acceptance gates — suite: unit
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
# AT-SCR-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SCR-*` | scoring | 1 | formula matches reference over 100 tuples |
# Defined at docs/06_WORLD.md:194
#   | AT-SCR-01 | Unit test over 100 synthetic score tuples matches the reference formula exactly |
# Tier: unit
func test_at_scr_01_unit_test_over_synthetic_score_tuples():
	pending("AT-SCR-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
