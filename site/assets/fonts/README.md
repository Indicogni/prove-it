<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Prove It Mono

The course's code font: a subset of **JuliaMono 0.63.2** by cormullion, renamed **Prove It Mono** as the SIL Open Font License requires of a modified version (JuliaMono is a Reserved Font Name). Licence: [`OFL.txt`](OFL.txt), the SIL Open Font License 1.1, which also covers these files. The site's own code and text are under the licences in the repository root; this folder is not.

Why: in the fallback fonts of many machines, `⟨ ⟩` look like `( )`, and a learner who types what they see builds something else (DECISIONS/open-05-glyph-font.md). JuliaMono draws every glyph the course uses, distinctly.

| File | Source | Weight |
|---|---|---|
| `prove-it-mono-regular.woff2` | `JuliaMono-Regular.ttf` (SHA-256 `40a07da0d1601215eb6b89312eb44128a3e2f36675d3e1f518264bd391fc7023`) | 400 |
| `prove-it-mono-semibold.woff2` | `JuliaMono-SemiBold.ttf` (SHA-256 `6c455a2488c1a69585d8a8f9d07e6ee394fc060b705dc607e7a4120bb2e3e630`) | 600 |

Both sources come from the release archive `https://github.com/cormullion/juliamono/releases/download/v0.63.2/JuliaMono-ttf.tar.gz` (SHA-256 `be6517295198ec5c92bdbaad42f4f6f8d83f921d80512b79f54fe036add95c0c`).

To rebuild (needs Python 3 with `fonttools` and `brotli` in a virtual environment; nothing here runs at site build time):

```sh
python site/tools/subset-font.py JuliaMono-Regular.ttf site/assets/fonts/prove-it-mono-regular.woff2 Regular
python site/tools/subset-font.py JuliaMono-SemiBold.ttf site/assets/fonts/prove-it-mono-semibold.woff2 SemiBold
```

The subset keeps Basic Latin, Latin-1, Greek, punctuation, super- and subscripts, the modifier letters (`ᶜ`, the `ᶠ` of `∀ᶠ`), ℕ ℤ ℚ ℝ ℂ, arrows, the mathematical operators block, the n-ary operators `⨀` to `⨆`, the brackets `⟦ ⟧ ⟨ ⟩ ⟪ ⟫`, `✓ ✗ ✝`, and the geometric shapes used by the SAFE and CHOICE badges. Last rebuilt 2026-12-02 with fonttools 4.69.1 and brotli 1.2.1, from the sources above (checksums verified), when chapters 32 and 35 added `ᶜ`, `ᶠ` and `⨆` to the reading table. A glyph outside it falls back to the next font in `--mono`. `site/test/lib.test.mjs` checks that every glyph of the reading table (`site/lib/lean-highlight.mjs`) is covered.
