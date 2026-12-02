<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 35: model answer

**The flaw.** `tendsTo_add3` is not proved, although every helper is correct. `Near x A ε` means "within `ε / 2`": the definition spends half of the tolerance on each number, which is the right budget for two numbers. `near_add h₁ h₂` therefore returns `|a n + b n - (A + B)| < ε`: the whole tolerance, not half of it. The second `near_add` asks for `Near (a n + b n) (A + B) ε`, that is, a distance below `ε / 2`, and the teammate hands it a distance below `ε`. Lean's application type mismatch on the last line names both types; they look alike only until `Near` is unfolded. The report's starter line is in `generated/out/35-limits/review/ThreeSum.txt`.

**Why it looked right.** The pull request reads `near_add` as "the sum of two near numbers is near", but its conclusion is not a `Near` fact: it is a bound with the full `ε`. Packaging the budget in a definition hid it from the main proof, which is where three sequences share it.

**The fix.** Ask `all_near` for `ε / 2`. Then `a n` and `b n` are within `ε / 4` each and `near_add h₁ h₂` gives a distance below `ε / 2`, which is `Near (a n + b n) (A + B) ε`. The third sequence is now within `ε / 4`, so weaken it to a `Near … ε` fact before the second `near_add`:

```
  obtain ⟨N, hN⟩ := all_near ha hb hc (ε / 2) (by positivity)
  …
  have h₃' : Near (c n) C ε := by
    unfold Near at h₃ ⊢
    linarith
  exact near_add h₁₂ h₃'
```

The budget is then `ε / 4 + ε / 4 + ε / 2`, which adds up to `ε`. The fixed file is `math/solutions/chapters/35-limits/review/ThreeSum.lean`. Any split whose parts add up to at most `ε` works; a direct proof that unfolds `Near` three times and uses the triangle inequality twice is also a fix.

**The review comment (three sentences).**

> `tendsTo_add3` claims the sum law for three sequences, but the second `near_add` is given a distance below `ε` where it needs a `Near` fact, which is a distance below `ε / 2`, so the theorem is not proved. `./prove check 35-review` shows it as an application type mismatch on the last line, and unfolding `Near` shows the factor 2 between the two types. `Near` hard-codes the budget for two numbers, so three numbers need a smaller tolerance from `all_near` (`ε / 2`) and one weakening step, not a second application of the two-number law.

**Why the PR description did not help.** "Builds clean on my machine" was not true of this file, and "the helpers did it once" is the problem: a budget written once, for two, was spent three times. The error message was the review.
