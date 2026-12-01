---
id: 11-02-ex1
tier: warm-up
minutes: 5
lesson: 11-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# One input is enough

Two claims from school algebra, stated on `Nat`. On `Nat`, subtraction stops at 0 and `/` rounds down, as in lesson 01-02. So both claims are false, and each needs exactly one input to refute it.

1. Find an input for each claim. Try small values first: 0, 1, a pair with `a` smaller than `b`. You can `#eval` candidates in a scratch file of your own (the recipe is "A scratch file of your own" in IN YOUR EDITOR of lesson 11-01; a line added to this file outside the GAPs fails the check).
2. `not_sub_add_cancel`: `intro h` is written for you. In the GAP, apply `h` to your two numbers (`have hBad := h …`), then refute `hBad` with `exact absurd hBad (by decide)`.
3. `not_div_two_mul_two`: the same three steps, and this time you write `intro h` yourself.

`¬` is read "not" and typed `\not`. If `decide` reports that a proposition "is false", the input you chose does not break the claim: the claim holds there, so `hBad` is true and cannot be refuted. Pick another input.

Repo path: `chapters/11-stuck/exercises/02-ex1-one-input-is-enough/OneInput.lean`

Done when: `./prove check 11-02-ex1` prints "goal met: pass".
