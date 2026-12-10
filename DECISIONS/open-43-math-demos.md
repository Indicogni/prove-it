<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-43 Mathlib demos for the math lens of chapter 43

Status: answered 2026-12-09 (engine owner) (see the last section). Before: Filed 2026-12-08 by the chapter 43 fixer, round 1. Not blocking.

## Evidence

The mathematician's review (round 1) asked for a two-handed math block that prints Mathlib's binder and set-builder notation with `pp.notation false`: `∑ i ∈ Finset.range n, f i` and `{x : ℕ | x > 2}`. `./prove dev facts` writes `generated/out/math/chapters/` for chapters 30–36 and 46 only; no Mastery chapter's math demos are generated (`ls generated/out/math/chapters/` shows no 41, 42 or 43, although `math/chapters/41-under-the-hood/demos/` and `42-proof-engineering/demos/` exist). A pinned output in a demo that the facts pipeline never runs is not a generated source, so the block cannot quote one.

## What the chapter does now

The math lens gets scoped notation and `open … in` from a core demo, `demos/ScopedNotation.lean` (43-05, and one line in the audit recipe). No Mathlib practice item is added while `open-43-engine-requests.md` §3 is open. No Mathlib output is quoted.

## Request

Generate facts and `generated/out/` for `math/chapters/40-…` to `45-…/demos` (with `version_scoped` where needed). Then chapter 43 adds `math/chapters/43-macros/demos/MathlibBinders.lean` (pinned `#check` of `∑ i ∈ Finset.range n, f i` and `{x : ℕ | x > 2}`, with and without `pp.notation`) and a `:::two-handed math name="Mathlib's binders"` block in 43-01 that quotes it, next to "the bounded quantifier".

## Engine owner resolution (Mastery fixes, 2026-12-09)

Answered: the facts exist. `dev facts` puts a chapter's core folder and its `math/` folder in one shard, and keys a math demo like a core one (`41-under-the-hood/demos/RealFootprint`, `42-proof-engineering/demos/PushNegRetired`): `generated/out/41-under-the-hood/demos/RealFootprint.txt` and the facts in `generated/facts/41.json` are there. (`generated/out/math/chapters/` holds the math-package chapters 30 to 36 and 46, which have no core folder.) A math demo must therefore not share a name with a core demo of the same chapter. Chapter 43 can add `math/chapters/43-macros/demos/MathlibBinders.lean` and quote it.
