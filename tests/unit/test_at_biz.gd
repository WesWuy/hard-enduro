# AT-BIZ-* acceptance gates — suite: unit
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
# AT-BIZ-IAP-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-BIZ-IAP-01` | 11 | business | static | Exactly 4 SKUs; no rewarded-video SDK in the build manifest |
# Defined at docs/07_PROGRESSION.md:291
#   | AT-BIZ-IAP-01 | Exactly four SKUs live at v1; no rewarded-video SDK present in the build manifest |
# Tier: unit
func test_at_biz_iap_01_exactly_skus_rewarded_video_sdk_build():
	pending("AT-BIZ-IAP-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-BIZ-TM-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-BIZ-TM-01` | 11 | business | process | Trademark clearance filed before store listing assets are commissioned |
# Defined at docs/07_PROGRESSION.md:290
#   | AT-BIZ-TM-01 | Trademark clearance report filed before any store listing asset is commissioned; recorded in the release checklist |
# Tier: unit
func test_at_biz_tm_01_trademark_clearance_filed_before_store_listing():
	pending("AT-BIZ-TM-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
