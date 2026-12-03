---
id: 32-05
title: "`Finset` versus `Set`, relations and quotients"
minutes: 44
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [Setoid, Quotient, Quotient.mk, Quotient.sound, Quotient.exact, Quotient.lift, Quotient.ind, Equivalence, Equivalence.refl, Equivalence.symm, Equivalence.trans, ≈, "⟦a⟧"]
requires: []
lens: both
lab: proof-theater
lab_model: 32-sets-and-functions/demos/QuotientParts
figures: [I103, I3204]
recall: [32-04-a, 32-01-a, 05-04-a]
skills: [intent, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `noncomputable` marks ({{lesson 32-04}}), what a set is in Lean ({{lesson 32-01}}), and how to use an "if and only if" ({{lesson 05-04}}). The first matters at once: today a set refuses to be counted, for the same reason a function built by choice refuses to run.

## COMMIT

Braces with commas list the elements of a set: `({1, 2, 3} : Set ℕ)` is the set of natural numbers that holds 1, 2 and 3. `#eval` runs code and prints the result.

```commit
id: a
kind: choice
prompt: Which question can `#eval` answer about `({1, 2, 3} : Set ℕ)`?
choice: w | How many elements it has. | misc=M56
choice: x | Whether `2` is in it. | correct
choice: y | None: a set is a predicate, so nothing about it can run. | misc=sets-never-compute
choice: z | What its elements are, printed in order. | misc=set-is-a-list
feedback: w | On paper this is a finite set, and a finite set has a size. But Mathlib's `Set` is not the textbook finite set. Counting needs the elements stored somewhere, so that a program can walk through them, and a `Set ℕ` stores a test, "is `n` in?", and a test cannot be walked through: a program would have to try every natural number. Mathlib can count a set inside a proof, but not by running code.
feedback: y | A predicate can run when Lean has an algorithm that decides it. "Is 2 equal to 1, 2 or 3?" is such a question: equality of natural numbers can be checked, and so can "or".
feedback: z | Printing needs the elements as data. Lean builds `{1, 2, 3}` by adding one element at a time to a predicate, so what it holds is the test "`n` is 1, or 2, or 3", and no printer can turn a test back into a list.
```

The numbers modulo 5 come next; first, the pieces. Two natural numbers are related when they leave the same remainder on division by 5: `sameRem 5 a b` says `a % 5 = b % 5`, so 2 and 7 are related. The course packages that relation together with a proof that it behaves like equality (REASON says how) and calls the package a **setoid**, `modSetoid 5`.

The **class** of a number is the set of all numbers related to it; 2 and 7 have the same class. `Quotient.mk (modSetoid 5) 2`, which Lean prints `⟦2⟧`, read "the class of 2" and typed `\[[` and `\]]`, is a value that stands for that class. `≈`, read "is related to" and typed `\approx`, is the setoid's relation: `2 ≈ 7` means `sameRem 5 2 7`.

```commit
id: b
kind: choice
prompt: `Quotient.sound` has type `a ≈ b → ⟦a⟧ = ⟦b⟧`. In the numbers modulo 5, you type `apply Quotient.sound` on the goal `⟦2⟧ = ⟦7⟧`. What is the goal after it?
choice: x | `2 = 7` | misc=quotient-sound-gives-equality
choice: y | `2 % 5 = 7 % 5` | misc=notation-unfolds-itself
choice: z | `2 ≈ 7` | correct
feedback: x | That goal could never be proved: 2 and 7 are different numbers. `Quotient.sound` asks for less than equality. It asks only that 2 and 7 be related, and the classes of two different numbers can be equal. That is what a quotient is for.
feedback: y | That is what `2 ≈ 7` means here, and Lean accepts either as the same statement. But `apply` writes the new goal exactly as the type of `Quotient.sound` states its premise: `a ≈ b`, with 2 and 7 put in. The form matters to the next tactic, as REASON shows.
feedback: z | Right. `apply` matches `⟦a⟧ = ⟦b⟧` with the goal, so `a` is 2 and `b` is 7, and the new goal is the premise with those put in, in the setoid's notation.
```

## LAB

:::lab proof-theater model=32-sets-and-functions/demos/QuotientParts caption="What you're looking at: two proofs about the numbers modulo 5, one tactic at a time: the class of 2 equals the class of 7, and the class of 2 differs from the class of 3."
Step through `two_eq_seven` first, and say what the goal will be before each step. Then step through `two_ne_three` and find the line where an equation of classes turns back into a fact about remainders.
:::

:::reveal a
Whether `2` is in it. Lean prints `true` for the membership, refuses to print the set, and refuses to count it:

```lean
/-- info: true -/
#guard_msgs in
#eval (2 : ℕ) ∈ ({1, 2, 3} : Set ℕ)
```

```lean
/--
error: Could not synthesize a `ToExpr`, `Repr`, or `ToString` instance for type
  Set ℕ
-/
#guard_msgs in
#eval ({1, 2, 3} : Set ℕ)
```

```lean
/--
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'Set.ncard', which is 'noncomputable'
-/
#guard_msgs in
#eval ({3, 1, 2, 1} : Set ℕ).ncard
```

The last message is the one from {{lesson 32-04}}. `#eval` first compiles the expression as a small hidden definition, which is the definition the message means; marking anything `noncomputable` cannot help, because `Set.ncard`, Mathlib's count of a set, is `noncomputable` and there is no code to run. Lean can reason about its value in a proof.
:::

:::reveal b
`2 ≈ 7`: after `apply Quotient.sound`, the goal is {{goals 32-sets-and-functions/demos/QuotientParts@q1}}. `apply` matched `⟦a⟧ = ⟦b⟧` with the goal, so `a` stands for `2` and `b` for `7`, and the new goal is the premise `a ≈ b` with those filled in. In the lab, the next line restated the goal as `2 % 5 = 7 % 5` before `decide`; REASON shows what happens without it.
:::

## REASON

### What a program can ask a set

If you picked "how many elements" or "what its elements are", you read a set as a list. A `Set ℕ` holds a test, a predicate in a box ({{lesson 32-01}}). Membership applies the test to one number, and when Lean has an algorithm for the test, as for "is 2 equal to 1, 2 or 3?", `#eval` can run it. Printing and counting need the elements themselves. If you picked "none", you were right that a predicate is not data, and wrong that nothing runs: a program can ask a set "is this element in?".

Sources for this section: `demos/SetCannotCount.lean` and `demos/FinsetPreview.lean`.

:::misconception M56 src=math/chapters/32-sets-and-functions/demos/SetCannotCount.lean
The textbook "finite set" is one idea. Mathlib has several, each built for a different job: a `Set` together with a proof that it is finite, a `Finset`, which stores its elements, and `Fintype`, a type with finitely many values. Lemmas called bridge lemmas move a fact from one to another. Chapter 34 picks the one that computes, `Finset`.
:::

:::preview a Finset stores its elements
Read, do not write yet: chapter 34 introduces `Finset`. The same numbers as a `Finset` can be counted, by running code and by `decide` in a proof; the repeated 1 is stored once.

```lean
/-- info: 3 -/
#guard_msgs in
#eval ({3, 1, 2, 1} : Finset ℕ).card

/-- info: true -/
#guard_msgs in
#eval (2 : ℕ) ∈ ({1, 2, 3} : Finset ℕ)

/-- The count, proved by evaluation in the kernel. -/
theorem card_three : ({3, 1, 2, 1} : Finset ℕ).card = 3 := by
  decide
```

The bridge between the two: `↑s` turns a `Finset` into the `Set` of its elements, and `Set.Finite s` says that a set has finitely many; {{lesson 34-01}} uses both.

```lean
/-- info: ↑{1, 2, 3} : Set ℕ -/
#guard_msgs in
#check (({1, 2, 3} : Finset ℕ) : Set ℕ)

/-- info: Set.Finite.{u} {α : Type u} (s : Set α) : Prop -/
#guard_msgs in
#check Set.Finite
```
:::

The rest of this lesson builds sets of a new kind, classes, and a type whose values are classes.

### Relations that behave like equality

:::familiar math
A **relation** on a type `α` is a function `r : α → α → Prop`: give it two elements, and it returns a proposition, `r a b`, read "a is related to b". Equality is one relation. Many relations behave like it in three ways, and a relation with all three is an **equivalence relation**:

- **reflexive**: every element is related to itself;
- **symmetric**: if `a` is related to `b`, then `b` is related to `a`;
- **transitive**: if `a` is related to `b` and `b` to `c`, then `a` is related to `c`.
:::

In Lean, `Equivalence r` is a structure with three fields, one per property. Given `h : Equivalence r` and elements `x`, `y`, `z`, the fields read:

```lean
/-- info: h.refl x : r x x -/
#guard_msgs in
#check h.refl x

/-- info: h.symm : r x y → r y x -/
#guard_msgs in
#check (h.symm : r x y → r y x)

/-- info: h.trans : r x y → r y z → r x z -/
#guard_msgs in
#check (h.trans : r x y → r y z → r x z)
```

Here are two equivalences of the same shape, one from a log service and one from arithmetic.

:::two-handed code name="the minute buckets"
A log service stores timestamps in seconds and groups them by minute. Two timestamps fall in the same minute when integer division by 60 gives the same answer: 61 and 119 do, 59 and 60 do not.

```lean
/-- Two timestamps, in seconds, fall in the same minute when integer division by 60 agrees. -/
def sameMinute (a b : ℕ) : Prop := a / 60 = b / 60

/-- Falling in the same minute is reflexive, symmetric and transitive. Which field needs the
hypotheses, and which needs none? -/
theorem sameMinute_equiv : Equivalence sameMinute := by
  constructor -- @at m1 -- @safe
  · intro a -- @at m2 -- @safe
    rfl -- @at m3
  · intro a b h -- @at m4 -- @safe
    exact h.symm -- @at m5
  · intro a b c h₁ h₂ -- @at m6 -- @safe
    unfold sameMinute at * -- @at m7
    rw [h₁] -- @at m8
    exact h₂ -- @at m9
```

`constructor` opens one goal per field. Reflexive is `rfl`. Symmetric is `h.symm`: `sameMinute a b` is an equation by definition, and the equation's `symm` flips it. Transitive needs the definition in plain view: `unfold sameMinute at *`, then `rw [h₁]` leaves exactly `h₂`.
:::

:::two-handed math name="the remainders"
Two natural numbers are related when they leave the same remainder on division by `n`. For `n = 5`: 2 and 7 are related, 2 and 3 are not.

```lean
/-- Two naturals are related when they leave the same remainder on division by `n`. -/
def sameRem (n a b : ℕ) : Prop := a % n = b % n

/-- Having the same remainder is reflexive, symmetric and transitive. -/
theorem sameRem_equiv (n : ℕ) : Equivalence (sameRem n) :=
  ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩
```

The proof is one anonymous constructor, `⟨…, …, …⟩`, holding the three fields in order. Each field is a fact about equations: `rfl`, then `symm` to flip one, then `trans` to chain two.
:::

In the minute buckets, here is the transitive field after `unfold`, with both hypotheses and the goal as plain equations:

:::state 32-sets-and-functions/examples/MinuteBuckets@m7 after

Both relations say "same output of a function", `a / 60` or `a % n`. Every function `f` gives such a relation, "`f a = f b`", always an equivalence, and the elements related to `a` form the preimage `f ⁻¹' {f a}` ({{lesson 32-03}}). Not every "close enough" relation is one: "within one second" fails one of the three fields, and the read-the-state item 32-05-st asks which.

### Setoid and Quotient

A relation and its proof of being an equivalence travel together as a {{name Setoid}}:

```lean
/--
info: class Setoid.{u} (α : Sort u) : Sort (max 1 u)
number of parameters: 1
fields:
  Setoid.r : α → α → Prop
  Setoid.iseqv : Equivalence ⇑self
constructor:
  Setoid.mk.{u} {α : Sort u} (r : α → α → Prop) (iseqv : Equivalence r) : Setoid α
-/
#guard_msgs in
#print Setoid
```

Read the fields: `r` is the relation, and `iseqv` is the proof that it is an equivalence; `⇑self` marks the setoid itself used as the function `r`. Ignore `Sort u` and the levels until chapter 41. The word `class` here means a **type class**, a structure Lean can find by itself from the type, and has nothing to do with the class of an element. This course always passes a setoid by name, so read it as a structure: `modSetoid n` is `⟨sameRem n, sameRem_equiv n⟩`, the remainders relation with its proof.

Why build a new type at all? For remainders you could pick one number per class, 0 to 4, and the classes of "same value under `f`" are named by `f a`. A quotient lets proofs and functions ignore which representative was picked, even when such a normal form exists, and `Quotient.lift` (below) turns "does not depend on the representative" into an obligation Lean checks. Some classes have no pick a program can compute: sequences of natural numbers up to agreeing from some index on, or unordered pairs from a type with no order to sort by. For a setoid `s` on a type `α`, `Quotient s` is a **new type** whose values stand for whole classes. It is not a subset of `α`: no element is picked to stand for its class.

:::figure I103 caption="What you're looking at: the natural numbers split into five blocks by their remainder on division by 5, and the quotient type, with one new value for each whole block; 2 and 7 go to the same value." misread="a quotient is a subset"

`⟦a⟧` is a value of the type `Quotient s`, and `{x | x ≈ a}` is a value of the type `Set α`. They are different things, and they match exactly: two classes are equal when the two sets are.

```lean
/-- info: ClassAsSet.class_eq_iff {α : Type} [s : Setoid α] (a b : α) : ⟦a⟧ = ⟦b⟧ ↔ {x | x ≈ a} = {x | x ≈ b} -/
#guard_msgs in
#check class_eq_iff
```

Three names connect elements and classes. `Quotient.mk` sends an element to its class; `Quotient.sound` turns "related" into "same class", and {{name Quotient.exact}} goes back:

```lean
/-- info: @Quotient.mk : {α : Sort u_1} → (s : Setoid α) → α → Quotient s -/
#guard_msgs in
#check @Quotient.mk

/-- info: @Quotient.sound : ∀ {α : Sort u_1} {s : Setoid α} {a b : α}, a ≈ b → ⟦a⟧ = ⟦b⟧ -/
#guard_msgs in
#check @Quotient.sound

/-- info: @Quotient.exact : ∀ {α : Sort u_1} {s : Setoid α} {a b : α}, ⟦a⟧ = ⟦b⟧ → a ≈ b -/
#guard_msgs in
#check @Quotient.exact
```

You write `Quotient.mk (modSetoid 5) 12`, and Lean prints the class with the brackets:

```lean
/-- info: ⟦12⟧ : Quotient (modSetoid 5) -/
#guard_msgs in
#check Quotient.mk (modSetoid 5) 12
```

If you picked `2 = 7` in commit b, you expected `Quotient.sound` to ask for equality. It asks only that the elements be related. That is how two different numbers get equal classes:

```lean
/-- In the numbers modulo 5, the class of 2 is the class of 7. -/
theorem two_eq_seven : Quotient.mk (modSetoid 5) 2 = Quotient.mk (modSetoid 5) 7 := by
  apply Quotient.sound -- @at q1 -- @safe
  change 2 % 5 = 7 % 5 -- @at q2 -- @safe
  decide -- @at q3 -- @safe
```

`apply Quotient.sound` is SAFE on a goal `⟦a⟧ = ⟦b⟧`: the new goal `a ≈ b` is provable exactly when the old one was, because `Quotient.exact` takes the equation of classes back to the relation. After it the goal is `2 ≈ 7`. If you picked `2 % 5 = 7 % 5`, you were right about the meaning, and the next line matters. A teammate tried `decide` on `2 ≈ 7` directly:

:::read-the-error 32-sets-and-functions/demos/QuotientDecide
- Lean underlines `decide`, on line {{fact 32-sets-and-functions/demos/QuotientDecide first_error_line}}: the tactic failed, not `apply`.
- "failed to synthesize `Decidable (2 ≈ 7)`": `decide` needs an algorithm, a `Decidable` instance, for exactly the statement it sees. It looks one up by the form of the goal, and `≈` hides the remainder equation underneath.
- The cause is the goal `apply` left: correct, but in the notation of the setoid.
- The fix restates the goal first: `change 2 % 5 = 7 % 5` ({{lesson 07-01}}), which Lean accepts because both forms mean the same. Then `decide` finds the algorithm for an equation of numbers (the `change` line of `two_eq_seven`).
:::

:::state 32-sets-and-functions/demos/QuotientParts@q2 after

The way back runs through `Quotient.exact`. To show that the class of 2 is not the class of 3, assume the classes are equal and get the remainders back:

```lean
/-- In the numbers modulo 5, the class of 2 is not the class of 3. -/
theorem two_ne_three : Quotient.mk (modSetoid 5) 2 ≠ Quotient.mk (modSetoid 5) 3 := by
  intro h -- @at r1 -- @safe
  have h' : 2 % 5 = 3 % 5 := Quotient.exact h -- @at r2 -- @safe
  revert h' -- @at r3 -- @safe
  decide -- @at r4 -- @safe
```

`Quotient.exact h` proves `2 ≈ 3`, and `have h' : 2 % 5 = 3 % 5` states the form it wants; Lean accepts it, because the two mean the same. `decide` reads only the goal, so the fact must be moved into it: `revert h'` turns the goal into `2 % 5 = 3 % 5 → False`, and `decide` evaluates that.

A function **out of** a quotient must not depend on which element you picked from a class. `Quotient.lift` takes a function `f` on elements and a proof `h` that related elements give equal answers:

```lean
section
variable {α β : Type} (s : Setoid α) (f : α → β) (h : ∀ a b, a ≈ b → f a = f b)

/-- info: Quotient.lift f h : Quotient s → β -/
#guard_msgs in
#check (Quotient.lift f h : Quotient s → β)

end
```

:::fold Write something before opening: why does Quotient.lift ask for h? Try f n = n / 5 on the class of 2.
The class of 2 is also the class of 7 and of 12. A function on classes gets only the class, never the number you named it by. With `f n = n / 5`, the numbers 2, 7 and 12 give 0, 1 and 2: the class does not say which answer to give, so no function on classes matches `f`. `h` is the promise that this cannot happen, and for `n / 5` it is false, so `Quotient.lift` cannot be applied.
:::

:::figure I3204 caption="What you're looking at: one block of the numbers modulo 5; the remainder gives one answer on the whole block and lifts, while n / 5 gives three answers and has no lift." misread="any function on the numbers works on the classes"

The remainder on division by 5 passes: `a ≈ b` means `a % 5 = b % 5`, so the obligation is the hypothesis itself, `fun _ _ h => h`. The remainder can be read off a class:

```lean
/-- The remainder modulo 5, read off a class: it does not depend on which element you picked. -/
def rem5 : Quotient (modSetoid 5) → ℕ :=
  Quotient.lift (fun a => a % 5) (fun _ _ h => h)

/-- info: 2 -/
#guard_msgs in
#eval rem5 (Quotient.mk (modSetoid 5) 12)
```

To prove something about **every** class, {{name Quotient.ind}} says it is enough to prove it for the class of every element: `Quotient.mk` is onto.

```lean
/-- info: Quotient.ind : (∀ (a : α), p (Quotient.mk s a)) → ∀ (q : Quotient s), p q -/
#guard_msgs in
#check (Quotient.ind : (∀ a, p (Quotient.mk s a)) → ∀ q, p q)
```

`induction q using Quotient.ind` applies it to the class `q` (`using` names the rule, as in {{lesson 08-05}}). After it, `q` is the class of an element Lean names `a✝`, shown in the long form `Quotient.mk (modSetoid 5) a✝`; `case a` on the first line is only the goal's name:

:::state 32-sets-and-functions/demos/QuotientInd@i1 after

Sources for this section: `demos/QuotientParts.lean`, `demos/ClassAsSet.lean`, `demos/QuotientDecide.lean` and `demos/QuotientInd.lean`.

### Which axiom each step used

The equation of classes rests on one axiom, `Quot.sound`, an axiom of Lean's quotient types: related elements have equal classes. `Quot.sound` appeared first inside {{name Set.ext}} ({{lesson 32-01}}); quotients bring no new axiom, only the place where it lives. Here is one small theorem per kind of step the chapter took, each of which only applies the library result named beside it:

| Step | Where | Library result | Axioms |
|---|---|---|---|
| two sets equal, by extensionality | {{lesson 32-01}} | `Set.ext` | {{fact 32-sets-and-functions/demos/StepExt axioms}} |
| Cantor's theorem | {{lesson 32-03}} | `Function.cantor_surjective` | {{fact 32-sets-and-functions/demos/StepCantor axioms}} |
| a right inverse, by choice | {{lesson 32-04}} | `Function.Surjective.hasRightInverse` | {{fact 32-sets-and-functions/demos/StepChoice axioms}} |
| two classes equal | this lesson | `Quotient.sound` | {{fact 32-sets-and-functions/demos/StepQuot axioms}} |

Sources for this section: `demos/StepExt.lean`, `demos/StepCantor.lean`, `demos/StepChoice.lean`, `demos/StepQuot.lean`; `demos/AxiomDoors.lean` pins `#print axioms` of the four library results.

:::paper
Let ≈ be an equivalence relation on a set A, and write [a] for the class of a, the set of x with x ≈ a. The classes partition A. Every element lies in a class: a ≈ a by reflexivity, so a is in [a]. Two classes that share an element are equal: suppose c is in [a] and in [b], so c ≈ a and c ≈ b. Take x in [a]. Then x ≈ a, a ≈ c by symmetry, and c ≈ b, so x ≈ b by transitivity, twice: x is in [b]. So [a] ⊆ [b], and the same argument with a and b swapped gives [b] ⊆ [a]. Hence any two classes are equal or share no element.
:::

:::not-proved
The theorems here are about `Quotient (modSetoid 5)`, this lesson's own numbers modulo 5. That this type behaves like Mathlib's integers modulo 5, with addition and multiplication, is not proved here; chapter 33 meets that type. An equation of classes rests on `Quot.sound`, an axiom of Lean's quotient types, as the pin for `Quotient.sound` shows. Nothing here makes equality of classes decidable for a program: `decide` worked on remainders, never on classes.
:::

:::from-code
A quotient is like normalising keys before comparing them, as when e-mail addresses are lower-cased, except that no normal form is chosen: the value is the whole group of spellings. `Quotient.lift` is the rule that every function out of the quotient gives the same answer for equivalent keys, as a hash function must agree with equality. A function that breaks the rule cannot be lifted, because its proof obligation `h` is false.
:::

:::from-math
In ZF set theory a quotient is the set of equivalence classes. Lean does not build it that way: `Quot` is a primitive type former, and `Quot.sound` is the axiom that related elements have equal classes ("Axioms and Computation" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/)). `Quotient` wraps `Quot` for a setoid. `Quotient.lift` is the universal property: a map constant on classes factors uniquely through `Quotient.mk`, and it computes, as `rem5` shows under `#eval`. `Quotient.ind` says that `Quotient.mk` is surjective. The relation "same value under `f`" is Mathlib's `Setoid.ker`, the kernel of `f`, whose classes are preimages of single points (`demos/SetoidKer.lean` pins its cards).
:::

## IN YOUR EDITOR

Open `math/chapters/32-sets-and-functions/demos/QuotientParts.lean` and put the cursor at the end of line {{fact 32-sets-and-functions/demos/QuotientParts#q1 line}}, the `apply Quotient.sound` line of `two_eq_seven`. The Infoview shows:

:::state 32-sets-and-functions/demos/QuotientParts@q1 after

Move the cursor down one line and watch `2 ≈ 7` become `2 % 5 = 7 % 5`. To check the file on its own, run `./prove check math/chapters/32-sets-and-functions/demos/QuotientParts.lean`. You should see:

:::expected 32-sets-and-functions/demos/QuotientParts

Then check this lesson's exercises from the repository root:

```sh
./prove check 32-05
```

## PRACTICE

**Warm-up** (`32-05-ex1`): adapt the proof that "same remainder" is an equivalence to log timestamps grouped by the hour, then check two pairs of timestamps. One of them meets the `decide` problem from REASON in a new place.

**Core** (`32-05-ex2`): any function gives an equivalence, "same value". Prove that two classes are equal exactly when the function agrees on them, and that the value read off a class tells different classes apart.

**Read the proof state** (`32-05-st`, off the clock): a teammate tried to prove that "within one second" is an equivalence and got stuck in one field. Find which field, find the smallest numbers that break it, and prove the relation is not an equivalence.

**Mixed** (`32-mx`, off the clock): a membership about a function defined by recursion.

:::exercises

## EXPLAIN IT

Open `math/chapters/32-sets-and-functions/NOTES.md` (run `./prove notes 32` first if it does not exist yet) and answer the three prompts under 32-05, about the Core exercise (`32-05-ex2`).

Compare your answers with "32-05 check your explanation" in `math/chapters/32-sets-and-functions/HINTS.md`.

## CARDS

```card
id: 32-05-a
q: What does `Quotient.sound` ask for, and what does `Quotient.exact` give back?
a: `Quotient.sound` turns `a ≈ b` (related) into `⟦a⟧ = ⟦b⟧` (same class); `Quotient.exact` goes back from the equation of classes to `a ≈ b`.
```

```card
id: 32-05-b
q: Which questions about a `Set ℕ` can a program answer, and which need a `Finset`?
a: Membership, when the predicate is decidable; listing and counting need stored elements, which a `Finset` has and a `Set` does not (`Set.ncard` is noncomputable).
```
