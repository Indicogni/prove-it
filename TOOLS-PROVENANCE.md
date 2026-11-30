<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Tools provenance

Every tool the course downloads is pinned in `tools.lock` by URL and SHA-256, and the Lean toolchain also by commit (AUTHORING §13.9). The checksums and the commit are the control: `scripts/get-tools.sh` and `scripts/get-tools.ps1` discard any download whose SHA-256 differs, check the commit that the installed `lean --version` prints, and `./prove doctor` compares that commit with `tools.lock`. Version strings are recorded for people, never trusted by the tools.

## Lean 4 toolchain

| Field | Value |
|---|---|
| Toolchain | `leanprover/lean4:v4.36.0` (core `lean-toolchain` and `math/lean-toolchain`) |
| Printed version | `Lean (version 4.36.0, x86_64-unknown-linux-gnu, commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9, Release)` |
| Commit | `611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9` |
| Upstream | release `v4.36.0` of github.com/leanprover/lean4, one archive per platform (`.tar.zst` and `.zip`; Windows `.zip`) |
| Installed size | about 3.1 GB (Linux x64, measured with `du` on the unpacked toolchain at pin time) |
| Licence | Apache-2.0 |

How it was checked, when pinned (2026-11-29):

- The SHA-256 of every archive in `tools.lock` is the digest GitHub's release API reports for that asset (`GET /repos/leanprover/lean4/releases/tags/v4.36.0`, field `digest`).
- The Linux x64 `.tar.zst` was downloaded by `scripts/get-tools.sh` on a Linux x64 host with zstd, matched its pinned SHA-256, unpacked, and its `lean --version` printed the commit above. elan then used that folder for a project whose `lean-toolchain` names `leanprover/lean4:v4.36.0`, without downloading anything.
- The Linux x64 `.zip` was downloaded by `scripts/get-tools.sh` inside the pinned dev container image (which has `unzip` but no `zstd`), as the container's user, matched its pinned SHA-256, and printed the same commit; `lean` elaborated a one-line file and `lake --version` ran.
- The macOS and Windows archives are pinned from the release API digests only. `scripts/get-tools.ps1` has not yet been run on Windows.

**Why get-tools installs the toolchain itself.** elan's own toolchain download was not checked for integrity verification during Phase 0. Rather than rely on it, `get-tools` downloads the release archive, checks it against `tools.lock`, and places it where elan looks for that toolchain (`$ELAN_HOME/toolchains/leanprover--lean4---v4.36.0`). A learner whose elan already installed the toolchain is protected by the commit check in `get-tools` and `./prove doctor`, not by a checksum of the archive; the weekly from-source rebuild in CI is the remaining control.

## elan

| Field | Value |
|---|---|
| Version | `elan 4.4.0 (3cc76985a 2026-11-18)` |
| Commit | `3cc76985a1becb3c03cd65c1c5007e6f186ae474` |
| Upstream | release `v4.4.0` of github.com/leanprover/elan; each archive holds `elan-init` |
| Licence | Apache-2.0 or MIT (the repository ships `LICENSE-APACHE` and `LICENSE-MIT`) |

The SHA-256 values come from GitHub's release API digests. The Linux x64 archive was downloaded and hashed locally at pin time and matched; `get-tools` runs `elan-init -y --no-modify-path --default-toolchain none` from it, and installs no toolchain through elan.

## Mathlib (math package only)

| Field | Value |
|---|---|
| Tag | `v4.36.0` |
| Revision | `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (the commit the tag points at, read from GitHub's git refs API; also the `rev` recorded in `math/lake-manifest.json`) |
| Licence | Apache-2.0 |

`math/lake-manifest.json` pins Mathlib and every dependency it brings by commit. At pin time, Lake resolved this manifest against a checkout of exactly those commits without changing it, and a test file importing `Mathlib.Tactic.Use` elaborated with the prebuilt cache (`use 4` on `∃ n : ℕ, 3 < n` left `⊢ 3 < 4`, as AUTHORING §4.3 records).

**The build cache.** `lake exe cache get` (run by `scripts/get-tools.sh --math` or by hand in `math/`) downloads prebuilt `.olean` files for that revision from Mathlib's cache service. Whether the cache tool verifies the integrity of what it downloads has **not** been established yet (Phase 0 item, AUTHORING §13.9). Until it is, the control is the weekly CI job that rebuilds the solutions from source, never from cached oleans.

## gitleaks (CI only)

Version `8.30.1`, a pinned binary rather than the GitHub Action. `scripts/get-tools.sh --gitleaks` installs it into `.tools/bin/`. The checksums are the ones the sibling TLA+ course pinned from `gitleaks_8.30.1_checksums.txt` on the upstream release, where the Linux x64 archive was downloaded and matched. Licence: MIT.

## Upgrading a tool

1. Open a pull request that changes only `tools.lock`, this file, both `lean-toolchain` files and, for Mathlib, `math/lakefile.toml` and `math/lake-manifest.json`: the new URL, version, commit and SHA-256, with how each was checked.
2. Bump at most once per stable release, after the rc-canary job has reported on the new release (AUTHORING §11, §13.9).
3. Run `./prove dev tactics`, `./prove dev constructs`, `./prove dev facts`, `./prove dev gen`, `./prove check --all` and `./prove dev selftest`, and commit the regenerated `generated/`.
4. Review every changed fact: a changed goal, message or axiom list is a change in what the course teaches.
