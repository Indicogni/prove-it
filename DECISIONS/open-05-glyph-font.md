<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 Angle brackets render like parentheses in the code font

Status: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); resolved (site owner, 2026-11-30). One request remains for the integrator: a NOTICE.md entry (below). Recorded 2026-11-29 by the chapter 05 fixer, round 1.

## Evidence

`site/assets/course.css` (the `--mono` stack, line 27) names JuliaMono first, but there is no `@font-face` anywhere in `site/assets`, so on a Linux machine without JuliaMono installed the stack falls to DejaVu Sans Mono. In that font `⟨` and `⟩` look almost like `(` and `)`. A learner who copies what they see and types `( )` builds a product (`Prod`) or a parenthesised term instead of an anonymous constructor, and gets an error. `⟨hp, hq⟩` is chapter 05's central construct. A preview of figure I10 rendered with the course CSS in headless Chrome on the build machine showed the brackets as parentheses until the figure enlarged them.

## What chapter 05 did

- The 05-01 symbol table says: "They are not parentheses: typing `( )` builds something else, and Lean refuses it here." CONCEPTS repeats it.
- Hand-drawn figures (I10 and others) draw `⟨`, `⟩`, `→` and `↔` at 14 px inside 11 px text, with a `font-size` attribute on a `tspan` (no style attribute, no colour).

## Request

Self-host a monospace font with distinct `⟨ ⟩` and good coverage of the course's symbols (JuliaMono is SIL OFL), serve it from `/learn/prove-it/assets/` under the existing CSP (`font-src 'self'`), and load it ahead of DejaVu in `--mono`. Check the byte budget (§10.8).

## Resolution (site owner, 2026-11-30)

The site self-hosts **Prove It Mono**, a subset of JuliaMono 0.63.2 renamed as the SIL Open Font License requires (JuliaMono is a Reserved Font Name), at `site/assets/fonts/prove-it-mono-{regular,semibold}.woff2` (about 41 KB each), with `OFL.txt` and a README that records the source archive, the SHA-256 of each source file and the subsetting command (`site/tools/subset-font.py`, fonttools in a virtual environment; nothing runs at build time). `course.css` declares it with `@font-face` and puts it first in `--mono`; `layout.html` preloads the regular weight; `serve.mjs` serves `.woff2`. It loads under the existing CSP (`font-src 'self'`). The build fails a font over 64 KB.

Verified: `site/test/lib.test.mjs` ("font: …") reads each WOFF2's `cmap` and checks that every glyph of the reading table, and `⟨ ⟩ ∀ ∃ → ↔ ∧ ∨ ¬ ⊢ ℕ ℝ ✓ ✗ ◆ ●`, is covered. In Chromium (Playwright) on this Linux machine the chapter 05 lessons render `⟨hSigned, hEditor⟩` with distinct angle brackets, and `document.fonts` reports both weights loaded.

Request (integrator): add JuliaMono to `NOTICE.md` as a third-party component: "Prove It Mono, a subset of JuliaMono 0.63.2 by cormullion, SIL Open Font License 1.1, `site/assets/fonts/`". The hand-drawn figures may keep their 14 px brackets; they no longer need them.

## Integrator resolution (2026-12-01)

**Integrator part resolved.** NOTICE.md lists JuliaMono 0.63.2 (as Prove It Mono) under third-party software, with its SIL Open Font License 1.1, and the licences-by-path table names `site/assets/fonts/*.woff2`.
