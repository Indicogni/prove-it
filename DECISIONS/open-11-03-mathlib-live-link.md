<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11-03 The chapter's Mathlib live link (11-03 `:::from-math`)

Status: open (integrator, math package). Not blocking: the fold states the point in words. Recorded 2026-12-01 by the 11-03 lesson builder.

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
