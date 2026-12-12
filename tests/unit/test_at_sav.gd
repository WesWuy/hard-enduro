# AT-SAV-* acceptance gates — suite: unit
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
# AT-SAV-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SAV-*` | saves | 5 | atomic; migration; defensive parse; free re-equip; cloud restore |
# Defined at docs/07_PROGRESSION.md:208
#   | AT-SAV-01 | Save → kill the process mid-write (simulated) → reload: file is either the old version or the new one, never truncated |
# Tier: unit
func test_at_sav_01_save_kill_process_mid_write_simulated():
	pending("AT-SAV-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SAV-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SAV-*` | saves | 5 | atomic; migration; defensive parse; free re-equip; cloud restore |
# Defined at docs/07_PROGRESSION.md:209
#   | AT-SAV-02 | v1 save file loads through the migration chain and preserves credits and entitlements |
# Tier: unit
func test_at_sav_02_v1_save_file_loads_through_migration():
	pending("AT-SAV-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SAV-03
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SAV-*` | saves | 5 | atomic; migration; defensive parse; free re-equip; cloud restore |
# Defined at docs/07_PROGRESSION.md:210
#   | AT-SAV-03 | Corrupt JSON, wrong types, and missing keys each load to a safe default without a crash |
# Tier: unit
func test_at_sav_03_corrupt_json_wrong_types_missing_keys():
	pending("AT-SAV-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SAV-04
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SAV-*` | saves | 5 | atomic; migration; defensive parse; free re-equip; cloud restore |
# Defined at docs/07_PROGRESSION.md:211
#   | AT-SAV-04 | Re-equipping an owned part costs 0 credits |
# Tier: unit
func test_at_sav_04_re_equipping_owned_part_costs_credits():
	pending("AT-SAV-04 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SAV-05
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-SAV-*` | saves | 5 | atomic; migration; defensive parse; free re-equip; cloud restore |
# Defined at docs/07_PROGRESSION.md:212
#   | AT-SAV-05 | Cloud restore on a fresh install returns all purchases and parts |
# Tier: unit
func test_at_sav_05_cloud_restore_fresh_install_returns_all():
	pending("AT-SAV-05 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
