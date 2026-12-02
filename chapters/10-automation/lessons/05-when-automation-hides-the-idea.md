---
id: 10-05
title: When automation hides the idea
minutes: 34
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [simpa]
constructs: [List.Perm.refl, List.Perm.cons, List.Perm.trans, List.Perm.swap]
requires: []
lens: both
lab: proof-theater
lab_model: 10-automation/examples/SumTo
figures: [I65]
recall: [08-02-b, 10-01-a, 10-02-b]
skills: [evidence, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards: one from {{lesson 08-02}} on an `omega` step that failed until the definitions were opened, one from {{lesson 10-01}} on `simp` and its simp set, and one from {{lesson 10-02}} on deciders. This lesson puts all three into one proof.

## COMMIT

Recall `simp` and its simp set from {{lesson 10-01}}. {{name List.length_append}}, which says `(xs ++ ys).length = xs.length + ys.length`, is one of its default lemmas; `++` is read "append".

```commit
id: a
kind: choice
prompt: You run `simp` on the goal `(xs ++ ys).length = ys.length + xs.length`. What does it leave?
choice: x | Nothing: simp closes the goal, because both sides are the same number. | misc=simp-closes-or-fails
choice: y | The goal `xs.length + ys.length = ys.length + xs.length`. | correct
choice: z | `False`, because the two sides are written in different orders. | misc=simp-decides-equality
feedback: x | The two sides are the same number, but `simp` does not compare numbers. It rewrites with lemmas, and no lemma in its default set turns one of these sums into the other. It stops with the sides in different orders and leaves that goal for the next tactic.
feedback: y | Right. `List.length_append` rewrites the left side, and then no lemma matches any more, so `simp` stops. What it leaves is a goal, and the next tactic finishes it.
feedback: z | Each simp lemma is a proved equation, so every rewrite keeps the goal true exactly when it was true before. This goal is true for every pair of lists, so no chain of rewrites can turn it into `False`. `simp` leaves `False` only for a goal that, as written, is false, unless the hypotheses contradict each other.
```

`sumTo n` is `0 + 1 + ⋯ + n` (chapter 08). In `simp only [..] at ih ⊢`, the words `at ih ⊢` say where to rewrite: in the hypothesis `ih` and in the goal (`⊢` is read "the goal is"). An atom ({{lesson 10-02}}) is a term `omega` treats as an unknown number.

```commit
id: b
kind: choice
prompt: Your proof of `2 * sumTo n = n * (n + 1)` ends its induction step with `simp only [sumTo, Nat.mul_add, Nat.add_mul] at ih ⊢`, then `omega`, which closes the step. Which atoms does `omega` see in `ih` and the goal?
choice: x | `sumTo k`, `k * (k + 1)` and `k`. | misc=at-ih-ignored
choice: y | `sumTo k`, `k * k` and `k`. | correct
choice: z | `sumTo k` and `k`: `k * k` is arithmetic `omega` reads. | misc=M46
choice: w | It does not matter: `omega` closed the step, so the reason is settled. | misc=M47
feedback: x | `at ih ⊢` rewrites `ih` too, so `k * (k + 1)` is multiplied out there as well. Without `at ih`, that product would stay in `ih` as one more atom, the failure REASON reads.
feedback: y | Right. Multiplied out, `ih` and the goal share the atoms `sumTo k`, `k * k` and `k`; `k * 1` and `1 * k` are multiplications by a numeral, which `omega` reads.
feedback: z | `omega` reads multiplication by a fixed number. `k * k` multiplies two unknowns, so it is an atom ({{lesson 10-02}}).
feedback: w | `omega` told you that the step is true. It did not tell you why. Knowing which atoms it matched is how you write the reason down.
```

## LAB

:::lab proof-theater model=10-automation/examples/SumTo caption="What you're looking at: commit a's goal under simp, then the sumTo proof of chapter 08 finished with automation, one step at a time with Lean's own goals; predict each simp step before you step past it."
Start with `length_append_swap`: what does `simp` leave? Then, in `two_mul_sumTo`, step to the `simp only` line and stop. Write down what you expect after it, for `ih` and for the goal: which products get multiplied out, and into what. Then step and compare. Before the last step, ask: when `omega` reads these two lines, which unknown numbers does it see?
:::

:::reveal a
`simp` leaves a goal, and REASON shows it exactly as Lean prints it, next to I65. {{name List.length_append}} rewrote the left side. The default set has no commutativity lemma ({{lesson 10-01}}), so `simp` stopped with the sides in different orders. In `demos/SimpResidue.lean`, and in the first proof of the lab, the next line, `omega`, closes what is left: two unknown numbers, added in two orders.
:::

:::reveal b
`sumTo k`, `k * k` and `k`. Multiplied out, the step's goal and the hypothesis use the same three atoms. The hypothesis says what `2 * sumTo k` is, and what remains is adding up the terms of `(k + 1) * (k + 2)`. That sentence is the reason. `omega` checked it, and it would also check a step you could not explain.
:::

:::misconception M47 src=chapters/10-automation/demos/DecideLimit.lean
In {{lesson 10-02}}, `decide` said that 91 is not prime and never named the divisor 7. Here `omega` says the step holds and never says why. Each green check is a true verdict with no reason attached. The habit that fixes it costs one sentence: after every automated close, write down the fact it used.
:::

## REASON

If you picked "nothing: simp closes the goal", you read `simp` as a tactic that either finishes or fails. If you picked `False`, you read it as a judge of equality. It is neither. It rewrites, and it stops.

### What `simp` leaves

Recall the normal form and the residue from {{lesson 10-01}}: `simp` stops when no lemma in its set matches, and what it leaves is the residue. A residue is not `simp` failing. It is a smaller goal, and it says exactly what the simp set could not do.

:::figure I65 caption="What you're looking at: one goal before simp, the lemma that fired, the residue after, and omega finishing it; below, the five ways simp ends, each marked by a word and a shape." misread="`simp` either closes a goal or does nothing"

:::state 10-automation/demos/SimpResidue@r1 both

Each of the five exits says something different:

- **Closed.** The rewrites reached `True`, or both sides became the same term. Nothing is left.
- **Residue.** A smaller goal for the next tactic, as in the state after `simp` here. In the retry-log bound of `demos/SimpResidue.lean`, `simp` turns `(log ++ [e]).length ≤ n` into {{goals 10-automation/demos/SimpResidue@r2}}, and `omega` finishes it with the hypothesis `h`.
- **Residue `False`.** The rewrites reached `False`.
- **Error: no progress.** No lemma matched at all. In {{lesson 10-01}}, `simp` on `a ∣ a * b` changed nothing and said so. (`∣` is read "divides".)
- **Error: the recursion limit.** The simp set never reaches a normal form, as with the two `double` lemmas of {{lesson 10-01}}, and Lean's limit stops the run. The other four exits assume a simp set whose rewriting ends.

```lean
/-- error: `simp` made no progress -/
#guard_msgs in
example (a b : Nat) : a ∣ a * b := by
  simp
```

The third exit is the one to stop and read. Here is a claim that is false for every `n`:

```lean
theorem self_eq_succ (n : Nat) : n = n + 1 := by
  simp
```

{{output 10-automation/demos/SimpToFalse}}

Why does `False` mean something? Each rewrite replaces a part of the goal with something equal or equivalent to it, so the new goal is true exactly when the old one was. A chain of rewrites that ends in `False` shows that the goal is equivalent to `False`. So the goal can be proved only if the hypotheses clash, the vacuous case of {{lesson 05-05}}. Here there are no hypotheses, so the statement is false, for every `n`. Either way, the next move is to read the statement, not to try another tactic.

### Normalise, then decide

The residue of the retry-log bound is linear arithmetic: sums, numerals and `≤`, about unknown numbers. That is `omega`'s territory, from {{lesson 10-02}}. `simp` knew the facts about lists; `omega` knew the arithmetic; neither alone closes the goal. This two-step shape, **normalise, then decide**, is the pattern this lesson practises: `simp` rewrites the goal into the territory of a decider ({{lesson 10-02}}), and the decider answers.

When `simp` is not the last step, later lines depend on its exact output. A library update can add a simp lemma and change that output. So a non-terminal `simp` in a worked proof is written `simp only [..]` with the lemmas named, and the residue that the next line depends on stays the same.

Sometimes the hypothesis and the goal both need the same rewriting. In `demos/SimpaBothSides.lean`, `h` counts a log with an entry added at the end, and the goal counts the log with the entry in front. Both say "one more than `log.length`", in different words, and `exact h` is refused:

```lean
/--
error: Type mismatch
  h
has type
  (log ++ [e]).length = n
but is expected to have type
  (e :: log).length = n
-/
#guard_msgs in
example (log : List Nat) (e n : Nat) (h : (log ++ [e]).length = n) : (e :: log).length = n := by
  exact h
```

`simp at h` rewrites the hypothesis, `simp` rewrites the goal, and then `exact h` fits:

:::state 10-automation/demos/SimpaBothSides@a2 both

The tactic {{tactic simpa}} does all three in one line: `simpa using h` simplifies the goal and `h` with the same simp set, then closes the goal with the simplified `h`.

```lean
theorem length_front (log : List Nat) (e n : Nat) (h : (log ++ [e]).length = n) :
    (e :: log).length = n := by
  simpa using h -- @at a4
```

:::lean src=chapters/10-automation/demos/SimpaBothSides.lean
`exact h` needs the type of `h` to match the goal. `simpa using h` first rewrites both with the simp set, so two statements that reach the same normal form fit.
:::

### Finishing `sumTo`

In {{lesson 08-02}} you saw `2 * sumTo n = n * (n + 1)` proved with a `calc` chain of single `rw` steps, every lemma named by hand (`chapters/08-induction/examples/SumToFormula.lean`). The definition, from `examples/SumTo.lean`:

```lean src=chapters/10-automation/examples/SumTo.lean
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n
```

The induction step needs products multiplied out, and `omega` treats a product of two unknowns as one more unknown number, an **atom**. So the plan is: normalise with `simp only`, multiplying out the products, then decide with `omega`. The two lemmas that multiply out are from {{lesson 07-02}}:

```lean
/-- info: Nat.mul_add (n m k : Nat) : n * (m + k) = n * m + n * k -/
#guard_msgs in
#check Nat.mul_add

/-- info: Nat.add_mul (n m k : Nat) : (n + m) * k = n * k + m * k -/
#guard_msgs in
#check Nat.add_mul
```

A first attempt rewrites only the goal. `omega` fails:

:::read-the-error 10-automation/demos/SumToAtoms
- Lean underlines the `omega` line, line {{fact 10-automation/demos/SumToAtoms first_error_line}}. The `simp only` line before it ran without complaint.
- The `where` lines name the atoms `omega` saw: `a := ↑(sumTo k)`, `b := ↑k * ↑k` and `c := ↑k` (`↑` is read "cast": `omega` works over the integers and casts each natural number). The constraint with a minus sign is the case `omega` could not rule out: `2 * sumTo k` less than `k * k + k`. (One line appears twice; that changes nothing.)
- The real cause is a line earlier. The hypothesis `ih` still says `k * (k + 1)`, a product with a sum inside. To `omega` that is one more atom, unrelated to `k * k`. `ih` says this atom equals `2 * sumTo k`, and `omega` used that equation to eliminate the atom, so the report never mentions `k * (k + 1)`: `ih` told it nothing about `b`.
- The fix: rewrite the hypothesis with the same lemmas, `simp only [sumTo, Nat.mul_add, Nat.add_mul] at ih ⊢` (`⊢` here names the goal). Then both speak the same atoms, and the step is linear.
:::

That fixed proof is `examples/SumTo.lean`, the proof you stepped through in the LAB. After the `simp only` line, `ih` and the goal mention only `sumTo k`, `k * k`, `k` and numerals, and `omega` closes the step.

:::preview `grind` closes the same step
From `demos/SumToByGrind.lean`, on the core paths in {{lesson 10-03}}: `grind` closes the step after `induction`,

```lean
theorem two_mul_sumTo (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih => grind [sumTo]
```

`grind` can do this where `omega` cannot because it also multiplies out polynomial expressions ({{lesson 10-03}} on the core paths, `demos/GrindPolynomial.lean`). And one line closes everything, splitting the proof along the definition of `sumTo`:

```lean
theorem two_mul_sumTo' (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  fun_induction sumTo n <;> grind
```

You now have three proofs of one theorem: chapter 08's `calc` chain, this lesson's `simp only` and `omega`, and these. Which of them tells a reader why the formula holds?
:::

### Two closes, two reasons

Each automated close in this lesson has a reason you can say in a sentence. Say it every time.

:::two-handed code name="the doubled schedule"
A retry schedule is a list of delays in milliseconds, and `totalWait` adds them up. Doubling every delay should double the total wait. The definitions, from `examples/DoubledSchedule.lean`:

```lean src=chapters/10-automation/examples/DoubledSchedule.lean
def totalWait : List Nat → Nat
  | [] => 0
  | d :: ds => d + totalWait ds
```

```lean src=chapters/10-automation/examples/DoubledSchedule.lean
def doubleDelays : List Nat → List Nat
  | [] => []
  | d :: ds => 2 * d :: doubleDelays ds
```

The theorem:

```lean
theorem totalWait_doubleDelays (ds : List Nat) :
    totalWait (doubleDelays ds) = 2 * totalWait ds := by
  induction ds with
  | nil => rfl -- @at d0
  | cons d ds ih =>
    simp only [doubleDelays, totalWait] -- @at d1
    omega -- @at d2
```

The reason for the step after the `simp only` line: the doubled first delay adds `2 * d`, the rest adds twice its old total by the hypothesis, and for the old total `t`, `2 * (d + t)` is `2 * d + 2 * t`.
:::

:::two-handed math name="the sum of the first n numbers"
Twice `0 + 1 + ⋯ + n` is `n * (n + 1)` (`examples/SumTo.lean`):

```lean
theorem two_mul_sumTo (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl -- @at z1
  | succ k ih =>
    simp only [sumTo, Nat.mul_add, Nat.add_mul] at ih ⊢ -- @at s1
    omega -- @at s2
```

The reason: going from `k` to `k + 1` adds `2 * (k + 1)` to the left side, and `(k + 1) * (k + 2) - k * (k + 1)` is also `2 * (k + 1)`. Gauss's pairing says the same at once: write `0 + 1 + ⋯ + n` forwards and backwards, and each of the `n + 1` columns adds up to `n`, so twice the sum is `(n + 1) * n`.
:::

In the doubled schedule, the step after the `simp only` line reads:

:::state 10-automation/examples/DoubledSchedule@d1 after

One more habit, beyond the three EXPLAIN IT prompts: for every automated line, write the fact it used: "`List.length_append`, then linear arithmetic"; "multiplied out, then the hypothesis, then adding up". If you cannot write that line, you have a checked proof and no understanding of it yet. Run the step by hand, or read the residue before the decider, until you can.

### Where the sort is finished

{{lesson 09-05}}, on the core paths, proved that insertion sort returns a sorted list and showed the other half of 09-02's specification, the permutation half, in a preview. This lesson's Stretch finishes it, by chaining four facts about {{name List.Perm}}; the deeper block below has them, for when you start the Stretch.

:::deeper For the Stretch: four facts about permutations
`~` is read "is a permutation of" (09-02), and it needs `open List`.

```lean
/-- info: List.Perm.refl.{u_1} {α : Type u_1} (l : List α) : l ~ l -/
#guard_msgs in
#check List.Perm.refl

/-- info: List.Perm.cons.{u} {α : Type u} (x : α) {l₁ l₂ : List α} : l₁ ~ l₂ → x :: l₁ ~ x :: l₂ -/
#guard_msgs in
#check List.Perm.cons

/-- info: List.Perm.trans.{u} {α : Type u} {l₁ l₂ l₃ : List α} : l₁ ~ l₂ → l₂ ~ l₃ → l₁ ~ l₃ -/
#guard_msgs in
#check List.Perm.trans

/-- info: List.Perm.swap.{u} {α : Type u} (x y : α) (l : List α) : y :: x :: l ~ x :: y :: l -/
#guard_msgs in
#check List.Perm.swap
```

In words: every list is a permutation of itself; putting the same element in front keeps a permutation; permutations chain; and swapping the first two elements is a permutation. The Stretch is on the core paths; on the Essentials path it is optional.
:::

:::paper
Write `S = 0 + 1 + ⋯ + n`, and the same sum backwards, `S = n + (n - 1) + ⋯ + 0`. Add the two lines column by column: each of the `n + 1` columns adds up to `n`, so `2S = n(n + 1)`. The induction proof checks the same fact one step at a time. If `2 · sumTo k = k(k + 1)`, then `2 · sumTo (k + 1) = 2(k + 1) + k(k + 1) = (k + 1)(k + 2)`, by multiplying out and collecting terms.
:::

:::not-proved
`two_mul_sumTo` says that `2 * sumTo n = n * (n + 1)` for every natural number `n`, about this recursive definition of `sumTo`. It depends on the axioms {{fact 10-automation/examples/SumTo axioms}}. It does not show that any program which computes a sum uses this definition, or that a loop in your code adds the same numbers. It does not show that you, or a reader, understand why the formula holds: the proof term records rewriting and integer arithmetic, not the pairing idea. That explanation is yours to write.
:::

:::from-code
A non-terminal `simp` is a dependency on library internals: the next library version can add a simp lemma, change the residue, and break the line after it, although your code did not change. The AI item `10-ai1` shows such a break. `simp only` with a named list, followed by a decider, is the proof version of pinning your dependency versions; in `10-ai2` an assistant pins one, and you collect the evidence that it did so correctly.
:::

:::from-math
Mathlib has tactics for polynomial identities, such as `ring` ({{lesson 31-03}} and {{lesson 34-02}}); core Lean has no `ring`, so here you see the multiplying out. No such tactic prints Gauss's pairing argument. The idea is yours, and it is the part of the proof a reader can reuse.
:::

## IN YOUR EDITOR

Open `chapters/10-automation/examples/SumTo.lean` and put the cursor at the end of the `simp only` line (line {{fact 10-automation/examples/SumTo#s1 line}}). The Infoview shows:

:::state 10-automation/examples/SumTo@s1 after

Both `ih` and the goal are multiplied out. Now delete `at ih ⊢` from that line and watch `omega` fail as in `demos/SumToAtoms.lean`; then undo the change. Check this lesson's exercises from the repository root:

```sh
./prove check 10-05
```

A passing file reports this:

:::expected 10-automation/examples/SumTo

## PRACTICE

**Warm-up** (`10-05-ex1`, 5 minutes): predict a residue, then finish with a decider; and one `simpa using h`. Browser version: {{live 10-automation/exercises/05-ex1-simp-then-finish/SimpThenFinish}}

**Core**, in two lens variants; do either (8 minutes each). Each file shows a working proof, the one from this lesson, and asks you to change it for a changed statement.

- `10-05-ex2` (code): the padded schedule, every delay plus the same padding. Browser version: {{live 10-automation/exercises/05-ex2-the-padded-schedule/PaddedSchedule}}
- `10-05-ex2m` (math): `3 + 7 + 11 + ⋯`, the first `n` numbers that go up by four from 3, add up to `n * (2 * n + 1)`. Browser version: {{live 10-automation/exercises/05-ex2m-steps-of-four/SumByFour}}

**Off the clock.** `10-05-st` asks you to read the `omega` report of `demos/SumToAtoms.lean` and name the atom that the hypothesis never mentions. The chapter's Stretch, `10-05-ex3`, proves that insertion sort keeps every element, finishing the permutation half of {{lesson 09-05}}; on the Essentials path it is optional.

:::exercises

## EXPLAIN IT

Open `chapters/10-automation/NOTES.md` (run `./prove notes 10` first if it does not exist yet) and answer the three prompts under "10-05" ("What I proved, and why the statement says what I meant", "Which hypothesis or definition, if changed, breaks it", "What this proof does not establish") about the Core exercise you did (`10-05-ex2` or `10-05-ex2m`). Under the first prompt, write the reason for the step as algebra, without naming a tactic, and then one line for each automated line of your proof: the fact it used.

Compare your answers with "10-05 check your explanation" in `chapters/10-automation/HINTS.md`.

## CARDS

```card
id: 10-05-a
q: `simp` leaves `False` on your goal, and no hypothesis contradicts another. What does that tell you?
a: The statement, as written, cannot be proved: each rewrite kept the goal equivalent, and it ended at `False`. Check the statement (a missing hypothesis, a wrong side) before you try another tactic.
```

```card
id: 10-05-b
q: Why does the `sumTo` step need `simp only [sumTo, Nat.mul_add, Nat.add_mul] at ih ⊢`, and not the same line on the goal alone?
a: `omega` treats products of unknowns as atoms. If only the goal is multiplied out, it says `k * k` while the hypothesis says `k * (k + 1)`, two unrelated atoms. Rewriting both makes them speak the same atoms.
```
