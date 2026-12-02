---
id: 30-02-ex1
tier: warm-up
minutes: 5
lesson: 30-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Guess, check, use

Three facts about real numbers, each one line of Lean once you know the name of the Mathlib lemma behind it. No lesson prints these three names. You build each one from the statement's conclusion with the dictionary of lesson 30-02, and then you make Lean confirm it.

For each of `nonneg_product`, `pos_sum` and `below_max`:

1. **Guess.** Read the conclusion after the last colon and spell it with the words of the convention: `mul` for a product, `add` for a sum, `pos` for "greater than zero", `nonneg` for "at least zero", `le` for `≤`, `max` for the larger of two, `left` or `right` for a variant, and `_of_` before each hypothesis when the conclusion alone does not pick out one lemma.
2. **Check.** Write `#check <your guess>` in a scratch file of your own, not in the exercise file: under `math/my-proofs/` (run `./prove my-proofs init --math` once to create it), in a file that starts with `import Mathlib`. Read the card in the Infoview. Is the name known? Does the statement after its last colon match your goal? In which order does it take its hypotheses?
3. **Use.** Replace the `sorry` with one `exact` line that applies the lemma to the theorem's hypotheses, or to its numbers.

Each proof must be a single tactic. The search tactics (`exact?`, `apply?`, `rw?`, `show_term`, `hint`), `simp` in all its forms, `omega`, `decide` and `grind` are turned off: the exercise is the guess, not the search. A guess that does not exist prints "Unknown identifier"; that is information, not a failure. Try the next guess.

The last two theorems in the file are supplied. Each applies one of yours to small numbers whose hypotheses hold; they pass once your proofs do. `below_max` has no hypothesis, so it needs no such check.

The file is `math/chapters/30-meeting-mathlib/exercises/02-ex1-guess-check-use/GuessCheckUse.lean`.

Done when: `./prove check 30-02-ex1` prints "goal met: pass".
