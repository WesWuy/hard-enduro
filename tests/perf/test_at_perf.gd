# AT-PERF-* acceptance gates — suite: perf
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
# AT-PERF-01
# Catalogue row (docs/09_QUALITY.md section 3.2):
#   | `AT-PERF-01` | performance | device | Cold start from process launch to playable ≤ 3.5 s on Min-tier | v1.1 claim, never written |
# Tier: perf
func test_at_perf_01_v1_claim_never_written():
	pending("AT-PERF-01 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-PERF-02
# Catalogue row (docs/09_QUALITY.md section 3.2):
#   | `AT-PERF-02` | performance | perf | 95th-percentile physics step ≤ 5.0 ms on Min-tier | v1.1 claim, never written |
# Tier: perf
func test_at_perf_02_v1_claim_never_written():
	pending("AT-PERF-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-PERF-03
# Catalogue row (docs/09_QUALITY.md section 3.2):
#   | `AT-PERF-03` | performance | perf | No physics-step regression > +15% vs `baseline_metrics.json` | v1.1 claim, never written |
# Tier: perf
func test_at_perf_03_v1_claim_never_written():
	pending("AT-PERF-03 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-PERF-04
# Catalogue row (docs/09_QUALITY.md section 3.2):
#   | `AT-PERF-04` | performance | perf | `OBJECT_ORPHAN_NODE_COUNT == 0` and static memory growth < 1.5 MB over 10 trial lifecycles | v1.2 count bump, never written |
# Tier: perf
func test_at_perf_04_v1_count_bump_never_written():
	pending("AT-PERF-04 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-PERF-WARM-START
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | **`AT-PERF-WARM-START`** | 13 | performance | device | **Resume from background to last checkpoint ≤ 1.5 s on Min-tier**, measured cold-boot-excluded, as a gate separate from cold start |
# Defined at docs/10_MILESTONES.md:69
#   **Exit:** `AT-CAM-01..04`, `AT-RUN-01..05`, `AT-SCR-01`, `AT-LAT-01..02`, **`AT-PERF-WARM-START`** (v1.2); full suite green; 0 orphans; < 1.5 MB growt
# Tier: perf
func test_at_perf_warm_start_resume_background_last_checkpoint_s_min():
	pending("AT-PERF-WARM-START is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
