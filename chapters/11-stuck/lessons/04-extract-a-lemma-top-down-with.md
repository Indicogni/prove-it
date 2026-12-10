---
id: 11-04
title: "Extract a lemma: top-down with `sorry`"
minutes: 36
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [Nat.mul_dvd_mul]
requires: []
lens: both
lab: proof-theater
lab_model: 11-stuck/examples/SixDvd
figures: [I1102, I1104]
recall: [11-03-a, 04-04-a, 03-03-a]
skills: [evidence, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: two reasons a search for a lemma fails ({{lesson 11-03}}), what `have` adds to a proof state ({{lesson 04-04}}), and what a `sorry` warning does and does not tell you ({{lesson 03-03}}). The last card carries this lesson. A `sorry` is a hole that other proofs can build on, and today you build on holes on purpose.

## COMMIT

Kind (d) of {{lesson 11-01}} is a missing lemma: no counterexample turned up, so you work on the proof (a working hypothesis until the proof closes), and the stuck goal needs a step that no move you tried takes. {{lesson 11-03}} searched the library for that step. Often the library does not have it in the form you need, and you state the step yourself and prove it. This lesson does that from the top down: the plan first, the pieces after.

The running claim is about numbers. Multiply three consecutive natural numbers: 1 · 2 · 3 = 6, 2 · 3 · 4 = 24, 5 · 6 · 7 = 210. Each product is a multiple of 6. In Lean the claim is `6 ∣ n * (n + 1) * (n + 2)`, where `∣` is read "divides" and typed `\mid` (it is not the ASCII bar `|`). On paper the proof is a plan of three claims. The product is a multiple of 2. It is a multiple of 3. And a number that is a multiple of both is a multiple of 6. `demos/SixDvdPlan.lean` writes each claim as a lemma whose proof is `sorry`, then assembles the main theorem from them. Here is the whole file:

```lean src=chapters/11-stuck/demos/SixDvdPlan.lean
/-- Step 1: 2 divides the product of three consecutive numbers. -/
theorem two_dvd_prod (n : Nat) : 2 ∣ n * (n + 1) * (n + 2) := by
  sorry -- @at p1

/-- Step 2: 3 divides the product of three consecutive numbers. -/
theorem three_dvd_prod (n : Nat) : 3 ∣ n * (n + 1) * (n + 2) := by
  sorry -- @at p2

/-- Step 3: a number divisible by 2 and by 3 is divisible by 6. -/
theorem six_dvd_of_two_three (m : Nat) (h2 : 2 ∣ m) (h3 : 3 ∣ m) : 6 ∣ m := by
  sorry -- @at p3

/-- The goal, assembled from the three steps. -/
theorem six_dvd_prod (n : Nat) : 6 ∣ n * (n + 1) * (n + 2) :=
  six_dvd_of_two_three _ (two_dvd_prod n) (three_dvd_prod n)
```

The last proof is a term, not a tactic block: there is no `by`. Read it as a function call. It calls the third lemma with two proofs, one for each of its hypotheses `h2` and `h3`.

```commit
id: a
kind: number
prompt: A plan for "6 divides n(n+1)(n+2)" has three lemmas proved by `sorry` and a main theorem assembled from them, with no `sorry` of its own. How many "declaration uses sorry" warnings does Lean print?
answer: {{fact 11-stuck/demos/SixDvdPlan warnings}}
band: exact | Right: one warning per lemma, and none for the main theorem, whose text holds no `sorry`.
band: close | Close, but warnings are counted exactly. Count the declarations whose own text contains `sorry`.
band: low | Too few. Lean does not warn once per file: every declaration whose text contains `sorry` gets its own warning, and each lemma has one. | misc=sorry-warning-count
band: high | Too many. Lean warns once per declaration whose text contains `sorry`, not once per use of a lemma. | misc=sorry-warns-users
band: other | If you said 4, you expected the main theorem to be warned too. Its text has no `sorry`, so it gets no warning; `#print axioms` is what shows its dependence. If you said 2, count again: each lemma is its own declaration. | misc=sorry-warns-users
```

```commit
id: b
kind: choice
prompt: The plan checks: no errors, only `sorry` warnings. What has been shown?
choice: x | The theorem itself: Lean checked it, and only the lemma proofs are left as details. | misc=plan-is-proof
choice: z | Nothing yet: a file that uses `sorry` anywhere proves nothing until every hole is filled. | misc=sorry-voids-file
choice: y | That the lemmas, if true, give the theorem; each `sorry` is still an open claim. | correct
feedback: x | A `sorry` is not a detail. It is the axiom `sorryAx`, which proves any statement, false ones included ({{lesson 03-03}}). Until each lemma has a proof, the theorem rests on claims nobody has checked.
feedback: z | It proves less than the theorem, but not nothing: Lean checked that each lemma's statement fits where the assembly uses it. That is not automatic. REASON shows a plan that fails this check before any lemma is proved.
```

## LAB

:::lab proof-theater model=11-stuck/examples/SixDvd caption="What you're looking at: the plan of SixDvdPlan with every lemma proved, one tactic at a time. Each lemma is a short proof with an idea of its own; the main theorem only joins them."
Step through `two_dvd_prod`, then `three_dvd_prod`. Before each `rcases` line, say how many goals will be open after it, then step and compare. In each case, which factor of the product carries the 2 or the 3? The main theorem has no steps to show: its proof is the one-line assembly from COMMIT.
:::

:::reveal a
{{fact 11-stuck/demos/SixDvdPlan warnings}}, one per lemma. Lean prints "declaration uses `sorry`" at each declaration whose own text contains `sorry`. The main theorem contains none: its proof is a term built from the names of the lemmas. That does not make it proved. `#print axioms` follows a proof through every name it uses, and the demo pins what it reports for the main theorem:

```lean
/-- info: 'SixDvdPlan.six_dvd_prod' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms six_dvd_prod
```

The engine counts {{fact 11-stuck/demos/SixDvdPlan sorries}} declarations that rest on `sorry` in this file: the lemmas and the theorem built on them.
:::

:::reveal b
"That the lemmas, if true, give the theorem; each `sorry` is still an open claim." Lean checked the assembly: each lemma's statement fits the place where the main theorem uses it. So once every lemma is proved, the theorem is proved, with no change to the assembly. Until then the plan is a promise with holes in it. A false lemma means this plan cannot be completed: restate that lemma, or change the plan.
:::

## REASON

### Plan first

If you picked "the theorem itself", you read a plan that checks as a proof. If you picked "nothing yet", you read it as empty. It is neither.

:::familiar math
A long proof on paper is usually written top-down: the main result, the lemmas it needs, why they give the result, and the lemmas' proofs afterwards. A referee can check the reduction before reading a single lemma.
:::

Lean checks that reduction too. A lemma with hypotheses is a function from proofs to a proof ({{lesson 03-02}}, {{lesson 06-01}}): `six_dvd_of_two_three` takes a number `m`, a proof of `2 ∣ m` and a proof of `3 ∣ m`, and returns a proof of `6 ∣ m`. The `_` asks Lean to fill in `m` from the types around it ({{lesson 03-03}}). Lean checks that every argument has the type the function asks for. When each does, the plan checks:

:::expected 11-stuck/demos/SixDvdPlan

No errors: the pieces fit, and the warnings mark the holes. A plan that checks has proved one thing: **if** the lemmas are true, the theorem follows.

### Count the holes

The warnings and the axiom list count different things ({{lesson 03-03}}). A warning marks where a hole is written; `#print axioms` marks everything that rests on one, because `sorry` is the axiom `sorryAx` (M7), which proves anything. The theorem is proved only when its axiom list no longer shows `sorryAx`.

Prove the lemmas one at a time and the count falls. `demos/SixDvdHalf.lean` has two lemmas proved and `three_dvd_prod` still `sorry`: {{fact 11-stuck/demos/SixDvdHalf warnings}} warning, and {{fact 11-stuck/demos/SixDvdHalf sorries}} declarations still rest on `sorry`, the open lemma and the main theorem:

```lean
/-- info: 'SixDvdHalf.six_dvd_prod' depends on axioms: [propext, sorryAx, Quot.sound] -/
#guard_msgs in
#print axioms six_dvd_prod
```

The other two are standard axioms ({{lesson 00-04}}). In the finished plan, `examples/SixDvd.lean`, {{fact 11-stuck/examples/SixDvd sorries}} declarations rest on `sorry`, and the axioms are {{fact 11-stuck/examples/SixDvd axioms}}. The main theorem was never edited.

:::figure I1102 caption="What you're looking at: the plan for six_dvd_prod as a call, two lemmas plugged into the sockets of a third. The theorem is proved only when every lemma is. Frame 4: a plug that does not fit." misread="a plan that checks is a proof"

### A plan that does not fit

`demos/PlanMismatch.lean` is the same plan, with `three_dvd_prod` stated as someone might first write it: `3 ∣ n * (n + 1)`. Every lemma is still `sorry`.

:::read-the-error 11-stuck/demos/PlanMismatch
- Lean underlines the argument `three_dvd_prod n` inside the assembly, on line {{fact 11-stuck/demos/PlanMismatch first_error_line}}. The lemmas above it print only their `sorry` warnings.
- "Application type mismatch": a function received an argument of the wrong type. "has type" is what the argument proves, `3 ∣ n * (n + 1)`; "is expected to have type" is what the function needs there, `3 ∣ n * (n + 1) * (n + 2)`, since the main theorem's statement fixed `m`.
- The real cause is a few lines up, in the statement of `three_dvd_prod`: its product lacks the factor `n + 2`. That lemma is also false: at `n = 1` its product is 2.
- The fix: restate the lemma as the plan needs it. No proof was written for the wrong statement, so nothing is lost.
:::

That is the reason to write the plan first: a lemma stated a little wrong is found in seconds, before anyone spends an hour proving it.

:::fold Write something before opening: a lemma's statement names the same number the plan needs, written another way, for example with the factors grouped differently. Does the plan check?
Not always. Lean accepts a lemma's statement where the slot needs one that is the same up to unfolding definitions and computing: definitionally equal ({{lesson 11-03}}). `a * b * c` and `a * (b * c)` are the same number, but turning one into the other takes a lemma (associativity), not an unfolding, so they are not definitionally equal. In the plan of this lesson the assembly needs the left-grouped product `n * (n + 1) * (n + 2)`, so a lemma about another grouping does not fit until you restate it or rewrite it. The read-the-state item of this lesson shows a plan that fails this way.
:::

### Fill the holes one at a time

Each lemma is now a small problem with its own idea. For `two_dvd_prod`: one of `n` and `n + 1` is even. `omega` proves that disjunction (divisibility by a fixed number is linear), but it treats a product of unknowns as one more unknown ({{lesson 10-02}}). So the proof splits into cases with `rcases`, and in each case carries the factor out to the whole product with two library facts from {{lesson 11-03}}:

```lean
/-- info: Nat.dvd_mul_right_of_dvd {a b : Nat} (h : a ∣ b) (c : Nat) : a ∣ b * c -/
#guard_msgs in
#check Nat.dvd_mul_right_of_dvd

/-- info: Nat.dvd_mul_left_of_dvd {a b : Nat} (h : a ∣ b) (c : Nat) : a ∣ c * b -/
#guard_msgs in
#check Nat.dvd_mul_left_of_dvd
```

Read them aloud: if `a` divides `b`, then `a` divides `b` times anything, with the new factor on the right or on the left. Which one a case needs depends on the grouping. Multiplication groups to the left, like `+` ({{lesson 07-05}}): `n * (n + 1) * (n + 2)` is `(n * (n + 1)) * (n + 2)`, so `n + 2` is one step from the top, and `n` and `n + 1` are two steps down:

:::figure I1104 caption="What you're looking at: the product n * (n + 1) * (n + 2) as Lean groups it, a tree; each arrow up is one lemma, named by the side where the new factor sits, and each case of three_dvd_prod follows one path." misread="the three factors sit side by side, so every case uses the same lemma"

In `three_dvd_prod` the split is three ways, one goal per remainder:

:::state 11-stuck/examples/SixDvd@u2 after

That is {{fact 11-stuck/examples/SixDvd#u2 goals_after}} goals. In the last case the multiple of three is `n + 2`, so one use of {{name Nat.dvd_mul_left_of_dvd}} reaches the whole product; the other cases climb the tree twice. `six_dvd_of_two_three` is a single `omega`: divisibility of `m` by 2, 3 and 6 is linear.

### From `have` to lemma

More often you are in the middle of a proof, stuck on one step. Work the same way, from the inside: write the step as `have step : … := by sorry`, check that the rest of the proof closes around it, then decide whether the `have` should become a lemma of its own.

:::two-handed math name="six divides three in a row"
The same theorem can be proved in one piece, with the factor 2 and the factor 3 each written as a `have` inside the proof (`examples/SixDvdOneProof.lean`):

```lean
theorem six_dvd_prod (n : Nat) : 6 ∣ n * (n + 1) * (n + 2) := by
  have h2 : 2 ∣ n * (n + 1) * (n + 2) := by -- @at o1
    have h : 2 ∣ n ∨ 2 ∣ n + 1 := by omega
    rcases h with h | h
    · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_right_of_dvd h (n + 1)) (n + 2)
    · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_left_of_dvd h n) (n + 2)
  have h3 : 3 ∣ n * (n + 1) * (n + 2) := by -- @at o2
    have h : 3 ∣ n ∨ 3 ∣ n + 1 ∨ 3 ∣ n + 2 := by omega
    rcases h with h | h | h
    · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_right_of_dvd h (n + 1)) (n + 2)
    · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_left_of_dvd h n) (n + 2)
    · exact Nat.dvd_mul_left_of_dvd h (n * (n + 1))
  omega -- @at o3
```

It checks, but its two halves share nothing: each is a separate idea about remainders, buried in a proof about 6. As lemmas, each can be searched for ({{lesson 11-03}}), tested on small numbers ({{lesson 11-02}}) and proved alone, and the main theorem reads like its paper proof.
:::

:::two-handed code name="a day of refunds"
`refundAll` applies a list of refunds in order with `refundFixed`, the fixed refund of {{lesson 11-01}}. The cap comes first here, unlike `refundFixed balance amount cap`:

```lean
def refundAll (cap : Nat) : Nat → List Nat → Nat
  | balance, [] => balance
  | balance, amount :: rest => refundAll cap (refundFixed balance amount cap) rest
```

The promise: a wallet that starts at or under the cap ends at or under it. `demos/RefundAllPlan.lean` writes the induction in full, generalizing `balance` ({{lesson 08-04}}), because `refundAll` calls itself with a new balance. The step needs one fact about a single refund, so the plan names it, leaves it open, and passes the new balance and that fact to `ih`:

```lean
  | cons amount rest ih =>
    have step : refundFixed balance amount cap ≤ cap := by -- @at s3
      sorry
    exact ih (refundFixed balance amount cap) step -- @at s4
```

The file builds with {{fact 11-stuck/demos/RefundAllPlan warnings}} warning: the step is the only hole. `examples/RefundAll.lean` turns the step into a lemma stated before the theorem, `refundFixed_le_cap`, restated without the hypothesis `h`.
:::

Here is the refund step at the `have` line, before and after it. `ih` holds for every balance (`∀` is read "for all") and asks for a proof that the balance is within the cap; the `have` adds `step`, and the goal does not change:

:::state 11-stuck/demos/RefundAllPlan@s3 both

Inside a `have`, the proof may use everything in the context; a lemma sees only what its statement gives it. So give an extracted lemma exactly the hypotheses its proof uses. `refundFixed_le_cap` uses none: the refund caps any balance, so it does not need `h : balance ≤ cap`. {{lesson 11-01}}'s linter warning flagged `h` as unused; this proof, which never mentions `h`, is the evidence. A lemma with fewer hypotheses fits more places.

:::fold Write something before opening: the context of the step held `h : balance ≤ cap`. Stated with that hypothesis, would `refundFixed_le_cap` still fit the step?
Yes, here, because `h` is in the context of the step and you could pass it. But that lemma promises less, and the next proof that needs it may have no `h` at hand. A hypothesis the proof does not use is a cost to every caller. State the lemma with what its proof needs, no more.
:::

When should a `have` become a named lemma? When it has a proof idea of its own (a case split, an induction); when you need it more than once; when you want to search for it, test it on small inputs or read it alone; and when the proof around it has grown too long to read ({{lesson 11-06}}). A `have` that is one line of `omega` can stay.

:::paper
Claim: for every natural number n, 6 divides n(n + 1)(n + 2). It suffices that 2 and 3 both divide the product, since a number divisible by 2 and by 3 is divisible by 6. One of n and n + 1 is even, and one of n, n + 1, n + 2 is a multiple of 3 (their remainders on division by 3 differ). A divisor of one factor divides the product.
:::

:::not-proved
`six_dvd_prod` says that 6 divides the product; it does not compute the quotient, and it does not prove the stronger facts nearby (the product of four consecutive numbers and 24, for example). It is about `Nat`. It trusts the library facts it cites, which the kernel checked like any proof. Axioms: {{fact 11-stuck/examples/SixDvd axioms}}. `refundAll_le_cap` says the wallet ends within the cap; it says nothing about refunds lost to the cap, nor about the order of the list. Axioms: {{fact 11-stuck/examples/RefundAll axioms}}.
:::

:::from-code
This is writing an interface first: signatures, stub bodies, and a caller that type-checks against them. A stub that throws fails its tests; a `sorry` stub is an axiom, so the build stays green, and only the warning and `#print axioms` show the work is unfinished. Make the axiom list part of your definition of done.
:::

:::from-math
This is the structure of most written proofs: lemmas first, each cited where it is used. Lean checks the citations: a lemma whose statement does not quite match its use is an error, not a gap a reader fills silently. A blueprint (chapter 36) is this plan at the scale of a whole project.
:::

## IN YOUR EDITOR

Open `chapters/11-stuck/demos/SixDvdPlan.lean` and put the cursor on the `sorry` of `three_dvd_prod` (line {{fact 11-stuck/demos/SixDvdPlan#p2 line}}). The Infoview shows the claim that hole stands for:

:::state 11-stuck/demos/SixDvdPlan@p2 before

Hover over the name of each lemma, where Lean puts its warning, and over the name `six_dvd_prod`, which carries none. Then copy the proof of `two_dvd_prod` from `examples/SixDvd.lean` over its `sorry` and watch one warning go. Undo your edit when you are done (`git checkout -- chapters/11-stuck/demos/SixDvdPlan.lean`), because demos are course files. Check this lesson's exercises from the repository root:

```sh
./prove check 11-04
```

To check the finished plan on its own, run `./prove check chapters/11-stuck/examples/SixDvd.lean`. You should see:

:::expected 11-stuck/examples/SixDvd

## PRACTICE

**Warm-up** (`11-04-ex1`, about 6 minutes): a plan for "4 divides the product of four consecutive numbers", grouped as the outer pair and the inner pair. The assembly checks; prove the two lemmas about the pairs and watch the count fall. In the browser: {{live 11-stuck/exercises/04-ex1-finish-the-plan/FinishPlan}}

The step that joins the pairs is proved for you with one more library fact:

```lean
/-- info: Nat.mul_dvd_mul {a b c d : Nat} : a ∣ b → c ∣ d → a * c ∣ b * d -/
#guard_msgs in
#check Nat.mul_dvd_mul
```

Read it aloud: if `a` divides `b` and `c` divides `d`, then `a * c` divides `b * d`. With `a` and `c` both 2, it turns two even numbers into a multiple of 4.

**Core, code** (`11-04-ex2`, about 9 minutes): a day of withdrawals. The induction needs one fact about a single payment: find it, state it as a lemma with only the hypotheses it needs, and prove both. In the browser: {{live 11-stuck/exercises/04-ex2-a-day-of-withdrawals/Withdrawals}}

<!-- lint-allow: number reason=minutes of practice, not a count of lemmas -->
**Core, math** (`11-04-ex2m`, about 9 minutes): the plan for "6 divides `n * (n + 1) * (2 * n + 1)`", the numerator of the sum of the first `n` squares. Prove its three lemmas. In the browser: {{live 11-stuck/exercises/04-ex2m-six-divides-the-square-sum/SixDividesSquares}}

Do either Core variant; both count.

**Read the proof state** (`11-04-st`, off the clock): a teammate's plan for "12 divides the product of four consecutive numbers" does not check. Name the lemma that does not fit, and say what it should state.

:::exercises

## EXPLAIN IT

Open `chapters/11-stuck/NOTES.md` (run `./prove notes 11` first if it does not exist yet) and answer the three prompts under 11-04, about the Core exercise you did (`11-04-ex2` or `11-04-ex2m`).

Compare your answers with "11-04 check your explanation" in `chapters/11-stuck/HINTS.md`.

## CARDS

```card
id: 11-04-a
q: A theorem uses a lemma proved by `sorry`. Does the theorem get a `sorry` warning? How do you see the dependence?
a: No warning: only declarations whose own text contains `sorry` warn. `#print axioms` on the theorem (or `./prove axioms`) lists `sorryAx`.
```

```card
id: 11-04-b
q: When should a `have` become a named lemma, and which hypotheses should the lemma take?
a: When it has a proof idea of its own, is needed more than once, or you want to search, test or read it alone. Give it exactly the hypotheses its proof uses, so it fits as many places as possible.
```
