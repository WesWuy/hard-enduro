# AT-REF-* acceptance gates — suite: physics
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
# AT-REF-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-REF-*` | roll reference | 4 | 22° sidehill reads 0°; 24° cross-slope stable; degenerate pitch finite; flat 42° no crash |
# Defined at docs/05_PHYSICS.md:177
#   | AT-REF-01 | Parked, zero input, on the 22° `OffCamberSidehill`: `current_roll ≈ 0 ± 1°` and the bike does not slide or fall for 5 s |
# Tier: physics
func test_at_ref_01_parked_zero_input_offcambersidehill_current_roll():
	pending("AT-REF-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-REF-02
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-REF-*` | roll reference | 4 | 22° sidehill reads 0°; 24° cross-slope stable; degenerate pitch finite; flat 42° no crash |
# Defined at docs/05_PHYSICS.md:178
#   | AT-REF-02 | Same, on the 24° cross-slope `ScreeLane`: no low-side within 5 s at `assist` |
# Tier: physics
func test_at_ref_02_same_cross_slope_screelane_low_side():
	pending("AT-REF-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-REF-03
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-REF-*` | roll reference | 4 | 22° sidehill reads 0°; 24° cross-slope stable; degenerate pitch finite; flat 42° no crash |
# Defined at docs/05_PHYSICS.md:179
#   | AT-REF-03 | Nose-down 80° pitch on a ramp: `current_roll` finite, `|current_roll| < 45°`, no NaN in the torque path |
# Tier: physics
func test_at_ref_03_nose_down_pitch_ramp_current_roll():
	pending("AT-REF-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-REF-04
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-REF-*` | roll reference | 4 | 22° sidehill reads 0°; 24° cross-slope stable; degenerate pitch finite; flat 42° no crash |
# Defined at docs/05_PHYSICS.md:180
#   | AT-REF-04 | Flat ground, 42° commanded lean: crash detector does not fire |
# Tier: physics
func test_at_ref_04_flat_ground_commanded_lean_crash_detector():
	pending("AT-REF-04 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
