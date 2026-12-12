# AT-PHB-* acceptance gates — suite: physics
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
# AT-PHB-FRIC-EDGE
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-PHB-FRIC-EDGE` | 3 | friction seam | unit + physics | Instrument step 5 over a 60 s replay; assert on the raw radicand `B² − f_long²`, including `f_long = B` and `B = 0` |
# Defined at docs/05_PHYSICS.md:611
#   | **AT-PHB-FRIC-EDGE** | Combined force magnitude `≤ μN · 1.001` at **all** ticks, explicitly including boundary cases where `f_long` equals `B` (radi
# Tier: physics
func test_at_phb_fric_edge_instrument_step_over_s_replay_assert():
	pending("AT-PHB-FRIC-EDGE is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
