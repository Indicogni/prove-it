---
id: 31-02
title: Casts are functions
minutes: 40
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [push_cast, norm_cast, exact_mod_cast, zify]
constructs: ["↑", Nat.cast_add, Nat.cast_mul, Nat.cast_sub, Nat.cast_div, Nat.cast_inj, Nat.cast_le, Nat.cast_lt, Int.cast_natCast]
requires: []
lens: both
lab: proof-theater
lab_model: 31-numbers-and-casts/examples/CastMoves
figures: [I29, I3102]
recall: [31-01-a, 01-02-a|01-00-a, 12-03-b]
skills: [reading-goals, search]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: which type Lean gives a numeral that has no annotation ({{lesson 31-01}}), why `(5 : Nat) - 7` and `(5 : Int) - 7` differ ({{lesson 01-02}}, or {{lesson 01-00}} on the fast lane), and why `a / a = 1` needs a guard hypothesis ({{lesson 12-03}}). All three return today. A cast carries a number from one type into another, and the subtraction of the second card decides when that trip is safe.

## COMMIT

{{lesson 31-01}} met the arrow `↑` and named it a cast. Here is what you write and what Lean prints. `((a + b : ℕ) : ℝ)` adds two natural numbers and then turns the sum into a real number; Lean prints it `↑(a + b)`. `(a : ℝ) + b` turns each number into a real number first and adds afterwards; Lean prints it `↑a + ↑b`.

```commit
id: a
kind: choice
prompt: For natural numbers `a` and `b` you hold `h : ((a + b : ℕ) : ℝ) = 5`, and the goal is `(a : ℝ) + b = 5`. Does `exact h` close the goal?
choice: x | No: `↑(a + b)` and `↑a + ↑b` are different terms here. | correct
choice: y | Yes: the arrow `↑` only marks the type, and both say that a + b is 5. | misc=M53
choice: z | Yes: both sides are the same real number for every `a` and `b`, so `exact` accepts `h`. | misc=M37
feedback: x | Right. The two sides agree as numbers, and a theorem says so, but `exact` needs the hypothesis to be the goal once definitions are unfolded, and into ℝ these two do not unfold to one term. REASON shows the function behind the arrow.
feedback: y | The arrow is not a label. It is a function, applied to `a + b` in `h` and to `a` and to `b` separately in the goal. `exact` compares the two statements after unfolding definitions, and into ℝ they stay built differently.
feedback: z | They are equal as numbers, and that is a theorem about the cast. `exact h` accepts `h` when its statement is the goal up to unfolding definitions ({{lesson 07-01}}), not when the two are equal by a theorem. Into ℝ, unfolding does not bring `↑(a + b)` and `↑a + ↑b` to one term, so a cast lemma is needed. (Into ℤ they happen to unfold to the same term; the `:::deeper` box in REASON shows it.)
```

The second question is about the range length `hi - lo` of a binary search, where `lo` and `hi` are natural numbers. The tactic {{tactic push_cast}} rewrites a goal with the laws for casts, moving each cast toward the variables.

```commit
id: b
kind: choice
prompt: `push_cast` runs on the goal `((hi - lo : ℕ) : ℤ) = (hi : ℤ) - lo`, with no hypothesis about `lo` and `hi`. What is left?
choice: x | Nothing: the cast moves inside, both sides match, and the goal closes. | misc=cast-passes-everything
choice: y | The goal as it was, `↑(hi - lo) = ↑hi - ↑lo`. | correct
choice: z | The goal `↑hi - ↑lo = ↑hi - ↑lo`, which `push_cast` leaves for you to close. | misc=cast-passes-everything
feedback: x | The cast passes through a subtraction only when `lo ≤ hi`. Try `lo = 8` and `hi = 3`: in ℕ the difference stops at 0, while in ℤ it is negative. The statement is false there, so no tactic can close it.
feedback: y | Right. `push_cast` may split the cast of a difference only when it knows `lo ≤ hi`. Without that fact it changes nothing, and the goal stays open. REASON shows the law and the fact it asks for.
feedback: z | That is what happens when `push_cast` is told `lo ≤ hi`: the lab shows it. Without that fact the cast cannot move, because the equation is false whenever `lo > hi`.
```

## LAB

:::lab proof-theater model=31-numbers-and-casts/examples/CastMoves caption="What you're looking at: four proofs about a binary search's indices lo ≤ hi, one tactic at a time, with Lean's goal before and after push_cast, zify, norm_cast and exact_mod_cast."
Before each cast tactic, say where the arrows `↑` will be after it: closer to the variables, gone, or where they were. The first proof is commit b's goal with the fact `h : lo ≤ hi` passed to `push_cast` in square brackets.
:::

:::reveal a
No. `exact h` fails with a type mismatch. `h` says something about `↑(a + b)`, the cast of the sum; the goal says something about `↑a + ↑b`, the sum of the casts. Lean reports the two types and stops. The demo below gives the message.
:::

:::read-the-error 31-numbers-and-casts/demos/SumCastMismatch
- Lean reports the error at `exact h`, on line {{fact 31-numbers-and-casts/demos/SumCastMismatch first_error_line}}: the term you offered, `h`, does not have the type the goal needs.
- "has type `↑(a + b) = 5`": in `h` the arrow sits in front of the bracket, so the sum was taken in ℕ and then cast. "but is expected to have type `↑a + ↑b = 5`": in the goal there are two arrows, one on each variable, and the sum is taken in ℝ.
- The cause is not the `exact` line. It is the way the hypothesis was stated: `((a + b : ℕ) : ℝ)` puts one cast around the sum. The two statements are equal as numbers, but proving that takes a law about the cast.
- The fixes, all taught below: `push_cast at h` and then `exact h`, which rewrites `h` into the goal's form; or `exact_mod_cast h`, which brings both to one form before it compares them.
:::

:::misconception M53 src=math/chapters/31-numbers-and-casts/demos/SumCastMismatch.lean
The arrow `↑` is not decoration. It is a function applied to whatever follows it. `↑(a + b)` applies it once, to a sum; `↑a + ↑b` applies it twice and adds the results. Different terms: equal by a theorem, and into some types also by unfolding.
:::

:::misconception M37 src=math/chapters/31-numbers-and-casts/demos/SumCastMismatch.lean
A hypothesis that looks like the goal is not always the goal. `exact h` accepts `h` when its statement is the goal up to unfolding definitions ({{lesson 07-01}}). Into ℝ, unfolding does not bring `↑(a + b) = 5` and `↑a + ↑b = 5` to one statement, so a cast lemma has to connect them. Into ℤ the same pair unfolds to one term and `exact h` passes (`demos/CastRflDependsOnTarget.lean`); what you can rely on in every type is the lemma. Hidden casts are one reason a lemma that "looks identical" does not apply; implicit types and `≤` written as `≥` are others.
:::

:::reveal b
The goal as it was. Without a fact about `lo` and `hi`, `push_cast` cannot split `↑(hi - lo)`, so it changes nothing and the goal stays open. In the lab, with `h : lo ≤ hi` given in brackets, the same goal became {{goals 31-numbers-and-casts/examples/CastMoves@s1}}, and `rfl` closed it.
:::

Here is the run without the fact, and Lean's report:

```lean src=math/chapters/31-numbers-and-casts/demos/CastSubNeedsLe.lean
theorem gap_cast (lo hi : ℕ) : ((hi - lo : ℕ) : ℤ) = (hi : ℤ) - lo := by
  push_cast
```

:::expected 31-numbers-and-casts/demos/CastSubNeedsLe

## REASON

### `↑` is a function

If you picked "the arrow only marks the type", you read `↑` as a note in the margin: this number is now real. Ask Lean to print the same terms with the arrow spelled out. The two options turn off the arrow and the dotted style, so each function appears by its full name:

```lean src=math/chapters/31-numbers-and-casts/demos/CastIsAFunction.lean
/-- info: fun a b => Nat.cast (a + b) : ℕ → ℕ → ℝ -/
#guard_msgs in
set_option pp.coercions false in
set_option pp.fieldNotation false in
#check fun (a b : ℕ) => ((a + b : ℕ) : ℝ)

/-- info: fun a b => Nat.cast a + Nat.cast b : ℕ → ℕ → ℝ -/
#guard_msgs in
set_option pp.coercions false in
set_option pp.fieldNotation false in
#check fun (a b : ℕ) => (a + b : ℝ)
```

The arrow was a function all along: `Nat.cast`, applied once to `a + b` in the first term, and twice, to `a` and to `b`, in the second.

<!-- lint-allow: number reason=the numerals describe the definition of Nat.cast (0 to 0, a step of 1 to a step of 1), not a count of Lean output -->
A **cast** is a function from one number type to another. `Nat.cast` is required to send 0 to 0 and `n + 1` to `(cast n) + 1` (laws of `AddMonoidWithOne`), so its value at `n` is `1 + ⋯ + 1`, with `n` ones, added in the target type; how it is computed depends on the target (`Int.ofNat` into ℤ, `demos/CastRflDependsOnTarget.lean`; a constant Cauchy sequence into ℝ). In ℤ, ℚ and ℝ that sum is the number you expect, 3 to 3. Lean prints every cast as `↑`, read "cast" and typed `\u`. Which cast it is depends on where the number comes from: `Nat.cast` from ℕ, `Int.cast` from ℤ, `Rat.cast` from ℚ:

```lean src=math/chapters/31-numbers-and-casts/demos/CastIsAFunction.lean
/-- info: fun k q => Int.cast k + Rat.cast q : ℤ → ℚ → ℝ -/
#guard_msgs in
set_option pp.coercions false in
set_option pp.fieldNotation false in
#check fun (k : ℤ) (q : ℚ) => (k : ℝ) + q
```

You rarely write a cast yourself. When a type does not fit, Lean inserts one, and a cast Lean inserts by itself is called a **coercion**. Where it goes depends on where the mismatch is. Draw an expression as a tree: the last operation sits at the top, the *root*, and the variables and numerals sit at the ends of the branches, the *leaves*. Here are `↑(a + b)` and `↑a + ↑b`:

```text
  ↑(a + b)        ↑a + ↑b

     ↑               +
     |              / \
     +             ↑   ↑
    / \            |   |
   a   b           a   b
```

In `(a + b : ℝ)` the variables are natural numbers and the sum must be real, so Lean casts at the leaves, the variables `a` and `b` themselves. In `((a + b : ℕ) : ℝ)` the sum itself is natural, so the cast goes around the result, at the root. From here on, this lesson says cast for both.

:::fold Write something before opening: how does Lean print `((n : ℤ) : ℝ)` for a natural number `n`, and how many functions does it apply?
Two: `Nat.cast` from ℕ to ℤ, then `Int.cast` from ℤ to ℝ. Lean prints two arrows:

```lean src=math/chapters/31-numbers-and-casts/demos/CastIsAFunction.lean
/-- info: fun n => ↑↑n : ℕ → ℝ -/
#guard_msgs in
#check fun (n : ℕ) => ((n : ℤ) : ℝ)
```
:::

### The cast ladder

:::figure I29 caption="What you're looking at: the casts between ℕ, ℤ, ℚ and ℝ as functions, then two squares: for addition the two paths always meet; for subtraction they miss when lo > hi." misread="`↑` is decoration"

Each step up the ladder is a function, and a function can be applied before or after an operation. That gives two paths from `a` and `b` to a real number: add in ℕ and cast the sum, or cast each and add in ℝ. For `a = 3`, `b = 4` both paths give 7. A **commuting square** is the name for two such paths that always end at the same place. For subtraction the paths can miss: with `lo = 8` and `hi = 3`, subtracting in ℕ and casting gives 0, while casting and subtracting gives −5. Whether a square commutes is a theorem about the cast, and the theorem may ask for a fact first.

Here are the laws, as Lean states them. `{R : Type u_1}` says the lemma works for any target type `R`. Each bracket, such as `[AddMonoidWithOne R]`, is a requirement on `R`, as in "let R be a ring of characteristic zero" ({{lesson 30-04}} showed how Lean finds them for ℝ). `[CharZero R]`, on the cards for {{name Nat.cast_inj}} and {{name Nat.cast_le}} further down, carries a real condition:

```lean src=math/chapters/31-numbers-and-casts/demos/CastLemmas.lean
/-- info: Nat.cast_add.{u_1} {R : Type u_1} [AddMonoidWithOne R] (m n : ℕ) : ↑(m + n) = ↑m + ↑n -/
#guard_msgs (whitespace := lax) in
#check Nat.cast_add

/-- info: Nat.cast_mul.{u_1} {α : Type u_1} [NonAssocSemiring α] (m n : ℕ) : ↑(m * n) = ↑m * ↑n -/
#guard_msgs (whitespace := lax) in
#check Nat.cast_mul

/--
info: Nat.cast_sub.{u} {R : Type u} [AddGroupWithOne R] {m n : ℕ} (h : m ≤ n) :
  ↑(n - m) = ↑n - ↑m
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_sub

/--
info: Nat.cast_div.{u_1} {K : Type u_1} [DivisionSemiring K] {m n : ℕ} (hnm : n ∣ m) (hn : ↑n ≠ 0) :
  ↑(m / n) = ↑m / ↑n
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_div
```

| Operation | Law | The fact it asks for |
|---|---|---|
| `+` | `Nat.cast_add` | none |
| `*` | `Nat.cast_mul` | none |
| `-` | `Nat.cast_sub` | `h : m ≤ n` |
| `/` | `Nat.cast_div` | `n ∣ m` (read "n divides m") and `↑n ≠ 0` (division by zero is {{lesson 31-04}}'s subject) |

Addition and multiplication pass through a cast with no condition. Subtraction and division do not, because in ℕ they are not the operations of ℝ: `-` stops at 0 ({{lesson 01-02}}, or {{lesson 01-00}} on the fast lane) and `/` rounds down. Commit b's goal failed on that row: without `lo ≤ hi`, the two paths of the subtraction square end at different integers.

<!-- lint-allow: number reason=clock arithmetic modulo 5: the numerals are the example's inputs, and the cast's value is pinned in the fence below -->
Three more cards close the ladder. The first says that the two routes from ℕ to ℝ agree. The other two say that a cast into ℤ, ℚ or ℝ loses nothing: different natural numbers stay different, and order is kept. Both carry `[CharZero R]`, read "R has characteristic zero": no sum `1 + 1 + ⋯ + 1` in `R` comes back to 0. That condition is not decoration. In clock arithmetic modulo 5, the type `ZMod 5`, five steps of 1 come back to 0, so the cast of 5 is 0, the same as the cast of 0 (the last pin of `CastLemmas.lean`):

```lean src=math/chapters/31-numbers-and-casts/demos/CastLemmas.lean
/-- info: 0 -/
#guard_msgs in
#eval ((5 : ℕ) : ZMod 5)
```

ℤ, ℚ and ℝ have characteristic zero, so the cards apply to every cast in this chapter.

```lean src=math/chapters/31-numbers-and-casts/demos/CastLemmas.lean
/-- info: Int.cast_natCast.{u} {R : Type u} [AddGroupWithOne R] (n : ℕ) : ↑↑n = ↑n -/
#guard_msgs (whitespace := lax) in
#check Int.cast_natCast

/--
info: Nat.cast_inj.{u_1} {R : Type u_1} [AddMonoidWithOne R] [CharZero R] {m n : ℕ} :
  ↑m = ↑n ↔ m = n
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_inj

/--
info: Nat.cast_le.{u_1} {α : Type u_1} [AddMonoidWithOne α] [PartialOrder α] [AddLeftMono α]
  [ZeroLEOneClass α] [CharZero α] {m n : ℕ} : ↑m ≤ ↑n ↔ m ≤ n
-/
#guard_msgs (whitespace := lax) in
#check Nat.cast_le
```

`↔` is read "if and only if". `Nat.cast_inj` says the cast into a type of characteristic zero is **injective**: two natural numbers with equal casts were equal to begin with. `Nat.cast_le` says it keeps `≤` (read "is at most") in both directions. These two are why a fact can travel from ℕ to ℝ and back, which the tactics below do for you.

:::deeper
Into ℤ, `rfl` proves that the cast of a sum is the sum of the casts, and `exact h` accepts commit a's hypothesis for commit a's goal; into ℚ and into ℝ, the same `rfl` fails (`demos/CastRflDependsOnTarget.lean`):

```lean src=math/chapters/31-numbers-and-casts/demos/CastRflDependsOnTarget.lean
theorem cast_add_int (a b : ℕ) : ((a + b : ℕ) : ℤ) = (a : ℤ) + b := by
  rfl

theorem exact_into_int (a b : ℕ) (h : ((a + b : ℕ) : ℤ) = 5) : (a : ℤ) + b = 5 := by
  exact h

theorem cast_add_rat (a b : ℕ) : ((a + b : ℕ) : ℚ) = (a : ℚ) + b := by
  rfl

theorem cast_add_real (a b : ℕ) : ((a + b : ℕ) : ℝ) = (a : ℝ) + b := by
  rfl
```

Lean accepts the first two and reports on line {{fact 31-numbers-and-casts/demos/CastRflDependsOnTarget first_error_line}}, and again for ℝ, that the two sides are not definitionally equal. A cast is a function with a definition, and the definition depends on the target. Into ℤ it wraps the natural number as a nonnegative integer (`Int.ofNat`), and integer addition of two wrapped naturals is defined as the wrapped sum, so both sides compute to one term. Into ℚ a number is a fraction in lowest terms, and into ℝ a Cauchy sequence of them ({{lesson 31-01}}); there the two sides do not reduce to one term, although ℚ's addition is an ordinary function you can run. Of this chapter's targets, only ℤ lets `rfl` do it on variables. The lemma {{name Nat.cast_add}} works for every target, and it is what the tactics use.
:::

### Four tactics, two directions

Four tactics rewrite with these laws for you. They differ in the direction they move the arrows and in what they need.

:::figure I3102 caption="What you're looking at: push_cast moving casts down to the leaves; norm_cast moving them up, then removing them from both sides; below, zify going from ℕ to ℤ only, exact_mod_cast between ℕ and ℤ, ℚ or ℝ both ways." misread="the cast tactics are interchangeable"

**{{tactic push_cast}}** moves every cast toward the variables, using the laws of the table. It only rewrites. It does not close a goal, even when the two sides end up identical:

```lean src=math/chapters/31-numbers-and-casts/demos/PushCastDoesNotClose.lean
theorem sum_cast (a b : ℕ) : ((a + b : ℕ) : ℝ) = (a : ℝ) + b := by
  push_cast

theorem self_eq (x : ℝ) : x = x := by
  push_cast
```

:::expected 31-numbers-and-casts/demos/PushCastDoesNotClose

Follow it with a move that finishes: `rfl`, `exact`, or `simp` ({{lesson 10-01}}). For a subtraction, give it the fact in square brackets, `push_cast [h]`, as in the lab's first proof.

**{{tactic norm_cast}}** goes the other way. It moves casts up toward the root of each side and, when both sides are casts of the same type, removes them, so that `(mid lo hi : ℤ) ≤ hi` becomes a goal about natural numbers:

:::state 31-numbers-and-casts/examples/CastMoves@s5 both

At the end it tries `trivial` ({{lesson 03-02}}), so when what is left is a hypothesis, or anything else `trivial` closes, the goal is done.

**{{tactic exact_mod_cast}}** `h` is `exact h` with a cast normalisation first: it brings both `h` and the goal to the form `norm_cast` gives, then compares. A fact proved in ℕ proves its cast in ℤ or ℝ, and a fact about casts proves the fact in ℕ. Both directions are in this lesson: the lab's last proof goes from ℤ down to ℕ, and the Pythagorean triple goes from ℕ up to ℝ.

**{{tactic zify}}** restates a goal about natural numbers as a goal about integers, where subtraction obeys the laws you know from school. It turns a subtraction `a - b` into `↑a - ↑b` only when it is given `b ≤ a`:

```lean src=math/chapters/31-numbers-and-casts/demos/ZifyNeedsTheFact.lean
theorem gap_add (lo hi : ℕ) : hi - lo + lo = hi := by
  zify
```

:::expected 31-numbers-and-casts/demos/ZifyNeedsTheFact

`zify` cast the goal into ℤ, but `↑(hi - lo)` stayed whole, so the new goal is as hard as the old one. With `zify [h]` the difference splits; in the lab, `zify [h1, h2]` split both differences of a range cut in two. `zify` rewrites with `simp only`, so when the rewritten goal is reflexive it is closed: `gap_cast_of_le`, last in the same demo, is the cast of the range length with nothing after `zify [h]`.

Which tactics find the fact on their own? `demos/CastTacticsAndTheContext.lean` puts `h : lo ≤ hi` in the context and runs each tactic with nothing in brackets:

:::expected 31-numbers-and-casts/demos/CastTacticsAndTheContext

`push_cast` and `zify` left the cast whole: they use only the laws and the facts they are given. `norm_cast` and `exact_mod_cast` (the theorems `gap_norm` and `gap_exact`) have no error: they look for the fact in the context. `qify`, which {{lesson 31-04}} adds, behaves like `zify` (`demos/QifyNeedsTheFacts.lean`).

| Tactic | Moves casts | Closes the goal? | For `-` and `/` |
|---|---|---|---|
| `push_cast` | down, toward the variables | no, it only rewrites | the fact in brackets: `push_cast [h]` |
| `norm_cast` | up, then off both sides | when `trivial` finishes what is left | finds it in the context |
| `exact_mod_cast h` | up, in `h` and the goal | yes, or it fails | finds it in the context |
| `zify` | from ℕ into ℤ | when the rewritten goal is reflexive (it runs `simp only`) | the fact in brackets: `zify [h]` |
| `qify` ({{lesson 31-04}}) | from ℕ or ℤ into ℚ | when the rewritten goal is reflexive (it runs `simp only`) | the facts in brackets: `qify [h]` |

:::two-handed code name="the range length"
A binary search keeps indices `lo` and `hi` in ℕ, and its range length is `hi - lo`. In ℤ the same length is `↑hi - ↑lo`, and the two agree only when `lo ≤ hi`:

```lean src=math/chapters/31-numbers-and-casts/examples/CastMoves.lean
/-- The range length, cast into `ℤ`, against the difference of the casts. -/
theorem range_len_int (lo hi : ℕ) (h : lo ≤ hi) : ((hi - lo : ℕ) : ℤ) = (hi : ℤ) - lo := by
  push_cast [h] -- @at s1
  rfl -- @at s2
```

Drop `h` and the claim is false. With `lo = 8` and `hi = 3`, the two sides evaluate to two different integers:

```lean src=math/chapters/31-numbers-and-casts/demos/CastSubNeedsLe.lean
/-- info: 0 -/
#guard_msgs in
#eval ((3 - 8 : ℕ) : ℤ)

/-- info: -5 -/
#guard_msgs in
#eval (3 : ℤ) - 8
```

The first is a length that was cut off at zero; the second is the honest difference. Code that casts a length computed in ℕ inherits the cut.
:::

:::two-handed math name="the Pythagorean triple"
3, 4, 5 is a Pythagorean triple: `3 ^ 2 + 4 ^ 2 = 5 ^ 2` (`^` is read "to the power"). A triple of natural numbers stays a triple as real numbers, and the proof is one cast tactic:

```lean src=math/chapters/31-numbers-and-casts/examples/TripleAcrossTypes.lean
/-- A Pythagorean triple of natural numbers is still one after the cast into `ℝ`. -/
theorem pythag_real (a b c : ℕ) (h : a ^ 2 + b ^ 2 = c ^ 2) :
    (a : ℝ) ^ 2 + (b : ℝ) ^ 2 = (c : ℝ) ^ 2 := by
  exact_mod_cast h -- @at p1
```

`exact_mod_cast` moves the goal's casts up through `^` and `+`, which needs no fact, and removes them from both sides, as `Nat.cast_inj` allows. What is left is `h` itself. The Warm-up carries the triple back, from ℝ to ℕ.
:::

The Pythagorean triple's state right before `exact_mod_cast`: the hypothesis in ℕ, the goal in ℝ.

:::state 31-numbers-and-casts/examples/TripleAcrossTypes@p1 before

If you picked "nothing is left" or the goal with two differences in commit b, you let the cast through a subtraction with no fact: the table's `-` row asks for one.

:::from-code
The bracketed classes on the cards work like trait or interface bounds on a generic type parameter. A cast is an explicit conversion, like `(double) n` in C or `float(n)` in Python, but exact: ℕ to ℤ never overflows or truncates, since both are unbounded. The lossy direction, ℤ to ℕ, is a different function, `Int.toNat`, which sends every negative integer to 0; it is not a cast, and this lesson does not use it. The trap is the operation before the cast: in `(hi - lo) as i64` with unsigned `hi` and `lo`, the subtraction has already wrapped around, or panicked, before the cast runs.
:::

:::from-math
ℕ ⊂ ℤ ⊂ ℚ ⊂ ℝ are not literal subsets in Lean; the casts play the role of the inclusions, as maps. `Nat.cast_add` and {{name Nat.cast_mul}} say that they respect `+` and `×`, `Nat.cast_inj` that they are injective, and `Nat.cast_le` that they preserve and reflect order. The inclusion ℕ → ℤ does not respect truncated subtraction, which is not a ring operation; {{name Nat.cast_sub}} is the fact that it does on the pairs where truncation never happens.
:::

:::paper
The range length, as you would write it. Let lo ≤ hi be natural numbers, and let d be hi − lo computed in ℕ. Since lo ≤ hi, no truncation happens, so d + lo = hi. Casting both sides into ℤ keeps the equation, since the cast respects addition, so d = hi − lo as integers too. Without lo ≤ hi this fails: in ℕ, 3 − 8 is 0, while in ℤ it is −5.
:::

:::not-proved
The cast lemmas are Mathlib theorems, checked by the kernel when Mathlib was built; this lesson trusts their statements as printed on the pin. `range_len_int` speaks of ℕ and ℤ, which are unbounded. It says nothing about fixed-width machine integers, where `hi - lo` can wrap around or overflow, and a program's `int` is not `ℤ`. Without `lo ≤ hi` it says nothing at all. Axioms of the range length: {{fact 31-numbers-and-casts/examples/CastMoves axioms}}.
:::

## IN YOUR EDITOR

Open `math/chapters/31-numbers-and-casts/examples/CastMoves.lean` and put the cursor at the end of the `zify [h1, h2]` line (line {{fact 31-numbers-and-casts/examples/CastMoves#s3 line}}). The Infoview shows:

:::state 31-numbers-and-casts/examples/CastMoves@s3 after

Every subtraction is now a subtraction of integers, and `omega` finishes on the next line. Delete `h1` from the brackets and see which difference stays whole. Then check this lesson's exercises from the repository root:

```sh
./prove check 31-02
```

To check the worked file on its own, run `./prove check math/chapters/31-numbers-and-casts/examples/CastMoves.lean`. You should see:

:::expected 31-numbers-and-casts/examples/CastMoves

## PRACTICE

**Warm-up** (`31-02-ex1`): the file supplies `pythag_real`, the Pythagorean triple carried into ℝ. Adapt it four times: into ℤ, back from ℝ to ℕ, a sum under one cast solved for one term, and a subtraction under a cast. Predict where the model's move has to change.

**Core** (`31-02-ex2`): three blank proofs about the range length and the midpoint, cast into ℝ. Prove that the range length plus `lo` is `hi` when `lo ≤ hi`, prove that the fact cannot be dropped, and bound `(lo + hi) / 2` by `hi`.

**Read the proof state** (`31-02-st`, off the clock): two demos left a cast whole. Read their goals and say what is stuck, which fact is missing, and why.

:::exercises

## EXPLAIN IT

Open `math/chapters/31-numbers-and-casts/NOTES.md` (run `./prove notes 31` first if it does not exist yet) and answer the three prompts under 31-02, about the Core exercise (`31-02-ex2`).

Compare your answers with "31-02 check your explanation" in `math/chapters/31-numbers-and-casts/HINTS.md`.

## CARDS

```card
id: 31-02-a
q: What is `↑` in a goal, and why is `↑(a + b) = ↑a + ↑b` something Lean needs a reason for?
a: A cast: a function such as `Nat.cast`, applied to what follows it. `↑(a + b)` applies it to a sum, `↑a + ↑b` to each number; they are different terms, equal by a theorem (`Nat.cast_add`). Into ℚ and ℝ they do not unfold to one term, so `exact` refuses. Into ℤ they happen to, but the lemma is what works for every target.
```

```card
id: 31-02-b
q: Which cast tactic moves casts toward the variables, which removes them, and what must you give either one before it can handle `a - b` on ℕ?
a: `push_cast` moves them toward the variables; `norm_cast` moves them up and removes them. Both need `b ≤ a`: `push_cast [h]` takes it in brackets, `norm_cast` finds it in the context. Without it the cast of the difference stays whole.
```
