<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 2 review: model answer

**The flaw.** The teammate's `businessHours t` is `17 ≤ t ∧ t ≤ 9`: the two bounds are swapped. No number is at least 17 and at most 9, so no hour is a business hour, and `fee_small` is about nobody. Its hypothesis `hb` can never hold, so the theorem holds whatever it concludes (lesson 12-02). That is why `omega` closed it without a case split on the `if` in `fee`: after `unfold businessHours at hb`, the facts `17 ≤ t` and `t ≤ 9` contradict each other, and `omega` derives the goal from the contradiction alone. It never needed the amount, so the linter's note is the clue: `ha`, the bound on the amount, is unused. A correct proof of a fee bound has to use the bound on the amount.

**How to see it with tools.** `./prove check` on a copy of the file shows a warning for the `sorry` of the course's `hours_examples`, which is the learner's to fill, and another for the unused variable `ha`. A witness by hand fails: at noon, `businessHours 12` reads `17 ≤ 12 ∧ 12 ≤ 9`, which is false; so is every other hour. The course's `hours_examples` cannot be proved for the shipped definition either: its first part asks for `businessHours 9`, which is false there.

**The fix.**

```lean
def businessHours (t : Nat) : Prop :=
  9 ≤ t ∧ t ≤ 17

theorem fee_small (t amt : Nat) (hb : businessHours t) (ha : amt ≤ 500) : fee t amt ≤ 5 := by
  unfold businessHours at hb
  unfold fee
  simp [hb]
  omega
```

With the real hours, the teammate's three lines fail: `omega` cannot see inside the `if` of `fee`. `simp [hb]` uses `hb` to pick the branch of `if 9 ≤ t ∧ t ≤ 17 then amt / 100 else amt / 50`, leaving `amt / 100 ≤ 5`, and `omega` closes that from `ha`: at most 500 cents, divided by 100 and rounded down, is at most 5. Now both hypotheses are used. `hours_examples` takes `refine ⟨?_, ?_, ?_⟩`: the first part is `intro t h9 h17`, `unfold businessHours`, `exact ⟨h9, h17⟩`, and the two hours outside are `unfold businessHours` then `decide`. Its first part is a statement about every hour from 9 to 17, so a definition that only lists the hours 9 and 17 cannot prove it. The hidden witness, a payment of 300 cents at 9:00, applies `fee_small`, so the hypotheses can all hold at once.

**The review comment (three sentences).**

> `businessHours` has its bounds swapped (`17 ≤ t ∧ t ≤ 9`), so no hour satisfies it, and `fee_small` holds only because its hypothesis can never be true: it promises nothing about any real payment. That is also why `omega` closed it without looking at the `if` in `fee`, and why the linter flagged `ha` as unused, which is a warning about the statement, not about a name. Before opening a PR, apply the theorem to one concrete case the ticket names (a 300-cent payment at noon): if you cannot, the hypotheses are vacuous.

**Why the description did not help.** It says the proof is three lines and that `omega` "does the rest", and it does not mention the warning at all. A proof of a fee bound that never looks at the amount, and never opens the `if` of `fee`, is easier than the problem it claims to solve; when that happens, the statement may be weaker than the problem, here weak enough to be about nothing. The warning the description leaves out is the evidence.
