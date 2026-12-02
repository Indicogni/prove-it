---
id: 32-01
title: A set is a predicate
minutes: 43
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [ext]
constructs: [Set α, "{x | p x}", ∈, ⊆, ∉, Set.ext, Set.mem_ofPred_eq, Even, Odd, Nat.even_iff, Nat.odd_iff, Iff.symm]
requires: []
lens: both
lab: proof-theater
lab_model: 32-sets-and-functions/examples/EvensTwoWays
figures: [I33b, I3201]
recall: [06-02-a, 05-01-b, 07-04-b]
skills: [intent, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what the proof state shows when `intro` reuses a taken name ({{lesson 06-02}}), how to take an "and" apart ({{lesson 05-01}}), and what goal `funext x` leaves ({{lesson 07-04}}). The last matters most: today `ext x` does for sets what `funext x` did for functions.

## COMMIT

On paper, a set is a collection of things: the even numbers, the users who may edit a file. Mathlib, Lean's mathematics library, writes the even numbers as `{n : ℕ | Even n}`. Read the braces as "the set of `n` in ℕ such that `n` is even". `Even n` says that `n` is `r + r` for some `r`.

```commit
id: a
kind: choice
prompt: With Mathlib, Lean reads `{n : ℕ | Even n}` as which kind of thing?
choice: x | A value of type `Set ℕ`, made from the condition `Even n`. | correct
choice: y | A type whose values are the even numbers, as the values of `ℕ` are the numbers. | misc=M54
choice: z | A value of type `List ℕ` that holds the even numbers in order. | misc=set-is-a-list
choice: w | A proposition: a statement that is either true or false. | misc=set-is-a-statement
choice: v | A value of type `Set Prop`, made from the statements `Even 0`, `Even 1`, `Even 2`, and so on. | misc=set-holds-the-statements
feedback: x | Right. `#check` prints its type, `Set ℕ`, and REASON shows how Lean keeps the condition.
feedback: y | On paper "the even numbers" and "ℕ" are both collections, so a smaller one looks like a smaller type. In Lean, `n : ℕ` says what kind of thing `n` is, and Lean checks it; whether `n` is in a set is a statement you prove. The braces build a value of type `Set ℕ`.
feedback: z | No list could hold infinitely many even numbers. The braces keep the condition that decides membership; Lean never walks through the elements of a set.
feedback: w | A proposition says one thing that is true or false. "The even numbers" says nothing yet. "6 is in the set of even numbers" is a proposition; the set on its own is the thing it is about.
feedback: v | The condition `Even n` is a statement, so a set of statements looks natural. But the braces bind `n : ℕ`, and their elements are the numbers that pass the test, not the tests: 6 is an element, `Even 6` is not. A set of numbers has type `Set ℕ`.
```

The second question is about the first step of the lab's proof. On sets, `ext n` does what `funext n` did for functions ({{lesson 07-04}}): it turns an equation `A = B` into a statement about one new element `n`.

```commit
id: b
kind: choice
prompt: The lab proves `{n : ℕ | n % 2 = 0} = {n | Even n}` and starts with `ext n`. Which goal does Lean show after that line?
choice: x | A statement about one new `n`: it is in the first set exactly when it is in the second. | correct
choice: y | A statement about one new `n`, with the two conditions already out of their sets: its remainder is 0 exactly when it is even. | misc=ext-unfolds-membership
choice: z | One statement about every `n` at once: for each of them, the remainder is 0 exactly when it is even. | misc=ext-keeps-forall
choice: w | No goal at all: Lean refuses `ext n`, because the braces already use the name `n`. | misc=M19
feedback: x | Right. `ext n` adds a new `n` to the context and asks whether it is in each set. The `n` inside each pair of braces is a different, bound variable that prints with the same letter.
feedback: y | That is where the proof is going, one line later. `ext` compares memberships, `n ∈ A ↔ n ∈ B`; taking each predicate out of its box is a rewrite of its own.
feedback: z | `ext n` introduces one arbitrary `n`, as `intro` does, so the goal is about that `n` alone. The "for every" is in the rule `ext` applies (REASON).
feedback: w | The `n` inside the braces is bound: it lives only inside them, as the `x` of `fun x => …` does ({{lesson 06-02}}). A new `n` in the context is a different variable that prints with the same letter.
```

## LAB

:::lab proof-theater model=32-sets-and-functions/examples/EvensTwoWays caption="What you're looking at: a proof that the even numbers by remainder and by Even are one set, with Lean's goal before and after each step. Step with Next and Previous, or the arrow keys."
Before each step, say what the goal will become. The first step settles commit b: compare its goal with your answer.
:::

:::reveal a
A value of type `Set ℕ`. Lean says so when asked, and asked what `Set` is, it prints one structure with one field:

```lean
/-- info: {n | Even n} : Set ℕ -/
#guard_msgs in
#check {n : ℕ | Even n}
```

```lean
/--
info: structure Set.{u} (α : Type u) : Type u
number of parameters: 1
fields:
  Set.Mem : α → Prop
constructor:
  Set.ofPred.{u} {α : Type u} (Mem : α → Prop) : Set α
-/
#guard_msgs in
#print Set
```

As before, the comment above `#guard_msgs` is Lean's own output on the course's pin. REASON reads it line by line.
:::

:::misconception M54 src=math/chapters/32-sets-and-functions/demos/ForAllInNat.lean
A set is not a type. It is a value of type `Set α`, and its elements are values of `α`: `{n : ℕ | Even n}` has type `Set ℕ`, and 6 is in it. More exactly, on the course's pin, `Set α` wraps a predicate `α → Prop` in a one-field structure: "a set is a predicate in a box". `n : ℕ` is a typing Lean checks; `n ∈ s` is a statement you prove.
:::

:::reveal b
{{goals 32-sets-and-functions/examples/EvensTwoWays@s1}}. The `n` in the context is the new element. The `n` inside each pair of braces is bound and belongs to the braces alone. `ext` leaves both memberships as they are; the next line of the proof takes the predicates out of their boxes.
:::

## REASON

### What a set is, on this pin

If you picked "a value of type `List ℕ`", you read the braces as a container of elements. Read `#print Set` in commit a's reveal again. `Set α`, read "set of α", is a **structure** (a tuple type with named components, like `Account` in a moment) with one component, `Mem : α → Prop`. A value of type `α → Prop` is a **predicate** on `α`: a function that takes an element and returns a statement about it. So a set of natural numbers is a predicate in a one-field box, and the box's only constructor, `Set.ofPred`, puts a predicate in. The box holds the question, never the answers.

:::figure I3201 caption="What you're looking at: the predicate Even sends each number to a statement; Set.ofPred boxes the predicate, not the numbers; membership at 6 opens the box and gives the statement Even 6." misread="the box stores the elements"

Set-builder notation `{x | p x}`, read "the set of x such that p x", writes `Set.ofPred (fun x => p x)` for you. The symbol `∈`, read "is in" and typed `\in`, takes the predicate back out. Its negation `x ∉ s`, read "x is not in s" and typed `\notin`, means `¬(x ∈ s)`, and Lean prints it that way. Mathlib states membership as a rewriting rule:

```lean
/-- info: @Set.mem_ofPred_eq : ∀ {α : Type u_1} {x : α} {p : α → Prop}, (x ∈ {y | p y}) = p x -/
#guard_msgs in
#check @Set.mem_ofPred_eq
```

Read it: "`x` is in the set of `y` such that `p y`" is the statement `p x`. So `10 ∈ {n : ℕ | Even n}` is `Even 10`, and `Even` is defined as an `∃`:

```lean
/--
info: def Even.{u_2} : {α : Type u_2} → [Add α] → α → Prop :=
fun {α} [Add α] a => ∃ r, a = r + r
-/
#guard_msgs in
#print Even
```

`Even a` means "there is an `r` with `a = r + r`". (`[Add α]` says the type must have an addition; ignore `.{u_2}`.) A proof of an `∃` is a pair, a witness and a proof about it ({{lesson 06-04}}), so membership is proved with no tactic at all:

```lean
/-- `10` is in the set of even numbers. The proof is a witness and a computation. -/
theorem ten_mem_evens : (10 : ℕ) ∈ {n : ℕ | Even n} := ⟨5, rfl⟩
```

Lean unfolds the membership to `Even 10`, then to `∃ r, 10 = r + r`, and checks the pair against that.

Older Mathlib defined `Set α` as `α → Prop` itself and wrote `setOf`; web pages and assistants still do, and `CONCEPTS.md` shows the warnings Lean gives for those names.

Sources for this section: `demos/SetIsABox.lean`; `demos/SetNotAFunction.lean` shows that Lean keeps the box, refusing a set where a function `ℕ → Prop` is expected.

:::from-code
A `Set α` is close to `isMember : α → Bool`, with two differences: it returns a proposition, which you prove, not a Boolean, which code computes; and there is no collection behind it to loop over. A `HashSet` stores elements, a `Set` stores only the question; {{lesson 32-05}} shows what `#eval` can still ask it.
:::

### A type is not a set

On paper you may write "for every n ∈ ℕ, n + 0 = n". Written that way in Lean, the statement does not elaborate:

:::read-the-error 32-sets-and-functions/demos/ForAllInNat
- Lean reports the error on line {{fact 32-sets-and-functions/demos/ForAllInNat first_error_line}}, in the statement, not the proof: the proof never starts.
- "failed to synthesize instance of type class" means Lean found no way to read a piece of notation. It looked for `Membership` with a `?m` placeholder (a type not yet worked out) on the left and `Type` on the right: a way to read `∈` with a type on its right.
- The cause: on paper, "n ∈ ℕ" is membership in the set ℕ. In Lean, `ℕ` is a type, and "n has type ℕ" is written with a colon.
- The fix: `∀ n : ℕ, n + 0 = n`.
:::

With a set on its right, `∈` in a binder works. For `s : Set ℕ`, `∀ n ∈ s, n + 0 = n` elaborates, and it is the bounded `∀` of {{lesson 06-01}}: a `∀` over the type, with membership as a hypothesis. With the short form turned off, Lean prints the long one:

```lean
/-- info: ∀ (n : ℕ), n ∈ s → n + 0 = n : Prop -/
#guard_msgs in
set_option pp.mathlib.binderPredicates false in
#check ∀ n ∈ s, n + 0 = n
```

Keep the forms apart:

| You write | What it is | Who settles it |
|---|---|---|
| `n : ℕ` | a typing: `n` is a natural number | Lean checks it; it is not a proposition |
| `n ∈ s` | a proposition about `n` | you prove it |
| `s : Set ℕ` | `s` is a set of natural numbers | Lean checks it |
| `∀ n ∈ s, P n` | `∀ n : ℕ, n ∈ s → P n` | you prove it |

In chapter 30, `variable {G : Type*}` was read "let G be a set". That reading is about roles: a type plays the part of the carrier set on paper, the collection every element is drawn from. Lean still keeps the two apart, because a typing is checked by Lean and a membership is proved.

So `Set ℕ` and `Set ℝ` are different types, and Lean never treats a set of naturals as a set of reals by itself: `s : Set ℕ` written where a `Set ℝ` is expected is a type mismatch. {{lesson 32-03}} moves a set across with an image.

What if you write a set where a type is expected? Lean turns the set into the type of its elements. `EvenNumber` is defined with the set of even numbers as its type, and Lean prints it with an arrow:

```lean
/--
info: def SetNotAFunction.EvenNumber : Type :=
↑{n | Even n}
-/
#guard_msgs in
#print EvenNumber
```

The arrow `↑` marks a conversion that Lean inserted for you. On a set, as here, it means the **subtype**: the type of the elements of `s`. On a value of a subtype, it means the underlying number, as with chapter 31's casts. The subtype's values are not numbers: each one is a number together with a proof that it is even. You build one as a pair, and read its parts with `.1` and `.2`:

```lean
/-- Six, as a value of `EvenNumber`: the number 6 together with a proof that it is even. -/
def six : EvenNumber := ⟨6, ⟨3, rfl⟩⟩

/-- info: ↑six : ℕ -/
#guard_msgs in
#check six.1

/-- info: six.property : ↑six ∈ {n | Even n} -/
#guard_msgs in
#check six.2
```

`six.1` is the number, printed `↑six`; `six.2`, which Lean names `six.property`, is the proof that the number is in the set. Chapter 40 builds on subtypes, and the AI item `32-ai1` shows how one changes what a statement says.

Sources for this section: `demos/ForAllInNat.lean`, `demos/BoundedBinders.lean`, `demos/CastImage.lean` and `demos/SetNotAFunction.lean`.

:::figure I33b caption="What you're looking at: the type ℕ, the set {n | Even n} of some of its values, and the subtype those values form, whose values are pairs; only ℕ and the subtype are types." misread="a set is a smaller type"

:::from-math
`Set α` plays the role of a characteristic function, or of comprehension restricted to one type. Russell's set `{x | x ∉ x}` cannot start: with `x : α`, the condition `x ∈ x` needs something of type `Set α` on the right of `∈`. Every set is a set of elements of one type, so "a set that is a member of itself" cannot even be stated.
:::

### Subsets: an arrow under a for-all

`s ⊆ t` is read "s is a subset of t" and typed `\subseteq`; `⊂` (`\ssub`) is strict subset. Mathlib defines `⊆`:

```lean
/--
info: protected def Set.Subset.{u} : {α : Type u} → Set α → Set α → Prop :=
fun {α} s₁ s₂ => ∀ ⦃a : α⦄, a ∈ s₁ → a ∈ s₂
-/
#guard_msgs in
#print Set.Subset
```

Read it as "for any `a`, if `a` is in `s₁` then `a` is in `s₂`". The double braces make `a` an argument Lean fills in when you apply the fact; for proving, they change nothing. So the first move on a subset goal is `intro x hx`: take an arbitrary element and the fact that it is in `s`. That move is SAFE: it keeps any provable goal provable.

:::two-handed code name="the senior accounts"
An account record has an id and an age. The seniors (65 or older) are among the adults (18 or older):

```lean
/-- An account record: a numeric id and an age in years. -/
structure Account where
  id : ℕ
  age : ℕ

/-- The seniors (65 or older) inside the adults (18 or older). What does `ha` say after the first
line? -/
theorem seniors_sub_adults : {a : Account | 65 ≤ a.age} ⊆ {a | 18 ≤ a.age} := by
  intro a ha -- @at a1 -- @safe
  have h : 65 ≤ a.age := ha -- @at a2
  change 18 ≤ a.age -- @at a3
  omega -- @at a4
```

`ha : a ∈ {a | 65 ≤ a.age}` *is* `65 ≤ a.age`, by definition, so `have h : 65 ≤ a.age := ha` is accepted as it stands: Lean unfolds the membership to compare the two. `change 18 ≤ a.age` ({{lesson 07-01}}) restates the goal in the same way. Then `omega` sees two inequalities.
:::

:::two-handed math name="the multiples of four"
Every multiple of four is a multiple of two. `4 ∣ n`, read "4 divides n", means `n = 4 * c` for some `c` ({{lesson 06-04}}).

```lean
/-- Every multiple of four is a multiple of two. -/
theorem four_sub_two : {n : ℕ | 4 ∣ n} ⊆ {n | 2 ∣ n} := by
  intro n hn -- @at m1 -- @safe
  exact Nat.dvd_trans ⟨2, rfl⟩ hn -- @at m2
```

`hn` is `4 ∣ n` and the goal is `2 ∣ n`, both by definition. {{name Nat.dvd_trans}} chains `2 ∣ 4` and `4 ∣ n` into `2 ∣ n`; `⟨2, rfl⟩` proves `2 ∣ 4`, since `4 = 2 * 2` computes. `exact` unfolds both memberships while it checks, so no line restates them.
:::

In both, the first move leaves memberships in the context and in the goal. The senior accounts, after `intro a ha`:

:::state 32-sets-and-functions/examples/SeniorAccounts@a1 after

`omega` reads only the arithmetic it can see. In the senior accounts without the `have` and `change` lines, it finds nothing to work with:

```lean
/--
error: omega could not prove the goal:
No usable constraints found. You may need to unfold definitions so `omega` can see linear arithmetic facts about `Nat` and `Int`, which may also involve multiplication, division, and modular remainder by constants.
-/
#guard_msgs in
example : {a : Account | 65 ≤ a.age} ⊆ {a | 18 ≤ a.age} := by
  intro a ha
  omega
```

**One rule for when Lean sees through a membership.** Checking a term against a type unfolds definitions as far as needed, and so does taking a hypothesis apart: `exact`, `have h : … := …`, `⟨…⟩` and the patterns of `rintro` and `obtain` all read `x ∈ {y | p y}` as `p x`. Tactics that search the written form do not: `omega` and `linarith` look for arithmetic, `tauto` for connectives, `rw` for the left side of an equation. Before those, restate the goal or hypothesis with `change` or `simp only [the membership lemmas]`.

### Equal sets: extensionality

Two sets are equal when they have the same members. Mathlib's rule:

```lean
/-- info: Set.ext.{u} {α : Type u} {a b : Set α} (h : ∀ (x : α), x ∈ a ↔ x ∈ b) : a = b -/
#guard_msgs in
#check Set.ext
```

To prove `a = b`, prove `x ∈ a ↔ x ∈ b` for every `x`. The tactic {{tactic ext}} applies this rule: `ext x` turns the goal `A = B` into `x ∈ A ↔ x ∈ B` for a new `x`, as `funext x` did for functions.

:::fold Write something before opening: the even numbers by remainder and by Even have the same members. Why might rfl still fail to prove the two sets equal?
`rfl` only computes. `{n | n % 2 = 0}` and `{n | Even n}` are built from different predicates, and no amount of unfolding turns one into the other. That they agree on every number is a theorem, not a computation:

```lean
/--
error: Tactic `rfl` failed: The left-hand side
  {n | n % 2 = 0}
is not definitionally equal to the right-hand side
  {n | Even n}

⊢ {n | n % 2 = 0} = {n | Even n}
-/
#guard_msgs in
example : {n : ℕ | n % 2 = 0} = {n | Even n} := by
  rfl
```
:::

So "same members, same set" needs a proof of its own. Mathlib proves `Set.ext` from two axioms:

```lean
/-- info: 'Set.ext' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms Set.ext
```

Propositions are values of type `Prop`, so two of them can be equal, as two numbers can. `propext` says that two propositions that imply each other are equal. Function extensionality, `funext` ({{lesson 07-04}}), is not an axiom in Lean: it is a theorem proved from `Quot.sound`, an axiom about quotient types that {{lesson 32-05}} meets again. Both axioms are standard ({{lesson 12-05}}).

Now the lab's proof, step by step. After `ext n` you saw the goal of commit b. Then `rw [Set.mem_ofPred_eq, Set.mem_ofPred_eq]` takes both predicates out of their boxes, one rewrite per side:

:::state 32-sets-and-functions/examples/EvensTwoWays@s2 after

A library fact, `Nat.even_iff`, links the two predicates:

```lean
/-- info: @Nat.even_iff : ∀ {n : ℕ}, Even n ↔ n % 2 = 0 -/
#guard_msgs in
#check @Nat.even_iff
```

`rw [Nat.even_iff]` turns `Even n` into `n % 2 = 0`. Both sides are then the same statement, `rw` closes such a goal itself ({{lesson 07-02}}), and the proof is complete.

The odd numbers work the same way. `Odd` is also an `∃`, and `Nat.odd_iff` is the matching library fact:

```lean
/--
info: def Odd.{u_2} : {α : Type u_2} → [Semiring α] → α → Prop :=
fun {α} [Semiring α] a => ∃ k, a = 2 * k + 1
-/
#guard_msgs in
#print Odd
```

```lean
/-- info: @Nat.odd_iff : ∀ {n : ℕ}, Odd n ↔ n % 2 = 1 -/
#guard_msgs in
#check @Nat.odd_iff
```

An `↔` can be turned around with `Iff.symm`. After `ext n`, the goal of `evens_two_ways` is `Nat.even_iff` turned around, with each side read as a membership, so one more line finishes it:

```lean
/-- info: Iff.symm {a b : Prop} (h : a ↔ b) : b ↔ a -/
#guard_msgs in
#check Iff.symm

/-- The even numbers by remainder and by `Even`, in two lines. -/
theorem evens_by_symm : {n : ℕ | n % 2 = 0} = {n | Even n} := by
  ext n -- @at e1
  exact Nat.even_iff.symm -- @at e2
```

`Nat.even_iff.symm` is `Iff.symm Nat.even_iff`, written with a dot.

Sources for this section: `demos/SetIsABox.lean` (`Set.ext` and the axioms of `Set.ext` and `funext`), `demos/EvensNotRfl.lean` and `demos/OddAndIff.lean`.

:::paper
The multiples of four, as you would write it. Let n be a multiple of 4, so n = 4k for some natural number k. Then n = 2(2k), so 2 divides n. Since n was arbitrary, every multiple of 4 is a multiple of 2: the set of multiples of 4 is a subset of the set of multiples of 2.
:::

:::not-proved
`evens_two_ways` rests on Mathlib's definition of `Even` and on the library fact `Nat.even_iff`, both checked by the kernel when Mathlib was built. Its axioms are {{fact 32-sets-and-functions/examples/EvensTwoWays axioms}}: `Set.ext` brings the ones on its own card, and `Nat.even_iff` brings the rest. The theorem says which numbers are in the set. It does not list the even numbers, count them, or give a program that finds them.
:::

## IN YOUR EDITOR

Open `math/chapters/32-sets-and-functions/examples/EvensTwoWays.lean` and put the cursor at the end of the `ext n` line (line {{fact 32-sets-and-functions/examples/EvensTwoWays#s1 line}}). The Infoview shows:

:::state 32-sets-and-functions/examples/EvensTwoWays@s1 after

Move the cursor to the end of the next line and watch both memberships turn into predicates. Then check this lesson's exercises from the repository root:

```sh
./prove check 32-01
```

To check the worked file on its own, run `./prove check math/chapters/32-sets-and-functions/examples/EvensTwoWays.lean`. You should see:

:::expected 32-sets-and-functions/examples/EvensTwoWays

## PRACTICE

**Warm-up** (`32-01-ex1`): adapt the multiples of four to the multiples of six, then prove that 14 is even by giving its witness.

**Core** (`32-01-ex2`): the odd numbers two ways, `{n : ℕ | n % 2 = 1} = {n | Odd n}`, and one inclusion between an even set and an odd set. Both proofs are blank.

**Read the proof state** (`32-01-st`, off the clock): a teammate's `below`, whose braces reuse the parameter's name. Read its states, say which numbers are in it, then prove the statement for a `below` that names its element `m`.

:::exercises

## EXPLAIN IT

Open `math/chapters/32-sets-and-functions/NOTES.md` (run `./prove notes 32` first if it does not exist yet) and answer the three prompts under 32-01, about the Core exercise (`32-01-ex2`).

Compare your answers with "32-01 check your explanation" in `math/chapters/32-sets-and-functions/HINTS.md`.

## CARDS

```card
id: 32-01-a
q: What is a `Set α` on the course's Mathlib pin, and how do you get its predicate back?
a: A one-field structure wrapping a predicate `α → Prop` (`Set.ofPred`); `x ∈ s` applies it, and `x ∈ {y | p y}` is `p x` (`Set.mem_ofPred_eq`).
```

```card
id: 32-01-b
q: Why does `∀ n ∈ ℕ, n + 0 = n` not elaborate, and what do you write instead?
a: `ℕ` is a type, and `∈` needs a set on its right; write `∀ n : ℕ, n + 0 = n`. With a set `s`, `∀ n ∈ s, P n` is fine: it means `∀ n, n ∈ s → P n`.
```
