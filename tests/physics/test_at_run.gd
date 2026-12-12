# AT-RUN-* acceptance gates — suite: physics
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
# AT-RUN-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-RUN-*` | run state | 5 | single transition; ≤ 2 s respawn; impact thresholds; tilt thresholds; velocities zeroed |
# Defined at docs/06_WORLD.md:189
#   | AT-RUN-01 | State transitions occur exactly once each per event; no double-fire from a single crash |
# Tier: physics
func test_at_run_01_state_transitions_occur_exactly_once_each():
	pending("AT-RUN-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-RUN-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-RUN-*` | run state | 5 | single transition; ≤ 2 s respawn; impact thresholds; tilt thresholds; velocities zeroed |
# Defined at docs/06_WORLD.md:155
#   **Respawn budget: ≤ 2 s from crash detection to playable.** Gate AT-RUN-02.
# Tier: physics
func test_at_run_02_respawn_budget_s_crash_detection_playable():
	pending("AT-RUN-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-RUN-03
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-RUN-*` | run state | 5 | single transition; ≤ 2 s respawn; impact thresholds; tilt thresholds; velocities zeroed |
# Defined at docs/06_WORLD.md:141
#   **`BikeRoot` must set `contact_monitor = true` and `max_contacts_reported = 8`.** Without this there are no contact impulses and AT-RUN-03 (impact-bas
# Tier: physics
func test_at_run_03_bikeroot_must_set_contact_monitor_true():
	pending("AT-RUN-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-RUN-04
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-RUN-*` | run state | 5 | single transition; ≤ 2 s respawn; impact thresholds; tilt thresholds; velocities zeroed |
# Defined at docs/06_WORLD.md:192
#   | AT-RUN-04 | 89° roll triggers immediately; 76° at 0.3 s does not |
# Tier: physics
func test_at_run_04_roll_triggers_immediately_s_does():
	pending("AT-RUN-04 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-RUN-05
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-RUN-*` | run state | 5 | single transition; ≤ 2 s respawn; impact thresholds; tilt thresholds; velocities zeroed |
# Defined at docs/06_WORLD.md:193
#   | AT-RUN-05 | Respawn zeros both velocities and restores RPM to idle ±50 |
# Tier: physics
func test_at_run_05_respawn_zeros_both_velocities_restores_rpm():
	pending("AT-RUN-05 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
