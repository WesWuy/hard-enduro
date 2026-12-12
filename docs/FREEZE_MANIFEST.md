# FREEZE MANIFEST — Hard Enduro Spec v1.3.0

**Pass ID:** v1.3.0  
**Frozen:** 2026-12-12  
**Files hashed:** 27 normative sources  
**Algorithm:** SHA-256  

This is the reference point for post-freeze change. Any difference between a
listed hash and the file on disk is either a sanctioned change (which requires
a deviations entry in `14_CHANGELOG_v1.2.md` and a version bump) or unauthorised
drift (which is a defect).

---

## ⚠ Standing blocker: this workspace is NOT a git repository

`git rev-parse --is-inside-work-tree` fails: this workspace is not under
version control. Consequences, stated plainly:

- **No `v1.3.0` tag exists**, because there is nothing to tag.
- There is no history, so the changelog is the *only* record of how this
  specification reached its current state.
- The `.gitattributes` mandate (`04_PLATFORM.md` §2.1) is written but
  **unenforceable here**: line-ending normalisation, LFS tracking and
  the `git diff --exit-code` reproducibility gates all assume a repo.
- `git diff --exit-code` checks in `09_QUALITY.md` §4 cannot run.

**This has been the standing blocker since v1.2.1 and it is not resolved by
freezing.** The freeze manifest is the mitigation: it provides a hash-based
integrity check that survives the absence of history. Initialising a repo
and creating the tag is the first action of Phase One, before any `src/`
file is written.

---

## Environment at freeze

| Fact | Value |
| --- | --- |
| OS | Windows 11 |
| Python | 3.12.14 |
| git repository | NO |
| Documented engine pin | Godot 4.4.x-stable (not installed in this workspace) |

---

## Normative sources

| File | Bytes | SHA-256 |
| --- | --- | --- |
| `docs/00_HANDOVER.md` | 12,985 | `a0b9c886cb42bf99732566d9ed03c3ec04a399e62164501b045fc94c4e46b2db` |
| `docs/01_DECISIONS.md` | 11,392 | `0232ed2bd75a6692a8807f484302d841fd1576eb6dc682fb6303eb181b9f242f` |
| `docs/02_M0_GATE.md` | 8,215 | `49eeb53b8c1e156deb14c5a37d0fa480a5acf6886e04217f2f585357d4f86cb3` |
| `docs/03_CONTROLS.md` | 12,206 | `1599135b7d98e1292718187b35534e017f0e8eb063dd7bc5ffbf925efa990cc6` |
| `docs/04_PLATFORM.md` | 13,375 | `37f8480b808a786e196f885ea06c4550178e3373eb42cbde9565b051b65ad3b9` |
| `docs/05_PHYSICS.md` | 40,931 | `1b52e4669abc8fecfb28d747461b728047fcc50a5528b81966dc3176a8c5f557` |
| `docs/06_WORLD.md` | 15,724 | `ab0feaf4ef733025f622dfb017dc4e213c2c335bfd9e15f7fd87c8e63bd08be8` |
| `docs/07_PROGRESSION.md` | 17,587 | `38f36771798ffff66c996dff7ebb58c415d711616faf693168b7a4c627d3a129` |
| `docs/08_FEEDBACK.md` | 13,135 | `4ac0056a96a5e0c0d231a5e98fdcd6af6b484b57d0d83641266f3d16b734c797` |
| `docs/09_QUALITY.md` | 18,525 | `55339681ff7bf22f732f9918a921c283435caedc1267b74522471f33fa0719dc` |
| `docs/10_MILESTONES.md` | 9,157 | `d8b990ed7cb362bf4e4729f7907b6de9553243e4df553785f12d7231842b6445` |
| `docs/11_RISKS.md` | 11,050 | `ea9c932d16916f27a894cdbc558865f17929777821af232111eb2b1bf8b07866` |
| `docs/12_ART_STANDARD.md` | 13,673 | `327ee7e757ef241be770a4242b92c98290fa789daa14077763802377d760f1a3` |
| `docs/13_FTUE.md` | 7,687 | `4f9eebc292c384234b37ac624e9f1c6ade1c1a8505a734253682f4cce6f85370` |
| `docs/14_CHANGELOG_v1.2.md` | 38,417 | `e8f3262de022ec36c5c2f2b3457c2b528807daa8bfafbeeeea7ff1819f6e7e2e` |
| `docs/generated/param_audit.md` | 13,908 | `1f9163b3bd745a6754910c3d87aa6dec8e25d9d65d61bc9185ad57c6c9b84543` |
| `docs/generated/tuning.md` | 35,602 | `e66694696953c2d2b592699da93458b536e51c1e9edd370fb818b815b81aac4a` |
| `tools/audit_spec.py` | 20,646 | `a5800b26228d6266452ff34e9bde5e7b54422a914d55ac7c778f1ca2e30ee3c5` |
| `tools/build_docs.py` | 23,462 | `7c4d3e7fe5c064880373f3cf7ad2f9aec46cb3bb3f957074b1da00618dd6d05e` |
| `tools/derive_tuning.py` | 11,784 | `f47b2336d0d39188f28fe85757a35c12fadfa1b16176cbb72bb03e87185cba40` |
| `tools/economy_sim.py` | 7,739 | `d51e342dd3e2915859773772e3f67c3e99829553fb520ed1236a4ad1b099a8fe` |
| `tools/freeze_manifest.py` | 7,551 | `a83ec462d1bf4190755952a27328ee219446635e40a2bf4a4ae668a6da8f8b45` |
| `tools/lint_constants.py` | 10,819 | `262185a68a3a873511a10ce37a9280abe86b1c8d39cae297efc7d4874273d291` |
| `tools/requirements-docs.txt` | 436 | `a7b447c1efb831aaa8e2bcc78840bf3dc9e43024f4294d508ce8d5eefad06e80` |
| `CLAUDE.md` | 7,967 | `03660b81e76052ccd157cb28ef064f3ef8ce924673485f5d08ae5962c108561c` |
| `config/tuning.json` | 50,797 | `ef674cfe1f21961ad4c1e0f44be59691f85db878225ffc56cf1dfc3df6470a29` |
| `.gitattributes` | 1,253 | `45ba449db6d7fc8b48907614e402f6fe1523a461e2e7abc86165c5fa710a5d33` |

## Build artifacts (informational — deterministic products of the sources)

| File | Bytes | SHA-256 |
| --- | --- | --- |
| `out/Hard-Enduro-Spec-v1.3.0.docx` | 208,960 | `56254c7525aad4c33fa8d9e21c498a6b32b65a9494377704ded0be1f85a3c867` |

---

## Verification

```
python tools/freeze_manifest.py --check
```

Exits 1 if any normative source differs from this manifest. Run it as the
first step of any pass, and again before delivering.
