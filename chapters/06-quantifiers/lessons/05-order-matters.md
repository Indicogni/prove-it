---
id: 06-05
title: Order matters
minutes: 37
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [Nat.lt_trans, List.max?, Option.eq_none_or_eq_some, List.max?_eq_none_iff, List.max?_eq_some_iff]
requires: []
lens: both
lab: quantifier-game
lab_model: 06-quantifiers/order
figures: [I14, I602]
recall: [06-04-a, 06-01-a, 05-05-a]
skills: [intent, reading-goals]
milestone: 3
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: one from {{lesson 06-04}} on choosing a witness, one from {{lesson 06-01}} on what a `∀` hypothesis is and how you use it, and one from {{lesson 05-05}} on a theorem that builds and says nothing. This lesson leans on all three: who chooses a value, when, and what an arrow inside a statement really promises.

## COMMIT

This lesson adds no tactic. The chapter opened with two statements, in `demos/HookOrder.lean`:

```lean
theorem A : ∀ n : Nat, ∃ m, m > n := by
  sorry

theorem B : ∃ m : Nat, ∀ n, m > n := by
  sorry
```

{{lesson 06-03}} refuted B and {{lesson 06-04}} proved A. This lesson explains why the order of `∀` (read "for all", typed `\forall`) and `∃` (read "there exists", typed `\exists`) decided it, and asks whether it always does. Here is a statement you have not met:

```commit
id: a
kind: choice
prompt: `∃ m : Nat, ∀ n, n * m = 0` puts the `∃` first, as B did. Is it true?
choice: y | Yes: one single `m` works for every `n`. | correct
choice: x | No: one `m` would have to work for every `n`, and `∃ … ∀ …` never manages that. | misc=exists-forall-always-false
choice: z | Only if read as `∀ n, ∃ m, n * m = 0`; the order is a matter of style. | misc=M18
choice: w | Yes, with `m = 1`: one is the number that leaves every product alone. | misc=witness-looks-special
feedback: x | B fails because of its body, `m > n`: once `m` is fixed, the sceptic answers `n = m`. Here the body is `n * m = 0`, and `m = 0` makes it true for every `n` at once. An `∃ … ∀ …` statement is true whenever one value serves every case.
feedback: y | Right. Take `m = 0`: every number times 0 is 0. One `m`, chosen before any `n`, works for all of them. The order made the claim strong, and here the strong claim holds.
feedback: z | The order is part of the statement, not of its style: `∃ m, ∀ n` promises one `m` for every `n`, `∀ n, ∃ m` lets each `n` have its own. Here the stronger reading happens to be true as well, with `m = 0`.
feedback: w | The statement is true, but not with 1. At `m = 1` the body reads `n * 1 = 0`, and the sceptic answers `n = 1`: `1 * 1` is 1, not 0. A witness has to make the property hold at every `n`, so check the body at it before you commit. The witness that works is 0.
```

```commit
id: b
kind: choice
prompt: Read this aloud: "there is a number `n` such that, if `n` is above 10, then `n` is below 5". In Lean, `∃ n : Nat, n > 10 → n < 5`. Can it be proved?
choice: y | Yes: any `n` with `n > 10` false makes the implication true; 7 works. | correct
choice: x | No: no number is above 10 and below 5. | misc=M85
choice: z | Yes, with `n = 11`: Lean checks only the part before the arrow. | misc=arrow-part-unchecked
feedback: x | That is the statement with "and", `∃ n, n > 10 ∧ n < 5`, and it is false. The statement here has an arrow, and an arrow whose premise is false is true (05-05). So any `n` that is not above 10 is a witness.
feedback: y | Right. At `n = 7` the implication reads `7 > 10 → 7 < 5`. Both sides are false; the premise is false, so the implication holds, and `decide` checks it. The statement is true and tells you nothing about numbers above 10.
feedback: z | Lean checks the whole implication at the witness. At `n = 11` it would need a proof that `11 > 10` gives `11 < 5`, and none exists. The witness that works is one where the premise fails, such as 7.
```

## LAB

:::lab quantifier-game model=06-quantifiers/order caption="What you're looking at: quantified statements over a few small numbers. You play the ∃ side or the ∀ side; every verdict is re-checked in Lean by decide."
Before you play each statement, say whether it is true, out loud or on paper. Then play the side your answer backs: if you said true, you answer each `∀` move with an `∃` move; if you said false, you play the `∀` side and try to break every answer. Some statements come in pairs with the same body and the quantifiers in the other order; find the two pairs. Watch the line under each statement: it says where the numbers stop.
:::

:::reveal a
Yes. `examples/QuantifierOrder.lean` proves it with `m = 0`:

```lean
theorem zero_times_all : ∃ m : Nat, ∀ n : Nat, n * m = 0 := ⟨0, fun _ => by rfl⟩
```

The pair gives the witness 0 and then a function: for any `n`, `n * 0` computes to `0`, because multiplication on `Nat` is defined by recursion on its second argument, here the known `0`, so `rfl` checks it ({{lesson 06-04}}, after `divides_multiple`, says why `a * 1` is different). The order `∃ … ∀ …` made the claim strong; it did not make it false.
:::

:::misconception M18 src=chapters/06-quantifiers/demos/WitnessTooEarly.lean
Quantifier order is part of the meaning, not a matter of style. In `∀ n, ∃ m, …` the witness `m` may depend on `n`; in `∃ m, ∀ n, …` one `m` must work for every `n`. A witness may depend only on the variables written before it, and Lean enforces this: a hole for `m` made before `n` exists cannot be filled with `n + 1`.
:::

:::reveal b
Yes. `demos/VacuousWitness.lean` proves it with the witness 7, and refutes the version with "and":

```lean
theorem above_ten_below_five : ∃ n : Nat, n > 10 → n < 5 := ⟨7, by decide⟩

/-- The same words with `∧` in place of `→`. -/
theorem not_above_ten_and_below_five : ¬ ∃ n : Nat, n > 10 ∧ n < 5 := by
  rintro ⟨n, hBig, hSmall⟩
  exact absurd (Nat.lt_trans hBig hSmall) (by decide)
```

The first theorem is true and useless as a fact about numbers above 10: its witness is not above 10, and it is not below 5 either. Only the arrow is true at 7, because its premise is false.
:::

:::misconception M85 src=chapters/06-quantifiers/demos/VacuousWitness.lean
`∃ x, P x → Q x` does not say "some `P` is a `Q`". Any `x` with `P x` false satisfies it. "Some `P` is a `Q`" is `∃ x, P x ∧ Q x`, and "every `P` is a `Q`" is `∀ x, P x → Q x`.
:::

## REASON

If you picked "only if read as `∀ n, ∃ m`", you read the two orders as one sentence with its words shuffled. They are different sentences, and the difference is about time: who chooses each value, and what is already known when they choose. Here are the chapter's two proofs side by side, from `examples/QuantifierOrder.lean`. A, proved:

```lean
theorem A_holds : ∀ n : Nat, ∃ m : Nat, m > n := by
  intro n -- @at s1 -- @safe
  refine ⟨n + 1, ?_⟩ -- @at s2 -- @choice
  exact Nat.lt_add_one n -- @at s3 -- @safe
```

B, refuted:

```lean
theorem B_fails : ¬ ∃ m : Nat, ∀ n : Nat, m > n := by
  rintro ⟨m, hm⟩ -- @at s4 -- @safe
  have hmm := hm m -- @at s5 -- @safe
  exact Nat.lt_irrefl m hmm -- @at s6 -- @safe
```

In `A_holds`, `n` arrives first and the witness `n + 1` is written in terms of it. In `B_fails`, `m` arrives first, and the promise `hm` is then used at the one `n` that breaks it: `m` itself. (`m > n` and `n < m` are the same statement written two ways.) Step through both:

:::lab proof-theater model=06-quantifiers/examples/QuantifierOrder caption="What you're looking at: A proved and B refuted, one tactic at a time, with Lean's own goals. Watch which names are in the context when each value is chosen."
:::

### Who chooses, and when

Read a quantified statement from left to right as a game between you and a sceptic, as in the lab. (Logicians call this reading game semantics, after Jaakko Hintikka.) Each `∀` is the sceptic's move: they pick any value, and you must handle it. Each `∃` is your move: you pick a value. The statement is true when you have a way to win against every move the sceptic can make. The order of the quantifiers is the order of the moves, and a move can use only what was played before it.

In A, `∀ n, ∃ m, m > n`, the sceptic moves first and names `n`. You answer with `m`, and you have seen `n`, so you may answer `n + 1`. Your way to win is a rule that turns each `n` into its own `m`: the function that adds one. In B, `∃ m, ∀ n, m > n`, you move first and commit to one `m`. The sceptic then names `n`, having seen your `m`, and names `m` itself. `m > m` is false, so you lose, whatever `m` was.

:::figure I14 caption="What you're looking at: the two orders as two rows of choices, read left to right. An arrow means the value on its right may be written in terms of the value on its left." misread="swapping quantifiers is harmless"

The box at the bottom of figure I14 holds the rule: **a witness may depend only on names chosen before it.** A witness is the value you supply for an `∃`.

:::familiar code
If you program: the `∀ n, ∃ m` order is a function you write, called once per `n`, and it may read its argument. The `∃ m, ∀ n` order is a constant you fix before any caller exists, and a constant cannot read a caller's argument.
:::

:::familiar math
If you write proofs: this is "for each `n`, choose `m`" against "choose `m`; then for every `n`". In the first, the choice may be written `m(n)`. A rule `m(n)` of this kind is called a Skolem function, and `∀ n, ∃ m, P n m` holds exactly when one exists (proving the forward direction for every `P` uses the axiom of choice). Over `Nat` the paper proof needs no choice: let `m(n)` be the least witness. Lean can take the least witness too when `P` is decidable; for an arbitrary `P` it borrows decidability from `Classical`, which rests on choice. Continuity and uniform continuity differ by the same switch (the note on continuity near the end of REASON).
:::

### Lean records the order

The proof state records what has been chosen. In `A_holds`, `intro n` comes first, so when {{tactic refine}} places the witness, `n` is in the context and `n + 1` can mention it. What if you make the same moves in B's order? `demos/WitnessTooEarly.lean` opens B with `refine ⟨?m, ?h⟩`, introduces `n` afterwards, and then offers {{name Nat.lt_add_one}} `n`, the proof that worked for A. `?m` is a hole like `?_` that has a name, so a later line can refer to it; `?h` is the hole for the proof.

```lean
theorem one_bound : ∃ m : Nat, ∀ n : Nat, m > n := by
  refine ⟨?m, ?h⟩ -- @at s1 -- @safe
  case h =>
    intro n -- @at s2 -- @safe
    exact Nat.lt_add_one n -- @at s3 -- @safe
```

After `intro n`, the state is:

:::state 06-quantifiers/demos/WitnessTooEarly@s2 after

The witness is still the hole `?m`, made before `n` existed.

:::read-the-error 06-quantifiers/demos/WitnessTooEarly
- Lean underlines `exact Nat.lt_add_one n`, line {{fact 06-quantifiers/demos/WitnessTooEarly first_error_line}} of the demo, and names the term it could not use. A second error sits at the theorem's `by`, about a goal tagged `case m`.
- "has type `n < n + 1`" is what you gave. "is expected to have type `?m > n`" is what the goal asked for. `?m` is the hole for the witness: if Lean could put `n + 1` into it, the two types would match.
- It cannot, because the `refine` line made `?m` before `intro n` made `n`. A hole can only be filled with a term built from names that existed when the hole was made. That is the rule of figure I14, enforced by Lean. The hole stays empty, and the second error reports it: a natural number that nobody supplied.
- The fix is not a better term. No term fills `?m`, because B is false. Compare `A_holds`: there `intro n` comes before the witness, and the same `Nat.lt_add_one n` closes the goal.
:::

:::lean src=chapters/06-quantifiers/demos/WitnessTooEarly.lean
A hole created before a name was introduced cannot be filled with a term that mentions that name. Lean reports a type mismatch against the hole, and the hole remains an unsolved goal.
:::

### A rule of thumb that fails

After the opening pair it is tempting to conclude that `∃ … ∀ …` is always the false order. Commit a's statement breaks that rule: `∃ m, ∀ n, n * m = 0` is true, with `m = 0`, as `zero_times_all` shows. One `m` can serve every `n` when the body does not need `m` to keep up with `n`.

The opposite rule, that `∀ … ∃ …` is always true, fails too, and here a **restriction** decides. The domain stays what {{lesson 06-01}} called it, the type a quantifier ranges over, here `Nat`; a bound or membership hypothesis restricts the range of values the statement talks about. Statement A holds on `Nat`. Restrict both of its quantifiers to the numbers below 5, with the same domain, and it becomes a different statement, and a false one: at `n = 4` no number below 5 is above it. `examples/QuantifierOrder.lean` refutes it, and since every quantifier is now bounded, `decide` can check every case:

```lean
theorem A_below_five_fails : ¬ ∀ n : Nat, n < 5 → ∃ m : Nat, m < 5 ∧ m > n := by
  decide -- @at s7 -- @safe
```

Order changes what a statement says; whether it is true, you decide each time, for that body, that domain and that restriction. The Quantifier Game in the lab plays statements over small ranges, if you want more practice.

:::fold Write something before opening: one of the two directions between the orders always holds. Which one, and why?
`∃ m, ∀ n, P m n` implies `∀ n, ∃ m, P m n`, for any `P`: if one `m` works for every `n`, then for each `n` that same `m` works. The order that commits early is the stronger promise. The converse fails, and statement A is the counterexample: true, while its swap B is false.
:::

### ∃ goes with ∧, ∀ goes with →

Quantifiers usually carry a condition: "some *owner* can edit", "every *owner* can edit". Each one pairs with its own connective.

- "Some owner can edit" is `∃ u, owner u ∧ canEdit u`: the witness must be an owner, and must be able to edit.
- "Every owner can edit" is `∀ u, owner u → canEdit u`: for each user, if they are an owner, they can edit. Users who are not owners are not constrained.

:::figure I602 caption="What you're looking at: the same two regions, P and Q, twice. With ∧ the witness must sit in both; with → any value outside P is a witness, and the statement says nothing about the Ps." misread="`∃ x, P x → Q x` says some P is a Q"

Swap the connectives and each goes wrong. `∃ u, owner u → canEdit u` is true as soon as one user is not an owner, because an arrow with a false premise is true ({{lesson 05-05}}); that is the vacuous witness of COMMIT b. `∀ u, owner u ∧ canEdit u` says that every user is an owner, which is almost never what "every owner can edit" meant.

| You mean | Write | Not | Because the wrong one |
|---|---|---|---|
| some P is a Q | `∃ x, P x ∧ Q x` | `∃ x, P x → Q x` | is true once one `x` is not a P |
| every P is a Q | `∀ x, P x → Q x` | `∀ x, P x ∧ Q x` | says every `x` is a P |

The refutation in COMMIT b's reveal chains two strict inequalities with {{name Nat.lt_trans}}:

```lean
/-- info: Nat.lt_trans {n m k : Nat} (h₁ : n < m) : m < k → n < k -/
#guard_msgs in
#check Nat.lt_trans
```

Read it as: from `n < m` and `m < k`, conclude `n < k`. The braces mean Lean works out `n`, `m` and `k` from the two proofs you pass. In `not_above_ten_and_below_five`, `hBig : n > 10` is `10 < n`, so the chain gives `10 < 5`, which `decide` refutes.

:::lean src=chapters/06-quantifiers/demos/VacuousWitness.lean
An `∃` whose body is an implication is proved by a witness that makes the premise false: Lean checks the implication at that witness and nothing more.
:::

### Two orders, two ranges

:::two-handed code name="a timeout per request, or one for all"
`examples/Timeouts.lean` models a request by its cost `r` in milliseconds, and a timeout by a number `t`. A timeout covers a request when `r ≤ t`. Per request, the timeout is chosen after the request, so it may be the cost itself:

```lean
theorem per_request : ∀ r : Nat, ∃ t : Nat, r ≤ t := by
  intro r -- @at s1 -- @safe
  exact ⟨r, Nat.le_refl r⟩ -- @at s2 -- @safe
```

One timeout that covers every possible cost does not exist: the promise fails at the request whose cost is `t + 1`.

```lean
theorem one_for_all_fails : ¬ ∃ t : Nat, ∀ r : Nat, r ≤ t := by
  rintro ⟨t, ht⟩ -- @at s3 -- @safe
  exact Nat.lt_irrefl t (ht (t + 1)) -- @at s4 -- @safe
```

`ht (t + 1)` says `t + 1 ≤ t`. On `Nat`, `t < t` is defined to mean `t + 1 ≤ t`, so the same proof is a proof of `t < t`, which {{name Nat.lt_irrefl}} refutes.

A fixed batch is a different range: the same domain, `Nat`, restricted by membership in a list. There the order `∃ t, ∀ r` holds:

```lean
theorem batch_has_one : ∃ t : Nat, ∀ r ∈ [120, 80, 300], r ≤ t := by
  exact ⟨300, by decide⟩ -- @at s5 -- @safe
```

Same order as `one_for_all_fails`, a smaller range, the opposite verdict. A specification that says "there is a timeout that works for every request" is a statement about a range of requests; check which range, and which order, you meant.
:::

:::two-handed math name="as big as each, or as big as all"
`examples/AsBigAsAll.lean` asks two questions about the list `[3, 1, 4]`:

```lean
theorem each_has_bigger : ∀ x ∈ [3, 1, 4], ∃ m ∈ [3, 1, 4], x ≤ m := by
  decide -- @at s1 -- @safe
```

```lean
theorem one_is_biggest : ∃ m ∈ [3, 1, 4], ∀ x ∈ [3, 1, 4], x ≤ m := by
  decide -- @at s2 -- @safe
```

Both quantifiers range over `Nat`, and a membership hypothesis restricts each to the fixed list (`∀ x ∈ xs, …` is `∀ x, x ∈ xs → …`, {{lesson 06-01}}), so each statement is closed and `decide` checks it member by member. Both are true here, and they still say different things. The first holds for every list, because `m` may be `x` itself; the Core exercise proves that. The second says the list has a **maximum**, one member at least as big as every member. For the empty list it is false, since no `m` is in `[]`, while the first is true there with nothing to check.

The library computes the maximum as `List.max?`, which returns an `Option` (02-02): `some` of the largest member, or `none` for the empty list.

```lean
/-- info: some 4 -/
#guard_msgs in
#eval [3, 1, 4].max?
```

```lean
/-- info: none -/
#guard_msgs in
#eval ([] : List Nat).max?
```

```lean
/-- info: List.max?.{u} {α : Type u} [Max α] : List α → Option α -/
#guard_msgs in
#check List.max?
```

{{name List.max?}} works for any type with a `Max` operation; for `Nat` that is the larger of two numbers. The Stretch proves "empty or has a maximum" for every list.
:::

:::from-math
Continuity and uniform continuity of `f` on ℝ differ only in quantifier order: continuous is `∀ x, ∀ ε > 0, ∃ δ > 0, ∀ y, |y − x| < δ → |f y − f x| < ε`, and uniformly continuous moves `∀ x` after `∃ δ`, so one `δ` must serve every `x`. The square function is continuous and not uniformly continuous, and the negation rule of {{lesson 06-06}} gives the second claim its shape: there is an `ε > 0` (take `ε = 1`) such that for every `δ > 0` there are `x`, `y` with `|y − x| < δ` and `|y² − x²| ≥ 1`. Take `x ≥ 1/δ` and `y = x + δ/2`; then `y² − x² = δx + δ²/4 ≥ 1`. Chapter 35 returns to this, with figure I14 again. Optional and ungraded, the Mathlib file proves that statement with `x = 1/δ`, and then `¬ UniformContinuous (fun x : ℝ => x ^ 2)` from it: {{live 06-quantifiers/live/SquareNotUniform}}
:::

:::paper
Fill in the blanks, then compare with `A_holds` and `B_fails`.

For A: let `n` be an arbitrary natural number, and take `m = ___`. Then `m > n`, because ___.

For B: suppose some natural number `m` is greater than every natural number. Apply that to `n = ___`. This gives `___ > ___`, which is false, because no number is greater than ___. So no such `m` exists.
:::

:::not-proved
`examples/Timeouts.lean` is about natural numbers named costs and timeouts. It does not model a clock, a network or a scheduler, and it says nothing about whether a real request finishes in time. `one_for_all_fails` relies on costs having no upper bound: over a type of numbers with a largest value, the `≤` version would be true. `batch_has_one` trusts the kernel's evaluation of `decide` on a fixed list, and covers those three requests only. Axioms used by the file: {{fact 06-quantifiers/examples/Timeouts axioms}}.
:::

:::from-code
This chapter's AI item, `06-ai1`, gives you an assistant's proof of the team's timeout contract. Before you judge it, write down which of the two orders the contract states and which one the assistant's theorem states: a per-request budget and one global constant are different promises.
:::

## IN YOUR EDITOR

Open `chapters/06-quantifiers/examples/QuantifierOrder.lean` and put the cursor at the end of the `intro n` line of `A_holds`. The Infoview shows:

:::state 06-quantifiers/examples/QuantifierOrder@s1 after

`n` is in the context and the goal is the `∃`. Any witness you now write may mention `n`. Then move the cursor to the end of the `have hmm := hm m` line of `B_fails` and read `hmm`: the promise about every `n`, used at `m` itself.

Check this lesson's exercises from the repository root:

```sh
./prove check 06-05
```

A passing file reports this:

:::expected 06-quantifiers/examples/QuantifierOrder

## PRACTICE

**Warm-up** (`06-05-ex1`, 5 minutes): statements of the shape `∀ n, ∃ m, …`, where each witness is written in terms of `n`, after one worked for you. Browser version: {{live 06-quantifiers/exercises/05-ex1-the-witness-follows-n/FollowsN}}

**Core**, in two lens variants; do either (8 minutes each).

- `06-05-ex2` (code): a timeout per request when the cost function is unknown, and one timeout for a fixed nightly batch. Browser version: {{live 06-quantifiers/exercises/05-ex2-a-timeout-per-request/TimeoutPerRequest}}
- `06-05-ex2m` (math): in every list, each member has a member at least as big; every number has a multiple at least as large as itself; for every bound `k`, every number from some point on is at least `k`, while the swap, one point after which every number is at least every bound, is false and you refute it. Browser version: {{live 06-quantifiers/exercises/05-ex2m-as-big-as-each/AsBigAsEach}}

**Off the clock.** `06-05-st` asks you to read the proof state of `demos/ConstantTimeout.lean`, find the step after which no tactic could finish, and prove a stricter version. `06-05-ex3` is the chapter's Stretch: state "every list is empty or has a maximum" yourself, compare with the locked statement, and prove it with `List.max?` and three library facts about it, whose cards and plain readings are in the Stretch's README. The AI item `06-ai1` (in `ai/1-swapped-quantifiers/`) gives you an assistant's proof of the team's timeout contract and asks for a verdict with evidence.

:::exercises

## EXPLAIN IT

Open `chapters/06-quantifiers/NOTES.md` (run `./prove notes 06` first if it does not exist yet) and answer the three prompts under 06-05, about the Core exercise you did (`06-05-ex2` or `06-05-ex2m`). For the first prompt, name the variables each witness depends on. For the second, say what happens to the statement if you swap its `∀` and `∃`.

Compare your answers with "06-05 check your explanation" in `chapters/06-quantifiers/HINTS.md`.

## YOUR THEOREM

This is milestone 3 of your own theorem. In {{lesson 03-04}} you wrote a claim from your own work or coursework in prose, in logic and in Lean. Now check its quantifiers.

1. Open `my-proofs/MyProofs.lean` (run `./prove my-proofs init` if you have no `my-proofs/` folder yet) and find the statement from milestone 2.
2. Rewrite it with every `∀` and `∃` written out, in the order you mean. Binders before the colon count: `theorem t (x : Nat) : …` is a `∀ x`.
3. For each `∃`, list the variables its witness may depend on: the ones written before it. Draw it as the arrows of figure I14, on paper or in `my-proofs/MILESTONES.md` under milestone 3.
4. Write the statement with two neighbouring quantifiers of different kinds swapped, and say in one sentence what the swapped version claims. Which of the two did you mean? Keep the one you meant in the file.
5. Check that it still elaborates; `sorry` is allowed:

```sh
./prove check my-proofs/MyProofs.lean
```

If one of the two versions has a short proof or a short refutation, write it. A refutation of the swapped version is evidence that the order matters for your claim, and in the capstone, milestone 8 (`capstones/your-theorem/`), it counts as one of your kills. Keep your own work in a private repository, never in a public fork of this course.

## CARDS

```card
id: 06-05-a
q: In `∀ n, ∃ m, …` and `∃ m, ∀ n, …`, which variables may the witness `m` depend on?
a: In the first, on `n`, which is chosen before `m`. In the second, on nothing introduced after it: one `m` must serve every `n`.
```

```card
id: 06-05-b
q: `∀ n, ∃ m, m > n` is true on `Nat`. Is it still true when every quantifier is restricted to the numbers below 5, and what does that say about a restriction?
a: No: at `n = 4` no number below 5 is above it. The domain is still `Nat`, but the restriction is part of the statement, so the same words over another range of numbers are a different claim.
```
