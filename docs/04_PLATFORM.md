# 04 — Platform, Stack & Budgets

---

## 1. Stack

| Layer | Choice | Note |
|---|---|---|
| Engine | Godot 4.4.x-stable | D1. Text-based `.tscn`/`.gd`, no binary scene merges. |
| Physics | Jolt (built into 4.4) | D1. No GDExtension. 60 Hz + CCD per D2. |
| Renderer | Mobile (Vulkan) | D3. Baked lighting, no SDFGI. |
| Macro terrain | Terrain3D | Large-scale elevation only. |
| Micro trail | Procedural spline + custom collision ribbon | `06_WORLD.md` §2 |
| Explicitly out of scope | Voxel Tools, Recast navmesh | Fixed technical trails; no destruction, no AI pathing |
| Version control | Git, LFS for binary assets | `resources/*.tres` generated, committed, and diff-reviewed |

**Why Godot, retained:** text serialization is genuinely agent-friendly. Keep that advantage by honouring `01_DECISIONS.md` D8 — the moment tuning numbers live in five places, the advantage is gone.

### 1.1 Language map

The stack above mixes runtime and tooling. They are different languages and different machines, and conflating them has already caused one stakeholder to conclude this project is built in Python.

| Layer | Language | Runs where | Ships in APK/IPA |
|---|---|---|---|
| Game code (`src/`) | **GDScript** | engine runtime, 60 Hz tick | **yes** |
| Scene / resources | `.tscn`, generated `.tres` | engine runtime | **yes** |
| Spec tooling (`tools/`) | **Python 3.11+, stdlib only** | dev machine / CI only | **NO** |
| CI orchestration | GitHub Actions YAML | runners | **NO** |
| Audit / lint | Python (`tools/audit_spec.py`, `lint_constants.py`) | CI | **NO** |
| Future native hot path | Rust via `gdext` GDExtension | see §1.2 | maybe, later |

**No Python executes on any player device. The Python in `tools/` exists solely to generate and audit this specification; it is not part of the game.**

**One declared exception to "stdlib only":** `tools/build_docs.py` imports `python-docx` to render the DOCX artifact. It is a documentation-only dependency, pinned in `tools/requirements-docs.txt`, imported by nothing that runs at package time, and never shipped. Every other `tools/*.py` — including both tools CI gates on — is stdlib-only by rule.

### 1.2 Native-code escape hatch — deferred decision

Rust via GDExtension (`gdext`) is the **sanctioned** escape hatch if a measured profiler bottleneck in a single subsystem cannot be held by GDScript on Min-tier hardware. Preconditions, **all mandatory**:

1. a device-farm profile attributing **≥ 3.0 ms of the 16.67 ms frame to one named subsystem**;
2. the subsystem already conforms to the pure `step_*` contract (`05_PHYSICS.md` §2.1), so the swap is an implementation detail behind the `WheelState` interface;
3. a written spike report before any porting work.

**Re-engining the project — replacing Godot with a Rust-native engine — is REJECTED as policy** until after M0.4 retention data exists, and requires a new binding decision page of its own if ever revisited.

**Rationale:** the verified physics specification, test harness, CI design, and export pipeline are *engine-bound* assets. Discarding them trades months of schedule for a language preference, while the project's dominant risk — control ergonomics (`02_M0_GATE.md` M0.1) — is unaffected by language choice. A Rust engine does not make the controls playable, and the controls are what kill this project if anything does.

### 1.3 Reading `tools/` correctly

If a reader concludes this project is "built in Python" or "should have been Rust", the table in §1.1 is the answer: the Python generates the tables in this document and audits its constants. It ships nothing, it runs nowhere near a device, and replacing the engine would discard the verified physics, the acceptance gates and the export pipeline without touching the one risk that is actually fatal.

---

## 2. Repository scaffolding

```
enduro-game/
├── CLAUDE.md                       # agent contract (canonical)
├── config/
│   └── tuning.json                 # SINGLE SOURCE for every constant
├── docs/                           # this doc set; markdown is canonical
│   └── generated/                  # tables rendered from tuning.json — do not edit
├── tools/
│   ├── audit_spec.py               # gate census, exit blocks, parameter sweep, --summary
│   ├── build_docs.py               # md -> docx  (needs python-docx; see 1.1)
│   ├── derive_tuning.py            # evaluates every derived annotation; fails on >1% drift
│   ├── economy_sim.py              # progression simulation — REPORT ONLY
│   ├── lint_constants.py           # constant lint: stray literals + registry completeness
│   ├── gen_tres.py                 # tuning.json -> resources/*.tres  [M1.1 deliverable]
│   └── requirements-docs.txt       # the single declared python-docx dependency
├── resources/
│   ├── default_bike_tuning.tres    # GENERATED
│   ├── tire_setup.tres
│   └── trail_catalog.tres
├── src/
│   ├── bike/
│   │   ├── bike_physics_pipeline.gd    # THE per-tick orchestrator
│   │   ├── wheel_state.gd              # inter-system data contract
│   │   ├── bike_controller.gd
│   │   ├── suspension.gd
│   │   ├── drivetrain.gd
│   │   └── rider_ik.gd
│   ├── input/
│   │   ├── input_provider.gd           # interface: gyro | touch | gamepad
│   │   ├── gyro_provider.gd
│   │   └── touch_provider.gd
│   ├── world/                          # surface_types, trail_spline, obstacle_spawner, run_manager
│   ├── camera/
│   ├── ui/                             # hud, garage_hud, trial_results, settings
│   ├── audio/, vfx/
│   ├── progression/
│   └── platform/                       # asset_pack_manager, store_bridge
├── assets/
│   ├── bikes/, obstacles/, packs/
└── tests/
    ├── test_gym.tscn / .gd
    ├── unit/  physics/  perf/  replay/
```

Changes from v1.0: `input/` split out (so M0.1 can swap providers), `bike_physics_pipeline.gd` and `wheel_state.gd` added, `network/` deleted per D7, `tools/` added, `config/tuning.json` added.

**Rule:** `tools/gen_tres.py` output is committed and CI-verified. Hand-editing a `.tres` fails the build. This is the mechanism that makes "single source of truth" real instead of aspirational.

### 2.1 Dev environment

Development happens on **Windows (PowerShell)**; CI runs on **Linux**. Both must produce identical artifacts, or the reproducibility rule above is decorative.

| Requirement | Spec |
|---|---|
| `.gitattributes` at repo root | mandatory, before the first commit |
| Text normalisation | `* text=auto` |
| Explicit text types | `*.gd`, `*.tscn`, `*.tres`, `*.md`, `*.json`, `*.py`, `*.yml`, `*.cfg`, `*.godot` — `text eol=lf` |
| Binary assets | LFS-tracked: `*.png`, `*.psd`, `*.exr`, `*.wav`, `*.ogg`, `*.glb`, `*.blend`, `*.ttf` |
| Generated docs | `docs/generated/*.md` — `text eol=lf`, regenerated, never hand-edited |
| Tooling language | `tools/*.py` are **stdlib-only** (one declared exception: `build_docs.py` → `python-docx`, pinned in `tools/requirements-docs.txt`) |
| Line-ending discipline | read spec text with **universal newlines** (the default) so line splitting is identical on both OSes; **write generated artifacts with `newline="\\n"`** so the bytes are identical on both OSes |

**Why the write rule is not optional.** Python's default text write translates `\n` to `os.linesep`. Without `newline="\n"`, a generator run on Windows emits CRLF and a run on Linux emits LF: the same input, two different files, and the "byte-identical when regenerated on a Linux runner" gate fails for a reason that has nothing to do with the content. This was a live defect at v1.2.1 — `docs/generated/tuning.md` was CRLF (344 CRLF / 344 LF) while every hand-authored source was LF. Fixed in `tools/build_docs.py` and `tools/audit_spec.py`; see `14_CHANGELOG_v1.2.md` §10.

**Note on the mechanism:** reading with `newline=""` (as opposed to writing with it) would *disable* universal-newline translation and leave `\r` on every line, which breaks line-anchored markdown parsing. The invariant is identical bytes and identical audit results; the read side achieves that through universal newlines, the write side through an explicit `\n`.

---

## 3. Export & store rollout

### Phase A — Android first
Google Play Internal → Closed Testing. Signed AAB, `arm64-v8a` only. `targetSdk = 35`, `minSdk = 24`, NDK r27+, `useLegacyPackaging = false`. Landscape locked (`display/window/handheld/orientation = 0`, fixed landscape, not sensor — v1.3.5, D-033), permissions limited to network state + sensors.

### Phase B — iOS / iPadOS
iOS 17.0+, universal device family, landscape locked to one orientation (v1.3.5, D-033), `NSMotionUsageDescription`, Metal. **Single bundle, no ODR (D5).**

### Export hygiene
- `export_presets.cfg` committed. `export_credentials.cfg` and keystores are never committed.
- Signing material injected only via CI secrets; decoded to the runner workspace with restricted permissions and `rm`'d in an `always()` cleanup step.
- Pin `actions/checkout` and container images by digest, not tag.

---

## 4. Input and audio latency — gameplay dependencies, not polish

| Budget | Value | Why |
|---|---|---|
| Touch → visual response | ≤ **50 ms** | Above this, a 0.12 s clutch window is untimeable |
| Touch → audio response | ≤ **80 ms** | Mid-tier Android `AAudio` path |
| Audio output latency, visual-cue threshold | > **60 ms** triggers the fallback | |

**Godot Android audio settings:** `audio/driver/output_latency` tuned at M1.4, verified on Min-tier hardware at M3.4. Use the low-latency path; do not accept a default that measures above budget.

**Boot-time latency probe:** play a short inaudible-to-inaudible marker and measure the round trip via `AudioServer.get_time_since_last_mix()` plus the output-latency estimate. Record it. If measured latency exceeds the threshold, enable the pop-window visual cue (`03_CONTROLS.md` §5.4) unconditionally for that device profile.

**Why this is in the platform chapter:** a mechanic whose entire timing feel lives in a 0.12 s window cannot survive a 150 ms audio pipe. This is an architecture constraint, not a sound-design task.

---

## 5. Thermal and battery

| Setting | Value |
|---|---|
| `Engine.max_fps` | 60 |
| Render scale ladder | 1.00 → 0.85 → 0.70 |
| Step-down trigger | two consecutive 30 s windows with > 15% frame-time overrun |
| Step-up | never within a session |
| Pause behaviour | suspend gyro polling, VFX emitters, and audio low-pass updates on `Application.paused` |
| Soak test | 20-minute continuous run on Min-tier hardware, recording surface temperature proxy and frame-time drift |

**Rule:** 120 Hz physics must never ship on a device that throttles within 20 minutes. If the soak test shows drift, the physics tier drops to 60 Hz-with-CCD (it already is) and VFX tiers step down; physics does not get more expensive.

---

## 6. Install size and asset delivery

### Android — Play Asset Delivery

| Pack | Mode | Target size | Contents |
|---|---|---|---|
| `base_install` | install-time | ≤ **120 MB** (hard ceiling 200 MB for the AAB base module) | engine, 125cc bike, HUD, physics gym, starter biome |
| `biome_alpine` | fast-follow | ≤ **40 MB** | ASTC-compressed granite textures, cliff meshes, 250cc model |
| `biome_scree` | on-demand | ≤ **35 MB** | scree shaders, skyboxes, 300cc parts |
| `hd_audio_stems` | on-demand | ≤ **25 MB** | uncompressed exhaust stems; falls back to Vorbis in base |

**v1.0 numbers corrected:** v1.0 quoted "150 MB initial download ceiling" (the legacy APK limit, not the AAB base-module limit) and sized biome packs at ~145/160 MB, which assumed uncompressed textures. ASTC at 4:1 to 6:1 makes those packs 30–40 MB. Re-derive against actual content, but budget 160 MB shipped install, not 400 MB.

### iOS — single bundle

Ship everything. Must clear the App Store ceiling at M3.4. If it does not, the fix is texture compression and stem trimming, not ODR.

### Non-negotiable PAD rule
Packs must be **declared in Play Console before the first upload** that references them. A pack cannot be added retroactively to a shipped version. Do this at the first internal-track upload, not at launch.

---

## 7. Viewport and scaling

| Setting | Value |
|---|---|
| Base resolution | 1920 × 1080 |
| Stretch mode | `canvas_items` |
| Stretch aspect | `expand` |
| Supported aspect range | 16:9 → 21:9 phones; 4:3 / 3:2 iPad |
| FOV | 68° base, +6° at speed (see `06_WORLD.md` §1) |

`expand` is correct: it preserves 3D framing and lets HUD anchors reflow, rather than stretching letterboxes. The cost is that a 4:3 iPad sees *less* horizontal world than a 21:9 phone, so the sightline corridor and the steer-stick reach must both be re-validated at 4:3. Add that to the M1.4 checklist.

---

## 8. Localization readiness

- All player-facing strings via `tr()` from day one, even if only `en` exists.
- CSV → Godot `.translation` pipeline in `tools/`.
- No text in textures. No fixed-width label assumptions: German and Portuguese run 30–40% longer than English.
- Launch locales: `en`, `de`, `fr`, `pt-BR`, `es`, `ja`. Strings only; voice is out of scope.
