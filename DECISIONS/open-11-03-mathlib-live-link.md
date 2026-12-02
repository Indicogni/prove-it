<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11-03 The chapter's Mathlib live link (11-03 `:::from-math`)

Status: resolved 2026-12-01 by the chapter 11 fixer, round 3 ("Chapter fixer resolution", below). Was: open (integrator, math package). Not blocking: the fold states the point in words. Recorded 2026-12-01 by the 11-03 lesson builder.

## Evidence

AUTHORING §2.7 asks every spine chapter from 03 to 12 for at least one `:::from-math` live-link item that touches ℝ or Mathlib; the chapter 11 brief gives that item to 11-03. `{{live <key>}}` resolves `chapters/<key>.lean` or `math/chapters/<key>.lean`, so the source must be a committed file of the math package. The math package has no `.lake` on the build machine, so a builder here cannot elaborate a Mathlib file or pin what `exact?` prints there (the precedent is `DECISIONS/open-05-integrator-requests.md` §5).

## What the chapter does now

`chapters/11-stuck/lessons/03-find-the-lemma-hover-check-the.md`, `:::from-math` at the end of REASON, says in words that with Mathlib the library is far larger, that lesson 30-03 climbs the same ladder at that scale with natural-language search and `hint`, and that the two reasons for a failed search stay the same. It names no Mathlib lemma and makes no claim about what a search finds there.

## Request

Add `math/chapters/11-stuck/live/EvenSearch.lean` (namespace `EvenSearch`, `import Mathlib`), for example:

```text
example (n : ℕ) : Even (n * (n + 1)) := by
  exact?
```

plus, once its output is known on the pin, a named theorem that states the same fact with the lemma the search printed (so the live link opens on a file that builds without a search call), and a `#guard_msgs` pin of the `exact?` message in a demo beside it if the lesson is to quote it. Elaborate it in the math package on the pin. Then the 11-03 `:::from-math` fold gets one sentence and the link, for example: "Try the same search on the even product with Mathlib's `Even`: {{live 11-stuck/live/EvenSearch}}". If `exact?` fails there too, the file is still useful: it shows the second reason (two steps) at Mathlib scale, and the sentence says so instead.

## Chapter fixer resolution (2026-12-01, round 3)

**Resolved.** The math package now builds on the pin (`math/.lake` holds Mathlib's build), so the chapter did the request itself.

- `math/chapters/11-stuck/live/EvenSearch.lean` (namespace `EvenSearch`, `import Mathlib`): `even_product : Even (n * (n + 1)) := Nat.even_mul_succ_self n` and `two_dvd_product : 2 ∣ n * (n + 1) := Nat.two_dvd_mul_add_one n`, no search call. Its module doc tells the reader to replace either proof by `exact?`.
- `math/chapters/11-stuck/demos/EvenSearchPin.lean` pins both searches with `#guard_msgs`: on `Even (n * (n + 1))`, `exact?` prints `Try this: [apply] exact Nat.even_mul_succ_self n`; on `2 ∣ n * (n + 1)`, `exact Nat.two_dvd_mul_add_one n`. So with Mathlib the search succeeds in one step: the second reason (two steps) depends on the library.
- `cd math && lake env lean chapters/11-stuck/live/EvenSearch.lean` and `… demos/EvenSearchPin.lean`: both elaborate with no message.
- 11-03's `:::from-math` gained two sentences (five in all): "Whether a goal needs two steps depends on the library, though: Mathlib states the even product as a single fact, so there `exact?` closes `2 ∣ n * (n + 1)` in one step. Try it, optional and ungraded: {{live 11-stuck/live/EvenSearch}}". The lesson names no Mathlib lemma. `node site/build.mjs`: the link renders (`mathlib-stable` project), no chapter 11 error.
- Note for CI: nothing in CI elaborates `math/chapters/**` files yet, so the pin is evidence that has to be rerun by hand after a Mathlib bump.
