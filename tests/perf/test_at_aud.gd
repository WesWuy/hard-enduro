# AT-AUD-* acceptance gates — suite: perf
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
# AT-AUD-MIX-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-AUD-MIX-01` | 9 | audio | measurement | Integrated loudness ±1 LU of target; true peak ≤ −1 dBTP |
# Defined at docs/08_FEEDBACK.md:92
#   | AT-AUD-MIX-01 | Integrated loudness within ±1 LU of the target per output; true peak ≤ −1 dBTP on every measured capture |
# Tier: perf
func test_at_aud_mix_01_integrated_loudness_lu_target_true_peak():
	pending("AT-AUD-MIX-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-AUD-SPK-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-AUD-SPK-01` | 9 | audio | biometric | Blind A/B of a near-stall on a Min-tier speaker, ≥ 8/10 correct, 3 listeners |
# Defined at docs/08_FEEDBACK.md:91
#   | AT-AUD-SPK-01 | Bog cue is detectable on a Min-tier phone speaker: A/B a near-stall event against silence, blind, 10 trials, ≥ 8 correct for 3 liste
# Tier: perf
func test_at_aud_spk_01_blind_b_near_stall_min_tier():
	pending("AT-AUD-SPK-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
