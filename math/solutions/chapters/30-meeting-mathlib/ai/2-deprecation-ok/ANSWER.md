<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 30-ai2 · Answer

**Verdict: correct.** Tag: `correct`.

The claim "it compiles, and the yellow line does not affect the proof" is true. The evidence, from
`./prove ai-check … output/Proof.lean.txt --against … contract/CONTRACT.lean`:

- The file builds: no errors, and no `sorry`.
- The statement of `third_le` matches the contract (the report counts the statement check among
  the checks that passed), so the assistant proved what you asked for, not a nearby claim.
  `ThirdLe.lean` locks the same statement.
- The axioms are the standard ones (`propext`, `Classical.choice`, `Quot.sound`), as for any
  proof that goes through Mathlib's real numbers.
- The one warning is a deprecation: it names the assistant's `div_nat_le_self_of_nonnneg` as
  deprecated and names its replacement, `div_nat_le_self_of_nonneg` (the protected file
  `residue/DeprecationEvidence.lean` beside this answer pins the warning). The two names differ by one
  letter: the old one has a misspelled `nonnneg`, with three `n`s, and the new one has two.
  Mathlib fixed the spelling and kept the old name as a deprecated alias, so old code still builds.

**The update.** In `ThirdLe.lean`:

```lean
  exact div_nat_le_self_of_nonneg hx 3
```

`./prove check 30-ai2` then passes with no warning, and the grader confirms that the proof uses
the current name.

**Why a deprecation warning is a version smell, not an error.** A warning does not stop Lean from
checking the proof: the deprecated name is an alias of the same lemma, so the kernel checks the
same proof term either way. What the warning tells you is about time: the proof was written
against an older Mathlib, where that name was current, and Mathlib removes deprecated aliases
after a while. The proof is correct today and will stop building after a future update, so
updating the name now, while the warning still says what to replace it with, is cheaper than
later, when the name is gone and the error says only "Unknown identifier" (as for the names in
30-ai1). Lesson 30-01 makes the same point with `push_neg`.

**What the message got right and wrong.** It is right that the yellow line does not affect the
proof today. "Only a naming notice" undersells it: it is also the notice that this line will break
on a later Mathlib.
