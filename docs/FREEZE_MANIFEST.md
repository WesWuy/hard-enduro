# FREEZE MANIFEST — Hard Enduro Spec v1.3.2

**Pass ID:** v1.3.2  
**Frozen:** 2026-12-12  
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
| `docs/00_HANDOVER.md` | 13,307 | `18eb82c7fc6f03a043f6614be290839ea3654c7fd5acfdacd1bfec5cb69b0ca5` |
| `docs/01_DECISIONS.md` | 11,404 | `34e627428c7fb40385babc750f8a73154f760811e79fd779875103d0fa2323f5` |
| `docs/02_M0_GATE.md` | 8,215 | `49eeb53b8c1e156deb14c5a37d0fa480a5acf6886e04217f2f585357d4f86cb3` |
| `docs/03_CONTROLS.md` | 12,206 | `1599135b7d98e1292718187b35534e017f0e8eb063dd7bc5ffbf925efa990cc6` |
| `docs/04_PLATFORM.md` | 13,375 | `37f8480b808a786e196f885ea06c4550178e3373eb42cbde9565b051b65ad3b9` |
| `docs/05_PHYSICS.md` | 40,931 | `1b52e4669abc8fecfb28d747461b728047fcc50a5528b81966dc3176a8c5f557` |
| `docs/06_WORLD.md` | 15,724 | `ab0feaf4ef733025f622dfb017dc4e213c2c335bfd9e15f7fd87c8e63bd08be8` |
| `docs/07_PROGRESSION.md` | 17,587 | `38f36771798ffff66c996dff7ebb58c415d711616faf693168b7a4c627d3a129` |
| `docs/08_FEEDBACK.md` | 13,135 | `4ac0056a96a5e0c0d231a5e98fdcd6af6b484b57d0d83641266f3d16b734c797` |
| `docs/09_QUALITY.md` | 18,525 | `55339681ff7bf22f732f9918a921c283435caedc1267b74522471f33fa0719dc` |
| `docs/10_MILESTONES.md` | 10,133 | `1cad0cd53913cc1e6615b96c69032533ed292bdc6a1eab46205bb82ae7df2c6b` |
| `docs/11_RISKS.md` | 11,161 | `98ed37610dcb19029633e29f60a4388ac73e9c33fa8692b93ae2e74dded3db13` |
| `docs/12_ART_STANDARD.md` | 13,673 | `327ee7e757ef241be770a4242b92c98290fa789daa14077763802377d760f1a3` |
| `docs/13_FTUE.md` | 7,687 | `4f9eebc292c384234b37ac624e9f1c6ade1c1a8505a734253682f4cce6f85370` |
| `docs/14_CHANGELOG_v1.2.md` | 38,417 | `e8f3262de022ec36c5c2f2b3457c2b528807daa8bfafbeeeea7ff1819f6e7e2e` |
| `docs/DEVIATIONS.md` | 13,851 | `db023481a6351444ab9dc358a7161751f7d0d156ea51159ed877c86ee212db21` |
| `docs/generated/param_audit.md` | 13,908 | `1f9163b3bd745a6754910c3d87aa6dec8e25d9d65d61bc9185ad57c6c9b84543` |
| `docs/generated/tuning.md` | 35,602 | `b34feec1d6a133672d5b1c1df7d02e0ed4b2c0483c7fff5990ae53870ff2af98` |
| `tools/audit_spec.py` | 20,646 | `a5800b26228d6266452ff34e9bde5e7b54422a914d55ac7c778f1ca2e30ee3c5` |
| `tools/build_docs.py` | 23,678 | `69b3a24b5ec1ec7485ac139397fce9020415b92288a35b4e0bcc34fe6f55fd65` |
| `tools/derive_tuning.py` | 11,784 | `f47b2336d0d39188f28fe85757a35c12fadfa1b16176cbb72bb03e87185cba40` |
| `tools/economy_sim.py` | 7,739 | `d51e342dd3e2915859773772e3f67c3e99829553fb520ed1236a4ad1b099a8fe` |
| `tools/freeze_manifest.py` | 8,720 | `b42624929d9fa32747d85615a03d44ad45a0a988bbd10c50d8369a082a67f192` |
| `tools/gen_tres.py` | 9,933 | `2c78ac53b6d8c09e8a019e96a8d1b9abbff4ee9fb511647f439e520bde6ab63d` |
| `tools/lint_constants.py` | 10,819 | `262185a68a3a873511a10ce37a9280abe86b1c8d39cae297efc7d4874273d291` |
| `tools/requirements-docs.txt` | 436 | `a7b447c1efb831aaa8e2bcc78840bf3dc9e43024f4294d508ce8d5eefad06e80` |
| `CLAUDE.md` | 7,967 | `03660b81e76052ccd157cb28ef064f3ef8ce924673485f5d08ae5962c108561c` |
| `config/tuning.json` | 50,797 | `a729794841d53a79b8d61d53527b23bf8ea7812593ca6f82aa6c07ba2415ec4e` |
| `.gitattributes` | 2,013 | `dc3fed14ec371616332ca839fe9bf30f431da66df615577f0c6a66e98b9481ae` |

## Build artifacts (informational — deterministic products of the sources)

| File | Bytes | SHA-256 |
| --- | --- | --- |
| `out/Hard-Enduro-Spec-v1.3.2.docx` | 209,867 | `36697d4b876de0a8875b7b7db5b8f514cdf5562b92b5ac81ba579f68309ee914` |

---

## Verification

```
python tools/freeze_manifest.py --check
```

Exits 1 if any normative source differs from this manifest. Run it as the
first step of any pass, and again before delivering.
