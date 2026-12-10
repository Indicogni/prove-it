---
id: 41-00
title: Equivalence relations and quotients from zero
minutes: 45
track: mastery
branch: mastery
lane: bridge
for_paths: [mastery-software]
experimental: false
explain: proof
introduces: []
constructs: [Setoid, Quotient, Quotient.mk, Quotient.lift, Quotient.sound, Quotient.exact, Quotient.ind, Quotient.lift₂, Equivalence, Equivalence.refl, Equivalence.symm, Equivalence.trans, "≈"]
requires: []
lens: both
lab: proof-theater
lab_model: 41-under-the-hood/examples/BucketProofs
figures: [I103, I4101]
recall: [21-02-a, 07-01-a, 05-04-a]
skills: [evidence, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what a value of a subtype is made of ({{lesson 21-02}}), why `rfl` proves some equations and not others ({{lesson 07-01}}), and how to use an "if and only if" ({{lesson 05-04}}). The first matters most. A subtype builds a new type from an old one by keeping only the values that pass a test, and each value carries its proof. Today you build a new type from an old one the other way round: by gluing values together, so that the new type cannot tell them apart. The other two cards come back inside the proofs: `rfl` finishes them by computing, and the two directions of an "if and only if" return as two library names.

## COMMIT

This lesson is on the software Mastery path only. It teaches one idea that chapter 41's gate takes for granted: a type whose values are groups of old values.

A log service stores each timestamp as a number of seconds. For a report per minute, the timestamps 61 and 119 are "the same minute". You would like a type whose values are minute buckets, so that no function on buckets can depend on the second by accident. What would such a type be, and which functions could it have?

Two operations on `Nat` do the arithmetic. `t / 60` divides and drops the remainder, so `61 / 60` and `119 / 60` are both 1, the minute. `t % 60` is the remainder, the second within the minute. Suppose the type of buckets exists, and `minuteOf` reads a bucket's minute.

```commit
id: a
kind: choice
prompt: `minuteOf` sends a minute bucket to `t / 60`, for any timestamp `t` in it. A teammate wants `secondOf`, the same with `t % 60`. Can `secondOf` be a function on minute buckets?
choice: x | Yes: any function on timestamps also works on buckets. | misc=M100
choice: y | No: a function on buckets can return only buckets, never a number. | misc=lift-lands-in-quotient
choice: z | No: 61 and 119 share a bucket, and their seconds differ. | correct
choice: w | Yes: Lean picks the smallest timestamp of the bucket, 60, and uses its second. | misc=M98
feedback: x | A function on buckets receives a bucket, not a timestamp. For `minuteOf` that is enough, because every timestamp in a bucket gives the same answer. For `secondOf` the bucket of 61 would have to answer 1 (from 61) and 59 (from 119) at once.
feedback: y | `minuteOf` already returns a number, `t / 60`. A function out of the type of buckets may return any type; what it may not do is give two answers for one bucket. That is where `secondOf` fails.
feedback: z | Right. One bucket would need two answers. REASON turns this into the obligation Lean asks for, and shows that it is false for `t % 60`.
feedback: w | A bucket keeps no member, not even its smallest: it stands for the whole group, and nothing in it says which member to use. REASON shows that the type of buckets is a new type, not a part of `Nat`, and that a value of it has no number inside to print.
```

A bucket is written `Quotient.mk minuteSetoid t`, read "the bucket of `t`". `minuteSetoid` is the relation "same minute" packaged with some proofs; REASON says what is in the package. The symbol `≈`, read "is related to" and typed `\approx`, stands for that relation: `0 ≈ 59` says that 0 and 59 fall in the same minute. The tactic `apply` works backward, as in {{lesson 04-03}}: it matches the conclusion of a fact with the goal and leaves the fact's premises as new goals.

```commit
id: b
kind: choice
prompt: `Quotient.sound` has type `a ≈ b → Quotient.mk s a = Quotient.mk s b`. After `apply Quotient.sound` on the goal `Quotient.mk minuteSetoid 61 = Quotient.mk minuteSetoid 119`, what is the goal?
choice: x | `61 = 119` | misc=M99
choice: y | `minuteSetoid 61 119` | misc=setoid-is-relation
choice: z | No goal: `Quotient.sound` closes it. | misc=M28
choice: w | `61 ≈ 119` | correct
feedback: x | That goal could never be proved: 61 and 119 are different numbers. `Quotient.sound` asks for less than equality. It asks only that the two timestamps be related, and that is how two different timestamps can have the same bucket.
feedback: y | `minuteSetoid` is a package: the relation together with its proof of being an equivalence. It is not a function you apply to two numbers. `≈` is the notation that applies the relation inside the package, and `apply` writes the premise the way `Quotient.sound`'s type writes it.
feedback: z | `apply` closes a goal only when the fact has no premises left to prove. `Quotient.sound` has one, `a ≈ b`, so one goal remains. Closing the goal outright is what `exact` does with a complete proof.
feedback: w | Right. `apply` matches `Quotient.mk s a = Quotient.mk s b` with the goal, so `a` is 61 and `b` is 119, and the new goal is the premise with those put in. Its meaning for the minute buckets is `61 / 60 = 119 / 60`, and Lean accepts either form as the same statement.
```

## LAB

:::lab proof-theater model=41-under-the-hood/examples/BucketProofs caption="What you're looking at: the lesson's worked file, one tactic at a time: two equal buckets, a function that cannot be lifted to buckets, two different classes modulo 5, and two proof obligations."
Step through `bucket_61_119` first, and say what the goal will be before each step. Then `second_not_respected`: which two timestamps does it pick, and why is that step a CHOICE? Then `two_ne_three`: find the line where an equation of classes turns back into a fact about numbers. Last, the two definitions, `minuteOf` and `add5`: what must be shown about related timestamps or numbers?
:::

:::reveal a
No. 61 and 119 share a bucket, and their seconds differ. Lean refuses the claim that equal minutes give equal seconds (`demos/Buckets.lean`):

```lean
/-- The second within the minute is not a function of the bucket: 61 and 119 are related, and
their seconds differ. -/
theorem second_not_respected : ¬ ∀ a b : Nat, a / 60 = b / 60 → a % 60 = b % 60 := by
  intro h
  have h' := h 61 119 rfl
  contradiction
```

Read the statement: "it is not the case that, for all `a` and `b` in the same minute, `a` and `b` have the same second". The proof assumes the claim and applies it to 61 and 119, so `h'` says `61 % 60 = 119 % 60`. Lean computes both remainders, 1 and 59, and `contradiction` spots an equation between two different numerals. Any two timestamps of one minute with different seconds would do.
:::

:::reveal b
`61 ≈ 119`: after `apply Quotient.sound`, the goal is {{goals 41-under-the-hood/examples/BucketProofs@b1}}. `apply` matched the conclusion of `Quotient.sound` against the equation of buckets: `a` stands for 61 and `b` for 119. What remains is the premise `a ≈ b`, with those filled in. If you wrote `61 / 60 = 119 / 60`, you had the meaning right in the other form: Lean accepts either as the same statement, and in the lab the next line restates the goal that way before `rfl`.
:::

## REASON

### Relations from zero

Commit a asked whether a function on timestamps is automatically a function on buckets. The exact answer needs three ideas: a relation, a class, and a quotient type.

A **relation** on a type `α` is a function `r : α → α → Prop`: give it two elements, and it returns a proposition, `r a b`, read "a is related to b". From code: "same minute" on timestamps; "same contents" on file paths, when two paths hold the same bytes; "same user name, ignoring case" on strings, so that `"Ada"` and `"ADA"` are related. From mathematics: "same remainder on division by 5", "same parity".

:::familiar math
Many relations behave like equality in three ways, and a relation with all three is an **equivalence relation**:

- **reflexive**: every element is related to itself. Every timestamp shares a minute with itself.
- **symmetric**: if `a` is related to `b`, then `b` is related to `a`. If 61 shares a minute with 119, then 119 shares a minute with 61.
- **transitive**: if `a` is related to `b` and `b` to `c`, then `a` is related to `c`. 61 shares a minute with 100, and 100 with 119, so 61 shares a minute with 119.
:::

Not every "close enough" relation passes all three.

:::fold Write something before opening: which law does "at most five seconds apart" break?
Transitivity. The relation is reflexive (a timestamp is zero seconds from itself) and symmetric (distance does not care about order). But 0 and 5 are at most five seconds apart, 5 and 10 are, and 0 and 10 are not. Its "classes" would overlap: 5 would belong with 0 and with 10, which do not belong together. A relation like this gives no buckets.
:::

In Lean, `Equivalence r` is a structure, a record with named fields (chapter 02), with one field per law. Given `h : Equivalence r` and elements `x`, `y`, `z`, the fields read (`demos/RelationCards.lean`):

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

### Classes split the type into blocks

The **class** of `a` is the collection of all elements related to `a`; in the minute buckets, the class of 61 holds every timestamp from 60 to 119. Every element lies in its own class, by reflexivity, and two classes that share an element are equal, by symmetry and transitivity (the paper proof at the end of REASON). So the classes split the type into blocks that do not overlap.

:::figure I103 caption="What you're looking at: the natural numbers split into five blocks by their remainder on division by 5, and the quotient, a new type with one value per block; ⟦2⟧ is the mathematicians' name for the class of 2." misread="a quotient is a subset"

The figure writes the class of 2 as `⟦2⟧`, a notation from mathematics; this chapter writes `Quotient.mk s 2`, as core Lean prints it.

Lean packages a relation together with its proof of being an equivalence. The package is called a **setoid**, and a value of it is written `⟨r, proof⟩`: the relation first, then the proof of its three laws. The section after the examples prints the definition. Here are two equivalences of the same shape, one from a log service and one from arithmetic, each packaged as a setoid.

:::two-handed code name="the minute buckets"
Two timestamps fall in the same minute when division by 60 agrees: 61 and 119 do, 59 and 60 do not (`demos/Buckets.lean`).

```lean
/-- Two timestamps, in seconds, fall in the same minute when division by 60 agrees. -/
def sameMinute (a b : Nat) : Prop := a / 60 = b / 60

/-- The minute buckets: the relation together with its three laws. -/
def minuteSetoid : Setoid Nat :=
  ⟨sameMinute, ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩⟩

/-- A minute bucket, as a value: one value per whole class. -/
def Minute : Type := Quotient minuteSetoid
```

The inner `⟨…, …, …⟩` holds the three laws, in order. `sameMinute a b` is an equation by definition, so each law is a fact about equations: `rfl`, then `h.symm` to flip one, then `h₁.trans h₂` to chain two.
:::

:::two-handed math name="the remainders"
Two natural numbers are related when they leave the same remainder on division by `n`. For `n = 5`, 2 and 7 are related, and 2 and 3 are not (`demos/Buckets.lean`).

```lean
/-- Two natural numbers are related when they leave the same remainder on division by `n`. -/
def sameRem (n a b : Nat) : Prop := a % n = b % n

/-- The remainders mod `n`, as a setoid. -/
def modSetoid (n : Nat) : Setoid Nat :=
  ⟨sameRem n, ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩⟩
```

The classes are the numbers modulo `n`. The same construction on the integers gives the integers modulo `n`; this course stays with `Nat`.
:::

Both relations say "same output of a function", `t / 60` or `a % n`; any function gives an equivalence that way.

### Setoid and Quotient

The outer pair is the package from before the examples, a {{name Setoid}} (`demos/QuotientCards.lean`):

```lean
/--
info: class Setoid.{u} (α : Sort u) : Sort (max 1 u)
number of parameters: 1
fields:
  Setoid.r : α → α → Prop
  Setoid.iseqv : Equivalence Setoid.r
constructor:
  Setoid.mk.{u} {α : Sort u} (r : α → α → Prop) (iseqv : Equivalence r) : Setoid α
-/
#guard_msgs in
#print Setoid
```

Read the fields: `r` is the relation, and `iseqv` is the proof that it is an equivalence. Ignore `.{u}`, `Sort u` and `max` until {{lesson 41-01}}. The word `class` here means a **type class**, a structure Lean can find by itself from a type, unrelated to the class of an element; this chapter always passes a setoid by name, as a plain structure.

For a setoid `s` on `α`, {{name Quotient}} `s` is a **new type** with one value for each class. If you picked "Lean picks the smallest timestamp of the bucket" in commit a, you read a quotient as a subset of `α`. It is not: no element is picked to stand for its class. {{name Quotient.mk}} `s a` is the value for the class of `a`, and Lean prints it that way:

```lean
/-- info: Quotient.mk minuteSetoid 61 : Quotient minuteSetoid -/
#guard_msgs in
#check Quotient.mk minuteSetoid 61
```

Since a class is not a number, `#eval` has nothing to print:

:::read-the-error 41-under-the-hood/demos/ClassNoPrinter
- Lean underlines the `#eval` line, line {{fact 41-under-the-hood/demos/ClassNoPrinter first_error_line}}: the command failed, not the setoid above it.
- "could not synthesize a `Repr` or `ToString` instance": `#eval` turns a value into text with a printer, an instance of `Repr` or `ToString` for its type. It found none for `Quotient (modSetoid 5)`.
- The real cause is the type. A value of a quotient stands for a whole class, so there is no single number to print, and Lean finds no printer for this quotient type.
- The fix asks a question that has one answer per class. `remOf 5`, in the next section, reads the remainder off a class, and `#eval` prints that number.
:::

:::from-code
**Why not store `t / 60`?** For minutes you could: keep the number `t / 60` and forget the timestamp. That is a **normal form**, one chosen value per class, and it works whenever a normal form is cheap to compute and unique. Often it is not, or the choice loses something you need: the integers as pairs of natural numbers (Gate 41), user names compared without case but displayed with the spelling the user typed, unordered pairs `{a, b}` where neither order is "the" one. A quotient gives one promise in every case, which Lean checks: no function can depend on which member it was handed, because `Quotient.lift` refuses a function until its obligation is proved. Where a normal form does exist, computing it and lifting a function through it is also free of `Classical.choice`; only picking an arbitrary member needs it ({{lesson 41-03}}).
:::

:::from-math
This is ℤ/nℤ, and A/∼ in general. Lean's `Quotient s` is a type former, not the set of equivalence classes, and `Quotient.mk` is the quotient map. "Axioms and Computation" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/) describes the construction. Learners on the math paths meet the same construction in chapter 32, with Mathlib's notation `⟦a⟧`.
:::

### Functions on classes, "well defined"

A function out of `Quotient s` receives a class, never the element you named it by. So it must give the same answer for every element of a class; mathematicians call such a function **well defined**. {{name Quotient.lift}} builds one from a function `f` on elements and a proof of exactly that:

```lean
/--
info: @Quotient.lift : {α : Sort u_1} →
  {β : Sort u_2} → {s : Setoid α} → (f : α → β) → (∀ (a b : α), a ≈ b → f a = f b) → Quotient s → β
-/
#guard_msgs in
#check @Quotient.lift
```

Read the arguments after `s`: the function `f`, then the obligation `∀ (a b : α), a ≈ b → f a = f b` ("related elements give equal outputs"), and the result is a function `Quotient s → β`. If you picked "any function on timestamps also works on buckets", you left out the obligation.

For `minuteOf`, the obligation is free. `a ≈ b` means `sameMinute a b`, which is `a / 60 = b / 60`, so the proof is the hypothesis itself, `fun _ _ h => h`:

```lean
/-- The minute a bucket stands for: `t / 60` gives the same answer on every member. -/
def minuteOf : Minute → Nat :=
  Quotient.lift (fun t => t / 60) (fun _ _ h => h)

/-- info: 1 -/
#guard_msgs in
#eval minuteOf (Quotient.mk minuteSetoid 119)
```

For `secondOf`, the obligation is `∀ a b, a / 60 = b / 60 → a % 60 = b % 60`, and `second_not_respected` in reveal a proved it false. No proof exists, so `Quotient.lift` cannot be applied. The remainders behave the same way: the remainder of a class runs, while parity is not a function of the class modulo 5.

```lean
/-- The remainder a class stands for. -/
def remOf (n : Nat) : Quotient (modSetoid n) → Nat :=
  Quotient.lift (fun a => a % n) (fun _ _ h => h)

/-- info: 2 -/
#guard_msgs in
#eval remOf 5 (Quotient.mk (modSetoid 5) 7)
```

```lean
/-- Parity is not a function of the class mod 5: 2 and 7 are related, and one is even. -/
theorem parity_not_respected : ¬ ∀ a b : Nat, a % 5 = b % 5 → a % 2 = b % 2 := by
  intro h
  have h' := h 2 7 rfl
  contradiction
```

:::figure I4101 caption="What you're looking at: minute buckets as fenced blocks; t / 60 sends each whole block to one answer and lifts, while t % 60 sends the members of one block to three answers." misread="any function on the elements gives a function on the classes"

:::fold Write something before opening: what does omega say when the obligation is false?
A teammate lifts "is it even?" to the classes modulo 5 and hands the obligation to `omega` (`demos/LiftNeedsProof.lean`). After `have h' : a % 5 = b % 5 := h`, the state is {{goals 41-under-the-hood/demos/LiftNeedsProof@o1}}. `omega` fails:

{{output 41-under-the-hood/demos/LiftNeedsProof}}

`omega` adds the opposite of the goal to the facts and looks for numbers that satisfy them all ({{lesson 07-05}}). The `where` lines give names to terms it treats as unknowns, such as `↑a / 5`; the arrow `↑a` is read "`a` read as an integer", because `omega` does its arithmetic in the integers. The constraints above them are what it could not rule out, and some numbers satisfy them: 2 and 7 do. `omega` is not too weak here: the obligation is false, so no tactic can prove it.
:::

:::from-code
`Quotient.lift`'s obligation is the contract between `__eq__` and `__hash__` in Python: objects that compare equal must have the same hash. Java has the same contract between `equals` and `hashCode`. In the language of this lesson, the hash must be well defined on the classes of equality. The analogy breaks in one place: Python and Java state the contract in documentation and trust you to keep it, while Lean refuses the lift until the proof is written.
:::

### Equal classes, and back

{{name Quotient.sound}} turns "related" into "same class", and `Quotient.exact` goes back:

```lean
/--
info: @Quotient.sound : ∀ {α : Sort u_1} {s : Setoid α} {a b : α}, a ≈ b → Quotient.mk s a = Quotient.mk s b
-/
#guard_msgs in
#check @Quotient.sound
/--
info: @Quotient.exact : ∀ {α : Sort u_1} {s : Setoid α} {a b : α}, Quotient.mk s a = Quotient.mk s b → a ≈ b
-/
#guard_msgs in
#check @Quotient.exact
```

Together they say: two classes are equal exactly when the elements are related, an "if and only if" in two halves ({{lesson 05-04}}). In commit b, if you picked `61 = 119`, you expected `Quotient.sound` to ask for equality; it asks only for the relation. If you picked `minuteSetoid 61 119`, you took the setoid for the relation itself; it is the package, `≈` reaches the relation inside it, and the premise is written with `≈` because `Quotient.sound`'s type is. If you picked "No goal", you expected `apply` to finish the proof; it leaves the one premise `Quotient.sound` still needs. The goal `61 ≈ 119` means `61 / 60 = 119 / 60`: Lean accepts that as the same statement, so `show` restates the goal that way, and `rfl` computes both sides ({{lesson 07-01}}).

:::state 41-under-the-hood/examples/BucketProofs@b2 both

`apply Quotient.sound` is SAFE on an equation of classes: the goal `a ≈ b` it leaves is provable exactly when the old one was, because `Quotient.exact` leads back.

The way back proves that two classes differ. In `two_ne_three`, `intro h` assumes the classes of 2 and 3 modulo 5 are equal, and `Quotient.exact h` returns the relation. This is the line where an equation of classes turns back into a fact about numbers:

:::state 41-under-the-hood/examples/BucketProofs@r2 after

`have h' : 2 % 5 = 3 % 5` states the relation in the form `contradiction` can use, and two different remainders clash.

`#print axioms` ({{lesson 03-03}}) shows what each of the two proofs rests on (`demos/Buckets.lean`):

```lean
/-- info: 'Buckets.bucket_61_119' depends on axioms: [Quot.sound] -/
#guard_msgs in
#print axioms bucket_61_119

/-- info: 'Buckets.two_ne_three' depends on axioms: [propext] -/
#guard_msgs in
#print axioms two_ne_three
```

`Quot.sound` is the axiom behind `Quotient.sound`. `two_ne_three` lists `propext` because `Quotient.exact` is proved using it; {{lesson 41-03}} shows why, and says what each of these axioms is:

```lean
/-- info: 'Quotient.exact' depends on axioms: [propext] -/
#guard_msgs in
#print axioms Quotient.exact
```

### Two arguments

Addition of classes takes two classes: add one member of each, then take the class of the sum. The obligation now covers two related pairs at once (`demos/QuotientCards.lean`):

```lean
/--
info: @Quotient.lift₂ : {α : Sort u_1} →
  {β : Sort u_2} →
    {φ : Sort u_3} →
      {s₁ : Setoid α} →
        {s₂ : Setoid β} →
          (f : α → β → φ) →
            (∀ (a₁ : α) (b₁ : β) (a₂ : α) (b₂ : β), a₁ ≈ a₂ → b₁ ≈ b₂ → f a₁ b₁ = f a₂ b₂) →
              Quotient s₁ → Quotient s₂ → φ
-/
#guard_msgs in
#check @Quotient.lift₂
```

In the worked file, `add5` adds classes modulo 5. After `intro`, the obligation reads:

:::state 41-under-the-hood/examples/BucketProofs@p1 after

`apply Quotient.sound` leaves `a₁ + b₁ ≈ a₂ + b₂`; two `have` lines and a `show` restate the hypotheses and the goal as remainders, the arithmetic `omega` works with, and `omega` finishes. In the classes modulo 5, three plus four is {{fact 41-under-the-hood/examples/BucketProofs#e1 eval}}. Gate 41 asks for this move on a quotient of pairs.

### A statement about every class

"Every class modulo 5 has a remainder below 5" is a statement about a class `x`, and a class hands over no member: `remOf 5 x` cannot compute until `x` is written as the class of some number. `Quotient.ind` supplies the number: a statement proved for the class of every element holds for every class, because every class is the class of one of its members (`demos/QuotientCards.lean`):

```lean
/--
info: @Quotient.ind : ∀ {α : Sort u_1} {s : Setoid α} {motive : Quotient s → Prop},
  (∀ (a : α), motive (Quotient.mk s a)) → ∀ (q : Quotient s), motive q
-/
#guard_msgs in
#check @Quotient.ind
```

`motive` is the statement, one proposition per class. `induction x using Quotient.ind with | _ a => …` applies the rule to `x`; `using` names the rule the tactic follows, as `Nat.strongRecOn` did in {{lesson 08-05}}. The rule has one case, and its name is generated, so `| _ a` writes `_` where a case name would go, "whatever the case is called", and names the member `a`. In `remOf_lt` (`demos/Buckets.lean`), the goal inside that case is:

:::state 41-under-the-hood/demos/Buckets@i1 before

`a` is the member, and `case a` on the first line is only the goal's name. `show` restates the goal as `a % 5 < 5`, which is what `remOf 5` computes on the class of `a`, and `omega` closes it. Gate 41's laws of addition, such as "adding is commutative", start this way, once for each class in the statement.

:::paper
Let ≈ be an equivalence relation on a set A, and write [a] for the class of a, the set of all x with x ≈ a. Claim: two classes that share an element are equal. Suppose c is in [a] and in [b], so c ≈ a and c ≈ b. Take any x in [a], so x ≈ a. By symmetry a ≈ c. By transitivity x ≈ c, and again by transitivity, with c ≈ b, x ≈ b: x is in [b]. So [a] ⊆ [b]. The same argument with a and b swapped gives [b] ⊆ [a], so [a] = [b].
:::

:::not-proved
`bucket_61_119` says that the buckets of 61 and 119 are equal, given the relation `sameMinute` as written, and its `#print axioms` names `Quot.sound`. It says nothing about whether "same minute" is the right relation for the log service: time zones, leap seconds and clock skew are outside the model. The worked file's proofs use {{fact 41-under-the-hood/examples/BucketProofs axioms}}.
:::

## IN YOUR EDITOR

Open `chapters/41-under-the-hood/examples/BucketProofs.lean` and put the cursor at the end of line {{fact 41-under-the-hood/examples/BucketProofs#l1 line}}, the `intro a b h` line inside `minuteOf`. The Infoview shows the obligation of the lift:

:::state 41-under-the-hood/examples/BucketProofs@l1 after

`h` says the two timestamps are related, and the goal says `t / 60` agrees on them. Your own lift obligation is in `chapters/41-under-the-hood/exercises/00-ex2-hour-buckets/HourBuckets.lean`, for hours. Check this lesson's exercises from the repository root:

```sh
./prove check 41-00
```

All of them start in starter state. The warm-up, for example, shows:

:::expected 41-under-the-hood/exercises/00-ex1-last-digit-buckets/LastDigit

## PRACTICE

**Warm-up** (`41-00-ex1`): prove that "same last digit" is an equivalence, then that 13 and 23 have the same class.

**Core, code** (`41-00-ex2`): write `hourOf`, the hour of an hour bucket, as a lift with its obligation, and prove that "minute within the hour" is not a function of the bucket.

**Core, math** (`41-00-ex2m`): write `add7`, addition of the numbers modulo 7, with `Quotient.lift₂`, and prove that the quotient on division by 7 cannot be read off a class.

Do either Core variant; both count.

**Read the proof state** (`41-00-st`, off the clock): a teammate tried to prove that the classes of 2 and 7 modulo 5 are equal and ended at a false goal. Find the line where it went wrong, then prove the statement.

:::exercises

## EXPLAIN IT

Open `chapters/41-under-the-hood/NOTES.md` (run `./prove notes 41` first if it does not exist yet) and answer the three prompts under 41-00, about the Core exercise you did (`41-00-ex2` or `41-00-ex2m`).

Compare your answers with "41-00 check your explanation" in `chapters/41-under-the-hood/HINTS.md`.

## CARDS

```card
id: 41-00-a
q: What does `Quotient.lift f h` need besides `f`?
a: A proof `h` that related elements give equal outputs: `∀ a b, a ≈ b → f a = f b`. Then `f` gives one answer per class, and the lift is a function on the quotient. For `t % 60` on minute buckets no such proof exists (61 and 119).
```

```card
id: 41-00-b
q: `#eval Quotient.mk (modSetoid 5) 7` fails, yet `remOf 5 (Quotient.mk (modSetoid 5) 7)` runs. Why?
a: A class has no printer: it stands for a whole class, not one number, and Lean finds no `Repr` or `ToString` instance for its type. `remOf 5` is a lifted function; it computes on `Quotient.mk` by applying `a % 5` to the element, and its result is a number, which `#eval` prints.
```
