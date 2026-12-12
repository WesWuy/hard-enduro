# AT-WORLD-* acceptance gates — suite: perf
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
# AT-WORLD-DECAL-POOL
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-WORLD-DECAL-POOL` | 7 | decals | perf | Instrument the pool over 60 s; zero allocations after load; eviction is oldest-first |
# Defined at docs/06_WORLD.md:215
#   `AT-WORLD-DECAL-POOL` enforces this by instrumenting the pool during a 60 s replay: allocation count must be zero after load.
# Tier: perf
func test_at_world_decal_pool_instrument_pool_over_s_zero_allocations():
	pending("AT-WORLD-DECAL-POOL is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")

# --------------------------------------------------------------------------
# AT-WORLD-RUT-02
# Catalogue row (docs/09_QUALITY.md section 3.1):
#   | `AT-WORLD-RUT-02` | 7 | rut carving | perf | Vertex displacement ≤ 0.3 ms on Min-tier over the whitebox trail |
# Defined at docs/06_WORLD.md:279
#   | **AT-WORLD-RUT-02** | Rut displacement costs ≤ 0.3 ms on Min-tier over the whitebox trail; above that the baked-normal fallback is used and recorded
# Tier: perf
func test_at_world_rut_02_vertex_displacement_ms_min_tier_over():
	pending("AT-WORLD-RUT-02 is not implemented — M0 is unexecuted, so no assertion can run yet (docs/02_M0_GATE.md).")
