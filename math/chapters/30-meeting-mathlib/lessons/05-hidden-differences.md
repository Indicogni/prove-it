---
id: 30-05
title: Hidden differences
minutes: 40
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [simpa]
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 30-meeting-mathlib/examples/CastFixed
figures: [I96]
recall: [30-04-a, 07-02-b, 30-02-b]
skills: [search, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what the square-bracket arguments of a Mathlib lemma are, and who supplies them ({{lesson 30-04}}); what `rw` looks for in a goal ({{lesson 07-02}}); and on which side Mathlib's {{name add_le_add_left}} puts its new term ({{lesson 30-02}}). All three say the same thing from different angles. Lean works on the term you wrote, with every part of it, and not on the way the term looks on screen. This lesson is about the parts you cannot see.

## COMMIT

You have the name. {{lesson 30-03}} found `two_mul_le_add_sq`, and {{lesson 30-04}} showed which types of numbers it accepts. Now use it where many real proofs need it: on natural numbers read as real numbers. In Lean, `(m : ℝ)` is "the natural number `m`, read as a real number". That move is a **cast**: you write `(m : ℝ)`, and Lean displays it as a small arrow, `↑m`. The arrow `↑` is read "cast".

```commit
id: a
kind: choice
prompt: Your goal is `((2 * m * n : ℕ) : ℝ) ≤ (m : ℝ) ^ 2 + (n : ℝ) ^ 2`, for natural numbers `m` and `n`. The term `two_mul_le_add_sq (m : ℝ) n` proves `2 * ↑m * ↑n ≤ ↑m ^ 2 + ↑n ^ 2`. Does `exact` accept that term for the goal?
choice: x | Yes: both say the same thing about the same numbers. | misc=M37
choice: z | Yes: `exact` inserts or moves casts as needed. | misc=cast-is-invisible
choice: v | No: the numeral 2 of ℕ and the numeral 2 of ℝ differ, and that is all. | misc=numeral-is-the-difference
choice: y | No: the cast sits in another place. | correct
choice: w | Yes: Mathlib defines the cast as the inclusion of ℕ in ℝ, so the two are equal by definition. | misc=M56
feedback: x | They say the same thing about the same numbers, as mathematics. Lean does not compare meanings. It compares the two terms, and in one the product is computed in ℕ and then cast, while in the other each number is cast and the product is computed in ℝ.
feedback: z | Lean inserts a cast where a natural number stands and a real number is needed: the `n` you passed became `↑n`. It does not move a cast that is already in the goal, from outside a product onto its factors. That takes a lemma, and the LAB shows the step that applies it.
feedback: y | Right. One casts the whole product, the other multiplies casts. The two sides are equal numbers, and a lemma says so, but `exact` compares terms.
feedback: w | Unfolding a definition does not get you there. With `m` and `n` unknown, unfolding the cast has nothing to compute with, so `rfl` fails on that equation (REASON shows it). That the cast respects products takes a theorem, `Nat.cast_mul`.
feedback: v | The two 2s do differ, but they are not the whole difference. Take the 2 away: `↑(m * n)` and `↑m * ↑n` still differ, because one cast sits outside the product and the others on its factors. The 2 inside the cast is a natural-number 2 only because the whole product is computed in ℕ. The LAB's first step needs a lemma for the product as well as one for the numeral.
```

The second question is about `≥`, read "at least" and typed `\ge`. As you saw in {{lesson 07-02}}, `rw [h]` looks for the left side of `h` in the goal. `sub_nonneg` is the iff `0 ≤ a - b ↔ b ≤ a`, so `rw [sub_nonneg]` turns the goal `0 ≤ a - b` into `b ≤ a`.

```commit
id: b
kind: choice
prompt: `rw [sub_nonneg]` turns the goal `0 ≤ a - b` into `b ≤ a`. What does it do to the goal `a - b ≥ 0`?
choice: y | It fails: `rw` finds no `0 ≤ _ - _` in the goal. | correct
choice: x | The same: `≥` is another way of printing `≤`. | misc=ge-same-for-rw
choice: z | It works: Lean first flips `≥` to `≤` by itself, then rewrites. | misc=order-is-invisible
choice: v | It fails: `rw` cannot rewrite with an iff, only with an equation. | misc=rw-needs-equation
feedback: x | `a - b ≥ 0` means `0 ≤ a - b`, but it is written as a different term, with `≥` on top. Some tactics unfold it, and REASON shows that `exact` does. `rw` does not: it searches the goal as written.
feedback: y | Right. `rw` searches the goal as written for the lemma's left side, `0 ≤ _ - _`, and `a - b ≥ 0`, with `≥` on top, does not contain it.
feedback: z | `rw` does not flip comparisons. The flip is itself a lemma, `ge_iff_le`, and you apply it with its own `rw` first. Lean rewrites only what you tell it to.
feedback: v | It does fail, but not for that reason. `rw` rewrites with an iff as it does with an equation, putting one side in place of the other: the prompt's own `rw [sub_nonneg]` on `0 ≤ a - b` is one. Here it finds nothing to replace, because `0 ≤ _ - _` is not in the goal as written.
```

## LAB

:::lab proof-theater model=30-meeting-mathlib/examples/CastFixed caption="What you're looking at: the cast inequality proved in two steps, with Lean's own goal before and after each. Step with Next and Previous, or the arrow keys."
Before you step, predict: after the first step, `simp only [Nat.cast_mul, Nat.cast_ofNat]`, where do the cast arrows sit? On the whole product, on each factor, or nowhere? Then step and compare. The second step is the line commit a asked about. Does `exact` accept it now?
:::

:::reveal a
No. `demos/CastMismatch.lean` runs exactly that line, and Lean answers with a type mismatch: the term has a cast on `m` and on `n`, and the goal has one cast around `2 * m * n`. In the LAB, the first step moves the cast onto the factors, and then the same `exact` line closes the goal. REASON reads the message line by line.
:::

:::misconception M37 src=math/chapters/30-meeting-mathlib/demos/CastMismatch.lean
A lemma that looks like your goal may still not apply. What you see is a printing of the term, and the printer leaves parts out: where a cast sits, which type the numbers have (ℕ, whose subtraction stops at zero, or ℤ), which kind of set a membership is about. `exact` compares the whole terms. When a lemma "should" apply and Lean refuses, look for the hidden part first. REASON shows the tools that print it.
:::

:::reveal b
It fails. `demos/HiddenDifferences.lean` pins the message: "Did not find an occurrence of the pattern", then the pattern `0 ≤ _ - _` (with Lean's names for the two blanks), then the goal `a - b ≥ 0`. The fix is one rewrite earlier, `rw [ge_iff_le]`, which turns `a - b ≥ 0` into `0 ≤ a - b`.
:::

## REASON

### Same print, different term

If you picked "both say the same thing about the same numbers", you compared meanings, which is right on paper. Lean compares **terms**: trees of functions applied to arguments, with every part explicit. The Infoview and the error messages show a **printing** of the term, and the printer leaves parts out so that a goal stays readable: implicit arguments, instances, the type of each numeral, most of a cast.

When does Lean accept two terms as the same? When unfolding definitions turns one into the other: this is called **definitional** equality. `a ≥ b` is defined as `b ≤ a`, so unfolding `≥` makes the two identical, and `exact` accepts one for the other. Equality proved by a theorem is different. `↑(m * n) = ↑m * ↑n` holds for all `m` and `n`, but unfolding gets stuck on the variables: with `m` and `n` unknown, the definitions have nothing to compute with. So the equation needs a theorem, `Nat.cast_mul`, which Mathlib proves by induction on `n`. `demos/GeUnfolds.lean` pins both sides. In the message, `?m.11` is a blank that Lean has not filled: `rfl` proves "something equals itself", and Lean could not find one something that is both sides:

```lean src=math/chapters/30-meeting-mathlib/demos/GeUnfolds.lean
/--
error: Type mismatch
  rfl
has type
  ?m.11 = ?m.11
but is expected to have type
  ↑(m * n) = ↑m * ↑n
-/
#guard_msgs in
example (m n : ℕ) : ((m * n : ℕ) : ℝ) = (m : ℝ) * n := rfl
```

So Lean compares terms up to unfolding definitions, not up to theorems.

You met one hidden difference already. In {{lesson 30-04}}, these two lines printed the same text:

```lean src=math/chapters/30-meeting-mathlib/demos/RealInstances.lean
/-- info: two_mul_le_add_sq 3 4 : 2 * 3 * 4 ≤ 3 ^ 2 + 4 ^ 2 -/
#guard_msgs in
#check two_mul_le_add_sq 3 4

/-- info: two_mul_le_add_sq 3 4 : 2 * 3 * 4 ≤ 3 ^ 2 + 4 ^ 2 -/
#guard_msgs in
#check two_mul_le_add_sq (R := ℝ) 3 4
```

One is about natural numbers, the other about real numbers. The printer did not say which.

:::figure I96 caption="What you're looking at: three pairs of terms that print alike or almost alike. Under each card, a shaded, dashed layer shows what the printer left out: the numbers' type, the kind of set, the place of a cast." misread="identical printing means identical terms"

`exact` checks that your term's type and the goal are the same term, unfolding definitions where it needs to. So when a lemma looks right and is refused, ask what the printer is hiding. Five answers follow, each with the tool that shows it; the table at the end of REASON collects them.

:::deeper
With the option `pp.numericTypes`, Lean prints the type of every numeral. On the two `#check` lines of {{lesson 30-04}} it shows what the plain printing hides:

```lean src=math/chapters/30-meeting-mathlib/demos/NumeralsDefault.lean
/--
info: two_mul_le_add_sq (3 : ℕ) (4 : ℕ) : (2 : ℕ) * (3 : ℕ) * (4 : ℕ) ≤ (3 : ℕ) ^ (2 : ℕ) + (4 : ℕ) ^ (2 : ℕ)
-/
#guard_msgs (whitespace := lax) in
set_option pp.numericTypes true in
#check two_mul_le_add_sq 3 4
```

Without a hint, a numeral is a natural number. {{lesson 31-01}} teaches this option and the rules for numerals.
:::

### A cast in another place

A **cast** (Lean also says coercion) is a function that takes a number to the number with the same value in another type. From ℕ to ℝ it is `Nat.cast`; Lean inserts it when you write `(m : ℝ)` and prints it as one arrow. Commit a, as Lean ran it:

:::read-the-error 30-meeting-mathlib/demos/CastMismatch
- Lean underlines the `exact` line, line {{fact 30-meeting-mathlib/demos/CastMismatch first_error_line}}. The term was built; its type is the problem.
- "has type" is what the term proves: an arrow on `m` and an arrow on `n`, so each number is cast to ℝ and the product `2 * ↑m * ↑n` is computed in ℝ.
- "but is expected to have type" is the goal: one arrow, outside the parentheses. The product `2 * m * n` is computed in ℕ, and the result is cast.
- The cause: the cast sits in a different place. The two sides are equal numbers, by the lemma `Nat.cast_mul`, but different terms. The fix: move the cast first, then use the same line.
:::

The arrow is small, and the eye skips it. The option `pp.coercions false` prints the cast as the function it is, `.cast`:

```lean src=math/chapters/30-meeting-mathlib/demos/HiddenDifferences.lean
/--
info: ∀ (m n : ℕ), (OfNat.ofNat 2 * m * n).cast ≤ m.cast ^ OfNat.ofNat 2 + n.cast ^ OfNat.ofNat 2 : Prop
-/
#guard_msgs (whitespace := lax) in
set_option pp.coercions false in
#check ∀ m n : ℕ, ((2 * m * n : ℕ) : ℝ) ≤ (m : ℝ) ^ 2 + (n : ℝ) ^ 2
```

Now `.cast` is applied to the whole of `2 * m * n`. To move it, you need two cards:

```lean src=math/chapters/30-meeting-mathlib/demos/HiddenCards.lean
/-- info: Nat.cast_mul.{u_1} {α : Type u_1} [NonAssocSemiring α] (m n : ℕ) : ↑(m * n) = ↑m * ↑n -/
#guard_msgs (whitespace := lax) in
#check Nat.cast_mul

/--
info: Nat.cast_ofNat.{u_1} {R : Type u_1} {n : ℕ} [NatCast R] [n.AtLeastTwo] :
  ↑(OfNat.ofNat n) = OfNat.ofNat n
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_ofNat
```

`Nat.cast_mul`: the cast of a product is the product of the casts. `Nat.cast_ofNat`: the cast of a numeral such as `2` is the same numeral. Sums and powers have cards of the same shape:

```lean src=math/chapters/30-meeting-mathlib/demos/HiddenCards.lean
/-- info: Nat.cast_add.{u_1} {R : Type u_1} [AddMonoidWithOne R] (m n : ℕ) : ↑(m + n) = ↑m + ↑n -/
#guard_msgs (whitespace := lax) in
#check Nat.cast_add

/-- info: Nat.cast_pow.{u_1} {α : Type u_1} [Semiring α] (m n : ℕ) : ↑(m ^ n) = ↑m ^ n -/
#guard_msgs (whitespace := lax) in
#check Nat.cast_pow
```

Read from left to right, each card moves the cast inward, onto the pieces; with `←` in a `rw`, it moves the cast outward. A further card carries comparisons across, in both directions:

```lean src=math/chapters/30-meeting-mathlib/demos/HiddenCards.lean
/--
info: Nat.cast_le.{u_1} {α : Type u_1} [AddMonoidWithOne α] [PartialOrder α] [AddLeftMono α]
  [ZeroLEOneClass α] [CharZero α] {m n : ℕ} : ↑m ≤ ↑n ↔ m ≤ n
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_le
```

`simp?` ({{lesson 10-01}}) finds the list for the goal of commit a and prints the `simp only` line, here with the first two cards:

```lean src=math/chapters/30-meeting-mathlib/demos/HiddenCards.lean
/--
info: Try this:
  [apply] simp only [Nat.cast_mul, Nat.cast_ofNat]
-/
#guard_msgs in
example (m n : ℕ) : ((2 * m * n : ℕ) : ℝ) ≤ (m : ℝ) ^ 2 + (n : ℝ) ^ 2 := by
  simp?
  exact two_mul_le_add_sq (m : ℝ) n
```

That line is the LAB's first step, and after it the goal has the lemma's shape:

:::state 30-meeting-mathlib/examples/CastFixed@c1 after

The arrows sit on `m` and `n`, and the line commit a asked about closes the goal. Casts get their own lesson, {{lesson 31-02}}.

Simplify, then apply: the pair is common enough to have one tactic, {{tactic simpa}} (on the core paths, {{lesson 10-05}} introduced it). `simpa using e` simplifies the goal and the statement of the term `e` with the same lemmas, and closes the goal with `e` when the two results match:

```lean src=math/chapters/30-meeting-mathlib/demos/SimpaUsing.lean
example (m n : ℕ) : ((2 * m * n : ℕ) : ℝ) ≤ (m : ℝ) ^ 2 + (n : ℝ) ^ 2 := by
  simpa using two_mul_le_add_sq (m : ℝ) n
```

In Mathlib it is the usual last line for a goal one simplification away from a lemma or hypothesis. It also hides the step: the file no longer shows where the cast went. Where the step is the point, as in this chapter's exercises, write the `simp only` line and the `exact`.

### Two errors, one cause

The card of `sub_nonneg` ({{lesson 30-02}}) asks for `[AddGroup α]`: every number must have a negative. A teammate uses it on natural numbers:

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

Read the first error first. Lean does not stop at an error: it records it, fills the gap with a placeholder, and keeps going, so later errors often follow from an earlier one. Here the first error is instance search failing, as in {{lesson 30-04}}. The second follows from it. The lemma's `0` and `-` are built from the `AddGroup ℕ` instance that was never found, so its statement cannot be matched against the goal. Lean expands the first part where the two terms differ, here the zero, with `@` and its arguments; other differing parts, such as the `-`, can stay folded (`set_option pp.all true` shows everything). Fix the first error and the second goes with it. Two fixes work: state the fact over ℤ, where the instance exists, with each natural number cast; or use ℕ's own subtraction lemmas, which live under `Nat.`; find them with the ladder.

You can ask for the full printing yourself: `set_option pp.all true in` before a command.

```lean src=math/chapters/30-meeting-mathlib/demos/HiddenDifferences.lean
/--
info: ∀ (a b : Nat),
  @LE.le.{0} Nat instLENat (@OfNat.ofNat.{0} Nat (nat_lit 0) (instOfNatNat (nat_lit 0)))
    (@HSub.hSub.{0, 0, 0} Nat Nat Nat (@instHSub.{0} Nat instSubNat) a b) : Prop
-/
#guard_msgs (whitespace := lax) in
set_option pp.all true in
#check ∀ a b : ℕ, 0 ≤ a - b

/--
info: ∀ (a b : Int),
  @LE.le.{0} Int Int.instLEInt (@OfNat.ofNat.{0} Int (nat_lit 0) (@instOfNat (nat_lit 0)))
    (@HSub.hSub.{0, 0, 0} Int Int Int (@instHSub.{0} Int Int.instSub) a b) : Prop
-/
#guard_msgs (whitespace := lax) in
set_option pp.all true in
#check ∀ a b : ℤ, 0 ≤ a - b
```

The two statements print alike as `0 ≤ a - b`, and under `pp.all` the type behind them shows: `-` on ℕ is `instSubNat` and on ℤ `Int.instSub`. Read `pp.all` output by looking for the type and the instance names. In the editor, a hover on `a` shows its type, which is often enough. The type matters because the two subtractions are different functions:

:::two-handed code name="the unsigned subtraction"
One subtraction, `3 - 5`, in three types that all print it the same way:

```lean src=math/chapters/30-meeting-mathlib/demos/SubtractionStops.lean
#eval ((3 : ℕ) - 5, (3 : ℤ) - 5, (3 : UInt8) - 5) -- @at s1
```

Lean answers {{fact 30-meeting-mathlib/demos/SubtractionStops#s1 eval}}. ℕ stops at zero, ℤ goes below it, and a byte, an unsigned machine integer, wraps around to its largest values. So on ℕ, `0 ≤ a - b` holds for every `a` and `b` (`demos/SubtractionStops.lean` proves it) and says nothing about `b ≤ a`. `sub_nonneg` needs negatives, hence `AddGroup`.
:::

:::two-handed math name="the cast inequality"
On paper, the cast inequality needs one fact: the map from ℕ to ℝ respects products. In Lean that is `Nat.cast_mul`. Its partner for differences:

```lean src=math/chapters/30-meeting-mathlib/demos/HiddenCards.lean
/--
info: Nat.cast_sub.{u} {R : Type u} [AddGroupWithOne R] {m n : ℕ} (h : m ≤ n) :
  ↑(n - m) = ↑n - ↑m
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_sub
```

`Nat.cast_mul` has no hypothesis; `Nat.cast_sub` needs `m ≤ n`, because ℕ subtraction stops at zero: the cast of `3 - 5` is `0`, while `3 - 5` in ℝ is `-2`. A cast crosses `*` and `+` freely, and `-` only when the subtraction does not stop.
:::

### `≥` is not `≤` to `rw`

Commit b, as Lean ran it:

```lean src=math/chapters/30-meeting-mathlib/demos/HiddenDifferences.lean
/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  0 ≤ ?m.16 - ?m.17
in the target expression
  a - b ≥ 0

a b : ℝ
h : b ≤ a
⊢ a - b ≥ 0
-/
#guard_msgs in
example (a b : ℝ) (h : b ≤ a) : a - b ≥ 0 := by
  rw [sub_nonneg]
  exact h
```

`?m.16` and `?m.17` stand for the lemma's `a` and `b`, not yet matched. `rw` searched the goal as written for `0 ≤ _ - _`. If you picked "`≥` is another way of printing `≤`", you were half right: `a ≥ b` is defined as `b ≤ a` (the `rfl` line of `demos/GeUnfolds.lean` checks it), and `exact`, which unfolds definitions, accepts either:

```lean src=math/chapters/30-meeting-mathlib/demos/GeUnfolds.lean
example (a b : ℝ) (h : b ≤ a) : a - b ≥ 0 := by
  exact sub_nonneg.mpr h
```

`rw` does not unfold. The fix is `rw [ge_iff_le]` first, which turns `x ≥ y` into `y ≤ x`. Better still, state goals with `≤` and `<`, as Mathlib states `sub_nonneg`.

### A finite set is not a set

Two ways to say "below 5":

```lean src=math/chapters/30-meeting-mathlib/demos/HiddenDifferences.lean
/--
error: Application type mismatch: The argument
  h
has type
  x ∈ Set.Iio 5
but is expected to have type
  x ∈ Finset.range 5
in the application
  Finset.mem_range.mp h
-/
#guard_msgs in
example (x : ℕ) (h : x ∈ Set.Iio 5) : x < 5 := Finset.mem_range.mp h
```

`Set.Iio 5` ("interval, infinite below, open above") is a `Set`: a property, a yes-or-no test that is true of the numbers below 5. `Finset.range 5` is a finite set: an explicit list of its members, each once, which Lean can compute with, so that you can, for example, add them all up. `demos/HiddenCards.lean` asks Lean for both:

| | `Set.Iio 5` | `Finset.range 5` |
|---|---|---|
| what it is | a test: is `x < 5`? | a list without repeats: {{fact 30-meeting-mathlib/demos/HiddenCards#f1 eval}} |
| what you can do with it | ask whether a number passes | compute with it: its sum is {{fact 30-meeting-mathlib/demos/HiddenCards#f2 eval}} |
| its membership lemma | `Set.mem_Iio` | `Finset.mem_range` |

Mathlib keeps both because each does a job the other cannot: a test can describe infinitely many numbers, and a list can be summed. Same members here, different types, so each needs its own lemma. Sets come in {{lesson 32-01}}, finite sets in {{lesson 34-01}}.

### Mathlib's definition may be more general

What is a prime? Ask Lean, not your textbook:

```lean src=math/chapters/30-meeting-mathlib/demos/HiddenDifferences.lean
/--
info: def Nat.Prime : ℕ → Prop :=
fun p => Irreducible p
-/
#guard_msgs in
#print Nat.Prime
```

`#print` shows a definition's body: `Nat.Prime p` is defined as `Irreducible p`. `Irreducible` is a notion for any monoid, a type with an associative multiplication and a `1`: `p` is not a unit (a number with an inverse; in ℕ only 1), and if `p = a * b`, then `a` or `b` is a unit.

:::familiar math
Mathlib also has the ring-theoretic notion `Prime` (if `p` divides a product, it divides a factor), and in general the two differ; on ℕ they agree. Their cards and the bridge between them, `Nat.prime_iff`, are in `demos/HiddenCards.lean`.
:::

So `hp : p.Prime` does not directly say "every divisor of `p` is 1 or `p`". A **bridge lemma** does, the schoolbook one:

```lean src=math/chapters/30-meeting-mathlib/demos/HiddenDifferences.lean
/--
info: Nat.prime_def {p : ℕ} : Nat.Prime p ↔ 2 ≤ p ∧ ∀ (m : ℕ), m ∣ p → m = 1 ∨ m = p
-/
#guard_msgs (whitespace := lax) in
#check Nat.prime_def
```

:::misconception M56 src=math/chapters/30-meeting-mathlib/demos/HiddenDifferences.lean
Mathlib's definitions are often more general than the textbook's, so that one definition serves many structures. The textbook version is then a bridge lemma, such as `Nat.prime_def`. When a definition does not give you what you expect, `#print` it and look for the bridge. Chapters 32, 34 and 35 meet more.
:::

| Difference | How it shows | Tool that prints it | Fix |
|---|---|---|---|
| a cast in another place | an arrow outside or inside | the mismatch message; `pp.coercions false` | `simp?`, then its `simp only` line; or `simpa using` |
| a different type | same symbols | hover; `#check`; `pp.all` | restate the goal, or cast |
| `≥` for `≤` | `rw` cannot find its pattern | the rewrite message | `rw [ge_iff_le]` first |
| `Set` for `Finset` | a type mismatch on `∈` | `#check` | the lemma for the type you hold |
| a general definition | a field you did not expect | `#print` | the bridge lemma |

:::paper
The cast inequality on paper. Let m and n be natural numbers, and a and b the same numbers as reals. The map from ℕ to ℝ respects products, so the real number 2mn equals 2ab. By the two-squares inequality, 2ab ≤ a² + b². So 2mn ≤ m² + n² as real numbers. The step about products goes without saying on paper; in Lean it is a lemma (`Nat.cast_mul`).
:::

:::not-proved
The theorem says that one real number, the cast of the natural product 2mn, is at most another. It says nothing about computing `2 * m * n` on machine integers, where the product can wrap, nor about subtraction in ℕ, which stops at zero and does not commute with the cast. Its proof trusts `Nat.cast_mul`, `Nat.cast_ofNat` and `two_mul_le_add_sq` as Mathlib proved them. Axioms of the worked file: {{fact 30-meeting-mathlib/examples/CastFixed axioms}}.
:::

:::from-code
A cast is an implicit conversion, like an integer widening to a float. In a program, `(double)(a * b)` and `(double)a * (double)b` can differ, because `a * b` may overflow first. From ℕ to ℝ the two sides are equal, but only by a theorem you apply. `pp.all` is like reading the call after overload resolution: every hidden argument printed.
:::

:::from-math
On paper you identify ℕ with a subset of ℝ and never write the inclusion map. Lean writes it every time, as `↑`, and reasoning across it uses the facts that the inclusion respects `+`, `*` and order (`Nat.cast_add`, `Nat.cast_mul`, `Nat.cast_le`). In the same way, Mathlib defines `Nat.Prime p` as `Irreducible p`, a monoid notion; `Nat.prime_iff` connects it with the ring-theoretic `Prime p`, and `Nat.prime_def` with the schoolbook definition.
:::

## IN YOUR EDITOR

Open `math/chapters/30-meeting-mathlib/examples/CastFixed.lean` and put the cursor at the start of line {{fact 30-meeting-mathlib/examples/CastFixed#c2 line}}, the `exact two_mul_le_add_sq (m : ℝ) n` line. The Infoview shows the goal after the `simp only` step:

:::state 30-meeting-mathlib/examples/CastFixed@c1 after

Rest the mouse on `↑m` in the Infoview: the popup gives the type of that term, ℝ, while the hypotheses above say `m` is a natural number. Then delete the `simp only` line, and watch the `exact` line turn red with the message of `demos/CastMismatch.lean`; undo the deletion. Check this lesson's exercises from the repository root:

```sh
./prove check 30-05
```

To check the worked file on its own, run `./prove check math/chapters/30-meeting-mathlib/examples/CastFixed.lean`. You should see:

:::expected 30-meeting-mathlib/examples/CastFixed

## PRACTICE

**Warm-up** (`30-05-ex1`): three goals one step from a Mathlib lemma, each separated from it by a hidden difference: a `≥`, a finite set, Mathlib's prime.

**Core** (`30-05-ex2`): the cast inequality with the sum of squares cast as one number, and the cast of a natural-number difference, where the hypothesis `b ≤ a` matters.

**Stretch** (`30-05-ex3`, off the clock): prove one cast statement by two routes, crossing from ℕ to ℝ at the end or at the start, and say which instances each route used.

**Read the proof state** (`30-05-st`, off the clock): two errors, one cause. Read the two errors of `demos/NatSubHasNoGroup.lean` and the `pp.all` printing, answer four questions in `ANSWERS.toml`, among them which error to fix first, then prove the statement the teammate meant.

:::exercises

## EXPLAIN IT

Open `math/chapters/30-meeting-mathlib/NOTES.md` (run `./prove notes 30` first if it does not exist yet) and answer the three prompts under 30-05, about the Core exercise (`30-05-ex2`).

Compare your answers with "30-05 check your explanation" in `math/chapters/30-meeting-mathlib/HINTS.md`.

## CARDS

```card
id: 30-05-a
q: Name three differences that the normal printing can hide between a lemma and your goal, and the tool that shows each.
a: Where a cast sits (the type-mismatch message, or `set_option pp.coercions false`); which type the numbers have, such as ℕ, whose subtraction stops at zero, or ℤ (a hover, `#check`, or `set_option pp.all true`); a definition more general than the textbook's (`#print`).
```

```card
id: 30-05-b
q: Why does `exact sub_nonneg.mpr h` accept the goal `a - b ≥ 0`, while `rw [sub_nonneg]` fails on it?
a: `a ≥ b` is defined as `b ≤ a`, and `exact` unfolds definitions when it compares. `rw` searches the goal as written for the pattern `0 ≤ _ - _` and does not unfold `≥`. Rewrite with `ge_iff_le` first.
```
