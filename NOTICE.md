<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Notice

*Prove It: Hands-On Mastery of Theorem Proving in Lean 4* is published by Indicogni LLC. Copyright (c) 2026 Indicogni LLC.

## Licences by path

The course uses two licences (AUTHORING §14). Every file whose format allows a comment names its licence in an SPDX header; files with front matter carry the SPDX comment right after it. Data files, whose formats have no comments, are licensed by this table alone.

| Paths | Licence |
|---|---|
| `*.lean`, `*.lean.txt`, `*.toml`, `*.py`, `tools/**`, `scripts/**`, `site/**/*.{mjs,js,css}`, `site/templates/**`, the shims (`prove`, `prove.ps1`, `prove.cmd`), `tools.lock`, `wrangler.jsonc`, `.devcontainer/**`, `.vscode/**`, `.github/**`, `.gitignore`, `labs/**/*.json`, `generated/**`, and data and fixture files anywhere (`*.json`, `*.ndjson`, `*.txt`) | MIT ([`LICENSE`](LICENSE)) |
| `*.md` (prose), lesson files, figures (`*.svg`) | CC BY-NC-SA 4.0 ([`LICENSE-TEXT`](LICENSE-TEXT)) |
| `site/assets/fonts/*.woff2` (the font files, a third-party work; see below) | SIL Open Font License 1.1 ([`site/assets/fonts/OFL.txt`](site/assets/fonts/OFL.txt)) |

**Proofs are yours to use.** Every Lean file in this repository, including the solutions under `solutions/` and `math/solutions/`, is MIT-licensed. You may reuse them commercially, under the terms of `LICENSE`. The prose that explains them is CC BY-NC-SA 4.0.

**Earlier prose.** The first version of this course (retired; its last commit is `44839a1`) licensed its prose under CC BY 4.0. That text stays available under CC BY 4.0 in the repository's history. New prose is CC BY-NC-SA 4.0, matching the sibling course *Every Possible Future: Hands-On Mastery of TLA+* (owner ruling 29, `DECISIONS/0000-owner-rulings.md`).

## Third-party software

The course repository does not copy third-party code into its tree, except the small routine and the font subset noted below. These tools are downloaded by `scripts/get-tools.sh` or `scripts/get-tools.ps1`, checked against `tools.lock`, and kept outside the repository (elan and the toolchain under `~/.elan`, downloads under the gitignored `.tools/`).

- **Lean 4 and Lake** (the toolchain `leanprover/lean4:v4.36.0`). Apache-2.0. Downloaded by each learner, not redistributed. Library source (`Init`, `Std`, `Lean`) is referenced, never copied into this repository.
- **elan**, the Lean toolchain manager. Apache-2.0 or MIT, at the user's option. Downloaded by each learner, not redistributed.
- **Mathlib** and its dependencies (Batteries, Aesop, Qq, ProofWidgets, Plausible, LeanSearchClient, import-graph, lean4-cli), required by the math package at the Mathlib tag `v4.36.0`. Mathlib is Apache-2.0; each dependency carries its own licence file. Downloaded by each learner who uses `math/` (`lake exe cache get`), not redistributed.
- **JuliaMono 0.63.2** by cormullion, as **Prove It Mono**: a glyph subset of the Regular and SemiBold weights, renamed as the licence requires of a modified version (JuliaMono is a Reserved Font Name). SIL Open Font License 1.1. Redistributed in `site/assets/fonts/` with the licence (`OFL.txt`); source archive, checksums and the rebuild command in `site/assets/fonts/README.md`.
- **LZ-string 1.5.0** by pieroxy (the compression routine of the live.lean-lang.org links). MIT. Vendored in `site/lib/vendor/lz-string.mjs` with its MIT notice, and used at build time (`site/lib/livelink.mjs`) to compress each file into its live.lean-lang.org link. It is not shipped to the browser.
- **gitleaks** (pinned in `tools.lock`). MIT. CI only.
- **axe-core** (CI only, installed by the site workflow for the accessibility check, never shipped). MPL-2.0.
- **The dev container base image** (`mcr.microsoft.com/devcontainers/javascript-node`, pinned by digest in `.devcontainer/`) and the **Lean 4 VS Code extension** (`leanprover.lean4`, Apache-2.0) it installs. Pulled by each learner who uses the container, not redistributed.

Provenance of each pinned download: [`TOOLS-PROVENANCE.md`](TOOLS-PROVENANCE.md).

## Independence and trademarks

The course is not affiliated with, endorsed by or sponsored by the Lean FRO, Microsoft, the Mathlib community, or any AI vendor. Names are used only to identify tools and sources. The course uses no third-party logos.

## Original writing

All prose, examples and exercise framings are original. No text, examples or exercise framings come from other Lean courses or books. Classic results (Euclid's theorem, Cantor's theorem, the pigeonhole principle, a compiler correctness proof, binary search, two-phase protocols and others) are written from scratch with the course's own names, structure and constants, and cite their origins as further reading.

## Disclaimer

Indicogni LLC provides this course as is, for education, without warranty of any kind. A machine-checked proof shows that the stated theorem follows from the definitions and axioms used. It does not show that the definitions match a real system, or that compiled code behaves like the model. Readers should not rely on course material for production or safety-critical systems without independent verification.

AI tools were used to help build this course, including drafting text, writing proofs and creating exercises. Indicogni LLC reviews and tests the material, but mistakes can slip through. Corrections are welcome at feedback@indicogni.com.
