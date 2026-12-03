---
id: 30-04
title: How Lean knows ℝ is a field
minutes: 40
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [Type*, Sort*, "variable {G : Type*} [Group G]"]
requires: []
lens: both
lab: tactic-predictor
lab_model: 30-meeting-mathlib/examples/WhichNumbers
figures: [I34, I95, I3002]
recall: [02-05-b, 02-05-a, 30-02-a]
skills: [search, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: who decides what the numeral 7 means at a type of your own, and what `deriving` writes for you ({{lesson 02-05}}), and how to decode {{name lt_of_le_of_lt}} ({{lesson 30-02}}). The first matters most today. In {{lesson 02-05}} an instance decided what a numeral meant for `Mod5`. Mathlib runs on the same mechanism, at a much larger scale: instances decide that ℝ (read "R", typed `\R`) has an addition, an order and the laws that connect them.

## COMMIT

{{lesson 30-03}} found the Mathlib name of the chapter's two-squares inequality, `two_mul_le_add_sq`, and printed its card. The card starts with a type `R`, then six arguments in square brackets, then the two numbers `a` and `b`. This lesson asks what those six are, and who fills them in.

```commit
id: a
kind: choice
prompt: `two_mul_le_add_sq` takes `{R : Type u}` and six square-bracket arguments before `a b`. You write `two_mul_le_add_sq a b` with `a b : ℝ`. Who supplies the six?
choice: y | Lean, by a search for each one; the line fails if a search fails. | correct
choice: x | Nobody: they are optional defaults, and Lean skips the ones it cannot fill. | misc=M10
choice: z | Lean assumes them because the reals are a field; the brackets are documentation. | misc=brackets-are-assumed
choice: w | Lean inherits them from the class `Real`, as a subclass inherits methods. | misc=M55
feedback: x | An argument you do not write is still an argument. Braces and square brackets only say who fills it: Lean, from the other arguments or by search. If Lean cannot fill one, the line is refused; nothing is skipped.
feedback: z | Lean assumes nothing about a type. Each bracket is a requirement, and Lean must find a declaration that meets it. The lab shows types where the search finds nothing, and Lean refuses the same line.
feedback: y | Right. Square brackets mark instance-implicit arguments ({{lesson 02-05}}). For each one, Lean searches the instances declared so far, in the library and in your file, and the line elaborates only if every search succeeds.
feedback: w | `ℝ` is a type, not a class, and the type inherits nothing. Each requirement is answered by a value, an instance, that Lean finds by searching. The lesson shows each one by name.
```

The second question is about bytes. `UInt8` is Lean's type of bytes, the numbers 0 to 255. As in most programming languages, its arithmetic wraps around: a result past 255 starts again from 0, so 256 becomes 0, 257 becomes 1, and so on.

```commit
id: b
kind: number
prompt: With bytes, `a = 1` and `b = 200`. What does the left side of the two-squares inequality, `2 * a * b`, evaluate to?
answer: {{fact 30-meeting-mathlib/demos/BytesWrap#e3 eval}}
band: exact | Right: 2 * 1 * 200 is 400 in the natural numbers, and 400 is past 255, so it wraps once: 400 - 256.
band: close | Close: the product wraps once past 255. Subtract 256 from 400 exactly.
band: low | Too small. If you said 0, you read wrapping as "falls to zero"; it starts again from 0 and keeps counting, so 400 lands 400 − 256 steps past the wrap. | misc=bytes-overflow-is-zero
band: =400 | You computed in the natural numbers, where nothing wraps. A byte holds at most 255, so 400 cannot be a byte: the product wraps around once, and the byte is what is left past the wrap. | misc=bytes-hold-any-number
band: =255 | You stopped the product at the largest byte. Byte arithmetic does not stop at 255; it wraps around to 0 and keeps counting. | misc=bytes-hold-any-number
band: high | Too large for a byte: a byte holds at most 255, so the product must have wrapped around. | misc=bytes-hold-any-number
band: other | Not this one. Compute 2 * 1 * 200 in the natural numbers first, then wrap: every time the count passes 255 it starts again from 0. | misc=bytes-hold-any-number
```

## LAB

:::lab tactic-predictor model=30-meeting-mathlib/examples/WhichNumbers caption="What you're looking at: the two-squares inequality over six types of numbers, from ℝ to bytes; Lean ran the same three candidate lines on each goal, and the lab shows what each did."
Predict per type before you open it: does `exact two_mul_le_add_sq a b` close the goal? Then compare with the search, `exact?`, and with `decide`. `Fin 5` is the type of the numbers 0 to 4, with arithmetic that wraps around past 4, as bytes wrap past 255.
:::

On every goal of the lab, `decide` refuses before it computes anything. It decides a statement by evaluating it, and a statement with the variables `a` and `b` in it has no value to evaluate until they are fixed. `demos/BytesWrap.lean` pins the message:

```lean src=math/chapters/30-meeting-mathlib/demos/BytesWrap.lean
/--
error: Expected type must not contain free variables
  2 * a * b ≤ a ^ 2 + b ^ 2

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
example (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  decide
```

A "free variable" is one the statement does not fix. That is why the byte example of commit b fixes `a = 1` and `b = 200` before `decide` runs.

:::reveal a
Lean, by instance search. For each square-bracket argument it looks for a declaration, called an instance, whose type is that requirement for ℝ, and it fills the argument with what it finds. You can ask for each answer yourself with `#synth` ({{lesson 02-05}}), which runs the same search and prints the instance it found. For the first argument:

```lean src=math/chapters/30-meeting-mathlib/demos/RealInstances.lean
/-- info: Real.instCommSemiring -/
#guard_msgs in
#synth CommSemiring ℝ
```

The lab shows the other side: on bytes and on `Fin 5` the search fails, and the same line is refused with "failed to synthesize". REASON shows all six answers for ℝ.
:::

:::misconception M10 src=math/chapters/30-meeting-mathlib/demos/RealInstances.lean
Arguments in braces or square brackets are not optional. `{R}` is filled from the types of `a` and `b`, and each square-bracket argument by instance search. If any of them cannot be filled, the line is refused.
:::

:::misconception M55 src=math/chapters/30-meeting-mathlib/demos/RealInstances.lean
`ℝ` does not inherit anything. A class such as `CommSemiring` is a structure type, and an instance is one value of it: `Real.instCommSemiring` is a declaration that packs the operations and the proofs of the laws for ℝ. Lean finds it by searching while it elaborates your line.
:::

:::reveal b
{{fact 30-meeting-mathlib/demos/BytesWrap#e3 eval}}. The file `demos/BytesWrap.lean` computes both sides for `a = 1` and `b = 200`. On bytes, the pair (left side, right side) is {{fact 30-meeting-mathlib/demos/BytesWrap#e1 eval}}; on natural numbers, where nothing wraps, it is {{fact 30-meeting-mathlib/demos/BytesWrap#e2 eval}}. On bytes the left side is larger, so the inequality is false there, and `decide` proves its negation in the same file. The lab shows that the lemma is refused for bytes. REASON asks why, and finds that the honest reason is the order.
:::

## REASON

### One lemma, many number systems

Here is the card again:

```lean src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
/--
info: two_mul_le_add_sq.{u} {R : Type u} [CommSemiring R] [LinearOrder R] [ExistsAddOfLE R]
  [MulPosStrictMono R] [AddLeftReflectLE R] [AddLeftMono R] (a b : R) : 2 * a * b ≤ a ^ 2 + b ^ 2
-/
#guard_msgs (whitespace := lax) in
#check two_mul_le_add_sq
```

It has the kinds of part that {{lesson 30-02}} read on the card of {{name mul_pos}}, with more requirements, and with its two numbers in round brackets, so you write them. `{R : Type u}` is an implicit argument: a type, which Lean works out from the other arguments. Then six square-bracket arguments, each a class applied to `R`. Then `(a b : R)`, the two explicit numbers, and after the last colon the conclusion. `^` is read "to the power".

If you picked "optional defaults", look at how `R` gets its value. In `two_mul_le_add_sq a b` with `a b : ℝ`, the type of `a` must be `R`, so `R` is ℝ: unification ({{lesson 01-04}}, or {{lesson 01-00}} on the fast lane). When nothing fixes `R`, Lean picks a default, and the fold shows that this changes the statement.

:::deeper Bare numerals, and the hidden type
With bare numerals, nothing names a type:

```lean src=math/chapters/30-meeting-mathlib/demos/RealInstances.lean
/-- info: two_mul_le_add_sq 3 4 : 2 * 3 * 4 ≤ 3 ^ 2 + 4 ^ 2 -/
#guard_msgs in
#check two_mul_le_add_sq 3 4

/-- info: two_mul_le_add_sq 3 4 : 2 * 3 * 4 ≤ 3 ^ 2 + 4 ^ 2 -/
#guard_msgs in
#check two_mul_le_add_sq (R := ℝ) 3 4
```

The second line fills `R` by name, `(R := ℝ)`, the named-argument form of {{lesson 01-04}} (or {{lesson 01-00}} on the fast lane). The two lines print the same text, yet they are different statements. A bare numeral with nothing else to fix its type is a natural number ({{lesson 01-02}}, or {{lesson 01-00}} on the fast lane), so the first line is about ℕ, and the same demo accepts `two_mul_le_add_sq 3 4` as a proof of `2 * (3 : ℕ) * 4 ≤ 3 ^ 2 + 4 ^ 2`. The display option `pp.numericTypes` prints every numeral's type (`demos/NumeralsDefault.lean`, read-only here; {{lesson 31-01}} teaches it):

```lean src=math/chapters/30-meeting-mathlib/demos/NumeralsDefault.lean
/--
info: two_mul_le_add_sq (3 : ℕ) (4 : ℕ) : (2 : ℕ) * (3 : ℕ) * (4 : ℕ) ≤ (3 : ℕ) ^ (2 : ℕ) + (4 : ℕ) ^ (2 : ℕ)
-/
#guard_msgs (whitespace := lax) in
set_option pp.numericTypes true in
#check two_mul_le_add_sq 3 4
```

Identical printing that hides a difference is the subject of {{lesson 30-05}}.
:::

### Each bracket is a question

Once `R` is known, Lean has six questions about it, one per square bracket. Each names a structure: some operations and the laws they obey. The algebraic ones first, in words:

:::familiar math
| Structure | Operations | Laws, in words | Examples |
|---|---|---|---|
| semiring | `+`, `*`, `0`, `1` | `+` and `*` associative, `+` commutative, `0 + a = a` and `1 * a = a` (0 and 1 change nothing), `0 * a = 0` and `a * 0 = 0`, `*` distributes over `+` | ℕ |
| commutative semiring | the same | also `a * b = b * a` | ℕ |
| commutative ring | adds `-` | also every number has a negative | ℤ |
| semifield | `+`, `*`, `/` | a commutative semiring where every nonzero number has an inverse, and `0 ≠ 1` | the nonnegative reals |
| field | `+`, `-`, `*`, `/` | a commutative ring where every nonzero number has an inverse, and `0 ≠ 1` | ℚ, ℝ |
:::

A class name is a compressed question; here are the six of the lemma in words:

:::figure I3002 caption="What you're looking at: the two-squares lemma's six square-bracket arguments as questions about the type. Search answers all six for the reals. For bytes, some answers are true but not declared, and three order laws fail." misread="square-bracket arguments are assumed without checking"

| Bracket | The question about `R` |
|---|---|
| `[CommSemiring R]` | Can you add and multiply, with the laws of a commutative semiring? Subtraction is not required. |
| `[LinearOrder R]` | Is `≤` a total order: do any two numbers compare? |
| `[ExistsAddOfLE R]` | If `a ≤ b`, is `b = a + c` for some `c`? |
| `[MulPosStrictMono R]` | Does multiplying both sides on the right by a positive number keep `<`? |
| `[AddLeftReflectLE R]` | From `a + b₁ ≤ a + b₂`, can you cancel `a` and get `b₁ ≤ b₂`? |
| `[AddLeftMono R]` | Does adding the same number on the left of both sides keep `≤`? |

With `@` in front of a name, every argument becomes one you write, in the card's order; `_` asks Lean to fill a slot by search. Over ℚ (`demos/InstanceCards.lean`):

```lean src=math/chapters/30-meeting-mathlib/demos/InstanceCards.lean
example (p q : ℚ) : 2 * p * q ≤ p ^ 2 + q ^ 2 :=
  @two_mul_le_add_sq ℚ _ _ _ _ _ _ p q
```

The type comes first, then one `_` for each of the six square brackets, then the two numbers.

You need not trust the question table: the fold prints what two of the classes ask.

:::deeper What two of the classes say
For the order questions, `demos/InstanceCards.lean` prints what each class asks. Two of them:

```lean src=math/chapters/30-meeting-mathlib/demos/InstanceCards.lean
/--
info: @exists_add_of_le : ∀ {α : Type u_1} {inst : Add α} {inst_1 : LE α} [self : ExistsAddOfLE α] {a b : α},
  a ≤ b → ∃ c, b = a + c
-/
#guard_msgs (whitespace := lax) in
#check @ExistsAddOfLE.exists_add_of_le
```

```lean src=math/chapters/30-meeting-mathlib/demos/InstanceCards.lean
/--
info: @add_le_add_right : ∀ {α : Type u_1} {b c : α} [inst : Add α] [inst_1 : LE α] [AddLeftMono α],
  b ≤ c → ∀ (a : α), a + b ≤ a + c
-/
#guard_msgs (whitespace := lax) in
#check @add_le_add_right
```

The first card is the one statement the class `ExistsAddOfLE` holds: a larger number is a smaller one plus something. The second is not a class but a lemma that uses one: the {{name add_le_add_right}} of {{lesson 30-02}} needs `[AddLeftMono α]`, and adds `a` on the left. The class's `Left` and the lemma's `right` name the same move from opposite sides: the class counts where the new term goes, and Mathlib's lemma names count the other way ({{lesson 30-02}}).
:::

For ℝ, `#synth` names the declaration that answers each question:

```lean src=math/chapters/30-meeting-mathlib/demos/RealInstances.lean
/-- info: Real.linearOrder -/
#guard_msgs in
#synth LinearOrder ℝ

/-- info: StarOrderedRing.toExistsAddOfLE -/
#guard_msgs in
#synth ExistsAddOfLE ℝ

/-- info: Real.instIsStrictOrderedRing.toMulPosStrictMono -/
#guard_msgs in
#synth MulPosStrictMono ℝ

/-- info: IsLeftCancelAdd.addLeftReflectLE_of_addLeftReflectLT ℝ -/
#guard_msgs in
#synth AddLeftReflectLE ℝ

/-- info: IsOrderedAddMonoid.toAddLeftMono -/
#guard_msgs in
#synth AddLeftMono ℝ
```

Some answers are about the reals (`Real.linearOrder`); others are general rules applied to ℝ, routes you need not follow.

So what is an instance? A value. `Field` is a structure type ({{lesson 02-05}}: a class is a structure), and `Real.instField` is one value of it, a package of the operations on ℝ and the proofs of every field law:

```lean src=math/chapters/30-meeting-mathlib/demos/InstanceCards.lean
/-- info: Real.instField : Field ℝ -/
#guard_msgs in
#check (Real.instField : Field ℝ)
```

That gives the title's answer in two parts. Once, when Mathlib was built, its authors proved the field laws for their construction of ℝ and packaged them as `Real.instField`. Then, every time a lemma asks for a field, the search finds that value. In the editor, go to the definition of `Real.instField` to see the package.

If you picked "Lean inherits them from the class `Real`": classes can extend classes, and each `extends` clause gives a function from the richer class to the poorer one, which the search may apply; but the type ℝ inherits nothing. Lean looks for a value of the type `Field ℝ`.

### How the search climbs

`CommSemiring ℝ` had a direct answer. Most questions do not, and then the search works backward, like `apply` on a goal. Here it is for "is ℝ a semifield?", drawn from Lean's own trace of the search:

:::instances 30-meeting-mathlib/demos/RealInstances caption="What you're looking at: Lean's search for Semifield ℝ. One rule applies and leaves a smaller goal, Field ℝ; the declaration Real.instField answers it, and the answer climbs back up." misread="Lean checks every candidate before choosing"

Read it from the top. The goal `Semifield ℝ` has one candidate, `Field.toSemifield`: a rule that turns any field into a semifield. Applying it leaves a smaller goal, `Field ℝ`. Lean's trace, printed in full in the fold "Lean's record of the search", lists three candidates for that goal. Lean applies the last one listed, `Real.instField`, and it answers, so the trace shows no attempt at the other two. The answer then climbs back up and closes `Semifield ℝ`.

:::deeper Lean's record of the search
The tree is drawn from this pinned trace at the end of `demos/RealInstances.lean`. Each line is one event of the search, indented under the goal it belongs to; the check mark after the bracket marks a step that ran, not a goal that was met. The line `[Meta.synthInstance.instances]` under `new goal Field ℝ` is the list of three candidates.

```lean src=math/chapters/30-meeting-mathlib/demos/RealInstances.lean
/--
info: Field.toSemifield
---
trace: [Meta.synthInstance] ✅️ Semifield ℝ
  [Meta.synthInstance] ✅️ new goal Semifield ℝ
    [Meta.synthInstance.instances] #[@Field.toSemifield]
  [Meta.synthInstance.apply] ✅️ apply @Field.toSemifield to Semifield ℝ
    [Meta.synthInstance.tryResolve] ✅️ Semifield ℝ ≟ Semifield ℝ
    [Meta.synthInstance] ✅️ new goal Field ℝ
      [Meta.synthInstance.instances] #[@NormedField.toField, littleWedderburn, Real.instField]
  [Meta.synthInstance.apply] ✅️ apply Real.instField to Field ℝ
    [Meta.synthInstance.tryResolve] ✅️ Field ℝ ≟ Field ℝ
    [Meta.synthInstance.answer] ✅️ Field ℝ
  [Meta.synthInstance.resume] ✅️ propagating Field ℝ to subgoal Field ℝ of Semifield ℝ
    [Meta.synthInstance.resume] size: 1
    [Meta.synthInstance.answer] ✅️ Semifield ℝ
  [Meta.synthInstance] result Field.toSemifield
-/
#guard_msgs in
set_option trace.Meta.synthInstance true in
#synth Semifield ℝ
```

The first line of the output, `Field.toSemifield`, is what `#synth` prints: the rule at the top of the answer. `set_option trace.Meta.synthInstance true in` is the setting the "failed to synthesize" hint names.
:::

:::deeper The two candidates that were not tried
Their cards, and the rule's:

```lean src=math/chapters/30-meeting-mathlib/demos/InstanceCards.lean
/-- info: @Field.toSemifield : {K : Type u_1} → [Field K] → Semifield K -/
#guard_msgs in
#check @Field.toSemifield

/-- info: @NormedField.toField : {α : Type u_1} → [self : NormedField α] → Field α -/
#guard_msgs in
#check @NormedField.toField

/-- info: littleWedderburn.{u_1} (D : Type u_1) [DivisionRing D] [Finite D] : Field D -/
#guard_msgs in
#check littleWedderburn
```

`NormedField.toField` turns a field with a notion of size into a field. `littleWedderburn` is named after Wedderburn's little theorem: a finite division ring is commutative. From a division ring that is finite, it builds a field. For ℝ it would need `Finite ℝ`, and `#synth Finite ℝ` fails in the same demo, so it could not have answered here anyway.
:::

This is the search of {{lesson 02-05}}, where a printer for a list asked for a printer for its elements. The core picture:

:::figure I34 caption="What you're looking at: 02-05's search for a printer for a list. The list instance applies only once a smaller goal, a printer for the element, is answered; the Semifield ℝ search has the same shape." misread="instances are inherited like OOP classes"

`Field.toSemifield` is one arrow of a larger map. Mathlib arranges its algebraic structures so that each richer one gives the poorer ones, and each such step is a rule the search can apply:

:::figure I95 caption="What you're looking at: an algebra-only slice of Mathlib's hierarchy, five structures, each arrow read 'gives a'. Number systems sit at the richest structure they reach here. The accented arrow is the Semifield ℝ search's step." misread="the hierarchy is OOP inheritance"

`demos/InstanceCards.lean` pins the card of every arrow in figure I95, such as `@CommRing.toCommSemiring`: each is a function from one structure to another, from an `extends` clause or, like `Field.toSemifield`, declared as an instance on its own.

### When the search fails

:::two-handed code name="the byte example"
Bytes have `*`, `^` and `≤`, so the two-squares inequality can be written for `a b : UInt8`, and the statement elaborates. Only the proof fails, at the lemma:

```lean src=math/chapters/30-meeting-mathlib/demos/BytesHaveNoOrderedRing.lean
theorem two_mul_le_bytes (a b : UInt8) : 2 * a * b ≤ a ^ 2 + b ^ 2 :=
  two_mul_le_add_sq a b
```

Bytes are the integers modulo 256 and obey every ring law, but Mathlib declares that instance, `UInt8.instCommRing`, only inside a scope a file must open. With it open, `demos/InstanceCards.lean` shows the search stop at `LinearOrder UInt8`: true for bytes too, and not declared. Wrapping does its harm in the questions after that. `0 ≤ 1`, but adding 255 on the left gives {{fact 30-meeting-mathlib/demos/InstanceCards#w1 eval}}, in the wrong order; `1 < 2`, but multiplying by 200 gives {{fact 30-meeting-mathlib/demos/InstanceCards#m1 eval}}. The same file proves both failures with `decide`.
:::

:::two-handed math name="the natural-number subtraction"
{{name sub_nonneg}} says `0 ≤ a - b ↔ b ≤ a`, and its first square bracket is `[AddGroup α]`: every number has a negative. ℤ (read "Z", typed `\Z`) answers it, and the lemma applies there; ℕ does not, since it has no negatives and `a - b` stops at `0`. On ℕ the lemma fails:

```lean src=math/chapters/30-meeting-mathlib/demos/NatSubHasNoGroup.lean
/--
error: failed to synthesize instance of type class
  AddGroup ℕ

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
---
error: Type mismatch
  sub_nonneg.mpr h
has type
  @OfNat.ofNat ℕ 0 Zero.toOfNat0 ≤ a - b
but is expected to have type
  @OfNat.ofNat ℕ 0 (instOfNatNat 0) ≤ a - b
-/
#guard_msgs (whitespace := lax) in
example (a b : ℕ) (h : b ≤ a) : 0 ≤ a - b := sub_nonneg.mpr h
```

The first error is the one to read; the second follows from it, and {{lesson 30-05}} reads such pairs. Here the missing instance and the mathematics agree: the same file checks with `decide` that, at `a = 0` and `b = 1`, the left side `0 ≤ 0 - 1` holds and the right side `1 ≤ 0` does not, so the iff itself is false on ℕ. Two fixes work: state the fact over ℤ, with each natural number cast, or use ℕ's own subtraction lemmas, which live under `Nat.`; find them with the ladder of {{lesson 30-03}}.
:::

Here is the byte example's message, read line by line:

:::read-the-error 30-meeting-mathlib/demos/BytesHaveNoOrderedRing
- Lean underlines the lemma, `two_mul_le_add_sq a b`, on line {{fact 30-meeting-mathlib/demos/BytesHaveNoOrderedRing first_error_line}}. The statement above it was accepted; the failure is in using the lemma.
- "failed to synthesize instance of type class" means instance search found no declaration of the type printed under it, `CommSemiring UInt8`. That is the first square bracket of the card.
- The cause the search reports is one of library layout, not of truth: the ring laws hold for bytes, but Mathlib declares that instance only inside a scope, so with no scope opened the search stops at the first bracket. With the scope open, it stops at the order.
- The mathematical reason is the order: three of the order questions are false for bytes, so no honest instance can answer them, and the inequality is false too: at `a = 1`, `b = 200` the two sides are {{fact 30-meeting-mathlib/demos/BytesWrap#e1 eval}}. So the fix is not to declare the missing instances. Prove a different statement, one that is true for bytes, or work in ℕ.
:::

In both examples a law the lemma needs is false for the type, and so is its conclusion. Still, read a failed search as "no declared instance"; whether one could honestly exist is a separate question. The lab's `Fin 5`, the integers modulo 5, is a third case: a commutative ring inside a scope, as `demos/InstanceCards.lean` pins, with an order that breaks the inequality at `a = 1`, `b = 2`, where the sides are {{fact 30-meeting-mathlib/demos/InstanceCards#f1 eval}}.

### Reading Mathlib's binder lines

Many Mathlib files declare square-bracket arguments once for a whole section, with a line such as `variable {G : Type*} [Group G]`: "let `G` be a type with a group structure". `Type*` is read "type star". The fold reads the line in full.

:::deeper Reading `variable {G : Type*} [Group G]`
`demos/ReadingVariables.lean` declares the line in a section:

```lean
section
variable {G : Type*} [Group G]

theorem mul_inv_here (a : G) : a * a⁻¹ = 1 := mul_inv_cancel a

end
```

`variable` ({{lesson 01-06}}) declares arguments that every later theorem of the section takes when it uses them: an implicit type `G`, and an instance argument, a group structure on `G`. A group is a type with a multiplication that is associative, a unit `1` with `1 * a = a` and `a * 1 = a`, and for each element `a` an inverse `a⁻¹` (read "a inverse", typed `\inv`) with `a * a⁻¹ = 1` and `a⁻¹ * a = 1`. You only read this line today; {{lesson 36-00}} teaches groups.

`Type*` is a type at a size level that Lean picks and names for you. `#check` prints the name it chose, `u_1`; ignore it until chapter 41.

```lean
/-- info: ReadingVariables.mul_inv_here.{u_1} {G : Type u_1} [Group G] (a : G) : a * a⁻¹ = 1 -/
#guard_msgs in
#check mul_inv_here
```

`Sort*`, read "sort star", is the same for `Sort`, the universe that also contains propositions: `{α : Sort*}` prints as `{α : Sort u_1}` in the same demo. Chapter 41 explains levels.
:::

:::paper
The school proof of the two-squares inequality, with the facts about ℝ it uses marked. Let a and b be real numbers. The square (a − b)² is at least zero: squares are nonnegative, which needs the order and its compatibility with multiplication. Expanding the square uses the laws of + and ×, commutativity included, to get a² − 2ab + b² ≥ 0. Adding 2ab to both sides keeps the inequality: order compatible with addition. So 2ab ≤ a² + b².

That proof subtracts, which ℕ cannot do: a − b stops at zero there. A proof without subtraction covers ℕ too. Without loss of generality a ≤ b. The bracket `ExistsAddOfLE` gives a c with b = a + c. Then 2ab = 2a² + 2ac, while a² + b² = a² + (a + c)² = 2a² + 2ac + c², which is larger by c², a square and so at least zero. Every step adds or multiplies. Such a proof lets one lemma serve ℕ as well as ℝ, which is why its brackets ask for no negatives.
:::

:::not-proved
One proof of `two_mul_le_add_sq` covers every type for which Lean finds the six instances. It says nothing about a type without them: not about bytes, where the inequality is false, and not about a type that satisfies every law but has no declared instance. The instances themselves are declarations the kernel checked when Mathlib was built; the search only chooses among them. Axioms of `demos/InstanceCards.lean`, which applies the lemma over ℝ in `two_squares_real`: {{fact 30-meeting-mathlib/demos/InstanceCards axioms}}.
:::

:::from-code
Instance search resembles the compiler resolving an interface implementation for a type at compile time, as Rust does for a trait bound or Haskell for a type class constraint. The implementation is found by rules from the type, not declared on the type itself, which is why a rule such as `Field.toSemifield` can supply one structure from another. The difference from most languages: here an implementation carries proofs of laws, so no honest one exists for a type where a law fails, such as bytes and their `≤`.
:::

:::from-math
"Let R be a linearly ordered commutative semiring" at the top of a paper is the bracket list, and `variable {G : Type*} [Group G]` is "let G be a group". Mathlib states each assumption as a separate class, so a lemma asks for exactly the structure its proof uses; this is why `two_mul_le_add_sq` applies to ℕ, which is not a ring. Instance search is the formal version of "ℝ, with its usual structure". Mathlib keeps one instance per type and class, so a second structure on the same numbers gets a new type: `OrderDual ℝ` is the reals with the order reversed (`demos/InstanceCards.lean` pins its card). The hierarchy is described in Mathlib's documentation of its algebraic classes and in the chapter "Hierarchies" of [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/).
:::

## IN YOUR EDITOR

Open `math/chapters/30-meeting-mathlib/demos/RealInstances.lean` and put the cursor on the `#synth LinearOrder ℝ` line. The Infoview shows the instance the search found, the same text as the comment above the line. Move to the last `#synth` and read the trace in the Infoview: it is the text the tree in REASON was drawn from.

Then open `math/chapters/30-meeting-mathlib/examples/WhichNumbers.lean` and put the cursor at the start of line {{fact 30-meeting-mathlib/examples/WhichNumbers#r line}}, the ℝ goal. The Infoview shows:

:::state 30-meeting-mathlib/examples/WhichNumbers@r before

Rest the mouse on `two_mul_le_add_sq` in that line: the hover shows the card with its six square brackets. Then check this lesson's exercises from the repository root:

```sh
./prove check 30-04
```

To check the worked file on its own, run `./prove check math/chapters/30-meeting-mathlib/examples/WhichNumbers.lean`. Its byte and `Fin 5` goals fail on purpose; you should see:

:::expected 30-meeting-mathlib/examples/WhichNumbers

## PRACTICE

**Warm-up** (`30-04-ex1`): the two-squares inequality for ℚ (read "Q", typed `\Q`), ℤ and ℕ, one `exact` line each, then once for ℝ with every slot of the lemma written out, `@` and one `_` per square bracket, as the ℚ line in REASON does.

**Core** (`30-04-ex2`): the subtraction lemma on ℤ, then the natural-number lemmas that replace it on ℕ, where Lean finds no additive group. The search tactics are off: read the failed-to-synthesize message, then find the name by a guess or with Loogle, the README shows the pattern.

**Read the proof state** (`30-04-st`, off the clock): answer four questions about the instance tree and the `#synth` lines in `ANSWERS.toml`, then fill one slot of the lemma by name.

:::exercises

## EXPLAIN IT

Open `math/chapters/30-meeting-mathlib/NOTES.md` (run `./prove notes 30` first if it does not exist yet) and answer the three prompts under 30-04, about the Core exercise (`30-04-ex2`).

Compare your answers with "30-04 check your explanation" in `math/chapters/30-meeting-mathlib/HINTS.md`.

## CARDS

```card
id: 30-04-a
q: What are the square-bracket arguments of a Mathlib lemma, such as `[LinearOrder R]`, and who supplies them?
a: Facts about the type `R`, each an instance of a class. Lean supplies each by instance search when you apply the lemma; if one search finds nothing, the line fails with "failed to synthesize".
```

```card
id: 30-04-b
q: Why does `two_mul_le_add_sq a b` fail when `a` and `b` are bytes? Give the reason the search reports and the mathematical reason.
a: The search stops at the first bracket, `CommSemiring UInt8`, for a reason of library layout: the ring laws hold for bytes, but Mathlib declares that instance only inside a scope. The mathematical reason is the order: bytes wrap around, so three of the order questions are false, no honest instance can answer them, and the inequality itself is false on bytes.
```
