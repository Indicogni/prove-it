---
id: 41-02-ex2m
tier: core
minutes: 10
lesson: 41-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Strong induction from the recursor

Lesson 08-05 used strong induction, `induction n using Nat.strongRecOn`: to prove `P n` you may assume `P m` for every `m < n`. Is that a new principle, or does it follow from ordinary induction? Prove it from `Nat.rec`, the recursor of lesson 41-02.

Ordinary induction hands the step only the claim for `k`, and strong induction needs more. The file states the stronger claim to carry along as its own theorem, `holds_below`: "`P m` holds for every `m < n`", for every `n`.

1. In GAP `g1`, prove `holds_below` with one application of `Nat.rec`, whose motive is that stronger claim, `(motive := fun n => ∀ m, m < n → P m)`.
2. In GAP `g2`, prove `strong` from `holds_below`.

One trap in the zero case. Goals made by `Nat.rec` print the constructors themselves, `Nat.zero` and `k.succ`, not `0` and `k + 1`. They are the same numbers, but `omega` reads the text of a goal: it knows the numeral `0` and treats `Nat.zero` as an unknown it cannot see inside, so `exfalso; omega` on `hm : m < Nat.zero` fails with a "counterexample" that lists `Nat.zero` as a variable. Close the zero case with `cases hm`: no constructor of `<` builds `m < 0`, so there are no cases left. Or restate the hypothesis first with `have h0 : m < 0 := hm`, which Lean accepts because the two types unfold to the same term; then `omega` sees a numeral.

Two routes are refused. `Nat.strongRecOn`, `termination_by`, `decreasing_by` and the `induction` tactic are the principle you are deriving. And no step may be classical: on a goal that is not arithmetic, such as `P m`, `omega` brings in `Classical.choice` unless `exfalso` comes first (`demos/OmegaClassical.lean` prints both footprints). A theorem that calls itself on smaller numbers is the same principle in disguise, so it is not a derivation either. The grader asks for `Nat.rec` in `holds_below` and for `holds_below` in `strong`.

File: `chapters/41-under-the-hood/exercises/02-ex2m-strong-induction/StrongInduction.lean`

Done when: `./prove check 41-02-ex2m` prints "goal met: pass".
