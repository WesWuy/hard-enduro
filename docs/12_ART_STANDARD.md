# 12 — Art Direction & Rendering Standard

**New section at v1.2 (Directive 6). Authority: HIGH.**
This section is normative for every visual decision in the project. Where it conflicts with anything in `08_FEEDBACK.md` (VFX) or `04_PLATFORM.md` (renderer budget), this section wins.

Numeric art parameters live in `config/tuning.json → art` and `→ decal`. **Colour tokens do not** — palettes, LUTs and swatch values are content assets referenced by path, because a hex value has no unit and no tuning semantics. That boundary is deliberate and is recorded in the changelog.

---

## 1. Renderer contract

| Item | Value | Authority |
|---|---|---|
| Renderer | Godot **Mobile** (Vulkan) | `01_DECISIONS.md` D3 |
| Lighting model | **Per-pixel forward.** Vertex lighting is **not authorized** | D3, Directive 6g |
| Global illumination | **No real-time GI.** No SDFGI, no GI probes, no voxel GI | D3 |
| Lightmaps | Baked, intensity target `0.85` | `tuning.art.lightmap_intensity_target` |
| Directional light | One, sun elevation `42°`, shadows on | `tuning.art.sun_elevation_deg` |
| Dynamic lights per object | ≤ 4 | D3 |
| Forward+ features | Forbidden: SDFGI, volumetric fog, SSR, SSIL, DOF | D3 |

**On Directive 6g.** v1.1's decision table said "baked lightmaps + vertex lighting". That was a compatibility-renderer constraint that leaked into a Mobile-renderer decision — a contradiction that would have produced flat, unlit-looking geometry on hardware that can afford better. The constraint is deleted document-wide; per-pixel lighting is authorized. If a device-farm measurement at M3.4 proves per-pixel lighting cannot hold 58 FPS p95 on Min-tier, the fallback is a **documented quality-tier toggle**, not a return to vertex lighting. That measurement does not exist yet, so no fallback is specified.

---

## 2. (a) Tone mapping and exposure

| Setting | Value | Rationale |
|---|---|---|
| Tonemapper | **AgX** | AgX holds highlight chroma under the high-contrast alpine-sun angles this game lives in. ACES rolls highlights toward white and desaturates the granite specular that carries the "grippy rock" read. |
| Exposure bias | `0.0 EV`, scene-independent | Exposure is set per biome by the LUT, never by the camera |
| LUT | 3 × `32³` graded cubes, one per biome | `tuning.art.grading_lut_count`, `lut_size` |
| White nits | `0.0` (SDR only, no HDR output in v1) | Store review is simpler and the target hardware is phone screens |

**Per-scene override is a build error.** Exactly one LUT applies at a time, resolved from the biome id at load. `AT-ART-LUT-01` scans the project for a second `Environment` tonemapper or LUT assignment and fails the build. The reason is not purity: three overlapping grading layers is how a mobile game ends up with crushed blacks that look fine on the artist's OLED and muddy on a mid-tier LCD.

Exposure may only change via `exposure_bias` in `tuning.json`, and only during M3.4 grading passes.

---

## 3. (b) Per-biome colour script

Each biome is a script, not a filter. The palette drives albedo authoring *and* the LUT, so an asset that violates the script looks wrong before the LUT is applied.

| Biome | Mood | Time of day | Value structure | Chroma | Hue relationship | Shadow tint |
|---|---|---|---|---|---|---|
| **GRANITE_ALPINE** | Exposed, thin air, high stakes | 10:00, hard sun, `42°` elevation | High key: sky 0.92, rock 0.18–0.42, snow 0.85 | Low in rock (< 0.12), high in sky | Neutral grey rock against cyan sky; warm 4% in sunlit faces | 3% blue shift, slight cyan |
| **FOREST_LOAM** | Enclosed, damp, technical | 08:00, dappled, low sun | Compressed: 0.05 ground, 0.10–0.25 canopy shade, one 0.65 specular break | Medium, green-dominant | Yellow-green highlights against deep blue-green shade | 6% blue shift, high |
| **DESERT_ROCK** | Bleached, hot, fast | 15:00, overhead, haze | Very high key: ground 0.55–0.75, sky 0.88 | Very low, warm-biased | Orange-red rock against desaturated ochre haze | 2% magenta shift, low |

Rules:
- **Value separation is the readability mechanism, not colour.** Each biome reserves at least a 0.25 value gap between "trail surface" and "obstacle", so an interactive rock reads as a shape at speed and in greyscale.
- **One saturated accent per biome**, used only for gameplay-critical surfaces (wet roots in forest, chalk edges on granite, mud ruts in desert). Everything else sits under 0.18 chroma.
- The grey-scale test is a gate, not a critique: `AT-ART-VALUE-01` renders each biome in greyscale and asserts the trail centreline is separable from obstacles by ≥ 0.25 value over ≥ 90% of sampled frames.

### Reference-board policy

| Stage | Requirement |
|---|---|
| M1 | Placeholder boards acceptable: 6–12 images per biome in `assets/art/boards/<biome>/`, one `board.md` listing source, licence and the three images that define the palette |
| **Before M3.1 art production** | **Boards mandatory.** Each biome needs: 3 reference photographs (lighting), 2 references (material), 1 reference (colour), plus a one-page palette extraction (5 swatches, values and chroma) |
| Ownership | Art lead. No biome enters M3.1 without a signed board. |

A reference board is not a mood board. It is a constraint document: it fixes the light direction, the value structure, and the three colours that may exceed 0.18 chroma.

---

## 4. (c) Atmosphere

| Parameter | Granite | Forest | Desert | Notes |
|---|---|---|---|---|
| Height fog density (1/m) | `0.0015` | `0.0040` | `0.0008` | `tuning.art.height_fog_density_*` |
| Height falloff | `0.35` | `0.35` | `0.35` | shared |
| Max fog distance (m) | `220` | `220` | `220` | beyond this the spring arm is already clipping terrain |
| Volumetric fog | **off** | **off** | **off** | forbidden on Mobile renderer |
| Depth fog | on, tied to height fog | on | on | cheap, does the same job at 1/10 the cost |
| Sky | gradient + one cloud layer | canopy silhouette + low sky | haze gradient | no dynamic sky shader |

**"Volumetric-style" means height fog + depth fog + a sky shader, not volumetric rendering.** The visual target is aerial perspective — distant ridges washing toward the sky colour — and exponential height fog delivers 90% of it at a fraction of the cost. Real volumetric lighting is explicitly unavailable on the Mobile renderer and is not planned.

Baked lightmap targets:
- Intensity `0.85` on all static geometry; albedo must not carry baked-in lighting.
- Lightmap resolution classes: hero obstacle 64 texel/m, trail ribbon 16 texel/m, background cliffs 4 texel/m.
- One sun direction per biome, fixed at bake time. A moving sun would invalidate every lightmap and does not exist in this game's design.

---

## 5. (d) PBR material standards

### Value ranges per material family

| Family | Albedo value | Roughness | Metallic | Notes |
|---|---|---|---|---|
| Granite | 0.18–0.42 | 0.55–0.80 | 0.0 | Speckle must not exceed ±0.06 albedo or it sparkles under motion |
| Loam | 0.06–0.14 | 0.85–1.00 | 0.0 | Dark by design; the value gap to obstacles carries readability |
| Mud (wet) | 0.04–0.09 | 0.25–0.45 | 0.0 | Low roughness is the *only* wetness cue available without SSR |
| Mud (dry) | 0.10–0.18 | 0.80–0.95 | 0.0 | Cracks via normal map, not albedo |
| Chrome | 0.55–0.75 | 0.15–0.30 | **1.0** | Skid plate, exhaust, fork stanchions only |
| Plastic | 0.15–0.35 | 0.35–0.55 | 0.0 | Fenders, handguards; clear-coat not supported |
| Rubber | 0.03–0.06 | 0.75–0.90 | 0.0 | Tire sidewall; knob edges lighten to 0.10 |

**Hard rules:**
- No albedo value above 0.85 or below 0.02. Above 0.85 it blows out under AgX; below 0.02 it reads as a hole on an LCD in daylight.
- No metallic value other than exactly 0.0 or 1.0. Mid metallic is the most common authoring error and produces plastic chrome.
- Roughness may not be constant across a surface larger than 2 m² — every large surface needs a roughness variation map, or it reads as untextured at distance.

### Trim sheets and weathering

| Item | Rule |
|---|---|
| Trim sheet | 2048² per biome set; UV islands share one sheet; `8 px` bleed (`tuning.art.trim_bleed_px`) |
| Triplanar | Granite weathering only, blend sharpness `4.0`; never on trail ribbon (it destroys the rut read) |
| Weathering | Edge-based, driven by a curvature mask; no painted dirt decals on hero obstacles |
| Texel density | 512 texel/m hero, 256 texel/m trail, 64 texel/m background |

### Decal projection budget

Governed by `06_WORLD.md` §5 (Directive 7): pooled, prewarmed, `64 / 192 / 384` instances by tier. **No decal may be added to a scene as a node** — all decal rendering is instanced through the pool.

---

## 6. (e) Post-processing budget on the Mobile renderer

| Effect | Status | Cost class | Notes |
|---|---|---|---|
| Tonemap (AgX) | **Required** | free | on every frame |
| Graded LUT | **Required** | free | one per biome |
| Vignette | Allowed | free | strength `0.18` |
| Bloom / glow | Allowed | cheap | threshold `0.85`, cap `1.2`; single mip chain |
| FXAA | Allowed | cheap | Min tier only; Target+ uses MSAA 2× |
| Colour correction (per-channel) | Forbidden | — | folded into the LUT |
| SSAO | High tier only | moderate | off on Min and Target |
| Screen-space reflections | **Forbidden** | — | Mobile renderer; wetness is roughness |
| Depth of field | **Forbidden** | — | unreadable on a 6″ screen at a 3.6 m follow distance |
| Motion blur | **Forbidden** | — | hides obstacle silhouettes, which are the gameplay |
| Film grain | **Forbidden** | — | costs a full-screen pass for a look nobody asked for |
| Chromatic aberration | **Forbidden** | — | the single fastest way to make a mobile game look cheap |

**Total post-processing budget: 3 full-screen passes maximum** (tonemap+LUT fused, bloom, FXAA). Every additional full-screen pass on a 60 fps mobile budget is roughly 0.4–0.8 ms on Min-tier, which is 5–10% of the frame for zero gameplay value.

---

## 7. (f) Silhouette readability rule

**Rule: any interactive object must be identifiable at 40 m at a 720p render height.**

Derivation, so the number is checkable rather than asserted:

```
vertical FOV at 16:9 with fov_base_deg = 68 horizontal
  = 2·atan(tan(34°) · 720/1280)
  = 2·atan(0.6745 · 0.5625)
  = 2·atan(0.3794) = 41.6°

pixels per degree = 720 / 41.6 = 17.3 px/deg

a 1.0 m object at 40 m subtends atan(1.0/40) = 1.43°
  → 1.43 × 17.3 = 24.8 px
```

| Requirement | Value |
|---|---|
| Minimum screen height for an interactive object at 40 m | **≥ 24 px** at 720p render height |
| Equivalent at 1080p | ≥ 37 px |
| Silhouette contrast | the object's outline must differ from its backdrop by ≥ 0.15 value in greyscale |

Consequences for the art direction, stated so they are design constraints rather than surprises:
- A 12″ log (0.305 m) at 40 m subtends only 7.6 px. **A 12″ log is not readable at 40 m** and cannot be the player's first warning of an obstacle. This is why the camera's `look_ahead_distance` is 5.50 m and why the trail must telegraph obstacles by *rhythm and terrain shape*, not by object detail.
- Hero obstacles (24″ logs, rock slabs, ledges) must be ≥ 1.0 m in silhouette, or they must be preceded by a second cue: a berm, a colour break, or a shadow.
- `AT-ART-READ-01` asserts this on a rendered capture per biome, not on geometry bounds.

**This is also the reason the sightline corridor in `03_CONTROLS.md` §5 is not negotiable.** A HUD control in the centre 10% of the screen removes the only 25 px of warning the player gets.

---

## 8. Inputs routed from the former v1.0 §5

Directive 6 asks for the former §5 design-journal art references to be routed here as normative inputs. v1.0 §5 was a **competitor mechanics** chapter, not an art chapter — it described Trials' weight shift, MX Simulator's tire model, and Descenders' procedural terrain. Only three items were ever art-direction inputs, and they are now normative:

| Routed item | From | Now normative as |
|---|---|---|
| "Hand-authored obstacle archetypes with readable sightlines and natural trail flow" | v1.0 §5 Descenders | §7 readability rule + `06_WORLD.md` §2.2 apex exclusion |
| "Suspension compression absorbs harsh landings and rewards pumping" | v1.0 §5 Descenders | §5 (d) suspension visual compression must match `compression_ratio`, not be a canned animation |
| "Distinct longitudinal and lateral friction curves reward smooth torque delivery" | v1.0 §5 MX Simulator | §3 one-saturated-accent rule: substrate must read by *surface*, so the player can predict grip visually |

**Recorded honestly:** the other 90% of v1.0 §5 was not art direction and is not restored. It remains deleted, as recorded in `00_HANDOVER.md` §3.4.

---

## 9. Gates

| Gate | Assertion |
|---|---|
| **AT-ART-LUT-01** | Exactly one tonemapper and one LUT assignment exist in the project; per-scene override fails the build |
| **AT-ART-VALUE-01** | Greyscale render per biome: trail centreline separable from obstacles by ≥ 0.25 value over ≥ 90% of sampled frames |
| **AT-ART-READ-01** | Interactive object ≥ 24 px height at 40 m, 720p, per biome, on a rendered capture |
| **AT-ART-POST-01** | ≤ 3 full-screen post passes in the frame graph; forbidden effects enumerated in §6 absent from all `Environment` resources |
| **AT-ART-LIGHT-01** | No material carries baked-in lighting: darken the sun to 0 and assert static geometry luminance falls to the ambient term only |
| **AT-ART-MAT-01** | Material scan: no albedo outside 0.02–0.85, no metallic between 0.05 and 0.95, every surface > 2 m² has a roughness variation map |
