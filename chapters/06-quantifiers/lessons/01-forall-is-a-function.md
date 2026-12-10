---
id: 06-01
title: ∀ is a function
minutes: 39
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [specialize]
constructs: ["∀", "∀ n ≥ N", "∀ x ∈ xs", intro, Nat.lt_add_one, Nat.zero_le, Nat.le_refl, Nat.le_trans, "∈", "∉"]
requires: []
lens: both
lab: proof-theater
lab_model: 06-quantifiers/examples/EveryUser
figures: [I9b, I52]
recall: [05-01-a, 04-03-a, 03-02-b]
skills: [reading-goals, intent]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back from earlier lessons: whether `h : p → q` alone proves `q`, what `intro` and `apply` do to a goal, and what a proof of `p ∧ q` or of `p → q` is. Answer each one in your head before you turn it over. Recall is never required, and the site shows only the cards that are due for you.

## COMMIT

Chapter 05's rules spoke about one user at a time: `owner → canEdit` was a sentence about "the user", whoever that was. A real policy speaks about every user at once: "every owner may edit". Chapter 05 promised that this chapter's `∀` makes that step. This lesson takes it, and asks the chapter 05 questions of `∀`: how do you state it, prove it and use it?

The symbols in this lesson, with the way to read them aloud and to type them:

| Symbol | Read it as | Type it |
|---|---|---|
| `∀` | "for all" | `\forall` |
| `∈` | "is in" | `\in` |
| `∉` | "is not in": `x ∉ xs` is `¬ (x ∈ xs)` | `\notin` |
| `≥`, `≤` | "at least", "at most" | `\ge`, `\le` |
| `%` | "mod": the remainder after division | `%` |

Two predictions. You can answer both from chapters 03 to 05.

```commit
id: a
kind: choice
prompt: The goal is `∀ n : Nat, n < n + 1`. After `intro n`, someone types `decide`, because `decide` settles statements about numbers. What happens?
choice: y | It fails: `n` is not a fixed number, so there is nothing to compute. | correct
choice: x | It succeeds: `decide` tries every value of `n`. | misc=forall-tests-cases
choice: z | It succeeds for the `n` Lean picked, say 0, and that is enough. | misc=M89
feedback: x | `decide` computes one closed statement to `true` or `false`. After `intro n` the goal mentions `n`, a name with no value, so there is nothing to compute. Trying every value is not an option either: checking the natural numbers one at a time would never finish.
feedback: y | Right. After `intro n`, `n` stands for any number at all, and `decide` has no value to compute with.
feedback: z | `intro n` does not pick a number. It names one you know nothing about, so a proof that works for it works for every number. Checking one value would prove `0 < 0 + 1`, not the goal.
```

```commit
id: b
kind: choice
prompt: The context holds `h : ∀ u, canEdit u`, and the goal is `canEdit alice`. What does `exact h` do?
choice: x | It closes the goal: Lean fills in `alice` for `u`. | misc=forall-applies-itself
choice: y | It fails: `h` is about every user, and the goal is about one. | correct
choice: z | It fails: `exact` accepts an arrow such as `p → q`, never a `∀`. | misc=M15
feedback: x | Lean does not insert the argument of a `∀` you hand to `exact`. `exact h` offers the whole function, of type `∀ u, canEdit u`, and the goal has type `canEdit alice`. The two types differ, so Lean reports a type mismatch. Apply the function: `exact h alice`.
feedback: y | Right. A `∀` is a function, and `h alice` is its value at `alice`: that is the fact the goal asks for. `exact h alice` closes it.
feedback: z | `exact` accepts any proof whose type is the goal, a `∀` included. An arrow is itself a `∀` whose name is unused, as REASON shows. The failure here is a mismatch of types: `h` needs its argument.
```

## LAB

:::lab proof-theater model=06-quantifiers/examples/EveryUser caption="What you're looking at: two proofs about every user, one tactic at a time, with Lean's own goals and a badge on each step. Step with Next and Previous (or the arrow keys)."
Turn on predict mode. Before each step, say which user the step talks about and what the goal will be after it, then step and compare. In `alice_can_edit`, watch the context after `have`: is `ownerRule` still there? In `owners_can_view`, which user does `intro u hu` name, and who chose it?
:::

The file is `examples/EveryUser.lean`. `User` is a type, so `alice : User` is one user. `owner : User → Prop` is a **predicate**: a function that takes a user and returns a statement about that user, so `owner alice` is the statement "alice owns the document". The rule `ownerRule : ∀ u, owner u → canEdit u` reads "for every user `u`, if `u` is an owner, then `u` may edit". The letter `u` is a name for whichever user the rule is applied to.

Every step in the lab carries the badge SAFE, drawn as a circle. {{lesson 05-01}} defined the badges on kinds of move: a SAFE kind keeps a provable goal provable in every state where it applies; a CHOICE kind, drawn as a diamond, can lose a provable goal in some state. `have hRule := ownerRule alice` adds a fact and removes nothing, so it is SAFE. REASON shows the move that looks the same and is a CHOICE.

:::reveal a
`decide` fails. Lean prints this for the two theorems of `demos/DecideArbitrary.lean`:

{{output 06-quantifiers/demos/DecideArbitrary}}

The first error is the answer. After `intro n`, the goal `n < n + 1` contains `n`, a **free variable**: a name in the context that has no value. `decide` needs a statement it can compute, and a free variable cannot be computed. The demo's second theorem follows the message's hint, `+revert`, which puts `n` back as `∀ (n : Nat), n < n + 1`; the second error shows that this does not help, and the course does not use the option.

Why not? `decide` finds no `Decidable` instance for a `∀` over all of `Nat`, so it has no procedure to run; checking numbers one at a time would never finish. Other tactics (chapter 10) settle some such claims by reasoning. This lesson proves this one with a library fact.
:::

:::misconception M89 src=chapters/06-quantifiers/demos/DecideArbitrary.lean
`intro n` does not pick a convenient `n`. It names an arbitrary `n`: one you know nothing about and cannot choose. You choose a value at two other moments: when you use a `∀` (this lesson), and when you prove an `∃` ({{lesson 06-04}}).
:::

:::reveal b
It fails, with a type mismatch. `demos/ForallNotApplied.lean` makes this slip with `everyone : ∀ u, canView u`, and `./prove check` prints:

{{output 06-quantifiers/demos/ForallNotApplied}}

`exact` hands Lean the whole function, a fact about every user, where the goal asks for its value at `alice`. Lean does not insert the argument for you. `exact everyone alice` closes the goal; REASON reads this message line by line.
:::

:::misconception M15 src=chapters/06-quantifiers/demos/ArrowIsForall.lean
`∀` and `→` are not two unrelated things. `p → q` is `∀ (_ : p), q`: a `∀` over proofs of `p`, whose body never mentions the proof. Lean prints such a `∀` as an arrow.
:::

## REASON

What to keep from this lesson, in three lines:

- A proof of `∀ x, P x` is a function: give it any `x`, and it returns a proof of `P x`.
- To prove a `∀`, `intro x` names an arbitrary `x`. You cannot choose it.
- To use a `∀`, apply it to a value you choose: `h a`. `have` keeps `h`; `specialize` replaces it.

### A proof of ∀ is a function

If you picked "it succeeds: `decide` tries every value of `n`", you read a `∀` proof as a long list of checked cases. Chapter 00 showed why that cannot work: a claim held for forty cases and failed at the forty-first. A list of cases always stops somewhere, and the natural numbers do not.

`∀ n : Nat, P n` is read "for all `n` of type `Nat`, `P n`". `P n` is any statement that mentions `n`, and `Nat` is the **domain**: the type the quantifier ranges over. A proof of it is a function. Give the function any natural number `n`, and it returns a proof of `P n`, for that `n`.

:::figure I52 caption="What you're looking at: one proof of a ∀, drawn as a machine built once for an arbitrary n. Feed it 3 and it returns a proof of P 3; feed it 7, a proof of P 7." misread="`∀` checks many cases one by one"

The library is full of such functions. {{name Nat.lt_add_one}} says that every natural number is below the next one. Lean prints it in three ways (`demos/PrintQuantifiers.lean`):

```lean
/-- info: Nat.lt_add_one (n : Nat) : n < n + 1 -/
#guard_msgs in
#check Nat.lt_add_one

/-- info: Nat.lt_add_one : ∀ (n : Nat), n < n + 1 -/
#guard_msgs in
#check @Nat.lt_add_one

/-- info: Nat.lt_add_one 5 : 5 < 5 + 1 -/
#guard_msgs in
#check Nat.lt_add_one 5
```

The first card writes `n` as a parameter before the colon, the way you write a function's parameters. The second, with `@`, moves it after the colon as a `∀`. They are one statement: {{lesson 04-05}} showed `#print` moving everything before a theorem's colon into a `∀` after it. The third card gives it the number 5, and the result is a proof of `5 < 5 + 1`. Applying a `∀` proof to a value is ordinary function application.

The fix for commit a is that application: after `intro n`, the line `exact Nat.lt_add_one n` closes the goal. Three more library facts about `≤` come up in this chapter:

```lean
/-- info: Nat.zero_le (n : Nat) : 0 ≤ n -/
#guard_msgs in
#check Nat.zero_le

/-- info: Nat.le_refl (n : Nat) : n ≤ n -/
#guard_msgs in
#check Nat.le_refl

/-- info: Nat.le_trans {n m k : Nat} : n ≤ m → m ≤ k → n ≤ k -/
#guard_msgs in
#check Nat.le_trans
```

{{name Nat.zero_le}}: every natural number is at least 0. {{name Nat.le_refl}}: every number is at most itself. {{name Nat.le_trans}}: if `n ≤ m` and `m ≤ k`, then `n ≤ k`. Each is a function. The first two wait for a number. The last waits for two proofs; its numbers sit in braces, and Lean works them out from the proofs you pass.

### Proving a ∀: intro names an arbitrary value

To prove `∀ n : Nat, P n`, you write the function. The tactic `intro n` starts it: it moves `n` into the context as a new name of type `Nat`, and leaves the goal `P n`. This `n` is **arbitrary**: you know nothing about it except its type. You cannot pick it. If your proof of `P n` works without knowing which number `n` is, it works for every number, and that is what the `∀` claims.

`intro` is SAFE: the new goal holds exactly when the old one did. In `owners_can_view`, the line `intro u hu` names an arbitrary user and the fact that this user is an owner:

:::state 06-quantifiers/examples/EveryUser@s3 both

:::familiar math
This is "let `n` be an arbitrary natural number" at the start of a written proof. The rule behind it is the one you already use: the argument may not assume anything about `n` that the statement does not.
:::

A test checks the inputs someone chose. A proof after `intro` covers every input of the type at once, because it never chose.

:::fold Write something before opening: after intro n, why can't the proof go on as if n were 0?
Because `n` might not be 0. The proof is one function that must return a proof of `P n` for every `n` it is given. An argument that only works for 0 gives a function that breaks on 1. Lean enforces this without any extra check: in the context, `n` has no value, so no tactic can compute with it, and `decide` refuses it, as commit a showed.
:::

### Using a ∀: give it a value

To use `h : ∀ n, P n`, apply it: `h 3` is a proof of `P 3`. Here you choose the value. In `alice_can_edit`, the rule applied to `alice` gives a proof of `owner alice → canEdit alice`, and applying that to `hAlice` gives `canEdit alice`. In one line: `exact ownerRule alice hAlice`. The lab took it in two steps. Here is the state after `have hRule := ownerRule alice`:

:::state 06-quantifiers/examples/EveryUser@s1 after

`hRule` is new, and `ownerRule` is still in the context, ready for another user. That is why `have` is SAFE. {{tactic specialize}} looks similar: `specialize h a` replaces `h` by `h a`. Compare the two moves from one starting point. `demos/SpecializeForgets.lean` must prove that `alice` and `bob` can both edit, from `h : ∀ u, canEdit u`.

After `have ha := h alice`, the context keeps `h` and adds `ha`:

:::state 06-quantifiers/demos/SpecializeForgets@k1 after

After `specialize h alice`, `h` itself has become the fact about `alice`:

:::state 06-quantifiers/demos/SpecializeForgets@s1 after

The general fact is gone, so `specialize` is a CHOICE. The `specialize` attempt then splits the goal into its two halves, and Lean shows {{fact 06-quantifiers/demos/SpecializeForgets#s2 goals_after}} goals:

:::state 06-quantifiers/demos/SpecializeForgets@s2 after

The second goal asks about `bob`, and its context knows only that `alice` can edit. The read-the-state item 06-01-st asks you to fix it.

:::fold Write something before opening: after specialize h alice, could any tactic still prove canEdit bob?
No. Imagine that `canEdit u` means "u is alice", and that alice and bob are two different users. Then `canEdit alice` holds and `canEdit bob` does not: every hypothesis in that context is true, and the goal is false. Lean's rules are sound: from true hypotheses they prove only true statements. So a situation in which every hypothesis holds and the goal fails shows that no proof can exist. Before `specialize`, the context also held `h : ∀ u, canEdit u`, which this situation makes false; that fact was what made the goal provable.
:::

The commonest slip with a `∀` hypothesis is to hand over the function itself:

:::read-the-error 06-quantifiers/demos/ForallNotApplied
- Lean underlines the `exact everyone` line, line {{fact 06-quantifiers/demos/ForallNotApplied first_error_line}} of the demo; the message names `everyone`, the term it could not use.
- "has type `∀ (u : User), canView u`" is what you gave: the whole function, a fact about every user.
- "is expected to have type `canView alice`" is what the goal wants: one value of that function, the fact about `alice`.
- The cause: the function was never applied. The fact is the right one; it needs its argument. The fix is `exact everyone alice`.
:::

### An arrow is a ∀ that ignores its argument

If you picked "`exact` accepts an arrow, never a `∀`", you read `∀` and `→` as two kinds of statement. They are one kind. {{lesson 03-02}} said that a proof of `p → q` is a function from proofs of `p` to proofs of `q`, and `p → q` is `∀ (_ : p), q`: a `∀` whose body never mentions the proof it takes. Lean prints such a `∀` as an arrow. That is why `intro` works on both kinds of goal, and why `exact` accepts a proof of either. The deeper note "An arrow, printed as a ∀" at the end of REASON shows Lean saying so.

:::figure I9b caption="What you're looking at: the program type beside each statement form and what its proof is. The ∀ row is new: a dependent function, any x to a proof of P x. The ∃ row waits for 06-03 and 06-04." misread="`∀` and `→` are unrelated"

### Shorthand for a bounded ∀

Statements often quantify over part of a domain: every number from 5 up, every element of a list. Lean has shorthand for both, and `#check` reads each back in full (`demos/PrintQuantifiers.lean`):

```lean
/-- info: ∀ (n : Nat), n ≥ 5 → n ≥ 3 : Prop -/
#guard_msgs in
#check ∀ n ≥ 5, n ≥ 3

/-- info: ∀ (x : Nat), x ∈ [1, 2, 3] → x > 0 : Prop -/
#guard_msgs in
#check ∀ x ∈ [1, 2, 3], x > 0
```

:::familiar math
On paper, ∀ x ∈ S, P(x) ranges over a set. In Lean a quantifier ranges over a type, its domain, and the set turns into a hypothesis: `∀ x ∈ xs, P x` is `∀ x : Nat, x ∈ xs → P x`, as the second card prints. Membership is something you assume about `x`, not the place `x` comes from.
:::

`∀ n ≥ 5, …` is a `∀` and an arrow, so `intro` takes two names. In `examples/BoundedForall.lean`:

```lean
theorem at_least_three : ∀ n ≥ 5, n ≥ 3 := by
  intro n hn -- @at b1 -- @safe
  exact Nat.le_trans (by decide) hn -- @at b2 -- @safe
```

:::state 06-quantifiers/examples/BoundedForall@b1 after

`n` is arbitrary, and `hn` is all you know about it. `n ≥ 5` means `5 ≤ n`, so {{name Nat.le_trans}} chains `3 ≤ 5` with `hn` into `3 ≤ n`, which is the goal `n ≥ 3`. `decide` proves `3 ≤ 5`, because it mentions no variable. The second statement in that file is closed by `decide` alone:

```lean
theorem all_positive : ∀ x ∈ [1, 2, 3], x > 0 := by
  decide -- @at b3 -- @safe
```

This does not contradict commit a. The `∀` still ranges over `Nat`, but its first hypothesis is membership in a fixed list, `x ∈ [1, 2, 3]`. `decide` has a procedure for that shape: it checks each member of the list in turn. A bound such as `∀ i, i < 3 → …` is another shape it recognises. After `intro n`, the goal `n < n + 1` has a free `n`, and no such shape. {{lesson 06-06}}, in "When decide cannot settle it", shows which shapes `decide` recognises and which it does not.

### A counterexample refutes a ∀

{{lesson 03-04}} left one proof pattern for this chapter: a **counterexample** refutes a claim about every case with one case where it fails. In Lean, to prove `¬ ∀ n, P n`, you assume the `∀` and apply it to the failing value.

Claim: no odd number is a multiple of 3. The claim writes "`n` is odd" as `n % 2 = 1`: the remainder after dividing by 2 is 1. It fails at 9 (`examples/OddCounterexample.lean`):

```lean
theorem odd_multiple_of_three : ¬ ∀ n : Nat, n % 2 = 1 → ¬ n % 3 = 0 := by
  intro h -- @at c1 -- @safe
  exact h 9 (by decide) (by decide) -- @at c2 -- @safe
```

`¬ X` is `X → False` ({{lesson 05-03}}), so `intro h` assumes the claim and leaves the goal `False`:

:::state 06-quantifiers/examples/OddCounterexample@c1 after

`h` takes three arguments: a number, a proof that the number is odd, and a proof that it is a multiple of 3. Each argument you supply removes one layer of its type. `demos/ApplyStepByStep.lean` names the two facts about 9 `odd9` and `three9`, and checks each stage:

```lean
/-- info: h : ∀ (n : Nat), n % 2 = 1 → ¬n % 3 = 0 -/
#guard_msgs in
#check h

/-- info: h 9 : 9 % 2 = 1 → ¬9 % 3 = 0 -/
#guard_msgs in
#check h 9

/-- info: h 9 odd9 : ¬9 % 3 = 0 -/
#guard_msgs in
#check h 9 odd9

/-- info: h 9 odd9 three9 : False -/
#guard_msgs in
#check h 9 odd9 three9
```

The last stage has type `False`, the goal. In the proof, each of the two facts is `by decide`, because neither mentions a variable. You chose 9 here, because you were using `h`.

### Two hands, one shape

Both examples prove a `∀` with `intro`, then use `∀` facts by applying them.

:::two-handed code name="the edit rule for every user"
Owners may edit; anyone who may edit may view. So every owner may view (`examples/EveryUser.lean`):

```lean
theorem owners_can_view (User : Type) (owner canEdit canView : User → Prop)
    (ownerRule : ∀ u, owner u → canEdit u) (viewRule : ∀ u, canEdit u → canView u) :
    ∀ u, owner u → canView u := by
  intro u hu -- @at s3 -- @safe
  exact viewRule u (ownerRule u hu) -- @at s4 -- @safe
```

`ownerRule u hu` proves `canEdit u`, and `viewRule u` turns it into `canView u`. Both rules are used at the arbitrary `u` that `intro` named.
:::

:::two-handed math name="every common divisor"
Every common divisor of 12 and 18 divides 30 (`examples/EveryCommonDivisor.lean`):

```lean
theorem common_twelve_eighteen : ∀ d : Nat, d ∣ 12 → d ∣ 18 → d ∣ 30 := by
  intro d h12 h18 -- @at m1 -- @safe
  exact Nat.dvd_add h12 h18 -- @at m2 -- @safe
```

`intro` names the arbitrary `d` and its two hypotheses. {{name Nat.dvd_add}} ({{lesson 04-03}}) turns `h12 : d ∣ 12` and `h18 : d ∣ 18` into a proof of `d ∣ 12 + 18`, and `exact` accepts it for `d ∣ 30`, because Lean computes `12 + 18` while it compares ({{lesson 04-01}}). The numbers 12, 18 and 30 are fixed; `d` is arbitrary.
:::

### The ∀ row of the grid

| | Prove it (goal) | Use it (hypothesis `h`) |
|---|---|---|
| `∀ x, P x` | `intro x`: SAFE. `x` is arbitrary; you cannot choose it. | `h a`, a proof of `P a`: you choose `a`. `have ha := h a` keeps `h` (SAFE); `specialize h a` replaces it (CHOICE). |

The full table of the chapter is at the top of `CONCEPTS.md`, and figure I601 in {{lesson 06-04}} draws it.

:::paper
Fill the two blanks, then open the fold. Let d be any natural number with d ∣ 12 and d ∣ 18. Write 12 = d · k and 18 = d · l; then ______. As d was arbitrary, ______.
:::

:::fold Write something before opening: what goes in the two blanks?
First blank: "30 = 12 + 18 = d · (k + l), so d ∣ 30". Second blank: "every common divisor of 12 and 18 divides 30". The second sentence is the `intro` step read backwards: the proof never used a property of `d` beyond `d ∣ 12` and `d ∣ 18`, so it covers every `d`.
:::

:::not-proved
`owners_can_view` holds for any type `User` and any three predicates, once the two rules are assumed. It does not say that the rules are right, that any user is an owner, or how a real service decides `canEdit`: the predicates are names, not code. Its axioms: {{fact 06-quantifiers/examples/EveryUser axioms}}. `common_twelve_eighteen` is about `Nat` only. It rests on the library lemma {{name Nat.dvd_add}}, and its axioms are {{fact 06-quantifiers/examples/EveryCommonDivisor axioms}}; {{lesson 05-06}} says where that one comes from.
:::

:::from-code
A proof of `∀ x : T, P x` is like a generic function, with one difference: it is generic over values, not over types, and its return type mentions its argument. That is a dependent function type. A test suite samples inputs; a `∀` proof covers every input of the type. Chapter 05 said that in a real system `canEdit` would be a predicate on a request: here it is a predicate on a user.
:::

:::from-math
Natural deduction has two rules for `∀`. ∀-introduction: if you prove P(x) for an x that occurs free in no open assumption on which the derivation depends, conclude ∀x P(x); that is `intro`. ∀-elimination: from ∀x P(x), conclude P(t) for any term t; that is applying the proof to `t`.
:::

:::from-math
A subset of `α` is a predicate on `α`. In Mathlib a value of `Set α` is built from one predicate `P : α → Prop` and written `{n | P n}`; `x ∈ {n | P n}` unfolds to `P x`, by definition. So `x ∈ S` is a statement about a value `x : α`, not a typing judgement `x : S`. Inclusion is an ordinary `∀`: `S ⊆ T` means `∀ x, x ∈ S → x ∈ T`, so a proof of it starts with `intro x hx`, as in this lesson. Optional and ungraded, the Mathlib file proves `{n : ℕ | 4 ∣ n} ⊆ {n | 2 ∣ n}` that way, with `intro` and `dvd_trans`: {{live 06-quantifiers/live/SubsetIsForall#four_dvd_sub_two_dvd}}
:::

:::math src=https://doi.org/10.1007/BF01201353
The introduction rule for ∀ carries a side condition: the variable must not occur free in any open assumption on which the derivation depends. Gentzen states it in "Untersuchungen über das logische Schließen I", Mathematische Zeitschrift 39 (1935). Lean's `intro` meets it by construction: the new variable is fresh, a new local that no hypothesis mentions, even when its display name repeats an old one ({{lesson 06-02}}'s `x✝`).
:::

:::deeper
In Lean, `∀ (n : Nat), P n` is the dependent function type `(n : Nat) → P n`, which type theory writes Π n : Nat, P n. `#check` prints an arrow when the result does not mention the argument; when it does, and the result is a statement, it prints `∀` (`demos/ForallIsDependentArrow.lean`):

```lean
/-- info: Nat → Nat : Type -/
#guard_msgs in
#check (n : Nat) → Nat

/-- info: ∀ (n : Nat), n < n + 1 : Prop -/
#guard_msgs in
#check (n : Nat) → n < n + 1
```

One rule of type theory covers functions, `→` and `∀`; the printer picks the notation.
:::

:::deeper An arrow, printed as a ∀
What does Lean print for `#check ∀ (_h : 1 = 1), 2 = 2`? The arrow. `demos/ArrowIsForall.lean` locks the answer in with `#guard_msgs`; the `_` at the start of `_h` says the name is unused on purpose:

```lean
/-- info: 1 = 1 → 2 = 2 : Prop -/
#guard_msgs in
#check ∀ (_h : 1 = 1), 2 = 2
```

The same file asks `rfl` whether the two spellings are the same term, for any propositions `p` and `q`, and `rfl` accepts:

```lean
theorem arrow_is_forall (p q : Prop) : (∀ (_ : p), q) = (p → q) := rfl
```

The same reading explains braces. `#check @Nat.le_trans` shows the library lemma in full (`demos/ForallIsDependentArrow.lean`):

```lean
/-- info: @Nat.le_trans : ∀ {n m k : Nat}, n ≤ m → m ≤ k → n ≤ k -/
#guard_msgs in
#check @Nat.le_trans
```

`∀ {n m k : Nat}` is a `∀` like any other; the braces only say who supplies the values. They are implicit arguments (chapter 01): you do not write them, and Lean works them out from the proofs you pass. {{lesson 05-02}} read `∀ {a b : Prop}` in `#print Or` the same way.
:::

:::deeper Ending a refutation with absurd
A refutation often ends with {{name absurd}} ({{lesson 05-03}}). `not_all_below_fifty`, in `examples/OddCounterexample.lean`, refutes "every natural number is below 50":

```lean
theorem not_all_below_fifty : ¬ ∀ n : Nat, n < 50 := by
  intro h -- @at d1 -- @safe
  exact absurd (h 50) (by decide) -- @at d2 -- @safe
```

`h 50` proves `50 < 50`, a closed statement that is false. `by decide` proves its negation, `¬ 50 < 50`, and `absurd` turns a fact and its negation into any goal, here `False`.
:::

## IN YOUR EDITOR

Open `chapters/06-quantifiers/examples/EveryUser.lean` and put the cursor at the end of the line `intro u hu`. The Infoview shows this:

:::state 06-quantifiers/examples/EveryUser@s3 after

Check this lesson's exercises from the repository root:

```sh
./prove check 06-01
```

Before you fill any GAP, each exercise reports "starter state". For the example file itself, `./prove check chapters/06-quantifiers/examples/EveryUser.lean` prints:

:::expected 06-quantifiers/examples/EveryUser

## PRACTICE

The **Warm-up** gives you a worked proof that uses a `∀` at one number, then two faded ones: the same move at another number, and a `∀` to prove with `intro`. The **Core** comes in two variants of the same skill, proving a `∀` and using `∀` facts at the arbitrary value: the code variant works on the share policy over users and ends with the edit check of 05-04-ex2, `canEdit`, applied to every user on a list; the math variant bounds the divisors of a positive number. Do either; both count. The **read the proof state** item is off the clock: it is the `specialize` from REASON, and you write the proof that keeps `h` general.

Open them in your browser, without installing anything:

- Warm-up: {{live 06-quantifiers/exercises/01-ex1-give-it-a-value/ForallBasics}}
- Core, code: {{live 06-quantifiers/exercises/01-ex2-every-user-can-edit/EveryUserRule}}
- Core, math: {{live 06-quantifiers/exercises/01-ex2m-every-divisor/DivisorsBounded}}

:::exercises

## EXPLAIN IT

Run `./prove notes 06` once. It writes `chapters/06-quantifiers/NOTES.md` with the prompts for every lesson of this chapter, and it never overwrites your answers. Open that file and answer the three prompts under 06-01, about the Core exercise you did (`06-01-ex2` or `06-01-ex2m`).

Compare your answers with "06-01 check your explanation" in `chapters/06-quantifiers/HINTS.md`.

## CARDS

```card
id: 06-01-a
q: You hold `h : ∀ n : Nat, P n` and need both `P 7` and `P 8`. How do you get each, and why would `specialize h 7` get in the way?
a: `h 7` and `h 8`: a `∀` is a function, applied to each value (`have h7 := h 7` adds the first and keeps `h`). `specialize h 7` replaces `h` by `h 7`, so the fact about every `n` is gone and nothing in the context gives `P 8`.
```

```card
id: 06-01-b
q: `./prove check` on `demos/ForallNotApplied.lean` reports a type mismatch at `exact everyone`: the whole `∀`, a fact about every user, was given where the fact about `alice` was expected. An assistant summarises: "`everyone` is the wrong hypothesis; you need one about alice." Accurate?
a: No. `everyone` is the right fact. It is a function and needs its argument: `exact everyone alice`.
```
