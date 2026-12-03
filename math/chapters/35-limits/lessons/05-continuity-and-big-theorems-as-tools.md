---
id: 35-05
title: Continuity and big theorems as tools
minutes: 45
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [fun_prop]
constructs: [div_le_one, irrational_sqrt_two, Continuous, ContinuousOn, ContinuousAt, UniformContinuous, Set.Icc, Monotone, BddAbove, intermediate_value_Icc, tendsto_atTop_ciSup, Continuous.continuousOn, continuous_id, Continuous.mul, Metric.continuousAt_iff, Metric.uniformContinuous_iff, le_ciSup, ciSup_le, min, lt_of_lt_of_le, min_le_left, min_le_right, abs_lt, one_pos, add_sub_cancel_left, sub_sub_cancel_left, continuous_const, Continuous.sub, Set.mem_Icc, upperBounds, IsLUB, isLUB_ciSup]
requires: []
lens: both
lab: proof-theater
lab_model: 35-limits/examples/SqrtTwo
figures: [I154, I14, I3507, I3504, I3501]
recall: [35-04-a, 35-03-b, 06-05-b]
skills: [intent, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. "Eventually" in Mathlib's language ({{lesson 35-04}}): today's second tool ends in a `Tendsto`, and you will read it with the bridge. What bounds a whole sequence ({{lesson 35-03}}): today a bound is a hypothesis you must supply before a theorem will work for you. The same words over a smaller range ({{lesson 06-05}}): "continuous everywhere" and "continuous on an interval" are two statements, and Lean holds them apart.

## COMMIT

A function `f` from ℝ to ℝ is *continuous at* a point `x` when for every tolerance `ε > 0` there is a window `δ > 0` such that every point within `δ` of `x` has its value within `ε` of `f x`. `ε` is read "epsilon" and typed `\epsilon`; `δ` is read "delta" and typed `\delta`.

```commit
id: a
kind: choice
prompt: `fun x => x * x` is continuous at every real number. For a given ε > 0, is there one δ > 0 that works at every point?
choice: x | No: δ must shrink as x grows. | correct
choice: y | Yes: continuous at every point means one δ for all points. | misc=M18
choice: z | Yes: the graph of x * x has the same shape everywhere, so a window that works at one point works at all. | misc=same-shape-everywhere
feedback: x | Right. Near 1 a window of about ε/3 works; near 1000 you need one hundreds of times narrower. No single window serves every point: that would be *uniform continuity*, a stronger property. REASON proves both halves.
feedback: y | "At every point" lets each point have its own window. One window for all points is a stronger promise, called uniform continuity, and the square function cannot keep it: far out on the line its graph is so steep that any fixed window lets the value move by more than 1.
feedback: z | The parabola's shape repeats only in a sketch. Its slope near x is about 2x, so far out the values move hundreds of times faster than near 1, and a window that keeps them within ε at 1 lets them leave the band at 1000. A line, whose slope is the same everywhere, would keep one window.
```

The second prediction is about using a theorem. `Set.Icc 1 2` is read "the closed interval from 1 to 2", the real numbers `c` with `1 ≤ c ≤ 2`. Two facts from chapter 32 come back. `s ⊆ t`, read "s is a subset of t", unfolds to "every member of `s` is a member of `t`" ({{lesson 32-01}}). `f '' s` is read "the image of `s` under `f`", and membership in an image is an `∃` by definition: `y ∈ f '' s` is "there is an `x` in `s` with `f x = y`" ({{lesson 32-03}}, `image_is`).

```commit
id: b
kind: choice
prompt: The goal is `∃ c ∈ Set.Icc (1 : ℝ) 2, c * c = 2`. The intermediate value theorem's conclusion is `Set.Icc (f a) (f b) ⊆ f '' Set.Icc a b`. What does `apply intermediate_value_Icc (by norm_num : (1 : ℝ) ≤ 2)` do?
choice: x | Closes the goal: the statement matches. | misc=hypotheses-are-formalities
choice: y | Leaves two goals: continuity on [1, 2], and that 2 lies between 1 * 1 and 2 * 2. | correct
choice: z | Fails: an ∃ goal cannot match a ⊆ conclusion. | misc=conclusion-must-match-syntactically
feedback: x | A theorem's conclusion is yours only after its hypotheses are proved. `apply` matches the conclusion and hands every hypothesis it could not fill back to you as a goal. The `(by norm_num : …)` argument proved one of them on the spot; the others are left.
feedback: y | Right. The reveal shows Lean's own state, and REASON reads the theorem hypothesis by hypothesis.
feedback: z | `apply` compares up to definitions, not up to spelling. `⊆` unfolds to "every member of the first set is a member of the second", and membership in an image unfolds to an `∃`. After unfolding, the shapes match.
```

## LAB

:::lab proof-theater model=35-limits/examples/SqrtTwo caption="What you're looking at: a proof that some number in [1, 2] has square 2, by one apply of the intermediate value theorem. Each later step discharges one goal the apply left."
Step to the `apply` line and count the goals after it. Read each one's case tag. Then watch which step closes which goal.
:::

:::reveal a
No. One window for every point is *uniform continuity*, a different property. `examples/ContinuityByHand.lean` proves that the square function is continuous at 1 from your own definition, with a window that uses the tolerance. `examples/NotUniform.lean` proves that no single window serves every point. REASON reads both.
:::

:::reveal b
It leaves the theorem's hypotheses. After the `apply`, Lean shows {{goals 35-limits/examples/SqrtTwo@s1}}

`apply` unfolded both sides. `Set.Icc (f a) (f b) ⊆ f '' Set.Icc a b` says: every number between `f a` and `f b` is a value `f c` for some `c` in `[a, b]`. Membership in the image is an `∃`, so it matches your goal, with `f` read off as `fun a => a * a` and the target value as 2. The two goals are what the theorem needs before that conclusion holds: `case hf` asks for continuity on the interval, and `case a` (this `a` is a name Lean invents for an unnamed hypothesis; it has nothing to do with the endpoint `a`) asks that 2 lie between `f 1` and `f 2`, written out without computing them.
:::

## REASON

### Continuity at a point, by your own definition

If you picked "one δ for all points", you merged two definitions that differ only in the order of their quantifiers, as `TendsTo` and `TendsTo'` did in {{lesson 35-01}}. Start with continuity at one point; `∀ x, ContAt f x`, continuity at every point, is weaker than uniform continuity, defined below. Written the way the chapter wrote limits:

```lean
def ContAt (f : ℝ → ℝ) (x : ℝ) : Prop :=
  ∀ ε > 0, ∃ δ > 0, ∀ y, |y - x| < δ → |f y - f x| < ε
```

`ContAt f x` is read "f is continuous at x". The tolerance `ε` draws a band around the value `f x`; the window `δ`, chosen after it, draws an interval around `x`; every `y` in the window must have its value in the band. `∃ δ > 0, P` is short for "there is a `δ` with `δ > 0` and `P`": a pair of facts about one `δ`. If your path took {{lesson 35-00}}, this is its picture:

:::figure I154 caption="What you're looking at: the graph of f, a band of half-width ε around the value f(x₀), and a window of half-width δ around x₀ over which the graph stays inside the band. The band is chosen first." misread="the window must be the widest δ that works"

The worked proof shows the square function continuous at 1:

```lean
theorem sq_contAt_one : ContAt (fun x => x * x) 1 := by
  intro ε hε -- @at c1
  use min 1 (ε / 3) -- @at c2
  constructor -- @at c3
  · positivity -- @at c4
  · intro y hy -- @at c5
    have h1 : abs (y - 1) < 1 := lt_of_lt_of_le hy (min_le_left 1 (ε / 3)) -- @at c6
    have h2 : abs (y - 1) < ε / 3 := lt_of_lt_of_le hy (min_le_right 1 (ε / 3)) -- @at c7
    have h3 : abs (y + 1) < 3 := by -- @at c8
      rw [abs_lt] at h1 ⊢
      constructor <;> linarith [h1.1, h1.2]
    change abs (y * y - 1 * 1) < ε -- @at c9
    have e : y * y - 1 * 1 = (y - 1) * (y + 1) := by ring -- @at c10
    rw [e, abs_mul] -- @at c11
    calc abs (y - 1) * abs (y + 1) ≤ ε / 3 * abs (y + 1) := by gcongr -- @at c12
      _ < ε / 3 * 3 := by gcongr
      _ = ε := by ring
```

The paper idea: `y * y - 1` factors as `(y - 1) * (y + 1)`. The window controls the first factor; the second stays below 3 only while `y` is near 1. So the window `min 1 (ε / 3)`, the smaller of 1 and `ε / 3`, does two jobs: being at most 1 keeps `|y + 1|` below 3, and being at most `ε / 3` keeps the product below `ε / 3 * 3`.

So after `use min 1 (ε / 3)` the goal is that pair, joined by `∧`, which `constructor` splits into `case h.left` (the window is positive) and `case h.right`:

:::state 35-limits/examples/ContinuityByHand@c2 after

After `intro y hy` the goal shows the function as written, `fun` and all, applied to `y`:

:::state 35-limits/examples/ContinuityByHand@c5 after

`change` restates it as the arithmetic it means. After the factoring and {{name abs_mul}}, which splits the absolute value of a product, the goal sits next to the two facts that bound its factors:

:::state 35-limits/examples/ContinuityByHand@c11 after

:::deeper Cards for this lesson: which library facts did the proofs use without a card in the text?
Read at ℝ: {{name min_le_left}} and {{name min_le_right}}: the smaller of two numbers is at most each. {{name lt_of_lt_of_le}}: from `a < b` and `b ≤ c`, conclude `a < c`. {{name abs_lt}}: `|a| < b` exactly when `-b < a` and `a < b`. `abs_mul`: the absolute value of a product is the product of the absolute values. {{name continuous_id}}: the identity function is continuous. {{name Continuous.mul}}: a product of continuous functions is continuous. {{name div_le_one}}: for positive `b`, `a / b ≤ 1` exactly when `a ≤ b`. {{name continuous_const}}: a constant function is continuous. {{name Continuous.sub}}: a difference of continuous functions is continuous. {{name add_sub_cancel_left}}: `a + b - a = b`. Their cards:

```lean
/--
info: lt_of_lt_of_le.{u_1} {α : Type u_1} [Preorder α] {a b c : α} (hab : a < b) (hbc : b ≤ c)
  : a < c
-/
#guard_msgs (whitespace := lax) in
#check lt_of_lt_of_le
```

```lean
/-- info: min_le_left.{u_1} {α : Type u_1} [LinearOrder α] (a b : α) : min a b ≤ a -/
#guard_msgs (whitespace := lax) in
#check min_le_left
```

```lean
/--
info: abs_lt.{u_1} {α : Type u_1} [AddGroup α] [LinearOrder α] [AddLeftMono α] {a b : α}
  [AddRightMono α] : |a| < b ↔ -b < a ∧ a < b
-/
#guard_msgs (whitespace := lax) in
#check abs_lt
```

```lean
/--
info: continuous_id.{u_1} {X : Type u_1} [TopologicalSpace X] : Continuous id
-/
#guard_msgs (whitespace := lax) in
#check continuous_id
```

```lean
/--
info: Continuous.mul.{u_1, u_2} {M : Type u_1} [TopologicalSpace M] [Mul M] [ContinuousMul M]
  {X : Type u_2} [TopologicalSpace X] {f g : X → M} (hf : Continuous f) (hg : Continuous g)
  : Continuous (f * g)
-/
#guard_msgs (whitespace := lax) in
#check Continuous.mul
```

```lean
/--
info: div_le_one.{u_1} {α : Type u_1} [Semifield α] [PartialOrder α] [PosMulReflectLT α] {a b : α}
  (hb : 0 < b) : a / b ≤ 1 ↔ a ≤ b
-/
#guard_msgs (whitespace := lax) in
#check div_le_one
```

```lean
/--
info: continuous_const.{u_1, u_2} {X : Type u_1} {Y : Type u_2} [TopologicalSpace X]
  [TopologicalSpace Y] {y : Y} : Continuous fun x => y
-/
#guard_msgs (whitespace := lax) in
#check continuous_const
```

```lean
/--
info: Continuous.sub.{u_1, u_3} {G : Type u_1} {X : Type u_3} [TopologicalSpace X]
  [TopologicalSpace G] [Sub G] [ContinuousSub G] {f g : X → G} (hf : Continuous f)
  (hg : Continuous g) : Continuous (f - g)
-/
#guard_msgs (whitespace := lax) in
#check Continuous.sub
```

```lean
/-- info: add_sub_cancel_left.{u_3} {G : Type u_3} [AddCommGroup G] (a b : G) : a + b - a = b -/
#guard_msgs (whitespace := lax) in
#check add_sub_cancel_left
```

`min_le_right` has the same shape as `min_le_left`; `abs_mul` is in the 35-02 cards. Every card of this lesson is in the 35-05 section of `demos/LimitCards.lean`.
:::

Mathlib's own {{name ContinuousAt}} is stated with `Tendsto` ({{lesson 35-04}}); the note for proof writers connects it to yours.

### One window for every point

Move "for every point" after the window and you get *uniform continuity*:

```lean
def UnifCont (f : ℝ → ℝ) : Prop :=
  ∀ ε > 0, ∃ δ > 0, ∀ x y, |y - x| < δ → |f y - f x| < ε
```

`UnifCont f` is read "f is uniformly continuous". The window is chosen once, before any point, so it must serve them all. This is figure I14's rule again: a witness may depend only on names chosen before it.

:::fold Write something before opening: is the shift `fun x => x + 7` uniformly continuous?
Yes. Moving the input by less than `δ` moves the value by exactly as much, so the window `δ = ε` works at every point: it depends on `ε` only. A steeper graph needs a narrower window, and a graph whose slope grows without bound needs ever narrower ones.
:::

:::figure I14 caption="What you're looking at: the two quantifier orders of 06-05 as rows of choices. In UnifCont the window δ plays the role of m and the point x that of n: δ comes first and serves every x." misread="swapping quantifiers is harmless"

Why can the square function not keep that promise? Its graph gets steeper as `x` grows, so the same band of values needs a narrower window farther out:

:::figure I3507 caption="What you're looking at: y = x · x with bands of equal half-width ε at x = 1 and x = 3. The window that works at 3 is narrower; the window from 1, used at 3, overshoots." misread="uniform continuity is about how big f is, not how fast it changes"

:::misconception M18 src=math/chapters/35-limits/demos/DeltaBeforeX.lean
Lean enforces the order. `demos/DeltaBeforeX.lean` tries to prove `UnifCont (fun x => x * x)` with a window that works at a point, `use min 1 (ε / (2 * abs x + 1))`, and Lean rejects the line: it does not know the name `x` there. No point exists yet when the window is chosen.
:::

That only shows one window fails. `examples/NotUniform.lean` proves that every window fails: the farther out, the steeper the graph, so whatever window `δ` is offered, two points closer than `δ` far enough out have squares more than 1 apart. The note below has the plan and the proof.

:::deeper Every window fails: the plan and the proof
```lean
theorem sq_not_unifCont : ¬ UnifCont (fun x => x * x) := by
```

The plan: take the tolerance 1. Whatever window `δ` is offered, go to the point `x = 1/δ` and step half the window to `y = 1/δ + δ/2`. The points are closer than `δ`, yet `y * y - x * x = 1 + δ * δ / 4`, more than 1. The farther out, the steeper the graph, and `1/δ` is far enough out for any `δ`. {{lesson 06-05}} met this fact in a note for proof writers; here Lean checks it from your definition.

Where does the proof get two points from, and why may they depend on δ? The hypothesis `h : UnifCont fun x => x * x` is a promise with the tolerance as input, so `h 1 one_pos` uses it at tolerance 1 and `obtain` opens the box: a window `δ`, the fact `hδ : δ > 0`, and `hδx`, the promise for every pair of points. The points are chosen after `δ`, so they may use it. The rest is algebra:

```lean
  intro h -- @at n1
  obtain ⟨δ, hδ, hδx⟩ := h 1 one_pos -- @at n2
  have hxy : abs (1 / δ + δ / 2 - 1 / δ) < δ := by -- @at n3
    rw [add_sub_cancel_left, abs_of_pos (by positivity)]
    linarith
  have hy := hδx (1 / δ) (1 / δ + δ / 2) hxy -- @at n4
  have e : (1 / δ + δ / 2) * (1 / δ + δ / 2) - 1 / δ * (1 / δ) = 1 + δ * δ / 4 := by -- @at n5
    field_simp
    ring
  change abs ((1 / δ + δ / 2) * (1 / δ + δ / 2) - 1 / δ * (1 / δ)) < 1 at hy -- @at n6
  rw [e, abs_of_pos (by positivity)] at hy -- @at n7
  have hpos : 0 < δ * δ / 4 := by positivity -- @at n8
  linarith -- @at n9
```

After the rewrite, `hy` says that `1 + δ * δ / 4` is below 1, and `hpos` says the added part is positive. `linarith` finds the contradiction.
:::

### A theorem is a checklist

Mathlib has proved deeper facts, and you use them as tools: read the statement hypothesis by hypothesis, and supply each one. The intermediate value theorem:

```lean
/--
info: intermediate_value_Icc.{u, u_1} {α : Type u} [TopologicalSpace α]
  [ConditionallyCompleteLinearOrder α] [OrderTopology α] [DenselyOrdered α] {δ : Type u_1}
  [LinearOrder δ] [TopologicalSpace δ] [OrderClosedTopology δ] {a b : α} (hab : a ≤ b)
  {f : α → δ} (hf : ContinuousOn f (Set.Icc a b)) : Set.Icc (f a) (f b) ⊆ f '' Set.Icc a b
-/
#guard_msgs (whitespace := lax) in
#check intermediate_value_Icc
```

Read it slot by slot, at ℝ:

- `α` and `δ` are the types of inputs and values (this `δ` names a type, not a window). The square brackets are hypotheses too, which Lean discharges for ℝ; the note after this list says which two do the work.
- `(hab : a ≤ b)`: the interval is not empty.
- `(hf : ContinuousOn f (Set.Icc a b))`: `f` is continuous at every point of `[a, b]`, judged from inside the interval. Nothing is asked outside it.
- The conclusion: every number between `f a` and `f b` is `f c` for some `c` in `[a, b]`.
- To use the conclusion for one value `y`, you supply a third fact: `y ∈ Set.Icc (f a) (f b)`, that `y` lies between `f a` and `f b`. After `apply`, it is the goal tagged `case a`.

:::deeper Why ℝ: the two square brackets that do the work
`ConditionallyCompleteLinearOrder α` says every nonempty set that is bounded above has a least upper bound; the rationals lack it, and over them the theorem fails, since no rational number has square 2 (√2 is irrational, which this chapter takes on trust; Mathlib proves it as {{name irrational_sqrt_two}}). `DenselyOrdered α` says there is a point between any two; the integers lack it, and on them the function `2n`, from 0 to 2, never takes the value 1. Together they make an interval connected: it has no gap for a value to fall through.
:::

:::figure I3504 caption="What you're looking at: the theorem as a machine with three slots. With every slot proved, its conclusion is yours. With the continuity slot empty there is no conclusion, and a function with a jump shows why." misread="a theorem's conclusion holds without its hypotheses"

If you picked "closes the goal: the statement matches", you treated the slots as formalities. The figure's lower panel is the reason they are not: a function that jumps over the value `y` meets the other two slots and has no `c`.

:::two-handed math name="the square root of 2 exists"
Is there a real number whose square is 2? You could try to build one as a limit of decimals. The intermediate value theorem shows one exists without building it:

```lean
theorem sqrt_two_exists : ∃ c ∈ Set.Icc (1 : ℝ) 2, c * c = 2 := by
  apply intermediate_value_Icc (by norm_num : (1 : ℝ) ≤ 2) -- @at s1
  · exact (continuous_id.mul continuous_id).continuousOn -- @at s2
  · constructor <;> norm_num -- @at s3
```

The `apply` line fills `hab` with `norm_num`; the other two slots come back as goals. The first is closed by a continuity proof built from the identity function, restricted to the interval with `.continuousOn`. Membership in {{name Set.Icc}} is a pair of inequalities, which `constructor` splits and `norm_num` checks.
:::

:::two-handed code name="a root for bisection to find"
Bisection looks for a root of `g x = x * x * x - x - 1` on `[1, 2]`. The values at the ends, `g 1` and `g 2`, are {{fact 35-limits/examples/Bisection#ends eval}}: opposite signs. So it halves the interval and keeps the half where the sign still changes. The loop never asks whether a root exists. `cubic_root_exists` in `examples/Bisection.lean` answers that by the steps that found the square root of 2: one `apply`, a continuity proof built the way `g` is, and the check of the signs.
:::

:::deeper The bisection loop, and the cubic's proof
`examples/Bisection.lean` runs the loop in exact rationals; the intervals it keeps, each written (left end, right end), are {{fact 35-limits/examples/Bisection#halvings eval}}. The proof that a root exists:

```lean
theorem cubic_root_exists : ∃ c ∈ Set.Icc (1 : ℝ) 2, c * c * c - c - 1 = 0 := by
  have hab : (1 : ℝ) ≤ 2 := by norm_num
  apply intermediate_value_Icc hab -- @at r1
  · exact ((((continuous_id.mul continuous_id).mul continuous_id).sub continuous_id).sub
      continuous_const).continuousOn -- @at r2
  · constructor -- @at r3
    · norm_num -- @at r4
    · norm_num -- @at r5
```

Continuity is built the way `g` is: `x * x * x`, minus `x`, minus a constant. This time the proof names `hab` on its own line, and splits the membership with `constructor` before `norm_num` checks each half. The file proves a root exists, not that the loop converges to it.
:::

:::deeper How is "x * x is continuous" built from smaller facts?
`continuous_id` says the identity function is continuous; `Continuous.mul` says a product of continuous functions is, so `continuous_id.mul continuous_id` proves `x * x` continuous everywhere. `continuous_const` and `Continuous.sub` handle constants and differences. Their cards are in the note "Cards for this lesson". `f * g` is the function whose value at `x` is `f x * g x`; Lean accepts it where `fun a => a * a` is asked because the two unfold to the same function.
:::

Building a continuity proof by hand is the assembly of {{lesson 35-04}}'s limits by composition: the identity, a product, a difference, a constant. The tactic {{tactic fun_prop}} does that assembly for you: it proves that a function built from continuous pieces is continuous, everywhere, on a set or at a point. `sqrt_two_exists'` in `examples/SqrtTwo.lean` discharges the continuity slot with it:

```lean
theorem sqrt_two_exists' : ∃ c ∈ Set.Icc (1 : ℝ) 2, c * c = 2 := by
  apply intermediate_value_Icc (by norm_num : (1 : ℝ) ≤ 2) -- @at p1
  · fun_prop -- @at p2
  · constructor <;> norm_num -- @at p3
```

`fun_prop` proves the goal `ContinuousOn` as it stands, so no `.continuousOn` is needed. It fails when a piece has no continuity fact it knows, such as division by a value that may be 0; build that piece by hand.

The continuity slot asks for {{name ContinuousOn}}, and {{name Continuous}} is a different statement:

:::read-the-error 35-limits/demos/EverywhereNotOn
- Lean underlines `hc` in `exact hc`, on line {{fact 35-limits/demos/EverywhereNotOn first_error_line}}.
- "has type `Continuous fun x => x * x`": `hc` says the square function is continuous at every real number. "expected to have type `ContinuousOn (fun a => a * a) (Set.Icc 1 2)`": the goal asks for continuity on the interval only.
- The cause: `hc` proves a stronger statement than the goal, but a different one. `exact` accepts a proof of the goal's statement, not of something that implies it. The names `x` and `a` in the two `fun`s do not matter.
- The fix: `exact hc.continuousOn`. {{name Continuous.continuousOn}}, whose card follows, is the step from everywhere to any set.
:::

```lean
/--
info: Continuous.continuousOn.{u_1, u_2} {α : Type u_1} {β : Type u_2} [TopologicalSpace α]
  [TopologicalSpace β] {f : α → β} {s : Set α} (h : Continuous f) : ContinuousOn f s
-/
#guard_msgs (whitespace := lax) in
#check Continuous.continuousOn
```

### Monotone convergence, the second tool

An *upper bound* of a sequence is a number at least as large as every term. The *least upper bound*, or *supremum*, is an upper bound with no smaller upper bound, and it need not be a term: the climbing sequence `0, 1/2, 2/3, …` has the upper bounds 1, 2 and 7, and its least upper bound 1 is not one of its terms:

:::figure I3501 caption="What you're looking at: the climbing sequence's terms crowding toward 1 on a number line; 1 is the least upper bound and no term equals it; 2 and 7 are upper bounds too; later terms pass 0.9." misread="the least upper bound is the largest term"

A sequence that never goes down and stays below some bound tends to its least upper bound. Mathlib's card:

```lean
/--
info: tendsto_atTop_ciSup.{u_1, u_3} {α : Type u_1} {ι : Type u_3} [Preorder ι]
  [TopologicalSpace α] [ConditionallyCompletePartialOrderSup α] [SupConvergenceClass α]
  {f : ι → α} (h_mono : Monotone f) (hbdd : BddAbove (Set.range f))
  : Filter.Tendsto f Filter.atTop (nhds (⨆ i, f i))
-/
#guard_msgs (whitespace := lax) in
#check tendsto_atTop_ciSup
```

Two slots in parentheses. `Monotone f`: if `m ≤ n` then `f m ≤ f n`. `BddAbove (Set.range f)`: some number is at least every value of `f` (`Set.range f` is the set of values, {{lesson 32-03}}). The two square brackets on `α` are requirements that ℝ meets (the note after the next state says what they ask), so `apply` fills them by itself. The conclusion is a limit in Mathlib's form, and the limit is `⨆ i, f i`, read "the supremum over i of f i": the least upper bound of the values. You will read `⨆` and never need to type it. `examples/MonotoneLimit.lean` applies it to `climb n = 1 - 1 / (n + 1)`, taking the bound as a hypothesis `hbdd` (proving such a bound, and naming the supremum, for another sequence is your Core exercise):

:::state 35-limits/examples/MonotoneLimit@t1 after

:::deeper The square brackets of monotone convergence
`ConditionallyCompletePartialOrderSup` and `SupConvergenceClass` ask that every nonempty set that is bounded above (and directed) has a least upper bound, and that a monotone sequence approaches it. Mathlib proves both for ℝ. Over ℚ the first fails: the rationals below √2 have no least upper bound in ℚ.
:::

`⨆` is the least upper bound in Mathlib's own terms. {{name IsLUB}} is the definition: `IsLUB s a` says that `a` is the least member of `upperBounds s`, the set of upper bounds of `s`:

```lean
/--
info: def IsLUB.{u_1} : {α : Type u_1} → [LE α] → Set α → α → Prop :=
fun {α} [LE α] s => IsLeast (upperBounds s)
-/
#guard_msgs in
#print IsLUB
```

At a sequence of reals, {{name isLUB_ciSup}} reads: if the values are bounded above, `⨆ i, f i` is their least upper bound. The bound slot of monotone convergence is the same hypothesis:

```lean
/--
info: isLUB_ciSup.{u_1, u_4} {α : Type u_1} {ι : Sort u_4} [ConditionallyCompleteLattice α]
  [Nonempty ι] {f : ι → α} (H : BddAbove (Set.range f)) : IsLUB (Set.range f) (⨆ i, f i)
-/
#guard_msgs (whitespace := lax) in
#check isLUB_ciSup
```

What does the bound slot ask, in a proof? `BddAbove (Set.range f)` unfolds to "some number is in the upper bounds of the set of values". `examples/MonotoneLimit.lean` shows it on the reciprocal sequence, with the bound 1: after `refine ⟨1, ?_⟩` names the bound, `rintro _ ⟨n, rfl⟩` takes an arbitrary value. A value of the sequence is `recip n` for some `n`: the pattern `⟨n, rfl⟩` opens that `∃` and puts `recip n` in place of the value:

:::state 35-limits/examples/MonotoneLimit@b2 both

:::deeper The first slot, proved: why can `intro` start a proof of `Monotone climb`?
The first slot for the climbing sequence is proved in the same file:

```lean
theorem climb_mono : Monotone climb := by
  intro m n hmn -- @at m1
  have h : (m : ℝ) ≤ n := by exact_mod_cast hmn -- @at m2
  rw [climb, climb] -- @at m3
  gcongr -- @at m4
```

{{name Monotone}} unfolds to a `∀`: for all `m` and `n`, `m ≤ n` implies `climb m ≤ climb n`. So `intro` takes two indices and `hmn : m ≤ n`. After the cast and the unfolding the goal is {{goals 35-limits/examples/MonotoneLimit@m3}} and `gcongr` ({{lesson 31-05}}) reduces it to the comparison of the indices, which `h` supplies.
:::

:::paper
Let f(x) = x · x. It is continuous on [1, 2], since it is a product of continuous functions. f(1) = 1 and f(2) = 4, and 1 ≤ 2 ≤ 4, so 2 lies between f(1) and f(2). By the intermediate value theorem, f takes every value between f(1) and f(2) somewhere on the interval. In particular there is c with 1 ≤ c ≤ 2 and f(c) = 2, that is, c · c = 2. So 2 has a square root in [1, 2].
:::

:::not-proved
`sqrt_two_exists` says some number in `[1, 2]` has square 2. It does not say which number, give a decimal expansion, or say there is only one. It is not an algorithm: the rational loop in `examples/Bisection.lean` and any `Float` bisection are not covered, and nothing here says their output is near a root. It trusts Mathlib's proof of the intermediate value theorem, which rests on the completeness of ℝ, and your reading of `Set.Icc` and of the statement. Axioms: {{fact 35-limits/examples/SqrtTwo axioms}}.
:::

:::from-code
Read uniform continuity as an input-precision contract that does not look at the input. For a target output precision `ε`, it names one input precision `δ` good for every input. The square function breaks it: near `x = 1000` the output moves about 2000 times as fast as the input. Bisection has a bound of the uniform kind: after `k` halvings of `[1, 2]` the interval has width `1/2` multiplied by itself `k` times, whatever the function, so the number of steps for width below `ε` depends on `ε` only.
:::

:::from-math
`ContinuousAt` and {{name UniformContinuous}} are Mathlib's definitions, stated with filters. {{name Metric.continuousAt_iff}} and {{name Metric.uniformContinuous_iff}} turn them into the ε–δ forms, with `dist` in place of the bars, as {{name Real.dist_eq}} did for limits:

```lean
/--
info: Metric.continuousAt_iff.{u, v} {α : Type u} {β : Type v} [PseudoMetricSpace α]
  [PseudoMetricSpace β] {f : α → β} {a : α} : ContinuousAt f a ↔ ∀ ε > 0, ∃ δ > 0, ∀
  ⦃x : α⦄, dist x a < δ → dist (f x) (f a) < ε
-/
#guard_msgs (whitespace := lax) in
#check Metric.continuousAt_iff
```

A function continuous on a closed bounded interval is uniformly continuous there (the Heine–Cantor theorem). On ℝ, which is unbounded, the square function fails because its slope grows without bound; a line, whose slope never changes, is uniformly continuous on all of ℝ.
:::

## IN YOUR EDITOR

Open `math/chapters/35-limits/examples/SqrtTwo.lean` and put the cursor at the end of the `apply` line, line {{fact 35-limits/examples/SqrtTwo#s1 line}}. The Infoview shows:

:::state 35-limits/examples/SqrtTwo@s1 after

Each goal carries a case tag: `hf` is the name the theorem's card gives the continuity hypothesis, and `a` is the name Lean gives an unnamed hypothesis, here the membership that `⊆` unfolds to. Move the cursor into the next line and watch the first goal close. Then check this lesson's items from the repository root:

```sh
./prove check 35-05
```

Each exercise reports starter state until you fill its gaps; the read-the-state item reports which questions have no answer yet. To check the worked file on its own, run `./prove check math/chapters/35-limits/examples/SqrtTwo.lean`. You should see:

:::expected 35-limits/examples/SqrtTwo

## PRACTICE

**Warm-up** (`35-05-ex1`): prove that the line `t ↦ 3 * t + 1` is continuous at every point, from `ContAt`. Choose the window.

**Core** (`35-05-ex2`): discharge the second hypothesis of monotone convergence for the rising sequence `0, 1, 4/3, 3/2, …`, then use the tool and uniqueness of limits to show its least upper bound is 2.

**Read the proof state** (`35-05-st`, off the clock): read what the `apply` in the cubic's proof left to prove, a state this page does not show.

:::exercises

## EXPLAIN IT

Open `math/chapters/35-limits/NOTES.md` (run `./prove notes 35` first if it does not exist yet) and answer the three prompts under 35-05, about the Core exercise `35-05-ex2`:

1. What I proved, and why the statement says what I meant.
2. Which hypothesis or definition, if changed, breaks it.
3. What this proof does not establish.

Compare your answers with "35-05 check your explanation" in `math/chapters/35-limits/HINTS.md`.

## CARDS

```card
id: 35-05-a
q: Continuity at every point versus uniform continuity: what changes in the statement?
a: The order: in uniform continuity δ is chosen before x, so one δ serves every point.
```

```card
id: 35-05-b
q: After apply intermediate_value_Icc, what are the remaining goals?
a: The hypotheses the call did not supply: continuity on the interval and that the target value lies between f a and f b, and also a ≤ b unless you passed it as an argument.
```
