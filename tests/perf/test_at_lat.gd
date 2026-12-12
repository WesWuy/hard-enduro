# AT-LAT-* acceptance gates — suite: perf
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
# AT-LAT-01
# Catalogue row (docs/09_QUALITY.md section 3):
#   | `AT-LAT-*` | latency | 2 | touch→visual ≤ 50 ms; audio probe recorded and fallback cue armed |
# Defined at docs/10_MILESTONES.md:69
#   **Exit:** `AT-CAM-01..04`, `AT-RUN-01..05`, `AT-SCR-01`, `AT-LAT-01..02`, **`AT-PERF-WARM-START`** (v1.2); full suite green; 0 orphans; < 1.5 MB growt
# Tier: perf
func test_at_lat_01_exit_cam_run_scr_perf_warm():
	pending("AT-LAT-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-LAT-02
# Catalogue row (docs/09_QUALITY.md section 3.2):
#   | `AT-LAT-02` | latency | device | Boot-time audio-latency probe runs and records a per-device value; if measured latency > 60 ms the pop-window visual cue is forced on. Assert both branches. | v1.1 claim, never written |
# Tier: perf
func test_at_lat_02_v1_claim_never_written():
	pending("AT-LAT-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
