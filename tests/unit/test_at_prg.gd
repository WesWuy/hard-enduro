# AT-PRG-* acceptance gates — suite: unit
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
# AT-PRG-01
# Catalogue row (docs/09_QUALITY.md section 3.2):
#   | `AT-PRG-01` | progression | unit | Modifier chain resolves in declared order; only `MULTIPLY` and `ADD` operators exist; any `SET`-style absolute replacement fails the test | v1.1 claim, never written |
# Tier: unit
func test_at_prg_01_v1_claim_never_written():
	pending("AT-PRG-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-PRG-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-PRG-*` | progression | 2 | modifier chain resolves; no `SET` operator |
# Defined at docs/07_PROGRESSION.md:42
#   - The effective parameter set is dumped to the debug overlay on demand; AT-PRG-02 compares it against the expected chain.
# Tier: unit
func test_at_prg_02_effective_parameter_set_dumped_debug_overlay():
	pending("AT-PRG-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
