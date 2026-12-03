---
id: 33-02
title: gcd and Bézout
minutes: 40
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [set]
constructs: [Nat.gcd_dvd_left, Nat.gcd_dvd_right, termination_by, decreasing_by, Nat.gcdA, Nat.gcdB, Nat.gcd_eq_gcd_ab, Nat.Coprime, Nat.dvd_one]
requires: []
lens: both
lab: proof-theater
lab_model: 33-number-theory/examples/GcdCombination
figures: [I104, I3303]
recall: [33-01-a, 06-03-a, 11-03-a]
skills: [search, intent]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. The first is from {{lesson 33-01}}: `a ∣ b` is an `∃`, a witness `c` with `b = a * c`. Today every fact about the gcd is a fact of that shape. The second is from {{lesson 06-03}}: when you open an `∃`, you learn a name and one fact about it, nothing more. The third is from {{lesson 11-03}}: why `exact?` can fail on a true goal. The Core exercise of this lesson is a goal where `exact?` alone does not finish.

## COMMIT

:::familiar math
The *greatest common divisor* of two natural numbers `a` and `b`, the gcd, is the common divisor that every common divisor divides. When `a` and `b` are not both 0, that is the largest number that divides both. For 0 and 0 every number is a common divisor, and the one they all divide is 0, the top of the divisibility order: `Nat.gcd 0 0` is {{fact 33-number-theory/demos/BezoutCards#gcdZero eval}}. Euclid's algorithm finds it without listing any divisors. Replace the pair `(a, b)` by `(b, a % b)`, where `a % b` (read "a mod b") is the remainder when you divide `a` by `b`. Repeat until the second number is `0`; the first number is then the gcd. The pair changes, and the gcd does not: write `a = q * b + r`, with `q` the quotient and `r` the remainder. A number that divides `a` and `b` also divides `r = a - q * b`, and a number that divides `b` and `r` also divides `a`. So the two pairs have the same common divisors, and so the same gcd.
:::

Written in Lean, the algorithm is one line. Nothing in it says why it stops.

```commit
id: a
kind: choice
prompt: Euclid's algorithm in Lean: `def euclid (a b : ℕ) : ℕ := if b = 0 then a else euclid b (a % b)`, and nothing more. What does Lean do?
choice: y | It accepts it: `a % b` is smaller than `b`, so the calls stop. | misc=M41
choice: x | It refuses the definition: it cannot tell why the calls stop. | correct
choice: z | It accepts it, with a warning about termination. | misc=lean-warns-half-right
choice: w | It accepts it: every recursive function on `ℕ` ends. | misc=M41
feedback: x | Right. The calls do stop, because `a % b < b` whenever `b` is not 0, but Lean does not find that argument by itself. REASON reads the message line by line.
feedback: y | That is why the algorithm stops, and it is the argument Lean needs. Lean does not find it on its own: its default search fails, and it refuses the definition until you supply the measure and the proof.
feedback: z | Lean has no "accepted with a warning" for a function it cannot show to stop. It refuses the definition, and nothing named `euclid` exists afterwards.
feedback: w | Some recursive functions on `ℕ` never end: one that calls itself on the same number loops. Lean accepts recursion only when it can see why it ends, and here it cannot.
```

Lean can compute with a definition in two places. Keep them apart:

| | Program runner: `#eval`, `#guard` | Tactics that compute: `decide`, `rfl` |
|---|---|---|
| How it computes | runs the definition as compiled machine code | unfolds the definition, one step at a time |
| Speed | fast | slow on large inputs |
| What you get | a value, which is not a proof | a proof |

```commit
id: b
kind: choice
prompt: Suppose `euclid` is written with a measure, the second number `b`, and a proof that it shrinks at every call, so that Lean accepts it, and `#eval euclid 252 198` prints {{fact 33-number-theory/demos/EuclidComputes#euclid252 eval}}. Does `example : euclid 252 198 = 18 := by decide` (default setting) go through?
choice: y | Yes: `#eval` computed 18, and `decide` computes the same way. | misc=M93
choice: z | Yes: Lean accepted the definition, so `decide` can unfold every call. | misc=M93
choice: x | No: at its default setting `decide` does not unfold `euclid`, so it never reaches a number. | correct
feedback: x | Right. `#eval` is the program runner. `decide` unfolds definitions through the elaborator's reduction, the computation tactics see, and Lean marks a definition built with a measure as one that reduction does not unfold at its default setting. REASON shows what to use instead.
feedback: y | `#eval` runs compiled machine code, and its answer is not a proof. `decide` unfolds the definition step by step, through the elaborator's reduction, and at its default setting that reduction does not unfold `euclid`.
feedback: z | Accepted means Lean has a proof that every call ends. Lean then marks the definition as one that tactics do not unfold on their own, so `decide` at its default setting stops at the first call.
```

## LAB

Run the one-line definition, `demos/EuclidNeedsMeasure.lean`, from the repository root:

```sh
./prove check math/chapters/33-number-theory/demos/EuclidNeedsMeasure.lean
```

:::expected 33-number-theory/demos/EuclidNeedsMeasure

The one-line definition does not get through; reveal a says what the message asks for. `demos/EuclidComputes.lean` holds the fixed definition: it names a measure, the second number `b`, and proves that it shrinks at every call. Lean accepts that `euclid`, and `#eval euclid 252 198` prints {{fact 33-number-theory/demos/EuclidComputes#euclid252 eval}}, the gcd of 252 and 198.

Then settle commit b: open `math/chapters/33-number-theory/demos/EuclidComputes.lean` in your editor. It holds the accepted `euclid` and tries `#eval`, `decide` and `rfl` on `euclid 252 198`; the message above each attempt is the one Lean prints, pinned by `#guard_msgs`. Read the `decide` attempt before you open reveal b. From the shell:

```sh
./prove check math/chapters/33-number-theory/demos/EuclidComputes.lean
```

:::expected 33-number-theory/demos/EuclidComputes

The file's one deliberate failure is `euclidMeasureOnly`, a copy that names the measure and does not prove it shrinks; REASON reads its message.

:::reveal a
Lean refuses the definition. The message ends "Please use `termination_by` to specify a decreasing measure": Lean is asking you for the reason the calls stop. The mathematics is right; what is missing is an argument Lean can check. REASON reads the message phrase by phrase and supplies the argument in two lines.
:::

:::misconception M41 src=math/chapters/33-number-theory/demos/EuclidNeedsMeasure.lean
A recursion you can see ends is not yet one Lean accepts. Lean accepts a function that calls itself only when each call is on a piece of an input, as `n` is a piece of `n + 1`, or when you name a measure that shrinks at every call and Lean can prove that it does. In Euclid's algorithm the shrinking is a fact about remainders, and Lean wants that fact stated.
:::

Now the other half of this lesson: the worked proof that the gcd divides every sum of multiples of `a` and `b`. Step through it and watch the second line of the context.

:::lab proof-theater model=33-number-theory/examples/GcdCombination caption="What you're looking at: the worked proof that the gcd of a and b divides a * x + b * y, one step at a time; the context before and after set, then two facts and the closing line."
Step to the `set` line. What appears in the context, and what changed in the goal? Then step to the last line: which two facts does it use?
:::

:::reveal b
`decide` fails. `demos/EuclidComputes.lean` pins its message:

```lean
/--
error: Tactic `decide` failed to reduce
  @decide (euclid 252 198 = 18) (instDecidableEqNat (euclid 252 198) 18)
to `true` or `false`.

After unfolding the instances `instDecidableEqNat` and `Nat.decEq`, reduction got stuck at
  (euclid 252 198).beq 18
-/
#guard_msgs in
example : euclid 252 198 = 18 := by
  decide
```

Read the last line: Lean tried to compare `euclid 252 198` with 18 and got stuck, because at its default setting it does not unfold `euclid` at all. This is what the table before commit b left out. A definition built with a measure runs in the program runner like any other; for the tactics that compute, Lean marks it *irreducible*, not to be unfolded, and at their default setting they stop there. `rfl` fails on the same equation, and `norm_num [euclid]` proves it. REASON shows both.
:::

## REASON

### Lean asks why it stops

If you picked "it accepts it: `a % b` is smaller than `b`", you had the right reason, and Lean still refused. Lean's functions are mathematical functions: each must return a value for every input. A looping definition would state an equation such as `f n = f n + 1`, which no number satisfies, and accepting it would let Lean prove `0 = 1`. So a function that calls itself needs a reason that the calls end. Here is how Lean says it found none:

:::read-the-error 33-number-theory/demos/EuclidNeedsMeasure
- Lean flags line {{fact 33-number-theory/demos/EuclidNeedsMeasure first_error_line}}, the line that names `euclid`: the whole definition is refused, so nothing called `euclid` exists afterwards.
- "failed to infer structural recursion": Lean's first try. A call is *structural* when its argument is a piece of an input, as `n` is a piece of `n + 1`. Here the call gets `b` and `a % b`, which are new numbers, not pieces of `a` or `b`. That is what "Cannot use parameter a" and "Cannot use parameter b" say.
- "Could not find a decreasing measure": the second try. A *measure* is a number that must get smaller at every call. Lean tried each argument as the measure; the table has one row for the one recursive call, and `?` under `a` and under `b` means that every proof it tried failed. It did not prove that `a % b` is smaller than `b`.
- The fix is in the last line: name the measure with `termination_by`, and prove that it shrinks.
:::

`termination_by b` names `b` as the measure. Lean then asks for one fact, `a % b < b`, with the hypothesis that `b` is not `0` in the context, as `demos/EuclidComputes.lean` pins. `decreasing_by exact Nat.mod_lt a (by omega)` proves it, from the library fact that a remainder is smaller than a positive divisor.

```lean
/--
error: failed to prove termination, possible solutions:
  - Use `have`-expressions to prove the remaining goals
  - Use `termination_by` to specify a different well-founded relation
  - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
a b : ℕ
h✝ : ¬b = 0
⊢ a % b < b
-/
#guard_msgs in
def euclidMeasureOnly (a b : ℕ) : ℕ :=
  if b = 0 then a else euclidMeasureOnly b (a % b)
termination_by b
```

```lean
/-- Euclid's algorithm, with the measure `b` and the proof that it shrinks at every call. -/
def euclid (a b : ℕ) : ℕ :=
  if b = 0 then a else euclid b (a % b)
termination_by b
decreasing_by exact Nat.mod_lt a (by omega)

/-- info: Nat.mod_lt (x : ℕ) {y : ℕ} (hy : 0 < y) : x % y < y -/
#guard_msgs in
#check Nat.mod_lt
```

`h✝` is a hypothesis Lean named for itself (the `✝` means you cannot refer to it by that name), and `by omega` proves `0 < b` from it. On 252 and 198 the measure goes down like this:

:::figure I3303 caption="What you're looking at: each call of Euclid's algorithm on 252 and 198 as a pair (a, b) beside its measure b; each call replaces b by the smaller a % b, and decreasing_by proves that step." misread="Lean sees that the measure shrinks without being told"

In this chapter the definition is always supplied: you read it, you never write it. On the core paths, chapter 09 introduced both keywords in {{lesson 09-03}}.

:::from-code
`termination_by` is a loop variant. Dafny writes the same idea as a `decreases b` clause on a loop or a recursive method, and asks its prover to show that `b` gets smaller at each turn and never drops below zero. In Lean the variant is a natural number, so "never below zero" is free, and `decreasing_by` is the proof that it gets smaller.
:::

### Accepted is not computed by `rfl`

Commit b asked what `decide` does with the accepted `euclid`. `#eval` and `#guard` both compute 18:

```lean
/-- info: 18 -/
#guard_msgs in
#eval euclid 252 198

#guard euclid 252 198 == 18
```

`decide` gets stuck, as the reveal showed, and so does `rfl`:

```lean
/--
error: Tactic `rfl` failed: The left-hand side
  euclid 252 198
is not definitionally equal to the right-hand side
  18

⊢ euclid 252 198 = 18
-/
#guard_msgs in
example : euclid 252 198 = 18 := by
  rfl
```

:::misconception M93 src=math/chapters/33-number-theory/demos/EuclidComputes.lean
If you picked "yes: `#eval` computed 18", you read "accepted" as "computes everywhere". The program runner, `#eval` and `#guard`, runs compiled machine code. The tactics that compute, `decide` and `rfl`, unfold definitions through the elaborator's reduction, and Lean marks a definition built with a measure as one that reduction does not unfold at the default setting. Test such a definition with `#guard`; prove things about it with its equation.
:::

What Lean gives you in place of unfolding is an equation, generated from the definition and proved once:

```lean
/--
info: EuclidComputes.euclid.eq_1 (a b : ℕ) : euclid a b = if b = 0 then a else euclid b (a % b)
-/
#guard_msgs in
#check euclid.eq_1

/-- The equation of `euclid`, used once per call, computes the answer. -/
theorem euclid_252_198 : euclid 252 198 = 18 := by
  norm_num [euclid]
```

`norm_num [euclid]` rewrites with that equation once per call, deciding each `if` and computing each remainder. The definition also has an axiom list, because its construction contains proofs, among them the proof that the measure shrinks:

```lean
/-- info: 'EuclidComputes.euclid' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms euclid
```

:::deeper why a definition with a measure is not unfolded
In the logic, Lean does not define `euclid` as a function that calls itself. It builds it from one general principle, *well-founded recursion*: recursion along a relation in which every descending chain ends, here `<` on ℕ, with the recursive call fed the proof that `a % b < b`. Unfolding such a definition means computing through that construction, which is slow and hard to predict. So Lean marks these definitions *irreducible* for the elaborator's reduction, the computation tactics see: `decide` and `rfl`, at their default setting, stop at the call. The kernel, Lean's final checker, can still unfold it, slowly. Irreducibility is a setting of the tactic layer, not a limit of the kernel. `decide +kernel` asks the kernel to do the computation, and it proves the equation; this tactic is beyond the course's tactic set, so here it is read-only:

```lean src=math/chapters/33-number-theory/demos/EuclidKernel.lean
/-- The kernel unfolds the definition and checks the answer. -/
example : euclid 252 198 = 18 := by
  decide +kernel
```

Lean's core `Nat.gcd` is also defined with a measure, but Lean has built-in evaluation of `Nat.gcd` on numerals, so `decide` and `rfl` both prove `Nat.gcd 252 198 = 18`. `demos/EuclidComputes.lean` pins both:

```lean src=math/chapters/33-number-theory/demos/EuclidComputes.lean
/-- The library's `Nat.gcd` is also defined with a measure, but Lean evaluates it on numerals
directly, so `decide` and `rfl` both settle this equation. -/
example : Nat.gcd 252 198 = 18 := by
  decide

example : Nat.gcd 252 198 = 18 := by
  rfl
```

The equation `euclid.eq_1` is proved once, when the definition is accepted, and a rewrite with it does by hand what unfolding would have done. The program runner is separate: the compiler sees the plain recursive function, ignores the proof, and runs it.
:::

### One trace

Euclid's algorithm visits a sequence of pairs. `demos/EuclidTrace.lean` defines `euclidTrace`, which keeps them:

```lean
/-- info: [(252, 198), (198, 54), (54, 36), (36, 18), (18, 0)] -/
#guard_msgs in
#eval euclidTrace 252 198
```

{{fact 33-number-theory/demos/EuclidTrace#steps eval}} pairs, and the first number of the last pair is the gcd. Each pair has a picture. Draw a 252 by 198 rectangle and cut off the largest squares that fit: what is left is the next pair.

:::figure I104 caption="What you're looking at: the same pairs as the trace above, drawn by hand as a tiling of the 252 by 198 rectangle. Each frame cuts the largest squares that fit; the last frame shows the whole grid of 18-squares." misread="the trace is the proof"

:::fold Write something before opening: why does a square of side 18 tile the whole rectangle?
Go backwards through the frames. 36 is two 18s. 54 is 36 plus 18, so three 18s. 198 is three 54s plus 36, so a multiple of 18 too, and so is 252, which is 198 plus 54. So every square in the last frame splits into 18-squares, and together they tile the whole rectangle. No larger square can: if equal squares of side `s` tile a 252 by 198 rectangle, then `s` divides 252 and divides 198, so `s` is a common divisor, and 18 is the greatest one.
:::

The picture and the list are about one input: they show that Euclid's algorithm returns 18 on 252 and 198, not that it returns the gcd on every input. On paper the proof for every input is a strong induction on `b`: the pair `(a, b)` and the pair `(b, a % b)` have the same gcd, and `a % b < b`, so the claim for the smaller pair gives it for the larger. Mathlib states the step with the pair written the other way round:

```lean src=math/chapters/33-number-theory/demos/BezoutCards.lean
/-- info: Nat.gcd_rec (m n : ℕ) : m.gcd n = (n % m).gcd m -/
#guard_msgs in
#check Nat.gcd_rec
```

On the core paths, optional practice: the stretch exercise `euclid_isGcd` of {{lesson 09-01}}, which Mathematics express does not include.

### Bézout, two ways

What is all this for? {{lesson 33-05}} builds a toy RSA key. Its public exponent is 5, and its private exponent is a number `d` with `5 * d` one more than a multiple of 29464. Finding `d` is Euclid's algorithm run backwards. Keep the quotients of the trace, and each remainder can be written with the two numbers before it:

| Division | The remainder, written out |
|---|---|
| 252 = 1 × 198 + 54 | 54 = 252 − 1 × 198 |
| 198 = 3 × 54 + 36 | 36 = 198 − 3 × 54 |
| 54 = 1 × 36 + 18 | 18 = 54 − 1 × 36 |
| 36 = 2 × 18 + 0 | stop: the gcd is 18 |

Substitute from the bottom up: 18 = 54 − 36 = 54 − (198 − 3 × 54) = 4 × 54 − 198 = 4 × (252 − 198) − 198 = 4 × 252 − 5 × 198. So 18 is a sum of multiples of 252 and 198, with one coefficient negative; `back_substitution` in `examples/ExtendedLoop.lean` checks every line as integer arithmetic. That the gcd is always such a combination is *Bézout's identity*. Mathlib states it. This lesson proves its converse: the gcd divides every such combination.

:::two-handed math name="the gcd divides every combination"
Mathlib gives two functions, {{name Nat.gcdA}} and {{name Nat.gcdB}}, and one theorem: the gcd is `a` times the first plus `b` times the second.

```lean
/-- info: Nat.gcd_eq_gcd_ab (x y : ℕ) : ↑(x.gcd y) = ↑x * x.gcdA y + ↑y * x.gcdB y -/
#guard_msgs in
#check Nat.gcd_eq_gcd_ab
```

`x.gcd y` is `Nat.gcd x y` written with dot notation, and Lean prints every gcd that way; `x.gcdA y` is `Nat.gcdA x y`. `↑` is read "cast" ({{lesson 31-02}}): the natural number seen as an integer. The equation is stated in `ℤ` because one of the two coefficients is usually negative. For 252 and 198, `Nat.gcdA 252 198` is {{fact 33-number-theory/demos/BezoutCards#coefA eval}}, and 252 times that is already more than 18, so the other coefficient must bring the sum down.

The converse: every sum of multiples of `a` and `b` is a multiple of the gcd. The worked proof names the gcd `d` first, with `set`:

```lean
/-- The gcd of `a` and `b` divides every combination `a * x + b * y`. -/
theorem gcd_dvd_combination (a b x y : ℕ) : Nat.gcd a b ∣ a * x + b * y := by
  set d := Nat.gcd a b with hd -- @at c1
  have h1 : d ∣ a := Nat.gcd_dvd_left a b -- @at c2
  have h2 : d ∣ b := Nat.gcd_dvd_right a b -- @at c3
  exact Nat.dvd_add (Nat.dvd_mul_right_of_dvd h1 x) (Nat.dvd_mul_right_of_dvd h2 y) -- @at c4
```

{{tactic set}} names an expression: `set d := Nat.gcd a b with hd` writes `d` wherever `Nat.gcd a b` occurs, in the goal and in the context, and adds `hd : d = Nat.gcd a b`. The next two lines record what `d` divides. The last line builds the sum from two products, with these two library facts:

```lean
/-- info: Nat.dvd_add {a b c : ℕ} (h₁ : a ∣ b) (h₂ : a ∣ c) : a ∣ b + c -/
#guard_msgs in
#check Nat.dvd_add

/-- info: Nat.dvd_mul_right_of_dvd {a b : ℕ} (h : a ∣ b) (c : ℕ) : a ∣ b * c -/
#guard_msgs in
#check Nat.dvd_mul_right_of_dvd
```
:::

:::two-handed code name="the extended remainder loop"
Euclid's loop throws each quotient away. A loop that keeps them returns the coefficients too: `examples/ExtendedLoop.lean` defines it as `extGcd` (the deeper box after this section shows its code, next to a Python version, and the test that runs it on every pair below 60). `#eval extGcd 252 198` prints {{fact 33-number-theory/examples/ExtendedLoop#loop252 eval}}: the gcd, then the two coefficients. A test of finitely many pairs is not a proof for every pair; {{name Nat.gcd_eq_gcd_ab}} is the theorem. Mathlib's `Nat.gcdA` and `Nat.gcdB` compute as well, and they give the toy key's private exponent. `Nat.gcdA 5 29464` is {{fact 33-number-theory/demos/BezoutCards#inverseA eval}} and `Nat.gcdB 5 29464` is {{fact 33-number-theory/demos/BezoutCards#inverseB eval}}, so 5 × {{fact 33-number-theory/demos/BezoutCards#inverseA eval}} plus 29464 × ({{fact 33-number-theory/demos/BezoutCards#inverseB eval}}) is 1: five times the first number is one more than 29464. That is the `d` of {{lesson 33-05}}.
:::

In the worked proof that the gcd divides every combination, here is the context before and after `set`:

:::state 33-number-theory/examples/GcdCombination@c1 both

`d : ℕ := a.gcd b` is a local definition: `d` is a name, and the `:=` shows its value. The goal states the same thing as before, about the same number; `set` changed how it is written, and `hd` keeps the link.

:::fold Write something before opening: `Nat.gcdA 252 198` is the first coefficient above. What must `Nat.gcdB 252 198` be?
It is {{fact 33-number-theory/demos/BezoutCards#coefB eval}}. The sum must be 18, and 252 × {{fact 33-number-theory/demos/BezoutCards#coefA eval}} = 1008, so the second term is 18 − 1008 = −990, which is 198 × (−5). `demos/BezoutCards.lean` checks it:

```lean
/-- The coefficients, checked as integer arithmetic. -/
example : (252 : ℤ) * 4 + 198 * (-5) = 18 := by
  norm_num
```

No pair of natural numbers does the job here, because 252 and 198 are both larger than 18: any natural combination other than `0` is at least 198. That is why `Nat.gcd_eq_gcd_ab` lives in `ℤ`, and why the worked proof, which stays in `ℕ`, proves the converse.
:::

:::deeper the extended remainder loop, line by line
`extGcd` solves the smaller pair `(b, a % b)` first, as Euclid's loop does, then turns that pair's coefficients into coefficients for `(a, b)`. The coefficients are integers because one of them is usually negative, as the back-substitution showed.

```lean
def extGcd (a b : ℕ) : ℕ × ℤ × ℤ :=
  if b = 0 then (a, 1, 0)
  else
    let (g, x, y) := extGcd b (a % b)
    (g, y, x - ((a / b : ℕ) : ℤ) * y)
termination_by b
decreasing_by exact Nat.mod_lt a (by omega)
```

The same loop in Python; `//` is Python's floor division:

```text
def ext_gcd(a, b):
    if b == 0:
        return (a, 1, 0)
    g, x, y = ext_gcd(b, a % b)
    return (g, y, x - (a // b) * y)
```

Python never asks why the recursion stops. Lean asked, and `termination_by` answered. The file also tests `extGcd` on every pair below 60, against `Nat.gcd` and the coefficient equation:

```lean
#guard (List.range 60).all fun a => (List.range 60).all fun b =>
  match extGcd a b with
  | (g, x, y) => g == Nat.gcd a b && (a : ℤ) * x + (b : ℤ) * y == (g : ℤ)
```

Mathlib packages both coefficients as one pair, `Nat.xgcd`; `demos/CombinationCards.lean` evaluates `Nat.xgcd 252 198` to {{fact 33-number-theory/demos/CombinationCards#xgcd eval}}.
:::

:::from-math
Bézout's identity holds in every principal ideal domain, a ring in which every ideal (a set closed under sums and under multiplication by any element) is the multiples of one element: the ideal generated by `a` and `b` is the multiples of a gcd of `a` and `b`. `ℤ` has division with remainder, which makes it a Euclidean domain, and Euclid's algorithm finds that generator.
:::

### Coprime

Two numbers are *coprime* when their gcd is 1. In Mathlib that is a definition, not a new idea:

```lean
/--
info: @[reducible] def Nat.Coprime : ℕ → ℕ → Prop :=
fun m n => m.gcd n = 1
-/
#guard_msgs in
#print Nat.Coprime
```

So a proof of `Nat.gcd m n = 1` is a proof of `Nat.Coprime m n`. Consecutive numbers are always coprime: `Nat.gcd 30031 30030` is {{fact 33-number-theory/demos/BezoutCards#consecutive eval}}. The argument: a number that divides `n` and `n + 1` divides their difference, 1, and only 1 divides 1. In `ℕ` "their difference" is said with a sum, and the library has both facts:

```lean
/-- info: Nat.dvd_add_right {a b c : ℕ} (h : a ∣ b) : a ∣ b + c ↔ a ∣ c -/
#guard_msgs in
#check Nat.dvd_add_right

/-- info: Nat.dvd_one {n : ℕ} : n ∣ 1 ↔ n = 1 -/
#guard_msgs in
#check Nat.dvd_one
```

Proving `Nat.gcd n (n + 1) = 1` for every `n` is this lesson's Core exercise, and the same argument is the heart of Euclid's proof that there are infinitely many primes, in {{lesson 33-03}}.

:::paper
Let a, b, x and y be natural numbers, and let d be the greatest common divisor of a and b. Then d divides a and d divides b, so a = d·s and b = d·t for some natural numbers s and t. Therefore a·x + b·y = d·s·x + d·t·y = d·(s·x + t·y), which is a multiple of d. So d divides a·x + b·y. Nothing about d being the *greatest* common divisor was used: every common divisor of a and b divides every such sum.
:::

:::not-proved
`gcd_dvd_combination` is a statement about natural numbers with natural coefficients. It does not say that the gcd is itself such a combination; that is `Nat.gcd_eq_gcd_ab`, quoted from Mathlib and not proved here, and it needs integer coefficients. Nothing in this lesson proves that `euclid a b = Nat.gcd a b` for every input: the trace and the `#guard` test cover finitely many pairs. The worked proof rests on {{fact 33-number-theory/examples/GcdCombination axioms}} and on Lean's core definition of `Nat.gcd`.
:::

## IN YOUR EDITOR

Open `math/chapters/33-number-theory/examples/GcdCombination.lean` and put the cursor at the end of the `set d := Nat.gcd a b with hd` line, line {{fact 33-number-theory/examples/GcdCombination#c1 line}}. The Infoview shows:

:::state 33-number-theory/examples/GcdCombination@c1 after

Move the cursor to the end of the line before and compare: there the goal still says `a.gcd b`, and `d` and `hd` are not in the context. Then check this lesson's exercises from the repository root:

```sh
./prove check 33-02
```

To check the worked file on its own, run `./prove check math/chapters/33-number-theory/examples/GcdCombination.lean`. You should see:

:::expected 33-number-theory/examples/GcdCombination

## PRACTICE

**Warm-up** (`33-02-ex1`): the worked proof that the gcd divides every combination is supplied. Adapt it to a sum with a third term, `a * b * z`. The GAP must use `set`.

**Core** (`33-02-ex2`): from a blank proof, show that consecutive numbers are coprime: `Nat.gcd n (n + 1) = 1` for every `n`. The library facts are in this lesson's Coprime section; a search may find a shorter route.

**Read the proof state** (`33-02-st`, off the clock): a teammate ran `euclid 30 12` with `#eval`, then tried to prove the result with `decide` and with `rfl`. Read both messages, then prove the equation with the definition's equation.

:::exercises

## EXPLAIN IT

Open `math/chapters/33-number-theory/NOTES.md` (run `./prove notes 33` first if it does not exist yet) and answer the three prompts under 33-02, about the Core exercise `33-02-ex2`.

Compare your answers with "33-02 check your explanation" in `math/chapters/33-number-theory/HINTS.md`.

## CARDS

```card
id: 33-02-a
q: Why does `decide` get stuck on `euclid 252 198 = 18` while `#eval` prints 18?
a: `#eval` is the program runner: it runs compiled code, and its answer is not a proof. `decide` computes through the elaborator's reduction (what tactics see), and Lean marks a definition built with a measure as irreducible there, so at its default setting `decide` does not unfold it. The kernel could; irreducibility is a setting of the tactic layer. `norm_num [euclid]` proves the equation with the definition's equation, `euclid.eq_1`.
```

```card
id: 33-02-b
q: With `termination_by b` and no `decreasing_by`, Lean says "failed to prove termination, possible solutions:" and lists "Use `decreasing_by` to specify your own tactic for discharging this kind of goal"; the goal it leaves is `a % b < b`, with `¬b = 0` in the context. An assistant summarises: "Lean says your function never terminates." Is the summary accurate?
a: No. Lean could not prove one step, `a % b < b`, with its default tactic. The function does stop, and `decreasing_by exact Nat.mod_lt a (by omega)` supplies the proof.
```
