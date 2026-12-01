<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 10: model answer

**The flaw.** `native_decide` does not hand the kernel a proof to check. It compiles the decision
procedure for the claim, runs the compiled code, and records the result as a new axiom of its own.
`./prove axioms` names it: `all_rates_le` depends on `RateTable.all_rates_le._native.native_decide.ax_1`
and on nothing else. So the theorem is exactly as trustworthy as the compiler and every
`@[implemented_by]` or `@[extern]` override the evaluation passed through; the kernel never saw the
5000 cases. The course's evidence table (AUTHORING §12.11) puts it in one line: `native_decide`
covers "the same, via compiled code" and leaves "trusts the compiler (an extra axiom)". The grader
refuses it twice: the tactic is not in the course registry, and its axiom is outside the standard
list.

The PR description is right that `decide` stops at the recursion limit on this table (put
`unfold rateLimit` and `decide` in the GAP and read the error). That limit is a limit on how far the
kernel will evaluate, not a sign that the claim is hard. The way around it is a proof that does not
enumerate.

**The fix.** Prove the bound for every tier, so there is no table to evaluate:

```lean
  intro t _
  unfold rateLimit
  by_cases h : t < 3 <;> simp [h]
```

After `unfold rateLimit` the goal is an `if` on `t < 3`. `by_cases` splits on that condition, and
in each case `simp [h]` picks the branch with `h` and checks a closed inequality (`100 ≤ 1000` or
`1000 ≤ 1000`). The axioms are now within the standard list, and the proof never uses the bound
`t < 5000`: it holds for every `t`.

**The review comment (three sentences).**

> `native_decide` proves `all_rates_le` by running compiled code, and `./prove axioms` shows the
> price: the theorem now rests on the axiom `all_rates_le._native.native_decide.ax_1`, which says
> "the compiler was right", instead of on a proof the kernel checked. Our grader refuses that axiom
> and the tactic for exactly that reason, so a green local build is not a pass of our check. You
> don't need a bigger table check at all: `intro t _`,
> `unfold rateLimit` and `by_cases h : t < 3 <;> simp [h]` prove the ceiling for every tier, with
> the standard axioms only.

**What the fix still does not establish.** The theorem is about `rateLimit` as written. It says
nothing about whether the gateway enforces that function, or whether 1000 is the right ceiling for
the capacity plan.
