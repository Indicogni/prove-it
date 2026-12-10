<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 45: model answer

**The flaw.** `FitsSpec f` says: whenever `f` answers yes for a drive, every file of the drive is
at most the space the drive uses. The conclusion is true of every drive, whatever `f` answers:
it is the helper `mem_le_used`. So every function meets the specification, the honest `fits` and a
`fits` that always says yes alike. The tag is `spec-tautology`: a specification that every
implementation meets, so proving it says nothing. The check shows it at once: every wrong version
of `fits` survives, including the one that answers yes for every drive.

**Why the proof was so short.** A specification whose conclusion holds anyway is proved without
looking at `f`; the proof's `_` drops the one hypothesis about `f`. "Two lines on top of a small
helper" was the symptom. The quota, the number the ticket was about, appears nowhere in the
statement.

**The fix.**

```lean
def FitsSpec (f : List Nat → Bool) : Prop :=
  ∀ files : List Nat, f files = true ↔ used files ≤ quota
```

with the proof `intro files` and `simp [fits]`. Both directions matter: "yes only when within the
quota" alone lets a stricter `fits` through (one that says yes only below the quota), and "yes
whenever within the quota" alone lets a `fits` that always says yes through.

**The review comment (three sentences).**

> `FitsSpec` concludes that every file is at most the drive's total, which holds for every drive, so
> every `fits`, including one that always says yes, meets it: a `spec-tautology`, and
> `./prove mutate` shows every wrong version surviving. The specification should say what the doc
> comment says, `f files = true ↔ used files ≤ quota`, which the honest `fits` meets and the wrong
> ones do not. Next time, run `./prove mutate` on a new specification before proving it, and be
> suspicious of a proof that never uses its hypothesis about the function.
