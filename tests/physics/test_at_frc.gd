# AT-FRC-* acceptance gates — suite: physics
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
# AT-FRC-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-FRC-*` | friction budget | 3 | combined ≤ budget × 1.001; granite straight-line at limit; scree recoverable |
# Defined at docs/05_PHYSICS.md:610
#   | AT-FRC-01 | On every tick of a 60 s mixed-terrain replay, `sqrt(f_long² + f_lat²) ≤ B · 1.001` per wheel |
# Tier: physics
func test_at_frc_01_every_tick_s_mixed_terrain_replay():
	pending("AT-FRC-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-FRC-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-FRC-*` | friction budget | 3 | combined ≤ budget × 1.001; granite straight-line at limit; scree recoverable |
# Defined at docs/05_PHYSICS.md:612
#   | AT-FRC-02 | Granite 45° climb at full throttle in 1st: no lateral grip available, and the bike tracks straight (no phantom cornering) |
# Tier: physics
func test_at_frc_02_granite_climb_full_throttle_1st_lateral():
	pending("AT-FRC-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-FRC-03
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-FRC-*` | friction budget | 3 | combined ≤ budget × 1.001; granite straight-line at limit; scree recoverable |
# Defined at docs/05_PHYSICS.md:613
#   | AT-FRC-03 | Scree off-camber at 3 m/s: lateral slide occurs but is recoverable with weight shift — a directional assertion, not a numeric one |
# Tier: physics
func test_at_frc_03_scree_off_camber_m_s_lateral():
	pending("AT-FRC-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
