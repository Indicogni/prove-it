---
id: 08-06
title: Inductive predicates: rules that build proofs
minutes: 36
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [cases (indexed-family-hypothesis), induction (indexed-family-hypothesis)]
constructs: [inductive Ev : Nat → Prop]
requires: []
lens: both
lab: proof-theater
lab_model: 08-induction/examples/EvDerivations
figures: [I152]
recall: [05-02-a, 08-04-b, 03-01-a]
skills: [reading-goals, intent]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back first: one from {{lesson 05-02}} on what `rcases` does with a proof of `p ∨ q`, one from {{lesson 08-04}} on reading an `omega` message, and one from {{lesson 03-01}} on `isEven 4` and `IsEven 4`. This lesson takes proofs apart again, runs induction again, and adds a third way to say "even".

## COMMIT

Chapter 03 said "4 is even" in two ways: `isEven`, a function that computes a `Bool`, and `IsEven`, a statement defined by recursion. Here is a third way. `Ev` is defined by two rules: `Ev 0` holds, and whenever `Ev n` holds, so does `Ev (n + 2)`. `Ev n` is read "n is even".

```commit
id: a
kind: choice
prompt: `Ev` is defined by two rules: `Ev 0`, and if `Ev n` then `Ev (n + 2)`. In chapter 03, `decide` proved `isEven 4 = true`. What does `decide` do with the goal `Ev 4`?
choice: x | Proves it: it computes `Ev 4` the way it computes `isEven 4`. | misc=M94
choice: y | Refuses it: rules build `Ev 4`, and nothing tells `decide` how to run them. | correct
choice: z | Tries each number up to 4 against the rules, then says yes. | misc=induction-checks-cases
feedback: x | `isEven` is a function: give it 4 and it computes `true`. `Ev` is not a function with an answer inside. Its definition lists ways to build a proof of `Ev n`, and `decide` finds no procedure in that list to run.
feedback: y | Right. `decide` needs a procedure that answers yes or no for `Ev 4`, and nobody has written one. The rules say how to build a proof, not how to compute an answer.
feedback: z | `decide` never searches through numbers or tries rules. It runs a procedure that some definition supplies, and for `Ev` there is none. A search through the rules is your job: you build the proof.
```

```commit
id: b
kind: choice
prompt: In a proof you hold `h : Ev 1`, a proof that 1 is even by the rules, and you write `cases h`. How many goals are left after that line?
choice: x | None: neither rule can conclude `Ev 1`. | correct
choice: y | Two, one for each rule of `Ev`. | misc=cases-goal-per-rule
choice: z | It fails: `cases` splits data, not a proof. | misc=cases-on-proof-impossible
feedback: x | Right. No rule fits, so there is nothing left to prove. As with `False` in {{lesson 05-03}}, a hypothesis that nothing could have built ends the proof.
feedback: y | `cases` keeps a goal only for a rule whose conclusion can be `Ev 1`. The rule `zero` concludes `Ev 0`, and `add_two` concludes `Ev` of a number that is at least 2. Neither can be `Ev 1`, so both are dropped.
feedback: z | In {{lesson 05-02}}, `rcases` split a proof of `p ∨ q` into one case per constructor. A proof of `Ev 1` is a value of an inductive type too, so `cases` can ask which constructor built it.
```

## LAB

:::lab proof-theater model=08-induction/examples/EvDerivations caption="What you're looking at: the proofs of EvDerivations step by step, with Lean's goals after each step and SAFE or CHOICE badges. Watch the number inside Ev at each cases step."
Step through `ev_four` first: each `apply` turns the goal into what the rule needs. Then come the three proofs that use `cases`: `ev_zero_or_ge_two`, `ev_minus_two` and `not_ev_one`. Before each `cases` step, say how many goals you expect after it, and what number will sit inside `Ev` in each.
:::

:::reveal a
`decide` refuses. Here is what `./prove check` prints for the demo file `demos/EvNoDecide.lean`, generated in the Lean version this course uses:

{{output 08-induction/demos/EvNoDecide}}

The file's first theorem, `four_test`, proves `isEven 4 = true` with `decide` and passes. The second, `four_ev`, asks `decide` for `Ev 4`, and Lean looks for a `Decidable (Ev 4)`: a procedure that answers yes or no for `Ev 4`. Nobody has written one, so it stops. REASON shows what the rules give you instead.
:::

:::misconception M94 src=chapters/08-induction/demos/EvNoDecide.lean
`Ev` is not a `Bool` function in disguise. Its two rules say how to build a proof of `Ev n`; they do not compute an answer. A proof of `Ev 4` is a value you build from the rules, and `cases` takes such a value apart by asking which rule built it.
:::

:::reveal b
None. In `not_ev_one`, after `cases h` Lean reports {{goals 08-induction/examples/EvDerivations@n2}}, that is, {{fact 08-induction/examples/EvDerivations#n2 goals_after}} goals: the proof is finished. `cases h` asks which rule built `h` and keeps a goal only for a rule whose conclusion can be `Ev 1`. The rule `zero` concludes `Ev 0`. The rule `add_two` concludes `Ev (m + 2)` for some `m`, and `m + 2` is never 1. Both are dropped. `cases` did split a proof, as it did for `p ∨ q`; this time every case was impossible.
:::

## REASON

If you picked "it computes `Ev 4` the way it computes `isEven 4`", you read `Ev` as a function with a `Bool` inside. There is no function inside. The definition of `Ev` lists the ways to build a proof, and nothing else.

### Three ways to say "even"

| Name | What it is | "4 is even" means | `decide` |
|---|---|---|---|
| `isEven : Nat → Bool` (03-01) | a function, defined by recursion | `isEven 4` computes to `true` | runs the function |
| `IsEven : Nat → Prop` (03-01) | a statement, defined by recursion | `IsEven 4` unfolds to `True` | finds no procedure |
| `Ev : Nat → Prop` | a statement, defined by rules | a proof built from the rules exists | finds no procedure |

Ask Lean what `Ev` is. The demo file `demos/EvRules.lean` locks in what `#print Ev` shows:

```lean
/--
info: inductive EvRules.Ev : Nat → Prop
number of parameters: 0
constructors:
EvRules.Ev.zero : Ev 0
EvRules.Ev.add_two : ∀ (n : Nat), Ev n → Ev (n + 2)
-/
#guard_msgs in
#print Ev
```

`inductive` means what it meant for `Or` in {{lesson 05-02}}: the values of the type are exactly the ones its constructors build. The difference is that `Ev n` is a statement, so its values are proofs, and each constructor is a **rule** for building one. `Ev.zero` is a proof of `Ev 0`. `Ev.add_two` reads "for every `n`, if `n` is even then `n + 2` is even": give it a number `n` and a proof `h : Ev n`, and it returns a proof of `Ev (n + 2)`.

`Ev : Nat → Prop` is a statement for every number. The number in `Ev n` is called the **index**, and each rule fixes it in its conclusion: `zero` concludes `Ev 0`, `add_two` concludes `Ev (n + 2)`. Contrast it with a **parameter**, written before the colon and fixed once for the whole type: the `α` of `List α` is a parameter, and every constructor of a list of numbers builds a list of numbers. `Ev`'s number comes after the colon, so it is an index, and "number of parameters: 0" in the printout says so. A family of statements defined by rules like this is an **inductive predicate**.

Compare the two statements of the table. `IsEven 4` unfolds by computation, through its recursive definition, to `True`, which is why `trivial` proved it in {{lesson 03-01}}. `Ev 4` unfolds to nothing: there is no equation that says what `Ev 4` is. The only way to get a proof of it is to build one with the rules.

Why define evenness this way, when `isEven` already works? Many definitions in mathematics and computer science are rules: a sorted list is the empty list, a list of one element, or a smaller head in front of a sorted list; a well-typed program is whatever the typing rules allow. Rules state what you mean without choosing an algorithm. The price is the one the COMMIT showed: Lean has nothing to run.

### Building a proof: apply a rule

To prove `Ev 4`, find a rule whose conclusion can be `Ev 4`. `zero` concludes `Ev 0`, which is not `Ev 4`. `add_two` concludes `Ev (n + 2)`, which is `Ev 4` when `n` is 2; it then asks for its premise, `Ev 2`.

```lean
theorem ev_four : Ev 4 := by
  apply Ev.add_two -- @at b1 -- @choice
  apply Ev.add_two -- @at b2 -- @choice
  exact Ev.zero -- @at b3 -- @safe
```

Each `apply Ev.add_two` matches the goal against `Ev (n + 2)`, works out `n`, and leaves the premise as the new goal: {{goals 08-induction/examples/EvDerivations@b1}}, then {{goals 08-induction/examples/EvDerivations@b2}}. `exact Ev.zero` closes the last one. The finished proof is a term, one rule applied to the result of another:

```lean
theorem ev_four_term : Ev 4 := Ev.add_two 2 (Ev.add_two 0 Ev.zero)
```

Read it from the inside out. `Ev.zero` proves `Ev 0`. `Ev.add_two 0 Ev.zero` proves `Ev (0 + 2)`, which is `Ev 2`. `Ev.add_two 2 (…)` proves `Ev (2 + 2)`, which is `Ev 4`. The tactic proof worked from the outside in: its first `apply` chose the outermost rule, and its last line supplied the innermost one.

Drawn out, the proof is a **derivation**: a stack of rule uses with `Ev 4` at the bottom and `zero` at the top. `apply` with a rule is a CHOICE, as it was in {{lesson 05-01}}: it commits you to that rule's premises. For `Ev` the choice is harmless, because no number is the conclusion of both rules; for a predicate whose rules overlap, the wrong rule can leave a premise you cannot prove.

:::figure I152 caption="What you're looking at: top, a derivation of Ev 4, one bar per rule use. Bottom, which rules cases keeps for three hypotheses: a kept rule becomes a goal, a dropped rule (dashed) leaves nothing." misread="an inductive predicate is computed like a `Bool`"

### Using a proof: cases asks which rule built it

Now the other direction. You hold `h : Ev n`. Like a proof of `p ∨ q`, `h` was built by one of the rules, and you cannot look inside to see which. `cases h` gives you one goal for each rule that could have built `h`, and in each goal it replaces the index by that rule's conclusion. Nothing is known about `n` in `ev_zero_or_ge_two`, so both rules stay:

:::state 08-induction/examples/EvDerivations@z1 both

In the `zero` goal, `n` has become `0`. In the `add_two` goal, `n` has become `n✝ + 2`. The dagger in `n✝` marks a name Lean made up, which you cannot type ({{lesson 04-01}}); `case add_two m hm =>` names the number `m` and the proof `hm`. `omega` then closes each goal.

:::familiar code
If you program, `cases h` is a `match` on a value of a sum type whose variants carry data, with one twist: the type of `h` says which variants are possible at all. A match on a value of type `Ev 1` needs no arms, the way a match on a value of an empty enum needs none.
:::

When the index says more, rules drop out. In `not_ev_one` the index is 1, and no rule concludes `Ev 1`: the COMMIT's answer. In between sits `h : Ev (n + 2)`.

:::fold Write something before opening: if the number inside h is n plus two, which rules does cases keep, and what does the kept one hand you?
Only `add_two`. The rule `zero` would need `0` to equal `n + 2`, which no `n` makes true, so it is dropped. The rule `add_two` concludes `Ev (m + 2)` for its own `m`, and `m + 2 = n + 2` forces `m` to be `n`. Lean substitutes, so the premise it hands you is a proof of `Ev n`: exactly what `ev_minus_two` asks for.
:::

`cases` can do this matching when the number inside `Ev` is built from constructors and variables: `0`, `1`, `n + 2`. It cannot when the number is computed by a function such as `*`; the fold shows what happens then.

:::deeper
`demos/EvCasesStuck.lean` holds `h : Ev (2 * n + 1)`, an odd number for every `n`, and asks `cases h` to see that no rule fits:

```lean
/--
error: Dependent elimination failed: Failed to solve equation
  Nat.mul 2 n = (n✝.add 0).succ
-/
#guard_msgs in
theorem not_ev_odd (n : Nat) (h : Ev (2 * n + 1)) : False := by
  cases h
```

To drop the rule `add_two`, `cases` must show that `2 * n + 1` can never be `m + 2`, and it only solves such equations by matching constructors. `2 * n` is a multiplication, not a constructor, so it gives up. "Dependent elimination" is the name of what `cases` does on an indexed type. The way in is the rule induction of the next section: `ev_double` turns `h` into a number `k` with `2 * n + 1 = 2 * k`, and `omega` refutes that, as the same file's `not_ev_odd'` does.
:::

### Same move, two worlds

Even by rules and sorted by rules have the same shape: a proof of a statement about a larger value, taken apart to get the proof about a smaller one.

:::two-handed math name="even by rules"
If `n + 2` is even by the rules, then so is `n`:

```lean
theorem ev_minus_two (n : Nat) (h : Ev (n + 2)) : Ev n := by
  cases h with -- @at m1 -- @safe
  | add_two m hm => exact hm -- @at m2 -- @safe
```

There is no `| zero` line, because that rule was dropped. In the `add_two` case the state shows `n` where you named `m`, since the two were forced to be equal, and `hm : Ev n` closes the goal.
:::

:::two-handed code name="sorted by rules"
`Sorted` says a list of numbers is in non-decreasing order (each element at most the next), with three rules. `≤` is read "at most" and typed `\le`; `::` is read "cons" ({{lesson 02-02}}, or {{lesson 02-00}} on the fast lane).

```lean
inductive Sorted : List Nat → Prop where
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons (x y : Nat) (rest : List Nat) (hxy : x ≤ y) (h : Sorted (y :: rest)) :
      Sorted (x :: y :: rest)
```

Build a proof by applying rules; `omega` settles each comparison:

```lean
theorem sorted_125 : Sorted [1, 2, 5] := by
  apply Sorted.cons -- @at r1 -- @choice
  · omega -- @at r2 -- @safe
  · apply Sorted.cons -- @at r3 -- @choice
    · omega -- @at r4 -- @safe
    · exact Sorted.single 5 -- @at r5 -- @safe
```

After the first `apply Sorted.cons` there are two goals, the premises of the rule: {{goals 08-induction/examples/SortedRules@r1}}.

Take one apart with `cases`. A list `x :: xs` is never `[]`, so the rule `nil` is dropped; `single` leaves `xs` as `[]`, and `cons` leaves `xs` as `y :: rest`:

```lean
theorem sorted_tail (x : Nat) (xs : List Nat) (h : Sorted (x :: xs)) : Sorted xs := by
  cases h with -- @at t1 -- @safe
  | single => exact Sorted.nil -- @at t2 -- @safe
  | cons _ y rest hxy h' => exact h' -- @at t3 -- @safe
```

And refute one: only `cons` can conclude `Sorted [2, 1]`, and it needs `2 ≤ 1`, which `omega` refutes.

```lean
theorem not_sorted_21 : ¬ Sorted [2, 1] := by
  intro h -- @at u1 -- @safe
  cases h with -- @at u2 -- @safe
  | cons _ _ _ hxy h' => omega -- @at u3 -- @safe
```

Chapter 09 uses these rules to say what a sorting function must do.
:::

Here is the case that `cases` leaves in `ev_minus_two`, as Lean shows it when the case starts:

:::state 08-induction/examples/EvDerivations@m2 before

Every `cases` step in this lesson carries a SAFE badge. In each kept case the premises it hands you rebuild `h` with the same rule, so nothing you could have done with `h` is lost.

### Rule induction

`cases` looks one rule deep. To prove something about every even number, you have to follow the rules all the way back to `zero`. That is induction again, on the proof this time. `induction h` gives one case per rule. The `zero` case is the **base case**. The `add_two` case is the **step case**, and for its premise `hm : Ev m` it adds an **induction hypothesis**, `ih` (read "the induction hypothesis"): the claim you are proving, for `m`.

```lean
theorem ev_double (n : Nat) (h : Ev n) : ∃ k, n = 2 * k := by
  induction h with -- @at d1 -- @safe
  | zero => exact ⟨0, by rfl⟩ -- @at d2 -- @safe
  | add_two m hm ih =>
    obtain ⟨j, hj⟩ := ih -- @at d3 -- @safe
    exact ⟨j + 1, by omega⟩ -- @at d4 -- @safe
```

The step case when it starts:

:::state 08-induction/examples/EvDerivations@d3 before

The goal is about `m + 2`, and `ih` says `m` is twice some number. The `n : Nat` at the top is left over from the statement: the goal no longer mentions it, and nothing uses it. `obtain` takes the witness out of `ih` as `j`, with the equation `hj : m = 2 * j`, and `⟨j + 1, by omega⟩` gives the new witness; `omega` checks `m + 2 = 2 * (j + 1)` from `hj`. Naming the witness `j` keeps it apart from the `k` bound inside `ih`. Both `exact` lines are SAFE: a wrong witness fails on its own line, as `exact Or.inr hp` does in {{lesson 05-02}}.

This is **rule induction**: induction over the ways a proof can be built. It has the shape of induction on `Nat` in {{lesson 08-01}}, one case per constructor and a hypothesis for each argument whose type is the type itself. For `Ev`, the only such argument is the premise `h : Ev n` of `add_two`; the number `n` gets no hypothesis.

:::familiar math
If you write proofs, this is structural induction on derivations. Logic texts use it to prove a fact about everything a set of rules generates: every formula the grammar builds has balanced brackets, every derivable statement is true in a model. The claim is checked once per rule, assuming it for the rule's premises.
:::

Why induct on the proof and not on the number? The demo `demos/EvInductOnNumber.lean` tries `induction n`. In its statement, `h : Ev n` mentions `n`, so the induction takes `h` along, as {{lesson 08-04}} showed for any hypothesis that mentions the number: the claim proved for each number is "if `Ev n`, then `n` is twice some number". That is why `ih` starts with the premise `Ev m →`, and why `h` comes back for `m + 1`. Here is its step case:

:::state 08-induction/demos/EvInductOnNumber@stuck before

:::fold Write something before opening: can this step case be finished? What does ih need, and what do you hold?
Not with this hypothesis. `ih` gives the claim for `m` only if you hand it a proof of `Ev m`, and you hold `h : Ev (m + 1)`. Nothing turns a proof about `m + 1` into one about `m`: the rules move by two, and `induction n` moves by one. Inducting on `h` follows the rules, so its hypothesis is about the premise the last rule used, the number two below. Induction on the number can still work with a different hypothesis: strong induction (on the core paths, {{lesson 08-05}}) followed by `cases h`, or a claim strengthened to cover two numbers at once, `n` and `n + 1`. `demos/EvOnNumberAlternatives.lean` proves both.
:::

### Read the error

The COMMIT's failure, annotated:

:::read-the-error 08-induction/demos/EvNoDecide
- Lean underlines `decide` in `four_ev`, line {{fact 08-induction/demos/EvNoDecide first_error_line}} of the file. `four_test`, which runs `decide` on `isEven 4 = true`, passed above it.
- "failed to synthesize" means Lean searched for an **instance**, a value it finds by its type alone, and found none. `Decidable (Ev 4)` is the type it searched for: a procedure that answers yes or no for `Ev 4`, with proof that the answer is right ({{lesson 03-01}}). The hint about `diagnostics` shows more of the search; you do not need it here.
- The real cause is the definition. For `isEven 4 = true`, Lean has a procedure: compute both sides and compare. The rules of `Ev` say how to build a proof, not how to decide one. Someone could write a procedure, but only by proving that it agrees with the rules.
- The fix is to build the derivation, as `ev_four` does: `apply Ev.add_two` twice and `exact Ev.zero`, or the term `Ev.add_two 2 (Ev.add_two 0 Ev.zero)`.
:::

:::paper
Claim: if `n` is even by the rules, then `n = 2k` for some `k`. We use induction on the derivation of "`n` is even". If the last rule is `zero`, then `n = 0 = 2 · 0`. If the last rule is `add_two`, then `n = m + 2`, where `m` is even by the rules, and by the induction hypothesis `m = 2k` for some `k`. Then `n = 2k + 2 = 2(k + 1)`. Every derivation ends in one of the two rules, so the claim holds for every `n` the rules reach.
:::

:::not-proved
`ev_double` says that every number the rules of `Ev` reach is twice some number. It does not say the converse, that every `2 * k` is reached; that needs a separate theorem. `Ev` is this file's own definition: nothing ties it to `isEven` or to `2 ∣ n` until a theorem does, and `ev_double` is only one direction of that. `Sorted` says nothing about any sorting function. The axioms of the file are {{fact 08-induction/examples/EvDerivations axioms}}. The kernel is the trusted base.
:::

:::from-code
An inductive predicate is a set of inference rules, written the way typing rules for a programming language are written: premises above a line, the conclusion below. A proof of `Ev 4` is then a derivation tree, like the parse tree a grammar gives a sentence. `cases` is a match on the last rule used, and `induction` is a recursive function over the tree, with `ih` as the recursive call. A rule set is not a program: to answer "is 4 even?" by running something, you write the program and prove it agrees with the rules.
:::

:::from-math
`Ev` is the smallest set of natural numbers that contains 0 and is closed under adding 2: an inductively defined set. "Smallest" is what rule induction expresses: a property that holds at 0 and is kept by adding 2 holds on all of `Ev`. `cases` is the inversion step: from "`n + 2` is in the set", the last rule must have been `add_two`. That this set is exactly the numbers `2 * k` is a theorem in each direction, and `ev_double` is one of them.
:::

## IN YOUR EDITOR

Open `chapters/08-induction/examples/EvDerivations.lean` and find `ev_minus_two`. Put the cursor just after the `=>` of the `add_two` line, line {{fact 08-induction/examples/EvDerivations#m2 line}}, before `exact hm`. The Infoview shows the case that `cases` kept, with `n` where the line names `m`:

:::state 08-induction/examples/EvDerivations@m2 before

Then go to `not_ev_one`. Put the cursor at the end of `intro h`, then at the end of `cases h`, and compare the two states. Check this lesson's exercises from the repository root:

```sh
./prove check 08-06
```

Each exercise reports "starter state" until you fill its GAPs. The worked file itself checks clean:

:::expected 08-induction/examples/EvDerivations

## PRACTICE

The Warm-up builds a proof of `Ev 10` from the rules and refutes `Ev 3`, with the first step of each supplied. The Core gives you a worked proof in the same file as a model: in the code variant, `sorted_tail`, and you take a sorted list apart two elements deep; in the math variant, `ev_double`, and you prove by rule induction that the sum of two even numbers is even. The read-the-state item counts the goals that `cases` leaves for three different numbers inside `Ev`.

- Warm-up `08-06-ex1` in the browser: {{live 08-induction/exercises/06-ex1-build-and-refute/EvBuild}}
- Core `08-06-ex2` in the browser: {{live 08-induction/exercises/06-ex2-sorted-tails/SortedTail}}
- Core `08-06-ex2m` in the browser: {{live 08-induction/exercises/06-ex2m-even-plus-even/EvAdd}}

Do either Core variant; both count.

:::exercises

## EXPLAIN IT

Open `chapters/08-induction/NOTES.md` (run `./prove notes 08` first if it does not exist yet) and answer the three prompts under 08-06, about the Core exercise you did (`08-06-ex2` or `08-06-ex2m`).

Compare your answers with "08-06 check your explanation" in `chapters/08-induction/HINTS.md`.

## CARDS

```card
id: 08-06-a
q: What does `cases h` do when `h : Ev (n + 2)`?
a: It asks which rule built `h`. Only `add_two` can conclude `Ev (n + 2)`, so one goal remains, with a proof of `Ev n`; the rule `zero` is dropped because `0` is never `n + 2`.
```

```card
id: 08-06-b
q: Why does `decide` fail on `Ev 4` but not on `isEven 4 = true`?
a: `isEven` computes a `Bool`, so Lean has a procedure to run. `Ev` is a set of rules with no evaluation procedure (no `Decidable (Ev 4)` instance); you build the proof from the rules instead.
```
