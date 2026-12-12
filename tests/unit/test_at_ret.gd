# AT-RET-* acceptance gates — suite: unit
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
# AT-RET-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-RET-*` | retention | 3 | daily seed stable; ghost ≤ 35 KB; bracket validation rejects edits |
# Defined at docs/07_PROGRESSION.md:155
#   | AT-RET-01 | Daily trial seed resolves to identical obstacle transforms on two devices |
# Tier: unit
func test_at_ret_01_daily_trial_seed_resolves_identical_obstacle():
	pending("AT-RET-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-RET-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-RET-*` | retention | 3 | daily seed stable; ghost ≤ 35 KB; bracket validation rejects edits |
# Defined at docs/07_PROGRESSION.md:156
#   | AT-RET-02 | Ghost replay ≤ 35 KB for a 3-minute run and interpolates without visible jitter at 60 FPS |
# Tier: unit
func test_at_ret_02_ghost_replay_kb_minute_run_interpolates():
	pending("AT-RET-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-RET-03
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-RET-*` | retention | 3 | daily seed stable; ghost ≤ 35 KB; bracket validation rejects edits |
# Defined at docs/07_PROGRESSION.md:157
#   | AT-RET-03 | Bracket submission rejects a run whose bike spec or elapsed time fails hash validation |
# Tier: unit
func test_at_ret_03_bracket_submission_rejects_run_whose_bike():
	pending("AT-RET-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
