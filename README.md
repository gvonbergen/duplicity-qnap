# duplicity-qnap

**[Download the latest QPKG](https://github.com/gvonbergen/duplicity-qnap/releases/latest)** · [All releases and corresponding sources](https://github.com/gvonbergen/duplicity-qnap/releases)

**Intended specifically for my QNAP HS-251 (Intel Celeron J1800, x86-64), running QTS 4.3.6 build 20240619.** Other models and firmware versions are unverified.

![Duplicity command-line backups for QNAP HS-251](catalog/preview.png)

Community packaging for [Duplicity](https://duplicity.gitlab.io/). Native command line, no Docker or Entware on the NAS. **Experimental, unsigned, not affiliated with QNAP.** No web interface. Never disable signature checks to install a build.

## Build from a fresh clone

Use Bash, Git, Python 3.10+, curl, shasum, uv 0.13.10 and Docker with Linux AMD64 support. On ARM hosts enable AMD64 emulation. Run `./build.sh` from a disposable checkout. Output is in `dist/v3.2.2-r3/` for the initial revision. Verify with `shasum -a 256 -c SHA256SUMS` in that directory. This is a repeatable process, not a bit-identical build: packaging timestamps and Debian build tools vary.

## Install and test

Review the source and release notes before manually installing a trusted QPKG via App Center. The package requires administrator privileges. It links `/usr/bin/duplicity` on start if unoccupied; stopping removes only its own link. Use `duplicity --version` over SSH. A same-version reinstall may not be accepted by QTS. Keep previous packages, backups and keys separately. Never store data in the package directory.

The prototype ran on an HS-251 with QTS 4.3.6, not every firmware. Host GnuPG, rsync and SSH are required for the corresponding features. Only local files and rsync are targeted. Other optional backend libraries are deliberately omitted. Before migrating a job, test restoring an actual backup to an empty directory. Do not run retention cleanup during migration.

## Automation

Every six hours GitHub Actions checks the latest stable PyPI version. A new compatible three-part version gets a new wheel hash from PyPI and revision 1. A missing compatible wheel or failed test blocks release. Pushes to main and manual runs build the checked-in version. Tests run against the extracted package in an offline AMD64 container: PATH conflict and lifecycle, encrypted full/incremental backups, two historical restores and file comparisons with both symmetric and public-key encryption. This is not a firmware or installer test.

Successful new tags are automatically published with SHA-256 checksums, wheel hashes and corresponding sources. Changes to the reviewed Duplicity COPYING text, librsync hash or native file inventory block publication. These mechanical checks are not a legal opinion or a security audit. Download the raw `.qpkg`, `SHA256SUMS` and `wheels.lock` separately from the run summary or Artifacts list while signed in (30 days). No ZIP extraction is needed. Rebuilds never replace existing release files; use checksums from the same run. Only the publish job has write permission. No NAS credentials or automatic deployment. Scheduled workflows may stop after 60 days of inactivity in public repositories.

Before production use, review upstream changes, test on hardware and verify restoration. To refresh the checked-in baseline, promote the tested version by updating `VERSION`, `REVISION` and `duplicity.lock` (`python3 upstream.py "$(cat VERSION)" > duplicity.lock`, compare to candidate). Increment only `REVISION` for packaging changes; existing release tags are never overwritten. Update `deps.in` and regenerate with `python3 upstream.py deps > deps.lock` for reviewed dependency changes. Unsupported cloud backends are not installed automatically.

## Licensing

Original packaging scripts: GPL-3.0-only, see LICENSE. Third-party software keeps its own licensing. See [NOTICES.md](NOTICES.md). No vendor signing, automatic NAS updates or production-support guarantee.
