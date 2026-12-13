# FREEZE MANIFEST — Hard Enduro Spec v1.3.4

**Pass ID:** v1.3.4

**Frozen:** 2026-12-13

**Files hashed:** 29 normative sources

**Algorithm:** SHA-256

This is the reference point for post-freeze change. Any difference between a
listed hash and the file on disk is either a sanctioned change (which requires
a deviations entry in `docs/DEVIATIONS.md` and a version bump) or unauthorised
drift (which is a defect).

---

## Version control

**The standing blocker recorded at v1.2.1–v1.3.0 is CLOSED.** This workspace
is a git repository: `git rev-parse --is-inside-work-tree` succeeds, the frozen
set is history, and the freeze is tagged.

| Tag | Meaning |
| --- | --- |
| `v1.3.1` | post-freeze errata + register |
| `v1.3.0` | frozen import of the set |

The `.gitattributes` mandate (`04_PLATFORM.md` §2.1) is now enforceable, and the
`git diff --exit-code` reproducibility gates in `09_QUALITY.md` §4 can run.
This manifest remains the second, independent integrity check: a hash mismatch
means a normative source changed without a `docs/DEVIATIONS.md` entry.

---

## Environment at freeze

| Fact | Value |
| --- | --- |
| OS | Windows 11 |
| Python | 3.12.10 |
| git repository | yes |
| Documented engine pin | Godot 4.4.1-stable — project.godot + CI image digest |

---

## Normative sources

| File | Bytes | SHA-256 |
| --- | --- | --- |
| `docs/00_HANDOVER.md` | 13,777 | `e7659e4ea02668fe876a2cd9f2a8a0f19596b3ccd8a5a06f0e35e7d0d3eac510` |
| `docs/01_DECISIONS.md` | 11,404 | `34e627428c7fb40385babc750f8a73154f760811e79fd779875103d0fa2323f5` |
| `docs/02_M0_GATE.md` | 9,630 | `87c74db581721b79ca559f57a563e1d745065f5063118f98523b0474bd2451c9` |
| `docs/03_CONTROLS.md` | 12,926 | `a08a51b505faa8263a62eaea2eddc65af614b6198657f459351928a182a3e6e7` |
| `docs/04_PLATFORM.md` | 13,469 | `5c00cee9f00b4600787a4e29a2d6ec252c62a8011042d446f4e63ed968ee9775` |
| `docs/05_PHYSICS.md` | 45,483 | `340b1146b0c2e4de6ccc622b820017d4aba1eb3f938fa37f4b2dce7b99b35d93` |
| `docs/06_WORLD.md` | 15,724 | `ab0feaf4ef733025f622dfb017dc4e213c2c335bfd9e15f7fd87c8e63bd08be8` |
| `docs/07_PROGRESSION.md` | 17,587 | `38f36771798ffff66c996dff7ebb58c415d711616faf693168b7a4c627d3a129` |
| `docs/08_FEEDBACK.md` | 13,135 | `4ac0056a96a5e0c0d231a5e98fdcd6af6b484b57d0d83641266f3d16b734c797` |
| `docs/09_QUALITY.md` | 18,640 | `4885bb929149a2ccbdd38ad3866f06e06d7b4863c616fa1d55bbda4f2232e5c1` |
| `docs/10_MILESTONES.md` | 10,896 | `ae9a7df9a833850b12ab93720db76044a11a925e74c93947eafb8bf030b1eeca` |
| `docs/11_RISKS.md` | 11,161 | `98ed37610dcb19029633e29f60a4388ac73e9c33fa8692b93ae2e74dded3db13` |
| `docs/12_ART_STANDARD.md` | 13,673 | `327ee7e757ef241be770a4242b92c98290fa789daa14077763802377d760f1a3` |
| `docs/13_FTUE.md` | 7,687 | `4f9eebc292c384234b37ac624e9f1c6ade1c1a8505a734253682f4cce6f85370` |
| `docs/14_CHANGELOG_v1.2.md` | 38,417 | `e8f3262de022ec36c5c2f2b3457c2b528807daa8bfafbeeeea7ff1819f6e7e2e` |
| `docs/DEVIATIONS.md` | 24,274 | `7f67f4783f2bc3a8a80c6db415d64e99cd67ecb93dfb7481bb18bd984239c00d` |
| `docs/generated/param_audit.md` | 13,908 | `1f9163b3bd745a6754910c3d87aa6dec8e25d9d65d61bc9185ad57c6c9b84543` |
| `docs/generated/tuning.md` | 35,800 | `fa3574ff6c2e817bc76bdaf60f7058713dfa9b2d29d3408ae33cda6997916705` |
| `tools/audit_spec.py` | 20,646 | `a5800b26228d6266452ff34e9bde5e7b54422a914d55ac7c778f1ca2e30ee3c5` |
| `tools/build_docs.py` | 23,853 | `cb8482f46f1266bf2ab97eee108eb85caf6cde6803e6581a4b753e4885b95dd7` |
| `tools/derive_tuning.py` | 11,784 | `f47b2336d0d39188f28fe85757a35c12fadfa1b16176cbb72bb03e87185cba40` |
| `tools/economy_sim.py` | 7,739 | `d51e342dd3e2915859773772e3f67c3e99829553fb520ed1236a4ad1b099a8fe` |
| `tools/freeze_manifest.py` | 8,748 | `d6562656125e40c568f47a327d9b280d0b0c34a9ff6f2757489568d67698b9dd` |
| `tools/gen_tres.py` | 9,933 | `2c78ac53b6d8c09e8a019e96a8d1b9abbff4ee9fb511647f439e520bde6ab63d` |
| `tools/lint_constants.py` | 11,980 | `a4f911d03285c2ef6186cacf58e1c025a9a196397539f9358215c34151707109` |
| `tools/requirements-docs.txt` | 436 | `a7b447c1efb831aaa8e2bcc78840bf3dc9e43024f4294d508ce8d5eefad06e80` |
| `CLAUDE.md` | 7,967 | `03660b81e76052ccd157cb28ef064f3ef8ce924673485f5d08ae5962c108561c` |
| `config/tuning.json` | 51,070 | `23d620bb45559a438aac3abc29c6260fb077398fa2f3c17df3f06a4ab7773634` |
| `.gitattributes` | 2,013 | `dc3fed14ec371616332ca839fe9bf30f431da66df615577f0c6a66e98b9481ae` |

## Build artifacts (informational — deterministic products of the sources)

| File | Bytes | SHA-256 |
| --- | --- | --- |
| `out/Hard-Enduro-Spec-v1.3.5.docx` | 214,362 | `2a5835c29923f4efbe0d677bdc34ef30ae24777f14ad34648b7a1d9b8dab97ad` |

---

## Verification

```
python tools/freeze_manifest.py --check
```

Exits 1 if any normative source differs from this manifest. Run it as the
first step of any pass, and again before delivering.
