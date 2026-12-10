<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 43: answer

**The flaw.** The last alternative of `bounds` is `sorry`. `first` runs it whenever `omega` and `unfold clamp; grind` both fail, so the tactic never fails: on a goal it cannot prove, it closes the goal without a proof. Five of the six lemmas are proved by the honest alternatives. `level_le_hi` is not: it is a statement about every list of changes, `level` is defined by recursion on the list, and neither arithmetic nor unfolding `clamp` (which does not even occur in the goal) can reach it. Lean still reports it: the starter outcome is `sorry level_le_hi`, the file prints "declaration uses `sorry`" for that lemma among the unused-variable warnings, and `#print axioms level_le_hi` lists `sorryAx`, while `#print axioms clamp_mono` lists only standard axioms. "The build is green" was true and beside the point: a `sorry` is a warning, not an error. "`#check` prints exactly the statement we had before" was also true: `sorry` does not change a statement, it removes the proof.

**The fix.** Drop the last alternative, so `bounds` fails on goals it cannot prove:

```lean
macro "bounds" : tactic => `(tactic| first | omega | (unfold clamp; grind))
```

and prove `level_le_hi` by induction on the list, keeping the starting level general, because each step starts from a different level:

```lean
  induction ds generalizing acc with
  | nil => exact hacc
  | cons d ds ih => exact ih _ (clamp_le_hi lo hi _ h)
```

The step case uses `clamp_le_hi`: after one change the level is a clamp, so it is at most `hi`, which is the hypothesis the rest of the list needs. The other five proofs stay `bounds`. Keeping `| sorry` and proving `level_le_hi` by hand does not pass: the item refuses `sorry` anywhere in your regions, because the next lemma the tactic cannot prove would be hidden the same way.

**A review comment, three sentences.** "The `| sorry` alternative makes `bounds` close every goal that `omega` and `grind` cannot, so a lemma it cannot prove builds with a warning and `sorryAx`, not an error. That is what happened to `level_le_hi`: it is about every list of changes, so it needs induction, which no alternative in the list does, and the warning sits among the unused-variable warnings of the same lemma. Please remove the last alternative so the tactic fails loudly, and prove `level_le_hi` by `induction ds generalizing acc` using `clamp_le_hi` in the step; before the controller module adopts `bounds`, run `#print axioms` on what it proves."
