<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 33: model answer

**The flaw.** `native_decide` does not hand the kernel a proof to check. It compiles the decision
procedure for the claim, runs the compiled code, and records the answer as a new axiom of its own.
`./prove axioms` names one per theorem: `prime_59`, `prime_509` and `coprime_5` each depend on
an axiom generated for that theorem alone, whose name ends in `native_decide.ax_1`, outside the
item's allow-list. So each fact is as trustworthy as the compiler and every `@[implemented_by]`
or `@[extern]` override the evaluation passed through; the kernel never checked that 509 has no
factor. The course's evidence table (AUTHORING §12.11) says it in one line: `native_decide` checks
"the same, via compiled code" and leaves "trusts the compiler (an extra axiom)". The grader
refuses it twice: the banned-construct check flags each `native_decide` line, and the axiom check
names each generated axiom as outside the standard list.

**The PR's claim about `decide` is a third true.** `demos/ReviewDecidePrime.lean` pins it: `decide`
proves `Nat.Prime 59` and `Nat.Coprime 5 29464`, and stops only on `Nat.Prime 509`, with
"maximum recursion depth has been reached". The teammate saw one failure and replaced all three
proofs. That limit is the one lesson 33-01 shows on `¬ Nat.Prime 30031` (M45: `decide` proves a
true closed statement only while the kernel's evaluation fits its limits). It is a limit on
evaluation, not a sign that the claim is hard.

**The fix.**

```lean
theorem prime_59 : Nat.Prime 59 := by
  decide

theorem prime_509 : Nat.Prime 509 := by
  norm_num

theorem coprime_5 : Nat.Coprime 5 29464 := by
  decide
```

`norm_num` proves `Nat.Prime 509` with a proof made of arithmetic steps that the kernel checks; it
works for the other two facts as well. The axioms are now the standard ones, and the kernel checked
every step. The PR's worry, "a lemma we would then have to trust", has it the wrong way round: a
lemma or a `norm_num` proof is checked by the kernel; the compiled check is not.

**The review comment (three sentences).**

> `native_decide` proves the three facts by running compiled code, and `./prove axioms` shows the
> price: each theorem now rests on an extra axiom that says "the compiled check said yes", not on a
> proof the kernel checked. Our grader refuses the tactic and those axioms, and `decide` reached
> its recursion limit on `Nat.Prime 509` only, so two of the three replacements were not needed
> even by the PR's own reasoning. Keep `decide` for 59 and for the coprimality, and prove
> `Nat.Prime 509` with `norm_num`, which leaves only the standard axioms.

**What the fix still does not establish.** The three facts are what the toy key needs, not that
the key works: that `5 * 5893 = 29464 + 1`, that decryption undoes encryption, and that 30031 is
`59 * 509` are separate statements (lesson 33-05). And a 5-digit modulus is a toy: nothing here
says anything about the security of RSA.
