# AT-ONB-* acceptance gates — suite: unit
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
# AT-ONB-CAMERA-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-ONB-CAMERA-01` | 8 | FTUE | unit | Chase framing by `t = 12 s`; no roll 8–12 s; no look-ahead before 12 s |
# Defined at docs/10_MILESTONES.md:98
#   **Exit:** `AT-HAP-01..03`, `AT-LAT-01..02`, **`AT-AUD-MIX-01`**, **`AT-ONB-POP-45S`**, **`AT-ONB-NO-TEXT`**, **`AT-ONB-CAMERA-01`**; accessibility che
# Tier: unit
func test_at_onb_camera_01_chase_framing_t_s_roll_s():
	pending("AT-ONB-CAMERA-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-ONB-NO-TEXT
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-ONB-NO-TEXT` | 8 | FTUE | static | Scan the tutorial string table: every string ≤ 12 words; zero modal screens |
# Defined at docs/10_MILESTONES.md:98
#   **Exit:** `AT-HAP-01..03`, `AT-LAT-01..02`, **`AT-AUD-MIX-01`**, **`AT-ONB-POP-45S`**, **`AT-ONB-NO-TEXT`**, **`AT-ONB-CAMERA-01`**; accessibility che
# Tier: unit
func test_at_onb_no_text_scan_tutorial_string_table_every_string():
	pending("AT-ONB-NO-TEXT is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
