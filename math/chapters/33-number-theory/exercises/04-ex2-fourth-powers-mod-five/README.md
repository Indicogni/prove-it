---
id: 33-04-ex2
tier: core
minutes: 8
lesson: 33-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Fourth powers mod five

Raise a natural number to the fourth power and divide by 5. Try a few: 1, 16, 81, 256 and 625 leave remainders 1, 1, 1, 1 and 0. Prove that 0 and 1 are the only remainders that can appear.

1. `pow_four_zmod_five` (GAP `g1`): the same claim inside `ZMod 5`, where there are five elements to check. The statement is supplied; prove it as lesson 33-04 proved the squares mod 4.
2. `pow_four_mod_five` (GAP `g2`): for every `n`, `n ^ 4 % 5` is 0 or 1. The proof is blank. Lemmas of your own, if you want any, go in the `helpers` region above both.

Lesson 33-04 showed two routes, and either one finishes step 2. In this chapter the checker does not yet accept `^` in lines you type; the statements already contain every power you need, and both routes below get by without writing one.

- **Split on the remainder**, as the last digit does: bound `n % 5`, record how the remainder of `n ^ 4` depends on it, split, and finish each case. When you need a power fact, let Lean state it: `have hp := Nat.pow_mod …` with no type after `hp`, then read it in the Infoview.
- **Check the residues and move back**, as the squares mod 4 and `examples/LastDigitResidues.lean` do: apply step 1 at `n`, which Lean reads as an element of `ZMod 5`, and carry each of its two answers back to ℕ with the cast lemma `ZMod.natCast_eq_natCast_iff'` (its card is in lesson 33-04).

The residue route's first case goes like this:

```lean
rcases pow_four_zmod_five n with h | h
· left
  apply (ZMod.natCast_eq_natCast_iff' _ 0 5).mp
  push_cast
  exact h
```

The second case is the same with `right` and 1. The `_` is the number whose cast the lemma talks about. `apply` reads it off the goal, `n ^ 4 % 5 = 0`, so you never type `n ^ 4`. Written the other way, as `have h0 := ZMod.natCast_eq_natCast_iff' (n ^ 4) 0 5`, or with the lemma's type after `h0`, the line contains `^`, and the checker refuses it. The lesson's example uses the same `_` with `.mpr`, after `intro h` has put the remainder fact in the context.

`exact?`, `apply?`, `hint` and `aesop` are turned off for this item.

The file is `math/chapters/33-number-theory/exercises/04-ex2-fourth-powers-mod-five/FourthPowers.lean`.

Done when: `./prove check 33-04-ex2` prints "goal met: pass".
