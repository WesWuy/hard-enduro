# AT-SOC-* acceptance gates — suite: perf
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
# AT-SOC-CLIP-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-SOC-CLIP-01` | 10 | clip export | perf | Zero allocations during a 60 s capture |
# Defined at docs/07_PROGRESSION.md:262
#   | AT-SOC-CLIP-01 | Buffer never allocates after session load; zero allocations during a 60 s capture |
# Tier: perf
func test_at_soc_clip_01_zero_allocations_during_s_capture():
	pending("AT-SOC-CLIP-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SOC-CLIP-02
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-SOC-CLIP-02` | 10 | clip export | perf | Capture ≤ +5% frame-time on Min-tier over 30 captures |
# Defined at docs/07_PROGRESSION.md:263
#   | AT-SOC-CLIP-02 | Capture adds ≤ 5% frame-time on Min-tier, measured over 30 consecutive captures |
# Tier: perf
func test_at_soc_clip_02_capture_frame_time_min_tier_over():
	pending("AT-SOC-CLIP-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SOC-CLIP-03
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-SOC-CLIP-03` | 10 | clip export | device | 14.0–15.0 s on Target, 7.0–8.0 s on Min; truncate, never pad |
# Defined at docs/07_PROGRESSION.md:264
#   | AT-SOC-CLIP-03 | Export duration 14.0–15.0 s on Target, 7.0–8.0 s on Min; short clips are truncated, never padded |
# Tier: perf
func test_at_soc_clip_03_s_target_s_min_truncate_never():
	pending("AT-SOC-CLIP-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-SOC-CLIP-04
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-SOC-CLIP-04` | 10 | clip export | render | Overlay never intersects the centre sightline corridor |
# Defined at docs/07_PROGRESSION.md:265
#   | AT-SOC-CLIP-04 | Watermark and overlay never intersect the centre 10% sightline corridor in the exported frame |
# Tier: perf
func test_at_soc_clip_04_overlay_never_intersects_centre_sightline_corridor():
	pending("AT-SOC-CLIP-04 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
