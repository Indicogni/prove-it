---
id: 30-02
title: Names you can guess
minutes: 39
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [mul_comm, mul_pos, sq_nonneg, lt_of_le_of_lt, le_of_lt, sub_nonneg, max_le, max_le_iff, add_le_add_left, add_le_add_right, le_refl, le_trans]
requires: []
lens: both
lab: tactic-predictor
lab_model: 30-meeting-mathlib/examples/GuessedNames
figures: [I27, I3021]
recall: [07-02-a, 11-03-b, 03-04-b]
skills: [search, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `rw [h]` looks for in the goal ({{lesson 07-02}}), what the name `Nat.dvd_mul_right_of_dvd` promises ({{lesson 11-03}}), and how to read `Nat.dvd_trans hab hbc` aloud ({{lesson 03-04}}). The second matters most today. Core Lean's names already spell their statements; this lesson reads Mathlib's names the same way, at a scale where reading is the only way to keep up.

## COMMIT

The chapter opened with the two-squares inequality, `2 * a * b ≤ a ^ 2 + b ^ 2` for real numbers `a` and `b`, and asked for the name of the Mathlib fact that proves it. Mathlib states facts like that once, for every kind of number where they hold. A fact stated once for every kind of number carries no `Nat.` or `Real.` in front of its name; facts about one type, or about that type's own definitions, do. Start with a smaller fact.

```commit
id: a
kind: choice
prompt: Mathlib proves `0 < a → 0 < b → 0 < a * b` once, for every kind of number with `0`, `*` and `<` that behave as they do on ℝ (ℚ and ℤ are two more). Which name is it most likely to have?
choice: y | `pos_pos_mul_pos` | misc=name-reads-hypotheses
choice: z | None you could guess: each name is looked up or memorized. | misc=M50
choice: w | `mul_pos_of_pos_of_pos` | misc=name-lists-every-hypothesis
choice: x | `mul_pos` | correct
feedback: x | Right. The name spells the conclusion, `0 < a * b`: `mul` for the product, `pos` for "greater than zero". The two hypotheses are not in the name at all; the `#check` card lists them.
feedback: y | That puts the hypotheses first and the conclusion last. Mathlib's names run the other way: the conclusion comes first, and hypotheses, when they are named at all, come after `_of_`. On the course's pin, `pos_pos_mul_pos` is an unknown name.
feedback: z | Mathlib is far too large to memorize, and you do not have to. Its names are built by a published convention from the statement itself, so you can read a statement into a name, then ask Lean whether that name exists and what it says.
feedback: w | Good order: conclusion first, then each hypothesis after `_of_`. But hypotheses are often left out when the conclusion already identifies the lemma, and here it does. On the course's pin, `mul_pos_of_pos_of_pos` is an unknown name.
```

The second question is about a name that exists and still surprises.

```commit
id: b
kind: choice
prompt: Mathlib's card for `add_le_add_left` reads: from `bc : b ≤ c` and any `a`, it proves `b + a ≤ c + a`. Your goal is `z + x ≤ z + y`, and you hold `h : x ≤ y`. What does `exact add_le_add_left h z` do?
choice: x | It closes the goal: `left` says `z` goes on the left, as in the goal. | misc=left-names-the-side
choice: z | It closes the goal: Lean treats `z + x` and `x + z` as the same. | misc=order-is-invisible
choice: y | Lean reports a type mismatch: the term and the goal differ. | correct
choice: v | Lean reports an error: the lemma wants `z` before `h`, so the arguments are in the wrong order. | misc=refusal-means-argument-order
feedback: y | Right. With your terms in its slots, the card proves `x + z ≤ y + z`. `exact` compares that with the goal as written, and the two differ on both sides.
feedback: x | The word in a name is not a promise about your goal. Substitute into the card: `h` fills `bc`, so the card's `b` is your `x` and its `c` is your `y`; its `a` is your `z`. The card then proves `x + z ≤ y + z`, with `z` on the right.
feedback: z | `z + x` and `x + z` are equal numbers, by a lemma (`add_comm`), but they are different expressions. `exact` asks whether the term's type is the goal as written, and here it is not.
feedback: v | Lean does refuse the line, but not for the order of the arguments. The card lists `(bc : b ≤ c)` first and `(a : α)` second, so `h` then `z` is the order it asks for, and the term is built. The refusal is about what that term proves: `x + z ≤ y + z`, with `z` on the right.
```

## LAB

:::lab tactic-predictor model=30-meeting-mathlib/examples/GuessedNames caption="What you're looking at: two goals, the two-squares inequality and z added on the left of x ≤ y, each with candidate lines that use a guessed name; Lean ran every candidate, and the lab shows what each did."
For each goal, predict before you look: does the candidate close the goal, or fail, and with which message? The first goal's candidates are guesses and near misses: names built from the convention, and real lemmas about squares. The second goal's are the lemmas of commit b. Read every error: REASON explains each kind.
:::

:::reveal a
{{name mul_pos}}. Its card, from the chapter's file of cards:

```lean src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
/--
info: mul_pos.{u_1} {α : Type u_1} [MulZeroClass α] {a b : α} [Preorder α] [PosMulStrictMono α]
  (ha : 0 < a) (hb : 0 < b) : 0 < a * b
-/
#guard_msgs (whitespace := lax) in
#check mul_pos
```

A card is long, and most of it is for later. The names in square brackets are conditions Lean checks for you about the type `α`, as a generic function in a programming language can require `T: Ord + Mul` of its type parameter; {{lesson 30-04}} reads them. For now, read past the last colon: the conclusion, `0 < a * b`. The two guesses that spell more, `pos_pos_mul_pos` and `mul_pos_of_pos_of_pos`, print "Unknown identifier" (`demos/GuessCards.lean`). REASON reads the rest of the card.
:::

:::misconception M50 src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
You do not memorize Mathlib. Its names follow a convention, published on Mathlib's naming page, that turns a statement into a name. So the work is to read the statement you need, spell it, and let `#check` confirm or correct the spelling. When the convention does not reach, the search ladder of {{lesson 30-03}} finds the rest.
:::

:::reveal b
A type mismatch. Put your terms into the card's slots:

| Card slot | Your term |
|---|---|
| `bc : b ≤ c` | `h : x ≤ y` |
| `b` | `x` |
| `c` | `y` |
| `a` | `z` |

The card's conclusion `b + a ≤ c + a` becomes `x + z ≤ y + z`: `z` on the right. The lab's second goal ran exactly this line, and Lean says the same. `add_le_add_right h z` closes the goal. REASON reads the error line by line, and shows a core lemma whose `left` means the opposite side.
:::

## REASON

### A name reads the conclusion

If you picked "none you could guess", you treated Mathlib's names as arbitrary labels. They are not. Mathlib is the community's library of formalized mathematics, and its contributors name each lemma by a written convention: [Mathlib's naming page](https://mathlib.org/contribute/naming.html). Its first rule is the one {{lesson 11-03}} gave for core Lean: the name describes the **conclusion**, a word for each symbol, in the order the symbols are written. The page's dictionary gives `mul` for `*`, `add` for `+`, `le` for `≤` (read "at most", typed `\le`), `lt` for `<`, `pow` for `^` (read "to the power"), `dvd` for `∣`.

Before decoding more names, read a whole card. `#check` prints a name, then its arguments, then a colon and the statement. Here is commit a's card again, in its parts:

:::figure I3021 caption="What you're looking at: the card of mul_pos cut into its parts, from the name to the conclusion after the last colon; each part says who supplies that argument." misread="every argument on a card is one you must write"

A card has four kinds of part, and the brackets around each argument say who supplies it:

- `{α : Type u_1}`: the lemma works for any type `α`. Curly braces mean Lean fills the argument in for you, from the goal. (`.{u_1}` after the name is a size level for types, which Lean picks; ignore it here.)
- The square brackets: conditions on `α`, such as having a `0` and a `*`. Lean finds these by itself too; {{lesson 30-04}} shows how. ℝ meets all of them.
- `{a b : α}`: the two numbers, in braces again. Lean reads them off the hypotheses you pass.
- `(ha : 0 < a) (hb : 0 < b)`: the arguments you pass, in round brackets. After the last colon: the statement, `0 < a * b`.

The parts need not come in this order: on this card `{a b : α}` sits between two square brackets, and other cards interleave them too. Read each argument by its brackets, not by its place.

So `mul_pos hx hy` needs only the two hypotheses: Lean works out `α`, `a` and `b` from their types. Name and statement read in the same order: `mul` is the product, `pos` says it is positive.

:::figure I27 caption="What you're looking at: two Mathlib names cut into tokens, each token pointing at the symbols it spells, then the loop that uses them: guess, #check, use, and back to guessing when the card disagrees." misread="names are arbitrary"

A Mathlib name has no `Nat.` or `Real.` in front when one lemma covers many types. {{name mul_comm}} is the commutativity of `*` for every type whose `*` commutes, and `two_mul` follows the equation rule of {{lesson 07-02}}: the name spells the left side.

```lean src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
/-- info: mul_comm.{u_1} {G : Type u_1} [CommMagma G] (a b : G) : a * b = b * a -/
#guard_msgs in
#check mul_comm

/-- info: two_mul.{u} {α : Type u} [NonAssocSemiring α] (n : α) : 2 * n = n + n -/
#guard_msgs in
#check two_mul
```

`[CommMagma G]` reads "`G` has a `*` that commutes"; nothing more is needed for `a * b = b * a`. So the same name works on ℕ, ℤ and ℝ.

The same decoding, once on lists and once on numbers:

:::two-handed code name="the list lemma"
A core name, decoded token by token: `List.` is the type the fact is about, `length` the outer function, `append` the operation inside it (`++`, joining two lists). The statement is "the length of an append".

```lean src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
/--
info: List.length_append.{u} {α : Type u} {as bs : List α} : (as ++ bs).length = as.length + bs.length
-/
#guard_msgs (whitespace := lax) in
#check List.length_append
```

Its arguments are all in curly braces, so `exact` uses the bare name and Lean reads `as` and `bs` off the goal:

```lean src=math/chapters/30-meeting-mathlib/examples/GuessedNames.lean
theorem length_of_append (xs ys : List ℕ) : (xs ++ ys).length = xs.length + ys.length := by
  exact List.length_append -- @at l1
```
:::

:::two-handed math name="the positivity lemma"
`mul_pos` is "a product is positive": `mul` for the product, `pos` for "greater than zero". A square is a product, so the same lemma, given the same hypothesis twice, proves that a positive number's square is positive:

```lean src=math/chapters/30-meeting-mathlib/examples/GuessedNames.lean
theorem square_pos (x : ℝ) (hx : 0 < x) : 0 < x * x := by
  exact mul_pos hx hx -- @at p1
```
:::

### `_of_` names the hypotheses

When a name needs its hypotheses to tell two lemmas apart, it lists them after `of`, "in the order they appear, *not* reverse order", as the naming page puts it. So {{name lt_of_le_of_lt}} reads: a `<` conclusion, from a `≤`, from a `<`.

```lean src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
/--
info: lt_of_le_of_lt.{u_1} {α : Type u_1} [Preorder α] {a b c : α} (hab : a ≤ b) (hbc : b < c) : a < c
-/
#guard_msgs (whitespace := lax) in
#check lt_of_le_of_lt

/-- info: le_of_lt.{u_1} {α : Type u_1} [Preorder α] {a b : α} (hab : a < b) : a ≤ b -/
#guard_msgs in
#check le_of_lt
```

The order of the words is the order of the arguments: `lt_of_le_of_lt hab hbc` takes the `≤` first. The page also says the hypotheses "are often omitted". That is why `mul_pos` names none: "a product is positive" already picks out one lemma. If you picked `mul_pos_of_pos_of_pos`, you applied the `_of_` rule where the convention does not ask for it.

A lemma applied to its arguments is itself a proof, so it can be the argument of another lemma. Three positive numbers have a positive product, because `a * b * c` is `(a * b) * c`, a product of two things:

```lean src=math/chapters/30-meeting-mathlib/examples/GuessedNames.lean
theorem triple_pos (a b c : ℝ) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) : 0 < a * b * c := by
  exact mul_pos (mul_pos ha hb) hc -- @at t1
```

Read it from the inside out. The inner term `mul_pos ha hb` proves `0 < a * b`. Written as two steps, with the inner term named first, the state shows it:

```lean src=math/chapters/30-meeting-mathlib/examples/GuessedNames.lean
  have hab := mul_pos ha hb -- @at t2
  exact mul_pos hab hc -- @at t3
```

:::state 30-meeting-mathlib/examples/GuessedNames@t2 after

The outer `mul_pos` then takes that fact as its first hypothesis and `hc` as its second.

### `pos`, `nonneg`, and comparisons with zero

Comparisons with zero have short words of their own: `pos` for `0 < x`, `nonneg` for `0 ≤ x`, and on the other side of zero `neg` for `x < 0` and `nonpos` for `x ≤ 0`. The naming page prefers them to `zero_lt` and `zero_le`. So "a square is at least zero" is {{name sq_nonneg}}:

```lean src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
/--
info: sq_nonneg.{u} {R : Type u} [Semiring R] [LinearOrder R] [ExistsAddOfLE R] [PosMulMono R]
  [AddLeftMono R] (a : R) : 0 ≤ a ^ 2
-/
#guard_msgs (whitespace := lax) in
#check sq_nonneg
```

:::fold Write something before opening: guess the name for "a sum of two positive numbers is positive", then predict its card.
`add_pos`, by the same rule as `mul_pos`. The name exists, and its card is not the statement you predicted:

```lean src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
/--
info: add_pos.{u_1} {α : Type u_1} {a b c : α} [AddZeroClass α] [Preorder α] [AddLeftStrictMono α] (hbc : b < c)
  (ha : 0 < a) : b < c + a
-/
#guard_msgs (whitespace := lax) in
#check add_pos
```

On this pin it proves `b < c + a` from `b < c` and `0 < a`: a more general fact. When `b` is `0`, it is the statement you expected, and `add_pos hx hy` still proves `0 < x + y` (`demos/GuessCards.lean`). A name that exists is a name, not a statement. Only the card says what you get.
:::

### `_iff`, and iffs without it

`↔` is read "if and only if" and typed `\iff`; its word in names is `iff`. Here is a one-way lemma beside its iff form:

```lean src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
/--
info: max_le.{u_1} {α : Type u_1} [LinearOrder α] {a b c : α} (h₁ : a ≤ c) (h₂ : b ≤ c) : max a b ≤ c
-/
#guard_msgs (whitespace := lax) in
#check max_le

/--
info: max_le_iff.{u_1} {α : Type u_1} [LinearOrder α] {a b c : α} : max a b ≤ c ↔ a ≤ c ∧ b ≤ c
-/
#guard_msgs (whitespace := lax) in
#check max_le_iff
```

{{name max_le}} takes two facts and gives one. {{name max_le_iff}} states both directions. As in {{lesson 05-04}}, you use an iff by taking one direction out of it: `.mp` from left to right, `.mpr` from right to left. Now read this card:

```lean src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
/--
info: sub_nonneg.{u} {α : Type u} [AddGroup α] [LE α] [AddRightMono α] {a b : α} : 0 ≤ a - b ↔ b ≤ a
-/
#guard_msgs (whitespace := lax) in
#check sub_nonneg
```

An iff, with no `_iff` in its name. The naming page gives no general rule for the suffix. In `max_le_iff` it tells the iff apart from the one-way `max_le`; {{name sub_nonneg}} has no suffix at all. So look for `↔` after the last colon, never only at the name. Both kinds in use:

```lean src=math/chapters/30-meeting-mathlib/examples/GuessedNames.lean
theorem minus_three_nonneg (x : ℝ) (h : 3 ≤ x) : 0 ≤ x - 3 := by
  exact sub_nonneg.mpr h -- @at i1

/-- If the larger of `x` and `0` is at most `5`, then `x` is at most `5`. -/
theorem le_five_of_max (x : ℝ) (h : max x 0 ≤ 5) : x ≤ 5 := by
  exact (max_le_iff.mp h).1 -- @at i2
```

### `left` and `right`: check the card

The naming page says only that "left" or "right" can "describe variants of a theorem". It does not promise which side your new term lands on. Three cards with that word:

```lean src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
/--
info: add_le_add_left.{u_1} {α : Type u_1} {b c : α} [Add α] [LE α] [i : AddRightMono α] (bc : b ≤ c)
  (a : α) : b + a ≤ c + a
-/
#guard_msgs (whitespace := lax) in
#check add_le_add_left

/--
info: add_le_add_right.{u_1} {α : Type u_1} {b c : α} [Add α] [LE α] [AddLeftMono α] (bc : b ≤ c)
  (a : α) : a + b ≤ a + c
-/
#guard_msgs (whitespace := lax) in
#check add_le_add_right

/-- info: Nat.add_le_add_left {n m : ℕ} (h : n ≤ m) (k : ℕ) : k + n ≤ k + m -/
#guard_msgs in
#check Nat.add_le_add_left
```

Mathlib's {{name add_le_add_left}} puts the new term on the right. Core's `Nat.add_le_add_left` puts it on the left. Same last word, opposite sides. If you picked "`left` says `z` goes on the left", this is the card that disagrees. Here is what Lean says to that guess:

:::read-the-error 30-meeting-mathlib/demos/WrongSideGuess
- Lean underlines the `exact` line, line {{fact 30-meeting-mathlib/demos/WrongSideGuess first_error_line}}: the name exists, and the term was built. The problem is its type.
- "has type" is what the term proves, with your variables in the card's slots. "but is expected to have type" is the goal.
- The cause is the guessed side: the two types differ only in where `z` sits.
- The fix is the other lemma, whose card puts the new term first: `exact add_le_add_right h z`.
:::

:::lean src=math/chapters/30-meeting-mathlib/demos/WrongSideGuess.lean
`exact` compares the type of the term with the goal as written. `z + x` and `x + z` are equal by `add_comm`, but they are different expressions, so `exact` refuses one for the other. If you picked "Lean treats them as the same", this is the line that says otherwise.
:::

### The convention is a guide

The naming page says it outright: "These conventions are not perfect." Two cards from the hook's family show it. In `add_sq` the token means `(a + b) ^ 2`, the square of a sum, while `four_mul_le_sq_add` spells the same square of a sum the other way round, `sq_add`:

```lean src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
/-- info: add_sq.{u} {α : Type u} [CommSemiring α] (a b : α) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 -/
#guard_msgs (whitespace := lax) in
#check add_sq
```

```lean src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
/--
info: four_mul_le_sq_add.{u} {R : Type u} [CommSemiring R] [LinearOrder R] [ExistsAddOfLE R]
  [MulPosStrictMono R] [AddLeftReflectLE R] [AddLeftMono R] (a b : R) : 4 * a * b ≤ (a + b) ^ 2
-/
#guard_msgs (whitespace := lax) in
#check four_mul_le_sq_add
```

So guess, then `#check`. Now spell the hook with the dictionary. Its conclusion is `2 * a * b ≤ a ^ 2 + b ^ 2`: `two_mul` for the left side, `le`, then a sum of two squares, `sq_add_sq`. The guess is `two_mul_le_sq_add_sq`. Another guess, from the other direction, is `sq_add_sq_ge_two_mul`. `#check` both:

```lean src=math/chapters/30-meeting-mathlib/demos/NameCards.lean
/-- error: Unknown identifier `sq_add_sq_ge_two_mul` -/
#guard_msgs in
#check sq_add_sq_ge_two_mul

/-- error: Unknown identifier `two_mul_le_sq_add_sq` -/
#guard_msgs in
#check two_mul_le_sq_add_sq
```

The lab's first goal refused every candidate: two names Lean does not know, and two real lemmas whose statements are not the goal. When a guess fails, the next step is a search, and {{lesson 30-03}} climbs that ladder.

That "Unknown identifier" message protects you. A name in a forum post, an old tutorial or an AI answer may never have existed, or may have been renamed since; `#check` on your pin settles it in one line.

The whole method, then, in four moves. Spell the conclusion you need, symbol by symbol. `#check` the spelling. Read the card after its last colon and compare it with your goal as written, including which side each term is on. Only then use it, with the arguments in the order the card lists them. The words this lesson used, and one more, for a property of `≤` whose card is in `demos/GuessCards.lean`:

| Word in a name | Means | Card that shows it |
|---|---|---|
| `mul`, `add`, `sub` | `*`, `+`, `-` between two terms | `mul_comm`, `add_sq`, `sub_nonneg` |
| `two`, `four` | the numeral, in that place | `two_mul`, `four_mul_le_sq_add` |
| `sq` | a square, `^ 2` | `sq_nonneg`, `add_sq` |
| `le`, `lt` | `≤`, `<` | `max_le`, `lt_of_le_of_lt` |
| `pos`, `nonneg` | `0 <` and `0 ≤` the term before them | `mul_pos`, `sq_nonneg` |
| `_of_` | a hypothesis follows, in order | `lt_of_le_of_lt`, `le_of_lt` |
| `_iff` | the statement is an iff; not every iff has it | `max_le_iff`, but `sub_nonneg` |
| `left`, `right` | a variant; the card says which side | `add_le_add_left`, `add_le_add_right` |
| `antisymm` | two `≤`, each the other way round, give `=` | `le_antisymm` |

:::paper
The two-squares inequality, on paper. Let a and b be real numbers. The square (a − b)² is at least zero, since every square of a real number is (Mathlib: `sq_nonneg`). Multiplying out the square gives a² − 2ab + b² ≥ 0. Adding 2ab to both sides gives 2ab ≤ a² + b², which is the claim. Which name Mathlib gives the result is the next lesson's question.
:::

The same proof in Lean, one line per step of the paper, without the hook's name:

```lean src=math/chapters/30-meeting-mathlib/examples/GuessedNames.lean
  have h := sq_nonneg (a - b) -- @at g1
  rw [sub_sq', sub_nonneg] at h -- @at g1r
  exact h -- @at g1e
```

The first line is "(a − b)² is at least zero". The second multiplies the square out (`sub_sq'`) and moves the middle term across (`sub_nonneg`, used from left to right), both inside the hypothesis `h`:

:::state 30-meeting-mathlib/examples/GuessedNames@g1r both

The last line says that `h` is now the claim.

:::not-proved
A Mathlib lemma such as `mul_pos` was proved once, when Mathlib was built, and the kernel checked that proof then; your file only applies it. Your use of it establishes the statement on its card, for the types that supply its square-bracket structure, and nothing about any other statement its name might suggest. A name that exists is not evidence of what it says: `add_pos` proves more than its name does, and `add_le_add_left` puts its term on a side the word does not predict. Axioms of the worked file: {{fact 30-meeting-mathlib/examples/GuessedNames axioms}}.
:::

:::from-code
A Mathlib name is closer to a function signature in prose than to a method name: `lt_of_le_of_lt` is "returns `<`, takes `≤` then `<`". A card reads like a generic function's signature: `{α : Type u_1}` is a type parameter the compiler infers, and the square brackets work like trait or interface bounds on it (`T: Ord + Mul`), which is why one lemma serves every type that meets the bounds ({{lesson 30-04}} shows a numeric type that does not). As with an unfamiliar API, read the signature before you call it; the name alone does not tell you the argument order.
:::

:::from-math
On paper you cite results by the name of a person or a short description ("AM–GM"). Mathlib names every lemma by its statement, so the name is a compressed statement you can reconstruct. The hook is the two-term AM–GM inequality applied to a² and b², weakened from |ab| (the absolute value of ab) to ab; its Mathlib name spells that conclusion, not "AM–GM". The dictionary is small, and the naming page is worth reading once, end to end.
:::

## IN YOUR EDITOR

Open `math/chapters/30-meeting-mathlib/examples/GuessedNames.lean` and put the cursor at the start of line {{fact 30-meeting-mathlib/examples/GuessedNames#g2 line}}, the `exact add_le_add_right h z` line. The Infoview shows the goal before that line:

:::state 30-meeting-mathlib/examples/GuessedNames@g2 before

Now rest the mouse on {{name add_le_add_right}}. The hover shows the same statement `#check` prints, `a + b ≤ a + c`, and the lemma's documentation when it has some. Hovering is the cheapest way to read a card. Then check this lesson's exercises from the repository root:

```sh
./prove check 30-02
```

To check the worked file on its own, run `./prove check math/chapters/30-meeting-mathlib/examples/GuessedNames.lean`. You should see:

:::expected 30-meeting-mathlib/examples/GuessedNames

## PRACTICE

**Warm-up** (`30-02-ex1`): three facts about real numbers, each one `exact` line once you have guessed the name from the conclusion and checked it with `#check`. No lesson prints these names; the dictionary builds them. The search tactics are off: the exercise is the guess.

**Core** (`30-02-ex2`): add a term on each side of an inequality with Mathlib's `left` and `right` lemmas, one applied inside the other as in `triple_pos`, use two iffs, one of them without `_iff` in its name, and turn two inequalities into an equation with the table's last word.

**Read the proof state** (`30-02-st`, off the clock): read the teammate's error in `demos/WrongSideGuess.lean` and the cards, answer four questions in `ANSWERS.toml`, then repair the line.

:::exercises

## EXPLAIN IT

Open `math/chapters/30-meeting-mathlib/NOTES.md` (run `./prove notes 30` first if it does not exist yet) and answer the three prompts under 30-02, about the Core exercise (`30-02-ex2`).

Compare your answers with "30-02 check your explanation" in `math/chapters/30-meeting-mathlib/HINTS.md`.

## CARDS

```card
id: 30-02-a
q: Decode `lt_of_le_of_lt`. What does it conclude, and in what order does it take its hypotheses?
a: It concludes a `<` (`a < c`); after `_of_` come its hypotheses in order, a `≤` then a `<`: `lt_of_le_of_lt (hab : a ≤ b) (hbc : b < c)`.
```

```card
id: 30-02-b
q: Mathlib's `add_le_add_left h z` and core's `Nat.add_le_add_left h z`, from `h : x ≤ y`: on which side does each put `z`?
a: Mathlib's puts it on the right (`x + z ≤ y + z`); core's puts it on the left (`z + x ≤ z + y`). Same word, opposite sides: `#check` before you use either.
```
