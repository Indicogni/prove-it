<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 34: model answer

**The flaw.** `native_decide` does not hand the kernel a proof to check. It compiles the decision
procedure for the claim, runs the compiled code, and records the answer as a new axiom of its own.
`./prove axioms` shows it: besides the three standard axioms, `groups_cover_every_word` depends on
an extra axiom generated for this one theorem. So the theorem is as trustworthy as the compiler
and every `@[implemented_by]` or `@[extern]` override the evaluation passed through; the kernel
never added up the 65 numbers. The course's evidence table (AUTHORING §12.11) says it in one
line: `native_decide` checks "the same, via compiled code" and leaves "trusts the compiler (an
extra axiom)". The grader refuses it twice: the tactic is not in the course registry, and its
axiom is outside the standard list.

The PR is right that `decide` stops on row 64, and wrong about what that means. Before the kernel
sees anything, `decide` evaluates the claim's `Decidable` instance in the elaborator, and that
evaluation stops at Lean's default `maxRecDepth`, while a row as small as 30 goes through
(`math/chapters/34-combinatorics/demos/RowSumDecide.lean` pins both). The default is a setting,
not a property of the claim: `demos/DecideLimits.lean` passes a ten-element powerset count once
the setting is raised for that one declaration. Lesson 34-05 shows the same limit (M45: `decide`
proves a true closed statement only while its evaluation fits the default limits), and its advice
is to find a proof that does not evaluate, not to raise the limit. The default limit is no sign
that the claim is hard.

**The fix.** The statement is row 64 of the law "row `n` of Pascal's triangle adds up to `2 ^ n`",
and Mathlib states that law for every `n` as `Nat.sum_range_choose` (its card is in
`demos/ChooseLemmas.lean`):

```lean
  exact Nat.sum_range_choose 64
```

`rw [Nat.sum_range_choose]` also works: it turns the left side into `2 ^ 64`, and `rw` closes the
goal by `rfl`. The axioms are now the standard three, and the kernel checks a proof term that
instantiates the general law, with no evaluation of the 65 numbers at all. The PR's worry, "a
formula we would then have to trust", has it the wrong way round: the library lemma has a
kernel-checked proof; the compiled check does not.

**The review comment (three sentences).**

> `native_decide` proves `groups_cover_every_word` by running compiled code, and `./prove axioms`
> shows the price: the theorem now rests on an extra axiom that says "the compiled check said
> yes", not on a proof the kernel checked. Our grader refuses that axiom and the tactic, so a
> clean local build is not a pass of our check, and `decide` stopping at row 64 is an evaluation
> limit, not a reason to trust the compiler. The claim is one row of Pascal's row-sum law, which
> Mathlib already proves for every row: `exact Nat.sum_range_choose 64` closes it with the
> standard axioms only.

**What the fix still does not establish.** The theorem counts flag words; it says nothing about
whether the planner's groups are the words with `k` flags on, whether it samples each group
without repeats, or how much of the `2 ^ 64` it can afford to test.
