<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 Angle brackets render like parentheses in the code font

Status: open question (site owner). Recorded 2026-11-29 by the chapter 05 fixer, round 1.

## Evidence

`site/assets/course.css` (the `--mono` stack, line 27) names JuliaMono first, but there is no `@font-face` anywhere in `site/assets`, so on a Linux machine without JuliaMono installed the stack falls to DejaVu Sans Mono. In that font `⟨` and `⟩` look almost like `(` and `)`. A learner who copies what they see and types `( )` builds a product (`Prod`) or a parenthesised term instead of an anonymous constructor, and gets an error. `⟨hp, hq⟩` is chapter 05's central construct. A preview of figure I10 rendered with the course CSS in headless Chrome on the build machine showed the brackets as parentheses until the figure enlarged them.

## What chapter 05 did

- The 05-01 symbol table says: "They are not parentheses: typing `( )` builds something else, and Lean refuses it here." CONCEPTS repeats it.
- Hand-drawn figures (I10 and others) draw `⟨`, `⟩`, `→` and `↔` at 14 px inside 11 px text, with a `font-size` attribute on a `tspan` (no style attribute, no colour).

## Request

Self-host a monospace font with distinct `⟨ ⟩` and good coverage of the course's symbols (JuliaMono is SIL OFL), serve it from `/learn/prove-it/assets/` under the existing CSP (`font-src 'self'`), and load it ahead of DejaVu in `--mono`. Check the byte budget (§10.8).
