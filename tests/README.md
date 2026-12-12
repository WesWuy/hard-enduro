# tests/ — the executable contract

`docs/09_QUALITY.md` §3 declares **94** acceptance gates (`AT-*`). Every one of them
has a placeholder here. `python tools/audit_spec.py --gates` reconciles the declared
counts against the ids written in the chapters and currently reports **94 = 94,
census OK**.

## The rule this directory enforces

A gate that exists only as prose is a wish. A gate that exists as a test with no
assertion is a debt with a name and an owner — which is what this tree holds today,
because **M0 is unexecuted** (`docs/02_M0_GATE.md`). There is no pipeline, no
`BikeRoot`, no scene and no recorded trace to assert against, and M1 code may not be
written until M0.1 reports a winning control variant (`CLAUDE.md` §0, §5).

So: **94 pending placeholders, 0 failing tests.** `pending()` is not a failure —
GUT exits 0 — but deleting a placeholder is a specification change, not a cleanup.

## Layout

| Directory | Suite | What belongs here | AT ids |
|---|---|---|---|
| `tests/unit/` | A — unit & math | pure functions, resource/logic assertions, static scans of the string tables, registries and build manifests | 28 |
| `tests/physics/` | B — physics stability | anything that needs the engine's 3D physics pipeline or a scene: balance, suspension, friction, surfaces, run state, camera probes | 45 |
| `tests/replay/` | C — golden replay | recorded input traces, tolerances ±0.03 m / ±0.05 m/s | 0 |
| `tests/perf/` | D/E/F — memory, orphans, budgets | frame and step timing, allocation counts, render and device measurements, the non-CI tiers | 21 |

`tests/replay/` holds no AT id on purpose: §2 defines suite C by tolerance bands, not
by a catalogue row, and the first golden trace cannot be recorded before there is a
bike to record it from. `.gitkeep` marks the directory so the harness exists before
the trace does.

The count split is 28 + 45 + 0 + 21 = 94. `tests/perf/` also parks the gates whose
own catalogue tier is `device`, `render`, `biometric` or `process`: they can never go
green from a headless CI run, and parking them in the suite a nightly device job owns
is honest about that (see `docs/DEVIATIONS.md` D-011).

## Running

```sh
godot --headless --path . --import --quit          # required after adding tests

godot --headless --path . -s addons/gut/gut_cmdln.gd \
      -gdir=res://tests/unit,res://tests/physics -gexit

godot --headless --path . -s addons/gut/gut_cmdln.gd \
      -gdir=res://tests/replay,res://tests/perf -gexit
```

Expected today: **73 pending** in the first run and **21 pending** in the second,
exit code 0 for both, zero failures. CI runs exactly these two commands.

## Promoting a placeholder

1. Write the implementation the gate needs (that is M1 work, gated on M0).
2. Replace the `pending(...)` body with the assertion named in the file header.
3. Keep the id. Keep the header's catalogue-row citation — it is the only thing that
   ties the test back to a row in `09_QUALITY.md`.
4. Cite the `AT-*` id in the PR description (`CLAUDE.md` §3).

## Vendored dependency

`addons/gut/` is GUT, vendored verbatim — the only dependency this repository adds.

| | |
|---|---|
| Upstream | `github.com/bitwes/Gut` |
| Tag | **v9.4.0** |
| Why this tag | GUT 9.7.1 is written against Godot 4.5+ and fails to parse on 4.4.1 (`EditorDock`, `DPITexture`, `AccessibilityServer`, `NavigationServer2DManager` are 4.5 engine classes). 9.4.0 is the release line for Godot 4.4 and imports clean on 4.4.1-stable. |
| Modified? | No. The tree is byte-identical to the tag. Do not patch it in place; pin a different tag and record why. |
| LFS? | No — `addons/gut/**` is exempted from the LFS rules in `.gitattributes`; see `docs/DEVIATIONS.md` D-012. |
| Plugin enabled? | No. The editor panel is not required for the two headless commands above, and enabling it would add an editor-only entry to `project.godot`. |

The addon is not upgraded casually: a GUT bump that needs a newer engine collides
with the D1 engine pin, and that collision is a decision, not a chore.
