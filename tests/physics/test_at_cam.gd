# AT-CAM-* acceptance gates — suite: physics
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
# AT-CAM-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-CAM-*` | camera | 4 | no horizon roll; FOV/zoom; no terrain clip; 4:3 framing |
# Defined at docs/06_WORLD.md:50
#   | AT-CAM-01 | A 42° commanded lean on flat ground does not roll the camera horizon beyond ±3.5° |
# Tier: physics
func test_at_cam_01_commanded_lean_flat_ground_does_roll():
	pending("AT-CAM-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-CAM-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-CAM-*` | camera | 4 | no horizon roll; FOV/zoom; no terrain clip; 4:3 framing |
# Defined at docs/06_WORLD.md:51
#   | AT-CAM-02 | At 12 m/s on `PACKED_DIRT`, FOV reaches ≥ 72° and the spring pulls back ≥ 0.6 m |
# Tier: physics
func test_at_cam_02_m_s_packed_dirt_fov_reaches():
	pending("AT-CAM-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-CAM-03
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-CAM-*` | camera | 4 | no horizon roll; FOV/zoom; no terrain clip; 4:3 framing |
# Defined at docs/06_WORLD.md:52
#   | AT-CAM-03 | Camera never intersects terrain across a 60 s replay (raycast from camera to bike, zero hits) |
# Tier: physics
func test_at_cam_03_camera_never_intersects_terrain_across_s():
	pending("AT-CAM-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-CAM-04
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-CAM-*` | camera | 4 | no horizon roll; FOV/zoom; no terrain clip; 4:3 framing |
# Defined at docs/06_WORLD.md:53
#   | AT-CAM-04 | 4:3 iPad aspect: the trail corridor is fully visible; the sightline band `x 0.40–0.60` contains no HUD control |
# Tier: physics
func test_at_cam_04_ipad_aspect_trail_corridor_fully_visible():
	pending("AT-CAM-04 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
