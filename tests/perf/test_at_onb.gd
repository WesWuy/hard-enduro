# AT-ONB-* acceptance gates — suite: perf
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
# AT-ONB-GRADIENT-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-ONB-GRADIENT-01` | 8 | FTUE | biometric | Trial 1–3 first-session clear rates within 10 points of 80 / 55 / 30% |
# Defined at docs/13_FTUE.md:127
#   | **AT-ONB-GRADIENT-01** | Trial 1–3 clear rates on a 20-tester first session satisfy the §6 targets; a trial missing its target by > 10 points is re-
# Tier: perf
func test_at_onb_gradient_01_trial_first_session_clear_rates_within():
	pending("AT-ONB-GRADIENT-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-ONB-POP-45S
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-ONB-POP-45S` | 8 | FTUE | biometric/analytics | ≥ 80% of n ≥ 20 first-session testers pop at `t ≤ 45 s`, from analytics, not a scripted run |
# Defined at docs/10_MILESTONES.md:98
#   **Exit:** `AT-HAP-01..03`, `AT-LAT-01..02`, **`AT-AUD-MIX-01`**, **`AT-ONB-POP-45S`**, **`AT-ONB-NO-TEXT`**, **`AT-ONB-CAMERA-01`**; accessibility che
# Tier: perf
func test_at_onb_pop_45s_n_first_session_testers_pop_t():
	pending("AT-ONB-POP-45S is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-ONB-RESPAWN-2S
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-ONB-RESPAWN-2S` | 8 | FTUE | device | Crash → control returned ≤ 2.0 s on Min-tier |
# Defined at docs/13_FTUE.md:125
#   | **AT-ONB-RESPAWN-2S** | Crash → control returned ≤ 2.0 s wall clock on Min-tier, with the death-cam removal in place |
# Tier: perf
func test_at_onb_respawn_2s_crash_control_returned_s_min_tier():
	pending("AT-ONB-RESPAWN-2S is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
