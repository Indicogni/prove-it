---
id: 31-04
title: Junk values in fields
minutes: 41
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [field_simp, nlinarith, qify, lift]
constructs: [div_zero, div_self, div_mul_cancel₀, add_div, sub_ne_zero]
requires: []
lens: both
lab: proof-theater
lab_model: 31-numbers-and-casts/examples/GuardedAverage
figures: [I19b, I3104, I3106]
recall: [12-03-a, 12-03-b, 31-03-a]
skills: [adversarial-inputs, intent]
milestone: 6
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. The first two are from {{lesson 12-03}}, and this lesson rests on them: the paper-reading rule, which decides at a junk input whether a statement needs a guard, and why `a / a = 1` needs one. A *junk value* is the value a function returns where paper gives no answer, fixed by a convention; a *guard* (guard hypothesis) is a hypothesis that keeps a statement on the inputs where it means what paper means. The paper-reading rule reads a statement at each junk input and gives one of three outcomes:

1. **False**: the statement is false in Lean there. Add a guard.
2. **Misleading**: the statement is true in Lean there, but only through the junk value, and it says something paper denies. Add a guard.
3. **Harmless**: the statement is true there and says nothing paper denies. No guard is needed.

The third card is from {{lesson 31-03}}'s toolbox: each tactic has a *territory*, the kind of goal it is built to close ({{lesson 10-02}} drew the first map of territories). Today `field_simp`, `nlinarith`, `qify` and `lift` join the map, and the first of them cares about guards.

## COMMIT

{{lesson 12-03}} met division on natural numbers, where `/` rounds down. The rational numbers `ℚ` and the real numbers `ℝ` have real division: `7 / 2` is the half, `3.5`, with nothing rounded away ({{lesson 31-01}}). They are *fields*: number systems where you can add, subtract, multiply, and divide by anything that is not zero. So what happens when you divide by zero anyway?

```commit
id: a
kind: choice
prompt: `#eval (1 : ℚ) / 0` prints:
choice: x | An error: division by zero. | misc=M52
choice: y | Infinity. | misc=junk-is-infinity
choice: z | Not a number (NaN). | misc=junk-is-infinity
choice: w | 0. | correct
feedback: x | `/` on `ℚ` is a function, and a function returns a value at every input of its type. Lean has no error for division while it computes: it gives `x / 0` a value, as it gave `7 / 0` one on natural numbers.
feedback: y | Infinity and NaN belong to `Float`, the machine's floating-point type ({{lesson 31-01}}). `ℚ` has no element called infinity: every rational number is a fraction of two integers. The value has to be one of them.
feedback: z | NaN is a special value of `Float`, not a rational number, and `ℚ` contains only fractions of integers. So the answer is a fraction, and the library picked one.
feedback: w | Right. Division by zero returns `0` in every number system of this chapter, the rationals included. The reveal shows the pins, and REASON explains why the library chose `0`.
```

The second commit is about a statement you may know from school: `(x ^ 2 - 1) / (x - 1)` simplifies to `x + 1`. `^` is read "to the power", so `x ^ 2` is `x` squared.

```commit
id: b
kind: choice
prompt: Is `∀ x : ℝ, (x ^ 2 - 1) / (x - 1) = x + 1` a theorem in Lean?
choice: x | Yes: at x = 1 both sides take the same value. | misc=junk-both-sides-equal
choice: y | Lean refuses to state it, because it divides by zero at x = 1. | misc=M52
choice: z | No: at x = 1 the two sides differ. | correct
feedback: x | Only the side that divides takes a junk value. At `x = 1` the left side divides `0` by `0`, while the right side, `x + 1`, divides nothing and is `2`. The two sides differ, so the statement for every `x` is false.
feedback: y | Lean states it without complaint, because `/` is defined at every input. Whether the statement is true is a separate question, and here the answer is no.
feedback: z | Right. At `x = 1` the left side is `0 / 0`, which is `0` by the convention of commit a, and the right side is `2`. Lean even proves the statement false: it takes `x := 1` and computes both sides. With the school side condition `x ≠ 1` added as a guard, the statement becomes a theorem.
```

## LAB

:::lab proof-theater model=31-numbers-and-casts/examples/GuardedAverage caption="What you're looking at: two laws of the average latency, one step at a time. average_double holds for every count; average_const carries the guard h : count ≠ 0. Watch which step needs it."
Step through `average_double` first, then `average_const`. Before you step past `field_simp`, find `h` in the context and predict: would `ring`, which closed the first law, close this goal too?
:::

:::reveal a
`0`. Lean's arithmetic returns `0` for a division by zero on natural numbers, on integers and on rationals, and the inverse of `0` is `0` too. `demos/JunkValues.lean` pins the values:

```lean
/-- info: 0 -/
#guard_msgs in
#eval (7 : ℕ) / 0

/-- info: 0 -/
#guard_msgs in
#eval (7 : ℤ) / 0

/-- info: 0 -/
#guard_msgs in
#eval (1 : ℚ) / 0

/-- info: 0 -/
#guard_msgs in
#eval (0 : ℚ)⁻¹
```

`(0 : ℚ)⁻¹` is read "the inverse of zero", typed `\inv`. Division in a field is multiplication by an inverse, so `1 / 0` and `0⁻¹` give the same answer.
:::

:::misconception M52 src=math/chapters/31-numbers-and-casts/demos/JunkValues.lean
Division by zero is not an error in Lean. Division is a total function: it returns a value at every input, and at a zero divisor that value is `0`. Infinity and NaN belong to `Float`; `ℚ` and `ℝ` have neither. What keeps theorems honest is not an error at run time but a hypothesis `≠ 0` in the statement.
:::

:::reveal b
No. `demos/RemovableSingularity.lean` proves the statement false:

```lean
theorem unguarded_false : ¬ ∀ x : ℝ, (x ^ 2 - 1) / (x - 1) = x + 1 := by
  intro h
  have h1 := h 1
  norm_num at h1
```

`h 1` is the claim at `x = 1`: `(1 ^ 2 - 1) / (1 - 1) = 1 + 1`. `norm_num` ({{lesson 31-03}}) computes each side, `0 / 0` on the left, which is `0`, and `2` on the right, finds that they differ, and turns `h1` into `False`, which closes any goal ({{lesson 05-03}}). The same file proves the statement with the guard `x ≠ 1`; REASON reads that proof.
:::

## REASON

### Every function returns something

If you picked "an error: division by zero", you expected Lean to stop, as a program does when it crashes while it runs. A Lean function cannot stop halfway. Every function is *total*: it returns a value at every input of its type, so `1 / 0` must be some rational, and the library chose `0`. Real division does the same, and the square root and the logarithm have junk values of their own. Over ℝ these are theorems, from `demos/JunkValues.lean`, since `#eval` cannot compute there ({{lesson 31-01}}):

```lean
theorem real_div_zero : (1 : ℝ) / 0 = 0 :=
  div_zero 1

theorem sqrt_neg_one : Real.sqrt (-1) = 0 :=
  Real.sqrt_eq_zero'.mpr (by norm_num)

theorem log_zero : Real.log 0 = 0 :=
  Real.log_zero

theorem log_neg_two : Real.log (-2) = Real.log 2 :=
  Real.log_neg_eq_log 2
```

`Real.sqrt` is the square root, written `√` on paper, and `Real.log` the natural logarithm. On paper `√(-1)` and `log 0` are not real numbers at all. Every number that is not positive has square root `0` in Lean; `log 0` is `0`, but for a negative `x`, `log x` is `log |x|`, not `0`. A junk value is whatever the library chose, so read the card before you assume one.

:::deeper The cards behind the square root and the logarithm

```lean
/-- info: Real.sqrt_eq_zero' {x : ℝ} : √x = 0 ↔ x ≤ 0 -/
#guard_msgs (whitespace := lax) in
#check Real.sqrt_eq_zero'

/-- info: Real.log_neg_eq_log (x : ℝ) : Real.log (-x) = Real.log x -/
#guard_msgs (whitespace := lax) in
#check Real.log_neg_eq_log
```

The first card says that `√x` is `0` exactly when `x ≤ 0`. In `sqrt_neg_one`, `.mpr` uses the card from right to left: `norm_num` proves `-1 ≤ 0`, and the card turns that into `√(-1) = 0`. The second says that Mathlib's `log` of a negative number is the `log` of its size.
:::

:::figure I3106 caption="What you're looking at: the graph of 1 / x, with the one point Lean adds at x = 0, the junk value 0; below, the square root, flat at 0 for every x ≤ 0." misread="every junk value is 0"

:::figure I19b caption="What you're looking at: a / b on natural numbers; the b = 0 column holds the junk value, a fence marks the guarded inputs, and three boxes give the three outcomes of the paper-reading rule there." misread="Lean “allows dividing by zero” in theorems"

The picture from {{lesson 12-03}} carries over to every field. Why total? If `x / 0` were an error, every formula with a division would need a proof that its divisor is not zero before you could write it; the library puts that burden on the theorems that need it (Kevin Buzzard's [Division by zero in type theory: a FAQ](https://xenaproject.wordpress.com/2020/07/05/division-by-zero-in-type-theory-a-faq/)). Four laws of division, as `demos/JunkValues.lean` pins them:

```lean
/-- info: div_zero.{u_2} {G₀ : Type u_2} [GroupWithZero G₀] (a : G₀) : a / 0 = 0 -/
#guard_msgs (whitespace := lax) in
#check div_zero

/-- info: div_self.{u_3} {G₀ : Type u_3} [GroupWithZero G₀] {a : G₀} (h : a ≠ 0) : a / a = 1 -/
#guard_msgs (whitespace := lax) in
#check div_self

/--
info: div_mul_cancel₀.{u_3} {G₀ : Type u_3} [GroupWithZero G₀] {b : G₀} (a : G₀) (h : b ≠ 0) :
  a / b * b = a
-/
#guard_msgs (whitespace := lax) in
#check div_mul_cancel₀

/-- info: add_div.{u_1} {K : Type u_1} [DivisionSemiring K] (a b c : K) : (a + b) / c = a / c + b / c -/
#guard_msgs (whitespace := lax) in
#check add_div
```

Skip `.{u_2}`: it is bookkeeping Lean adds to a lemma stated for every type `G₀`. `G₀` stands for any *group with zero* (the box below says what that is), ℚ and ℝ among them; `K` with `DivisionSemiring` adds an addition, for laws such as {{name add_div}}.

<!-- lint-allow: number reason=the zeros are the junk value and the axiom being described, not counts of Lean output -->
:::deeper A group with zero, and its axiom `0⁻¹ = 0`
A group with zero has no addition: only a multiplication, a 0, and an inverse for every element except 0. `0⁻¹ = 0` is not a theorem about it but one of its axioms, the rules a type must satisfy to be one:

```lean
/-- info: GroupWithZero.inv_zero.{u} {G₀ : Type u} [self : GroupWithZero G₀] : 0⁻¹ = 0 -/
#guard_msgs (whitespace := lax) in
#check GroupWithZero.inv_zero
```

A field becomes a group with zero by forgetting its addition and adding the junk value at zero: its multiplication, its zero, its inverses away from zero, and the inverse of zero set to zero. There is exactly one way to do it, because the field already fixes everything except the value at zero, and the axiom fixes that.
:::

What matters is the hypotheses: {{name div_self}} and {{name div_mul_cancel₀}} carry `(h : … ≠ 0)`, read "is not equal to zero"; the other two carry none. `demos/GuardsAtZero.lean` reads each law at a zero divisor:

| Law | Statement | Guard | At a zero divisor |
|---|---|---|---|
| `div_zero` | `a / 0 = 0` | none | the convention itself |
| `add_div` | `(a + b) / c = a / c + b / c` | none | both sides are `0`: true |
| `div_self` | `a / a = 1` | `a ≠ 0` | says `0 / 0 = 1`, that is `0 = 1`: false |
| `div_mul_cancel₀` | `a / b * b = a` | `b ≠ 0` | at `a = 1`, says `0 = 1`: false |

:::lean src=math/chapters/31-numbers-and-casts/demos/GuardsAtZero.lean
Lean proves the last column: `add_div_at_zero`, `div_self_false_at_zero` and `div_mul_cancel_false_at_zero`.
:::

That is the design: a law carries a guard only where it would be false at zero, so you pay only where paper also needs "for `b ≠ 0`".

### Guards keep theorems honest

If you picked "at x = 1 both sides take the same value", look at where the junk enters. Only an expression that divides by zero gets the value `0`; `x + 1` divides nothing, and at `x = 1` it is `2`. That is the *false* outcome of the paper-reading rule: false in Lean at the junk input, so add a guard.

:::two-handed math name="the removable singularity"
On paper, `(x ^ 2 - 1) / (x - 1)` is undefined at `x = 1`, and everywhere else it equals `x + 1`, because `x ^ 2 - 1 = (x - 1) * (x + 1)` and the factor `x - 1` cancels. A point where a function is undefined, but where one value (here `2`) would fill the hole so that the graph has no gap (figure I3104), is a *removable singularity*. The school identity carries the side condition `x ≠ 1`, often unspoken. In Lean it is spoken:

```lean
theorem guarded (x : ℝ) (hx : x ≠ 1) : (x ^ 2 - 1) / (x - 1) = x + 1 := by
  have h : x - 1 ≠ 0 := sub_ne_zero.mpr hx
  field_simp
  ring
```

The `have` line restates the guard in the shape of the denominator, `x - 1 ≠ 0`, with the library lemma {{name sub_ne_zero}} (its card follows this pair). Then `field_simp` clears the denominator, and `ring` checks the polynomial identity that is left.
:::

:::two-handed code name="the average latency"
A service reports its average latency: `count` requests took `total` milliseconds in all. `demos/AverageOfNothing.lean` defines it over `ℚ` and evaluates it:

```lean
/-- The average of `count` measurements whose sum is `total`. -/
def average (total count : ℕ) : ℚ := (total : ℚ) / count

/-- info: 5 / 2 -/
#guard_msgs in
#eval average 10 4

/-- info: 0 -/
#guard_msgs in
#eval average 10 0
```

The rationals fixed the rounding of {{lesson 12-03}}'s `averageOf`, which divided in `ℕ`. They did not fix the empty case: a service with no requests reports an average latency of `0` milliseconds, the best score possible, and nothing in the type warns. The lab showed both kinds of law. `average_double` holds for every `count`. `average_const` (every request took exactly `b` milliseconds, so the average is `b`) is false at `count = 0`, where the average is `0`, so it carries `h : count ≠ 0`.
:::

:::deeper Reading `sub_ne_zero.mpr hx`
```lean
/-- info: sub_ne_zero.{u_3} {G : Type u_3} [AddGroup G] {a b : G} : a - b ≠ 0 ↔ a ≠ b -/
#guard_msgs (whitespace := lax) in
#check sub_ne_zero
```

The card says `a - b ≠ 0` holds exactly when `a ≠ b`. `.mpr` uses the `↔` from right to left: from `hx : x ≠ 1` it gives `x - 1 ≠ 0`.
:::

:::figure I3104 caption="What you're looking at: the two sides of the removable singularity. On paper, one has a hole at x = 1; in Lean, the junk value 0 fills it; the guard x ≠ 1 fences that point out." misread="the function Lean defines has a gap at 1"

:::lean src=math/chapters/31-numbers-and-casts/demos/RemovableSingularity.lean
`x / 0 = 0` does not let Lean prove false things about division. A guarded theorem says nothing at the point its guard excludes; the junk value decides only unguarded statements there, and usually makes them false, as `unguarded_false` shows.
:::

:::fold Write something before opening: average_double has no guard. Is it true at count = 0 only because of the junk value, and does that make it misleading?
At `count = 0` both sides are `0`: the average of doubled times is `0`, and twice `0` is `0`. Its paper reading at an empty batch is "paper says nothing", and the statement claims nothing false there. That is the *harmless* outcome of the paper-reading rule: no guard needed. Compare `average_const`: at `count = 0` it would say the average is `b`, and Lean's average is `0`, so it is false there: the *false* outcome.
:::

### field_simp: clear denominators it can prove nonzero

{{tactic field_simp}} ("simplify in a field") multiplies out every denominator it can prove is not zero, using hypotheses in the context. What is left is an equation with no division, which `ring` usually finishes. In the lab, `h : count ≠ 0` was about the natural number `count`, while the denominator was its cast `↑count` ({{lesson 31-02}}); `field_simp` proved `↑count ≠ 0` from `h` by itself, and closed the goal. Here is the goal it cleared:

:::state 31-numbers-and-casts/examples/GuardedAverage@s6 before

`demos/RingDoesNotCancel.lean` runs `ring` alone on both laws: it proves `average_double` and fails on `average_const`:

:::expected 31-numbers-and-casts/demos/RingDoesNotCancel

`ring` turned the division into a product with the inverse `(↑count)⁻¹`, one more unknown to it. `↑count * (↑count)⁻¹` is `1` only when `count ≠ 0`, and `ring` reads no hypothesis ({{lesson 31-03}}).

:::fold Write something before opening: with no guard in the context, what should field_simp do with x / x = 1?
Nothing. At `x = 0` the goal says `0 / 0 = 1`, which is `0 = 1`, a false statement. Clearing the denominator would turn it into a true one, such as `x = x`, and a false goal must never become a true one.
:::

`demos/FieldSimpNeedsGuard.lean` tries it, without and then with `hx : x ≠ 0`. Without the guard, `field_simp` leaves the goal as it was:

:::expected 31-numbers-and-casts/demos/FieldSimpNeedsGuard

With `hx` in the context, it closes the goal: `field_simp` clears only the denominators it can show are nonzero.

### nlinarith: linarith with products

`linarith` ({{lesson 31-03}}) adds hypotheses, each scaled by a constant, and looks for a contradiction with the negated goal. A product of two variables is an opaque unknown to it, so `a * a ≤ b * b` is out of its territory. {{tactic nlinarith}} ("nonlinear `linarith`") first adds products to its facts: every pairwise product of the hypotheses and the negated goal, each one times itself included, plus the square of every term that appears squared. Then it runs `linarith` on the larger list. For the square of the larger number that is enough:

```lean
theorem mul_self_le_of_le (a b : ℝ) (ha : 0 ≤ a) (hab : a ≤ b) : a * a ≤ b * b := by
  nlinarith -- @at n1
```

:::fold Write something before opening: which products of the facts make nlinarith succeed here?
Multiply `0 ≤ a` by `0 ≤ b - a`, and multiply `0 ≤ b - a` by itself (the product of `hab` with itself). Twice the first product plus the second is `b * b - a * a`, which is therefore not negative.
:::

On the two-square inequality `2 * a * b ≤ a ^ 2 + b ^ 2`, the algebraic core of AM–GM that {{lesson 31-05}} proves by hand, with no hypotheses at all, its own products are not enough:

:::read-the-error 31-numbers-and-casts/demos/NlinarithNeedsAHint
- Lean reports the error on line {{fact 31-numbers-and-casts/demos/NlinarithNeedsAHint first_error_line}}, the `nlinarith` line: the tactic failed, not the statement.
- The message names `linarith`, because `nlinarith` ends by calling it. Below it, the context shows the negated goal as the hypothesis `a✝ : a ^ 2 + b ^ 2 < 2 * a * b` (the `✝` marks a name you cannot type), and the goal `False`: it assumed the opposite and looked for a contradiction.
- "failed" means the products it formed, added up with nonnegative constants, never reached a contradiction. The statement is true; the tool ran out of facts.
- The fix is a hint: `nlinarith [sq_nonneg (a - b)]`, `two_mul_le_hinted` in the same demo. The square of `a - b` expands to `a ^ 2 - 2 * a * b + b ^ 2`, which is the goal rearranged.
:::

`sq_nonneg (a - b)` is a proof that the square is not negative. `examples/SquareOfLarger.lean` puts it in the context with `have hsq := sq_nonneg (a - b)`, and the Infoview shows what it says:

:::state 31-numbers-and-casts/examples/SquareOfLarger@h1 after

With the square in the context, the next line of `sq_add_le` is plain `linarith`: multiplied out, both sides and `hsq` are linear in `a ^ 2`, `a * b` and `b ^ 2`. `nlinarith`'s own products mattered for `mul_self_le_of_le`, which had no hint; once you hand over the right square, `linarith` may be enough.

### qify and lift: moving between number systems

The ℕ operations under a cast have junk inputs too: `↑(hi - lo)` is not `↑hi - ↑lo` when the subtraction stopped at `0`, and `↑(n / 2)` is not `↑n / 2` when the division rounded. `qify` and `lift` each ask for a guard: the fact that rules those inputs out, as a division asks for `≠ 0`.

{{lesson 31-02}} moved goals from `ℕ` into `ℤ` with `zify`. {{tactic qify}} moves a goal about `ℕ` or `ℤ` into `ℚ`, where subtraction does not stop at `0` and division is exact; it moves a cast through `-` and `/` only when you give it the facts that make the two meanings agree. `examples/MidpointExact.lean` uses the midpoint a binary search probes. When `lo ≤ hi` and the gap `hi - lo` is even (`2 ∣ hi - lo`, read "2 divides hi minus lo", typed `\mid`), the midpoint is exactly the mean:

```lean
/-- The midpoint a binary search probes: `lo` plus half the gap. -/
def mid (lo hi : ℕ) : ℕ := lo + (hi - lo) / 2

/-- When the gap is even, the midpoint is exactly the mean of `lo` and `hi`. -/
theorem mid_eq_mean (lo hi : ℕ) (hle : lo ≤ hi) (h : 2 ∣ hi - lo) :
    (mid lo hi : ℚ) = (lo + hi) / 2 := by
  unfold mid -- @at q1
  qify [hle, h] -- @at q2
  ring -- @at q3
```

Here is the goal before and after `qify [hle, h]`:

:::state 31-numbers-and-casts/examples/MidpointExact@q2 both

Told `hle` and `h`, `qify` rewrote both into their exact versions in `ℚ`, and `ring` finishes. `demos/QifyNeedsTheFacts.lean` runs plain `qify` with the same facts in the context but not in brackets, and both stay inside one cast: like `zify`, `qify` uses only the facts you list.

:::expected 31-numbers-and-casts/demos/QifyNeedsTheFacts

{{tactic lift}} goes the other way, and its guard is a sign. An integer known to be nonnegative is the cast of a natural number. Read `lift n to ℕ using hn` as "replace the integer `n` by a natural number whose cast is `n`, using up the proof `hn : 0 ≤ n`". You need it when a function takes `ℕ`, as `mid` does, and your numbers arrive as integers:

```lean
/-- Integer indices that are not negative have a natural-number midpoint. -/
theorem mid_of_int (lo hi : ℤ) (hlo : 0 ≤ lo) (h : lo ≤ hi) :
    ∃ m : ℕ, (m : ℤ) = lo + (hi - lo) / 2 := by
  lift lo to ℕ using hlo -- @at l1
  lift hi to ℕ using (by omega) -- @at l2
  refine ⟨mid lo hi, ?_⟩ -- @at l3
  unfold mid -- @at l4
  omega -- @at l5
```

The context before and after the first `lift`:

:::state 31-numbers-and-casts/examples/MidpointExact@l1 both

`lo : ℤ` is gone; a new `lo : ℕ` stands in its place, and every old `lo` reads `↑lo`. The second `lift` needs `0 ≤ hi`, which `(by omega)` proves on the spot from `h`. Then `refine ⟨mid lo hi, ?_⟩` ({{lesson 06-04}}) offers `mid lo hi` as `m` and leaves its equation as the goal:

:::state 31-numbers-and-casts/examples/MidpointExact@l3 after

After `unfold mid` the goal is about natural numbers under casts, with `-` and `/` by 2, and `omega` finishes.

:::paper
Claim: for every real x ≠ 1, (x² − 1)/(x − 1) = x + 1. Proof. Since x ≠ 1, x − 1 ≠ 0, so we may multiply both sides by x − 1, and the claim becomes x² − 1 = (x + 1)(x − 1), which holds by expanding the right side. The step is reversible because x − 1 ≠ 0. At x = 1 the claim says nothing, which is why x ≠ 1 is part of it.
:::

:::not-proved
`guarded` says nothing at `x = 1`, the point its guard removes. An unguarded theorem can be true only through the junk value: `average_double` is harmless that way, but such a statement may say something paper denies, so read it with the paper-reading rule. Everything here is about `ℚ` and `ℝ`; `Float` follows different rules for division by zero, and no theorem here covers it. Axioms of the lab: {{fact 31-numbers-and-casts/examples/GuardedAverage axioms}}.
:::

:::from-code
A total `/` is a function that returns a default value instead of throwing, like a lookup with a fallback (`getOrElse`, `dict.get(key, 0)`). The guard on a theorem is the check a careful caller makes before the call, written into the theorem's statement, where every user of the theorem must discharge it. The function never fails; the theorem never applies where the check would fail.
:::

:::from-math
The convention costs nothing in the statements of standard theorems: every theorem about division that matters already carries its hypothesis `≠ 0`, because without it the theorem is false in Lean as well as meaningless on paper. The cost moves to your own definitions and statements, which milestone 6 audits: a statement that leaves the hypothesis out is settled by the junk value, sometimes harmlessly and sometimes not. The same reasoning covers `√(-1) = 0`, `log 0 = 0` and `log (-x) = log x`: a law that would fail at those inputs must carry a hypothesis that excludes them, and you read it as you read `div_self`.
:::

## IN YOUR EDITOR

Open `math/chapters/31-numbers-and-casts/examples/GuardedAverage.lean` and put the cursor at the end of the `push_cast` line of `average_const`, line {{fact 31-numbers-and-casts/examples/GuardedAverage#s5 line}}. The Infoview shows:

:::state 31-numbers-and-casts/examples/GuardedAverage@s5 after

The guard `h` sits in the context, above the goal, and the next line, `field_simp`, uses it. Delete `(h : count ≠ 0)` from the statement and watch what `field_simp` does without it, and what happens to the witness at the end of the file. Put the guard back, then check this lesson's exercises from the repository root:

```sh
./prove check 31-04
```

To check the worked file on its own, run `./prove check math/chapters/31-numbers-and-casts/examples/GuardedAverage.lean`. You should see:

:::expected 31-numbers-and-casts/examples/GuardedAverage

## PRACTICE

**Warm-up** (`31-04-ex1`): three proofs are worked for you, one with `field_simp`, one with `nlinarith`, one with `lift`. Adapt each to a new statement: a division undone by a multiplication, a sum of two reciprocals, a product of two numbers, and one more than a nonnegative integer.

**Core** (`31-04-ex2`): the average latency, from blank proofs. Prove the law that needs `count ≠ 0`, the value of the average with no requests, that the law is false without its guard, and that half of an even natural number is exact in `ℚ`.

**Read the proof state** (`31-04-st`, off the clock): two of a teammate's proofs failed. Read both reports and name what each tactic was missing.

**Mixed** (`31-mx`, off the clock): the chapter's mixed item, about the triangle numbers.

:::exercises

## EXPLAIN IT

Open `math/chapters/31-numbers-and-casts/NOTES.md` (run `./prove notes 31` first if it does not exist yet) and answer the three prompts under 31-04, about the Core exercise `31-04-ex2`.

Compare your answers with "31-04 check your explanation" in `math/chapters/31-numbers-and-casts/HINTS.md`.

## YOUR THEOREM

This is milestone 6 of your own theorem, on the math path: junk values and casts in your statement. In {{lesson 06-05}} you checked its quantifier order, and in {{lesson 12-06}} you audited it as a teammate would. Now read it as Lean reads its numbers. Open your folder in `math/my-proofs/`. If you have none yet, your earlier milestones are in `my-proofs/`: create `math/my-proofs/`, copy your claim's file, `MILESTONES.md` and `DECISIONS.md` into it, then run `./prove my-proofs init --math`, which adds the template's other files and keeps yours. Then work through four steps.

1. **List the dangerous operations.** Write down every division, subtraction, square root, logarithm and cast in your statement, and the type each one works in.
2. **Name each junk input.** For each operation, the inputs where Lean's answer differs from paper's: a zero divisor; a subtraction in `ℕ` whose result would be negative; a negative number under a square root; a logarithm of a number that is not positive; a cast placed after a subtraction or division in `ℕ` instead of before it ({{lesson 31-02}}). Decide with the paper-reading rule of {{lesson 12-03}} whether each one needs a guard: false in Lean, misleading, or harmless.
3. **Restate.** Add the guards you need, and write every cast where you mean it, with a type ascription such as `((hi - lo : ℕ) : ℝ)` or `(hi : ℝ) - lo`.
4. **Witness.** Prove that all the guards can hold at once, by applying your theorem to values that satisfy them, as the witnesses in this lesson's files do.

Check it from the repository root:

```sh
./prove check math/my-proofs/MyProofs.lean
./prove axioms math/my-proofs/MyProofs.lean
```

In `math/my-proofs/MILESTONES.md`, under milestone 6, write each junk input with its outcome and the guard or cast you chose; the capstone, milestone 8 (`capstones/your-theorem/`), collects them in its `DECISIONS.md`. Keep your own work in a private repository, never in a public fork of this course.

## CARDS

```card
id: 31-04-a
q: What is `(1 : ℚ) / 0` in Lean, and which laws of division carry a `≠ 0` guard?
a: `0`: division is total, and a zero divisor gives `0`. Laws that would be false at a zero divisor carry the guard (`div_self`: `a / a = 1` needs `a ≠ 0`; `div_mul_cancel₀`: `a / b * b = a` needs `b ≠ 0`); laws that stay true there carry none (`add_div`, `div_zero`).
```

```card
id: 31-04-b
q: Why is `∀ x : ℝ, (x ^ 2 - 1) / (x - 1) = x + 1` false in Lean, and what repairs it?
a: At `x = 1` the left side is `0 / 0`, which is `0`, and the right side is `2`. The guard `x ≠ 1` repairs it: then `field_simp` clears the denominator and `ring` finishes.
```
