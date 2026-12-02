<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-03 The gloss of `·` reads "focus on the next goal" inside `(· < 1000)`

Status: resolved 2026-12-01 by the site owner. Before: open (site owner). Recorded 2026-12-01 by the chapter 03 fixer (round 2). Not blocking.

## Evidence

`site/lib/lean-highlight.mjs` line 45 glosses every `·` with one text: `['·', '\\.', 'focus on the next goal']`. The 03-03 LAB shows the AI item's fixture (`chapters/03-statements-are-types/ai/1-hidden-sorry/output/Proof.lean.txt`, through the plausible-proof lab) and its probe `#eval retryDelays.all (· < 1000)`. There `·` is the placeholder of a small anonymous function, the argument of `fun x => x < 1000` (taught in 01-03), not the tactic bullet. A screen-reader user or a reader who hovers hears or sees "focus on the next goal" for it.

## What the chapter does now

Nothing; the chapter does not edit `site/lib`. The lesson text does not name the gloss.

## Request

Make the gloss depend on context: a `·` directly after `(` (or inside parentheses, before a `)` on the same line) is "the argument of this small function"; a `·` at the start of a tactic line keeps "focus on the next goal".

**Site owner, 2026-12-01: resolved.** In code, `·` inside parentheses reads "the argument of this small function" and at the start of a tactic line "focus on the next goal"; in prose it reads "times" between digits and nothing elsewhere.
