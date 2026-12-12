# AT-ART-* acceptance gates — suite: perf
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
# AT-ART-LIGHT-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-ART-LIGHT-01` | 6 | art | render | Sun to 0 → static geometry falls to ambient only (no baked-in lighting) |
# Defined at docs/10_MILESTONES.md:109
#   **Exit:** all twelve clearable by a scripted bot; no collision holes; par times within ±10% of the bot's best; `AT-ART-VALUE-01`, `AT-ART-READ-01`, `A
# Tier: perf
func test_at_art_light_01_sun_static_geometry_falls_ambient_only():
	pending("AT-ART-LIGHT-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-ART-READ-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-ART-READ-01` | 6 | art | render | Interactive object ≥ 24 px at 40 m, 720p, per biome |
# Defined at docs/10_MILESTONES.md:109
#   **Exit:** all twelve clearable by a scripted bot; no collision holes; par times within ±10% of the bot's best; `AT-ART-VALUE-01`, `AT-ART-READ-01`, `A
# Tier: perf
func test_at_art_read_01_interactive_object_px_m_720p_per():
	pending("AT-ART-READ-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-ART-VALUE-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-ART-VALUE-01` | 6 | art | render | Greyscale capture per biome; ≥ 0.25 value separation over ≥ 90% of sampled frames |
# Defined at docs/10_MILESTONES.md:109
#   **Exit:** all twelve clearable by a scripted bot; no collision holes; par times within ±10% of the bot's best; `AT-ART-VALUE-01`, `AT-ART-READ-01`, `A
# Tier: perf
func test_at_art_value_01_greyscale_capture_per_biome_value_separation():
	pending("AT-ART-VALUE-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
