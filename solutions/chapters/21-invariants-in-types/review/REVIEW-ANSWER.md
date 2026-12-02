<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 21: model answer

**The flaw.** `Split.ofPercent` fills its proof field with `sorry`, and the claim it skips is
false: for any `p` above 100, `10000 - p * 100` is cut off at 0 (subtraction on `Nat` stops at
zero) while `canary` is `p * 100`, so the two shares add up to more than all traffic. For `p = 150`
the "split" sends 15000 basis points to the canary. The type `Split` promises a total of 10000, and
this value breaks that promise. `./prove axioms` lists `sorryAx` for `ofPercent_canary` even
though its own proof is one `rfl`: `rfl` unfolds `Split.ofPercent`, and the axiom check follows the
definition into the field. The linter's warning that `h` is not referenced was the second sign:
the theorem's hypothesis `p ≤ 100` did no work, because the definition never looked at it.

**Why "proofs are erased" does not make it harmless.** Erasure removes the proof from the compiled
program; it does not make the promise true. Every theorem that uses the `total` field of such a
split inherits `sorryAx`, and from a false field Lean accepts a claim and its negation:
`demos/SorryField.lean` proves both that the canary share of `Split.ofPercent 150` is at most
10000 (through the field) and that it is not (by computing). Lean also refuses to `#eval` the
value. A caller that trusts the type, for example code that computes the stable share as
`10000 - canary`, gets a wrong answer without any error.

**The fix.** Decide the bound, name its proof, and build each branch with a real proof:

```lean
def Split.ofPercent (p : Nat) : Split :=
  if h : p ≤ 100 then
    { stable := 10000 - p * 100, canary := p * 100, total := by omega }
  else
    { stable := 0, canary := 10000, total := rfl }
```

Inside the `then` branch `h : p ≤ 100` is in scope, which is what `omega` needs; without it,
`omega` reports a counterexample with `p ≥ 101`, the same inputs the teammate's `sorry` hid. The
`else` branch is the agreed rule. The teammate's theorem then needs its hypothesis:

```lean
theorem ofPercent_canary (p : Nat) (h : p ≤ 100) : (Split.ofPercent p).canary = p * 100 := by
  unfold Split.ofPercent
  simp [h]
```

`kills_over` and `kills_quarter` are `rfl` on the fixed definition.

**A three-sentence comment.** "`total := by sorry` hides a false claim: for any percentage above
100, `10000 - p * 100` is 0 while the canary gets `p * 100`, so the split sends more than all
traffic, and every theorem that touches the field inherits `sorryAx` (`./prove axioms` shows it on
`ofPercent_canary`). Erasure removes the proof from the binary, not the promise from the type:
callers that trust `stable + canary = 10000` will compute wrong shares, and Lean even accepts a
claim and its negation about `Split.ofPercent 150`. Write the field as a real proof with
`if h : p ≤ 100` and our rule for larger values; the unused-hypothesis warning on `h` and the
`sorryAx` in the axiom list would both have caught this before review."
