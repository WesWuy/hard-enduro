# AT-AUD-* acceptance gates — suite: unit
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
# AT-AUD-LIC-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-AUD-LIC-01` | 9 | audio | static | Every asset has a licence record covering derived UGC/marketing video |
# Defined at docs/08_FEEDBACK.md:93
#   | AT-AUD-LIC-01 | Every audio asset has a licence record covering game **and** derived marketing/UGC video; asserted against the asset manifest |
# Tier: unit
func test_at_aud_lic_01_every_asset_has_licence_record_covering():
	pending("AT-AUD-LIC-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
