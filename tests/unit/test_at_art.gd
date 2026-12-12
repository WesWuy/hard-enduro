# AT-ART-* acceptance gates — suite: unit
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
# AT-ART-LUT-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-ART-LUT-01` | 6 | art | static | Scan for a second tonemapper or LUT assignment → build error |
# Defined at docs/12_ART_STANDARD.md:35
#   **Per-scene override is a build error.** Exactly one LUT applies at a time, resolved from the biome id at load. `AT-ART-LUT-01` scans the project for 
# Tier: unit
func test_at_art_lut_01_scan_second_tonemapper_or_lut_assignment():
	pending("AT-ART-LUT-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-ART-MAT-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-ART-MAT-01` | 6 | art | static | Albedo 0.02–0.85; metallic 0 or 1; roughness variation on surfaces > 2 m² |
# Defined at docs/10_MILESTONES.md:109
#   **Exit:** all twelve clearable by a scripted bot; no collision holes; par times within ±10% of the bot's best; `AT-ART-VALUE-01`, `AT-ART-READ-01`, `A
# Tier: unit
func test_at_art_mat_01_albedo_metallic_or_roughness_variation_surfaces():
	pending("AT-ART-MAT-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-ART-POST-01
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-ART-POST-01` | 6 | art | static | ≤ 3 full-screen post passes; forbidden effects absent from all `Environment` resources |
# Defined at docs/12_ART_STANDARD.md:197
#   | **AT-ART-POST-01** | ≤ 3 full-screen post passes in the frame graph; forbidden effects enumerated in §6 absent from all `Environment` resources |
# Tier: unit
func test_at_art_post_01_full_screen_post_passes_forbidden_effects():
	pending("AT-ART-POST-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
