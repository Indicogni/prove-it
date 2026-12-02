---
id: 31-05
title: Inequalities and targeted algebra
minutes: 39
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [gcongr, linear_combination, ring_nf, nth_rw]
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 31-numbers-and-casts/examples/AmGmCalc
figures: [I99, I3105, I3107]
recall: [07-05-b, 31-03-a, 31-04-b]
skills: [search, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. The first is from {{lesson 07-05}}: which lines of a `calc` chain Lean checks. Today's chains mix `=` links with `≤` links (`≤` is read "is at most", typed `\le`). The second is from {{lesson 31-03}}: which tool to use for which kind of goal. Each tool has a *territory*, the kind of goal it is built to settle (the word is from {{lesson 10-02}}). The third is from {{lesson 31-04}}: an unguarded equation and the guard hypothesis that repairs it. Today's tools ask for guards too, under the name *side conditions*.

Every tool so far worked on the whole goal. This lesson adds four that work on a part you choose: one position in an inequality, one combination of equations, one hypothesis, one occurrence of a variable.

## COMMIT

In school you solve an inequality by doing the same thing to both sides, and a system of equations by adding and scaling the equations. This lesson's tactic for the first habit is {{tactic gcongr}}: it compares the two sides of an inequality part by part. Two predictions.

```commit
id: a
kind: choice
prompt: For real numbers, with `h : a ≤ b` in the context and nothing about `c`, `gcongr` runs on the goal `a * c ≤ b * c`. What is left?
choice: x | Nothing: `gcongr` closes the goal with `h`. | misc=mult-preserves-le
choice: y | Two goals, `a ≤ b` and `0 ≤ c`. | misc=gcongr-ignores-context
choice: z | An error: the goal does not follow from `h` alone. | misc=side-goal-is-error
choice: w | The goal `0 ≤ c`. | correct
feedback: x | Try a number. From `1 ≤ 2`, multiplying both sides by `-1` gives `-1 ≤ -2`, which is false. Multiplying by a negative number turns the order round, so the step needs a condition on the factor, and nothing in the context gives it.
feedback: y | `gcongr` closes what the context gives it: the parts `a` and `b` make the goal `a ≤ b`, and `h` is exactly that, so it is gone. Only the condition on the factor stays.
feedback: z | `gcongr` does not fail because one condition is missing. It leaves the condition it could not prove as a new goal for you, and that goal is a true statement you may still prove.
feedback: w | Right. `gcongr` paired `a` with `b` and closed `a ≤ b` with `h`. Multiplying by `c` keeps `≤` only when `c` is not negative, so it asked for `0 ≤ c` and, finding nothing for it, left it to you.
```

For the second habit, the tactic is {{tactic linear_combination}}: you write a combination of equations, such as `h1 + h2` (add the left sides and add the right sides) or `h1 / 2` (halve both sides), and it checks it against the goal.

```commit
id: b
kind: choice
prompt: From `h1 : x + y = 5` and `h2 : x - y = 1`, a proof of `x = 3` runs `linear_combination h1 + h2`. Does it close the goal?
choice: x | No: part of the goal is left over. | correct
choice: y | Yes: it scales `h1 + h2` to fit the goal. | misc=linear-combination-scales
choice: z | No: Lean refuses `h1 + h2` before any algebra. | misc=lc-checks-before-ring
feedback: x | Right. `h1 + h2` is `2 * x = 6`: the right equation, twice over. The tactic hands the goal minus the combination to `ring`, and what is left is not 0. The reveal shows what Lean prints.
feedback: y | The coefficients are yours. `h1 + h2` is `2 * x = 6`, twice what the goal needs, and `linear_combination` checks the combination exactly as written; it does not search for a better multiple.
feedback: z | Lean accepts any combination of the hypotheses' names with `+`, `-`, `*` and `/`, and does the algebra. A wrong combination shows up afterwards, as what is left over when the algebra is done.
```

## LAB

Chapter 30 opened with `2 * a * b ≤ a ^ 2 + b ^ 2` over ℝ (`^` is read "to the power"). This lesson calls it *the two-square inequality*. It is the algebraic core of AM–GM, the inequality between two means of positive numbers `x` and `y`: the *arithmetic mean* `(x + y) / 2`, the average, and the *geometric mean* `√(xy)`, the side of a square with the same area as an `x` by `y` rectangle. Chapter 30 asked for the lemma's name, and {{lesson 31-04}} closed it with `nlinarith` and a hint. The lab proves it by hand, as you would on paper, so that you can see why it is true. The lab writes each square as a product, `a * a`, for a reason REASON gives.

:::lab proof-theater model=31-numbers-and-casts/examples/AmGmCalc caption="What you're looking at: the two-square inequality over ℝ, proved by hand. A square is never negative; then a calc chain with an equation link and an inequality link, each closed by its own tool."
Step through `two_mul_le_sq_add_sq`. Before each tool runs, read its goal and say which tool from {{lesson 31-03}} you would choose. Then look at the one-line proof below it and ask why it can be so short.
:::

:::reveal a
The goal `0 ≤ c`, under the case name `ha`: `gcongr` closes what the hypotheses give it and leaves you any goal it cannot prove. `demos/GcongrSideGoal.lean` gives `gcongr` the goal `a * c ≤ b * c` with only `h`, and `x ^ 2 ≤ y ^ 2` with only `x ≤ y`. In each case it closes the comparison of the parts with the hypothesis and leaves exactly the missing condition, `0 ≤ c` and `0 ≤ x`, as a goal for you. `h` alone is not enough for the statement: with `a = 1`, `b = 2` and `c = -1`, the hypothesis holds and the conclusion does not. The output follows this box.
:::

`gcongr` on the two statements, each without its side condition:

:::expected 31-numbers-and-casts/demos/GcongrSideGoal

:::reveal b
No: part of the goal is left over. The tactic checks the combination exactly as written: `h1 + h2` is `2 * x = 6`, the goal twice over, and `ring` finds a remainder. `demos/LinearCombinationResidue.lean` runs it, and then `(h1 + h2) / 2`, which closes the goal: half of `2 * x = 6` is `x = 3`. REASON reads the message.
:::

## REASON

### Doing the same thing to both sides is a theorem

If you picked "`gcongr` closes the goal with `h`", you used a rule from school with its condition left off: the rule is a theorem, and each operation has its own condition. If you picked "two goals" or "an error", the step list below shows what `gcongr` does with the context and with a condition it cannot prove.

:::familiar math
"Doing the same thing to both sides" means applying one function `f` to both sides. From `a ≤ b` you get `f a ≤ f b` exactly when `f` never reverses the order. Such a function is called *monotone* (here: increasing). Adding a fixed `c` is monotone for every `c`. Multiplying by `c` is monotone when `c` is not negative, and it reverses the order when `c` is negative. Squaring is monotone on the numbers that are not negative, and reverses the order on the negative ones.
:::

| Doing this to both sides of `a ≤ b` | Keeps `≤`? | Side condition | Shown in |
|---|---|---|---|
| add `c` | always | none | `add_both`, `exercises/05-ex1-same-thing-to-both-sides/BothSides.lean` |
| add another inequality `c ≤ d` | always | none | `two_requests`, `examples/LatencyBudget.lean` |
| multiply by `c` | when `c` is not negative | `0 ≤ c` | `demos/GcongrSideGoal.lean` |
| square both sides | when the smaller side is not negative | `0 ≤ a` | `demos/GcongrSideGoal.lean` |

In Mathlib each row is a lemma, and `gcongr` builds an ordinary proof from the right one. `demos/GcongrBuildsATerm.lean` proves the multiplication row with `gcongr` and prints the proof it built:

```lean
/--
info: theorem GcongrBuildsATerm.scale : ∀ (a b c : ℝ), a ≤ b → 0 ≤ c → a * c ≤ b * c :=
fun a b c h hc => mul_le_mul_of_nonneg_right h hc
-/
#guard_msgs in
#print scale
```

The proof is one lemma applied to the two hypotheses. Its card:

```lean
/--
info: mul_le_mul_of_nonneg_right.{u_1} {α : Type u_1} [Mul α] [Zero α] [Preorder α] {a b c : α}
  [MulPosMono α] (hbc : b ≤ c) (ha : 0 ≤ a) : b * a ≤ c * a
-/
#guard_msgs (whitespace := lax) in
#check mul_le_mul_of_nonneg_right
```

Its letters differ from yours: `hbc` is the inequality and `ha : 0 ≤ a` the side condition on the factor. The case name `ha` after commit a is this argument's name: the side condition `gcongr` could not supply.

:::lean src=math/chapters/31-numbers-and-casts/demos/GcongrBuildsATerm.lean
`gcongr` builds a proof term from monotonicity lemmas, `mul_le_mul_of_nonneg_right` for a factor and `pow_le_pow_left₀` for a square. The steps below say how it finds their goals and which it closes.
:::

### How gcongr reads a goal

`gcongr` does not look at the values of the two sides. It looks at their shapes. It reads each side as a tree, the way you would draw the expression with the last operation at the top and the variables at the ends of the branches (figure I3105 draws two), and walks the two trees together from the top:

1. If both sides have the same operation at the top, it looks at the parts below.
2. A part that is the same on both sides drops out.
3. A part that differs becomes a new *main goal*, with the same relation: `a ≤ b`.
4. The lemma for the operation adds its *side conditions*, such as `0 ≤ c`.

Then it closes each main goal with a hypothesis that states it, or a strict version of it (`a < b` closes `a ≤ b`: `strict_closes` in `demos/GcongrBuildsATerm.lean`), and tries each side condition with `positivity` ({{lesson 31-03}}); what neither closes becomes a goal for you. So `a * x ^ 2 ≤ b * x ^ 2` with only `h : a ≤ b` leaves nothing, since `positivity` proves `0 ≤ x ^ 2` (`scale_by_square`, same file); a bare `c` with no hypothesis leaves `0 ≤ c`.

:::figure I3105 caption="What you're looking at: both sides of an inequality as trees, the left above and the right below. Equal parts in the same place drop out, differing parts become goals, and side conditions come with them." misread="`gcongr` compares the values of the two sides"

:::fold Write something before opening: after commit a, gcongr turned a * c ≤ b * c into 0 ≤ c alone. Where did a ≤ b go?
It became a goal and was closed at once. The parts that differ made the goal `a ≤ b`, and `h : a ≤ b` sits in the context, so `gcongr` closed that goal with it. The side condition `0 ≤ c` had nothing in the context to close it, so it stayed. With `hc : 0 ≤ c` in the context, the third theorem of `demos/GcongrSideGoal.lean` passes with nothing left.
:::

Position is everything. `demos/GcongrWrongShape.lean` gives `gcongr` a true statement, `c * a ≤ b * c` from `h : a ≤ b` and `hc : 0 ≤ c`, with the factor `c` written first on the left and last on the right:

:::expected 31-numbers-and-casts/demos/GcongrWrongShape

Both tops are `*`, so `gcongr` paired the parts by position: `c` with `b`, and `a` with `c`. The goals `c ≤ b` and `a ≤ c` are main goals that compare the wrong parts; `0 ≤ a` and `0 ≤ b` are side conditions: when both factors of a product change, the lemma behind it (a variant of `mul_le_mul`) needs them nonnegative, since `-3 ≤ 1` twice over, multiplied, would give `9 ≤ 1`. `gcongr` compares shapes, not values. The fix puts the parts in the same places first: `examples/GcongrShapes.lean` rewrites `b * c` as `c * b` with `mul_comm`, and the goal becomes:

:::state 31-numbers-and-casts/examples/GcongrShapes@m1 after

Now `c` faces `c` and `a` faces `b`, and the next line, `gcongr`, closes the goal.

### Chains of inequalities: the two-square inequality by hand

On paper, the two-square inequality starts from one fact: a square is never negative. So `0 ≤ (a - b) ^ 2 = a ^ 2 - 2 * a * b + b ^ 2`, and moving `2 * a * b` across gives the claim. Figure I99 draws the same fact as areas, for `a > b > 0`.

:::figure I99 caption="What you're looking at: for a > b > 0, a square of side a + b holds four a × b tiles around a middle square, so (a + b)² ≥ 4ab; the algebra covers every real. Below, squaring keeps ≤ only from 0 up." misread="the area picture covers negative a and b, and squaring keeps ≤ everywhere"

The picture shows `(a + b) ^ 2 ≥ 4 * a * b`. Since `(a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2`, that is the same as `a ^ 2 + b ^ 2 ≥ 2 * a * b`, the two-square inequality. The picture needs positive lengths; the algebra does not, and holds for every real `a` and `b`.

In Lean, a `calc` chain ({{lesson 07-05}}) writes that argument one link at a time, each link its own goal with its own reason; a link may be `=` or `≤`.

:::two-handed math name="the two-square inequality"
```lean
theorem two_mul_le_sq_add_sq (a b : ℝ) : 2 * a * b ≤ a * a + b * b := by
  have hsq := sq_nonneg (a - b) -- @at s1
  calc 2 * a * b -- @at s2
      = a * a + b * b - (a - b) * (a - b) := by
        ring -- @at s3
    _ ≤ a * a + b * b := by
        linarith -- @at s4
```

`sq_nonneg (a - b)` says `0 ≤ (a - b) ^ 2` ({{lesson 31-04}}). The first link is an identity, so `ring` proves it. The second subtracts something not negative, which is linear once `hsq` is in the context (`linarith` multiplies `(a - b) * (a - b)` and `(a - b) ^ 2` out to the same thing).
:::

:::two-handed code name="the latency budget"
Each request of a service takes at most `b` milliseconds: that is the latency budget. Times are real numbers here, so a request may take 2.5 ms.

```lean
theorem two_requests (t u b : ℝ) (ht : t ≤ b) (hu : u ≤ b) : t + u ≤ 2 * b := by
  calc t + u -- @at c0
      ≤ b + b := by
        gcongr -- @at c1
    _ = 2 * b := by
        ring -- @at c2
```

```lean
/-- `n` requests of `t` milliseconds each, when `t` is within the budget; `n` is a count. -/
theorem n_requests (n : ℕ) (t b : ℝ) (h : t ≤ b) : (n : ℝ) * t ≤ n * b := by
  gcongr -- @at n1
```

In `two_requests`, `gcongr` pairs `t` and `u` with `b` and closes both with the hypotheses; adding has no side condition. In `n_requests` the count `n` is a natural number cast into ℝ ({{lesson 31-02}}). `gcongr` pairs `t` with `b`, and multiplying asks for `0 ≤ ↑n`. No hypothesis is needed: the cast of a natural number is never negative, `positivity` knows that shape, and `gcongr` closes the side condition itself.
:::

:::deeper Why `a * a` and not `a ^ 2` in the chain?
Statements may use `^`, but your own proof lines cannot write it yet: the course has not given `^` a row of its own on the math paths, and the checker refuses it in your text. Until it does, write squares in your own lines as `x * x`, or pass `sq_nonneg (…)` as a term, as `hsq` does; Lean writes the `^` in the state for you. The one-line proof below keeps chapter 30's `^` statement, because its proof line has no square in it.
:::

:::fold Write something before opening: a calc chain has an = link and then a ≤ link. What relation does the whole chain prove?
`≤`. Each link relates its left end to its right end, and "equal" followed by "at most" gives "at most". A chain proves `=` only if every link is `=`; one `≤` link anywhere makes the whole chain a `≤`.
:::

:::math src=math/chapters/31-numbers-and-casts/examples/AmGmCalc.lean
From the two-square inequality to AM–GM: for x, y ≥ 0, put a = √x and b = √y. Then 2ab ≤ a² + b² says 2√(xy) ≤ x + y, that is √(xy) ≤ (x + y)/2: the geometric mean is at most the arithmetic mean. AM–GM needs x, y ≥ 0 for the square roots; the two-square inequality holds for every real a and b.
:::

The lab's last proof is one line, `linarith [sq_nonneg (a - b)]`, and the chain is the same proof with its steps written out for a reader to check by eye.

:::deeper Why can the one-line proof be so short?
The brackets hand `linarith` one extra fact, as they did for `nlinarith` in {{lesson 31-04}}: the lemma `sq_nonneg` applied to `a - b`. Its card:

```lean
/--
info: sq_nonneg.{u} {R : Type u} [Semiring R] [LinearOrder R] [ExistsAddOfLE R] [PosMulMono R]
  [AddLeftMono R] (a : R) : 0 ≤ a ^ 2
-/
#guard_msgs (whitespace := lax) in
#check sq_nonneg
```

`linarith` reads the hypotheses and the goal through `ring`'s normal form ({{lesson 31-03}}): products of sums are multiplied out, and each product of unknowns that is left, here `a ^ 2`, `a * b` and `b ^ 2`, is one unknown. Multiplied out, the square fact and the goal are both linear in those three unknowns, so `two_mul_le_sq_add_sq'` closes in one line.
:::

### Equations from equations: linear_combination

If you picked "it scales `h1 + h2` to fit", you expected the tactic to find the right amount: the sum is `2 * x = 6`, and nothing halves it unless you write `/ 2`. If you picked "Lean refuses `h1 + h2`", the read-the-error below shows that the algebra ran, and what it left.

Two moves are always allowed with equations: add two of them, and multiply both sides of one by the same number. Any sequence of such moves gives "a number times `h1` plus a number times `h2`", a *linear combination*; the numbers are its *coefficients*.

`linear_combination e` takes the combination `e` from you, written with the hypotheses' names and `+`, `-`, `*`, `/`. If the goal is `L = R` and `e` stands for `A = B`, it asks `ring` to prove `L - R - (A - B) = 0`: the goal minus your combination is nothing. `ring` reads no hypothesis ({{lesson 31-03}}); `linear_combination` is how equations from the context reach it.

:::figure I3107 caption="What you're looking at: linear_combination as rows: each hypothesis times its coefficient, the goal, and the goal minus the combination; halving both leaves nothing, adding them as they are leaves the goal once more." misread="`linear_combination` searches for the coefficients"

```lean
theorem x_eq_three (x y : ℝ) (h1 : x + y = 5) (h2 : x - y = 1) : x = 3 := by
  linear_combination (h1 + h2) / 2 -- @at l1
```

With the combination of commit b, `h1 + h2`, `ring` finds something left over:

:::read-the-error 31-numbers-and-casts/demos/LinearCombinationResidue
- Lean reports the error on line {{fact 31-numbers-and-casts/demos/LinearCombinationResidue first_error_line}}, the `linear_combination h1 + h2` line of the first theorem. The second theorem, with `(h1 + h2) / 2`, passed.
- "ring failed, ring expressions not equal" comes from `ring`, which `linear_combination` calls at the end: the goal minus the combination did not reduce to `0`.
- The goal printed under the hypotheses is that leftover, the *residue*, in `ring`'s normal form: the goal minus a combination that is the goal twice over, so the goal once, with its sign turned round.
- The fix scales the combination: `linear_combination (h1 + h2) / 2`, as in `x_eq_three`.
:::

A coefficient does not have to be a number. It can be any expression, because multiplying both sides of an equation by the same expression keeps it true:

```lean
theorem sq_eq_sq_of_eq (a b : ℝ) (h : a = b) : a ^ 2 = b ^ 2 := by
  linear_combination (a + b) * h -- @at l2
```

`(a + b) * (a - b)` is `a ^ 2 - b ^ 2`, so the goal minus `(a + b)` times `h` is `0`.

:::from-code
`linear_combination` checks a certificate. You supply the multipliers, as a solver would after Gaussian elimination (the school method of removing one unknown at a time), and a simple checker (`ring`) confirms that they work; nothing is searched. It is the same split as a proof of a theorem: finding is hard, checking is mechanical. `gcongr` is a structural diff: it walks two expression trees in step, skips identical subtrees, and reports each place where they differ as an obligation.
:::

### Seeing the normal form: ring_nf

When `ring` fails, its information line suggests `ring_nf` ({{lesson 31-03}} showed it under `sub_add_nat`). {{tactic ring_nf}} rewrites both sides into `ring`'s normal form and leaves the result in the goal, so you can read what does not match. On the "freshman's cube", `(a + b) ^ 3 = a ^ 3 + b ^ 3`, which is false (the "freshman's dream" is the name of a common slip: expanding a power of a sum as the sum of the powers):

:::expected 31-numbers-and-casts/demos/RingNfShowsWhatIsLeft

The normal form writes the number last, so `a * b ^ 2 * 3` is 3ab². Both sides share `a ^ 3 + b ^ 3`; the two terms in the middle are what the claim leaves out. `ring_nf at h` does the same to a hypothesis:

```lean
theorem freshman_square (a b : ℝ) (h : (a + b) ^ 2 = a ^ 2 + b ^ 2) : a * b = 0 := by
  ring_nf at h -- @at r1
  linarith -- @at r2
```

:::state 31-numbers-and-casts/examples/TargetedAlgebra@r1 after

The hypothesis is now linear in the unknowns `a * b`, `a ^ 2` and `b ^ 2`, and `linarith` finishes.

### Rewriting one occurrence: nth_rw

`rw [h]` ({{lesson 07-02}}) rewrites every occurrence of `h`'s left side. `demos/RwEveryOccurrence.lean` has `h : a = 2` and the goal `a + a = 2 * a`, once with `rw [h]` and once with `nth_rw 2 [h]`:

:::expected 31-numbers-and-casts/demos/RwEveryOccurrence

`rw` replaced every `a`. {{tactic nth_rw}} `2` replaced only the second, counting from the left. That control is what the wrong-shape goal needed. A lemma such as `mul_comm` (`a * b = b * a`) fits every product, and `nth_rw` says which one to turn round, instead of naming the factors as `rw [mul_comm b c]` did:

```lean
theorem scaled' (a b c : ℝ) (h : a ≤ b) (hc : 0 ≤ c) : c * a ≤ b * c := by
  nth_rw 2 [mul_comm] -- @at p1
  gcongr -- @at p2
```

:::state 31-numbers-and-casts/examples/GcongrShapes@p1 after

The second product is turned round, the first is left alone, and `gcongr` now pairs the parts as it should.

:::paper
The two-square inequality. Let a and b be real numbers. The square of a real number is never negative, so 0 ≤ (a − b)². Expanding, (a − b)² = a² − 2ab + b², so 0 ≤ a² − 2ab + b². Adding 2ab to both sides, which keeps the inequality, gives 2ab ≤ a² + b².
:::

:::not-proved
These theorems are about ℝ. They say nothing about ℕ, where `-` stops at 0, nor about `Float`, which rounds. The latency budget treats times as exact real numbers and each request on its own: it says nothing about clocks, queues or requests running at the same time. Axioms of the two-square file: {{fact 31-numbers-and-casts/examples/AmGmCalc axioms}}.
:::

:::from-math
`gcongr` stands for "generalized congruence": `congr` proves `f a = f b` from `a = b`, and `gcongr` proves `f a ≤ f b` from `a ≤ b` when `f` is monotone. AM–GM for `n` numbers, with weights, is in Mathlib under a name you can guess from the conventions of {{lesson 30-02}}; finding it is a search exercise in the style of {{lesson 30-03}}. The Stretch proves the two-variable Cauchy–Schwarz inequality, and "the harmonic mean is at most the arithmetic mean", with this lesson's tools.
:::

## IN YOUR EDITOR

Open `math/chapters/31-numbers-and-casts/examples/AmGmCalc.lean` and put the cursor at the start of the `linarith` line of `two_mul_le_sq_add_sq`, line {{fact 31-numbers-and-casts/examples/AmGmCalc#s4 line}}. The Infoview shows the goal of the second link:

:::state 31-numbers-and-casts/examples/AmGmCalc@s4 before

The goal is the link, not the theorem: `calc` gave each link its own goal, and `hsq` is in the context for all of them. Delete the `have` line and watch the `linarith` line: with no fact about `(a - b) * (a - b)` in the context, what can `linarith` add up? Put the line back, then check this lesson's exercises from the repository root:

```sh
./prove check 31-05
```

Before you have filled anything in, the Warm-up reports its starter state:

:::expected 31-numbers-and-casts/exercises/05-ex1-same-thing-to-both-sides/BothSides

## PRACTICE

**Warm-up** (`31-05-ex1`): two proofs are worked for you, one with `gcongr` and one with `linear_combination`. Adapt them: multiply both sides, square both sides, find the other unknown of the same system, and multiply an equation by an expression.

**Core** (`31-05-ex2`): blank proofs of the two-square inequality in mean form, "the product is at most the square of the mean", a three-variable relative of it, and the latency budget with overhead. The squares you need may have to be handed to the tactic; write them as `sq_nonneg (…)` terms or as `x * x`, not with `^`.

**Read the proof state** (`31-05-st`, off the clock): read the goals `gcongr` left on `c * a ≤ b * c`, and choose the fix.

**Stretch** (`31-05-ex3`, off the clock): the chapter's Stretch, Cauchy–Schwarz for two pairs and the harmonic mean against the arithmetic mean.

:::exercises

## EXPLAIN IT

Open `math/chapters/31-numbers-and-casts/NOTES.md` (run `./prove notes 31` first if it does not exist yet) and answer the three prompts under 31-05, about the Core exercise `31-05-ex2`.

Compare your answers with "31-05 check your explanation" in `math/chapters/31-numbers-and-casts/HINTS.md`.

## CARDS

```card
id: 31-05-a
q: Besides `a ≤ b`, what does `gcongr` need to prove `a * c ≤ b * c`, and what does it do when it cannot find it?
a: The side condition `0 ≤ c`, from the lemma behind multiplication. `gcongr` first tries `positivity` on it; only if neither the context nor `positivity` proves it does it leave `0 ≤ c` as a goal for you (`demos/GcongrSideGoal.lean`, case `ha`).
```

```card
id: 31-05-b
q: What does `linear_combination e` check, and what does its failure print?
a: That the goal minus the combination `e` of hypotheses is `0`, by `ring`. On failure it prints "ring failed, ring expressions not equal" and the residue as a goal `… = 0`, which shows how far off the coefficients are (`demos/LinearCombinationResidue.lean`).
```
