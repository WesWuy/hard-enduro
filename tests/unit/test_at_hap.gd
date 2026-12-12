# AT-HAP-* acceptance gates — suite: unit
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
# AT-HAP-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-HAP-*` | haptics | 3 | ≥ 3 pulses; rate limit; off means off |
# Defined at docs/08_FEEDBACK.md:160
#   | AT-HAP-01 | Sustained traction loss produces ≥ 3 discrete pulses over a 1 s slide, not a single long buzz |
# Tier: unit
func test_at_hap_01_sustained_traction_loss_produces_discrete_pulses():
	pending("AT-HAP-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-HAP-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-HAP-*` | haptics | 3 | ≥ 3 pulses; rate limit; off means off |
# Defined at docs/08_FEEDBACK.md:161
#   | AT-HAP-02 | Rate limiter never exceeds 16 events/s under worst-case trigger spam |
# Tier: unit
func test_at_hap_02_rate_limiter_never_exceeds_events_s():
	pending("AT-HAP-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-HAP-03
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-HAP-*` | haptics | 3 | ≥ 3 pulses; rate limit; off means off |
# Defined at docs/08_FEEDBACK.md:162
#   | AT-HAP-03 | Disabling haptics in Settings produces zero calls to `vibrate_handheld` (assert on a mock) |
# Tier: unit
func test_at_hap_03_disabling_haptics_settings_produces_zero_calls():
	pending("AT-HAP-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
