---
id: 33-01
title: Divisibility is an existential
minutes: 41
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [split, plausible]
constructs: []
requires: []
lens: both
lab: tactic-predictor
lab_model: 33-number-theory/examples/DvdTerritory
figures: [I138]
recall: [03-04-a, 06-04-a, 10-02-a]
skills: [intent, search]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: how `a ∣ b` is read and typed ({{lesson 03-04}}), the ways to prove an `∃` from a witness and what a wrong witness does to each ({{lesson 06-04}}), and why `decide` refuses a statement with a variable in it while `omega` proves it ({{lesson 10-02}}). Today all three meet in one symbol. `∣` hides an `∃`, its proofs are witnesses, and the tools you choose between depend on whether the numbers are known.

## COMMIT

The chapter's opening asked whether 30031 is prime, and Lean answered with a factor, 59. On paper you write 59 ∣ 30031 and move on. This lesson asks what `59 ∣ 30031` is in Lean: a number, a test, or a statement, and what a proof of it holds. Start at the edge, with zero.

```commit
id: a
kind: choice
prompt: In ℕ, Lean is asked about `0 ∣ 0`, read "zero divides zero". Which is it?
choice: y | Undefined, like division by zero: Lean reports an error. | misc=dvd-is-division
choice: z | False: nothing divides 0. | misc=dvd-zero-backwards
choice: x | True: 0 equals 0 times some number. | correct
choice: w | True, because Lean defines 0 / 0 = 0. | misc=dvd-by-junk-division
feedback: x | Right. `a ∣ b` says that some `c` has `b = a * c`. For `0 ∣ 0` any `c` works, since `0 = 0 * c`. REASON shows the definition Lean uses.
feedback: y | Division by zero is a question about a number, `0 / 0`. `0 ∣ 0` is not a number: it is a statement, "some `c` has `0 = 0 * c`", and a statement about zero is as well formed as any other. Lean has nothing to refuse. It asks whether a witness exists, and one does.
feedback: z | It runs the other way. Every number divides 0, because `0 = a * 0` for every `a`: the witness is 0. What fails is 0 dividing a number other than 0. `0 ∣ 5` would need `5 = 0 * c`, and `0 * c` is 0 for every `c`.
feedback: w | Right verdict, wrong reason. Lean does define `0 / 0` as 0, a junk value ({{lesson 12-03}}), but `∣` never computes `/`. `0 ∣ 0` holds because the equation `0 = 0 * c` has a witness, and it would hold whatever `0 / 0` returned.
```

The second question is about the other symbol, `/`. Sixty does not divide 30031. Lean computes the division anyway.

```commit
id: b
kind: number
prompt: `#eval (30031 : ℕ) / 60`. What does Lean print?
answer: {{fact 33-number-theory/demos/FloorDivision#div60 eval}}
band: exact | Right. `/` on ℕ rounds down: 60 goes into 30031 that many times, something is left over, and the leftover is dropped.
band: close | Close, but this answer is exact. If you said 501, you rounded to the nearest whole number; `/` on ℕ always rounds down. | misc=M67
band: low | If you said 0, you expected no quotient because 60 does not divide 30031; `/` returns a number for every divisor, dividing or not. If you said 31, that is the remainder, which `%` returns, not `/`. | misc=dvd-is-division
band: high | If you said 30031, you expected Lean to leave the number alone because 60 does not divide it. `/` does not test divisibility first: it divides and rounds down. | misc=dvd-is-division
band: other | Count the multiples of 60: 60 times your answer should be at most 30031, and 60 times one more should be past it. `/` on ℕ is that count, the real quotient rounded down. | misc=M67
```

## LAB

Settle commit a first. The lab's first three goals are `0 ∣ 0`, `¬ 0 ∣ 5` and `5 ∣ 0`. Before you open any result, say what your answer to commit a predicts for `0 ∣ 0`: a proof, an error, or a false statement. Then look at what each candidate did.

The last goal offers one candidate you have not met, a library fact from `demos/WitnessCards.lean`. Read its type as: if `a` divides `b`, then `a` divides `c * b`, for any `c`.

```lean src=math/chapters/33-number-theory/demos/WitnessCards.lean
/-- info: Dvd.dvd.mul_left.{u_1} {α : Type u_1} [CommSemigroup α] {a b : α} (h : a ∣ b) (c : α) : a ∣ c * b -/
#guard_msgs in
#check Dvd.dvd.mul_left
```

:::lab tactic-predictor model=33-number-theory/examples/DvdTerritory caption="What you're looking at: seven divisibility goals, each with candidate tactics; Lean ran every candidate on its goal, and the lab shows which closed it, which failed and which left it unchanged."
For each goal, predict which candidate closes it before you look. Three goals are about zero, two mention only the numbers 59 and 30031, and two have a variable in them. Exactly one candidate closes each goal, and each of the others fails for a reason this lesson or an earlier one explains. Where your choice failed, read Lean's message: REASON reads the last goal's `omega` message line by line.
:::

Then settle commit b. Open `math/chapters/33-number-theory/demos/FloorDivision.lean` in your editor and find the line `#eval (30031 : ℕ) / 60`; the Infoview prints its value when the cursor is on that line. Compare it with your guess before you open the reveal. From the shell, `./prove check math/chapters/33-number-theory/demos/FloorDivision.lean` confirms that the whole file elaborates:

:::expected 33-number-theory/demos/FloorDivision

:::reveal a
True. `0 ∣ 0` is a closed statement about numerals, so `decide` settles it, as the lab showed, and `demos/DvdUnfolds.lean` settles the two cases next to it the same way:

```lean src=math/chapters/33-number-theory/demos/DvdUnfolds.lean
example : (0 : ℕ) ∣ 0 := by
  decide

example : ¬ (0 : ℕ) ∣ 5 := by
  decide

example : (5 : ℕ) ∣ 0 := by
  decide
```

Zero divides zero, zero does not divide five, and five divides zero. A file with no error message under an `example` means Lean accepted it. REASON derives all three from the definition of `∣`, with no `decide` at all.
:::

:::reveal b
{{fact 33-number-theory/demos/FloorDivision#div60 eval}}. Lean prints a number, even though 60 does not divide 30031: `/` on ℕ is total, which means it returns a value for every input, and it rounds down. The rest, `30031 % 60`, is {{fact 33-number-theory/demos/FloorDivision#mod60 eval}}. `%` is read "mod" and gives the remainder. The lab's goals never use `/` at all: divisibility is not division.
:::

:::misconception M67 src=math/chapters/33-number-theory/demos/FloorDivision.lean
`/` on ℕ is not the division of real numbers. It rounds down, and the remainder, {{fact 33-number-theory/demos/FloorDivision#mod60 eval}} here, is dropped. Multiply back and you miss: `30031 / 60 * 60` evaluates to {{fact 33-number-theory/demos/FloorDivision#back60 eval}}, while `30031 / 59 * 59` gives back {{fact 33-number-theory/demos/FloorDivision#back59 eval}}. `/` hands you a witness for `∣` only when `%` is 0.
:::

## REASON

### `∣` is a statement

If you picked "undefined, like division by zero", you read `∣` as an operation that produces a number. Ask Lean what `∣` means on ℕ:

```lean src=math/chapters/33-number-theory/demos/DvdUnfolds.lean
/--
info: @[instance_reducible] def Nat.instDvd : Dvd ℕ :=
{ dvd := fun a b => ∃ c, b = a * c }
-/
#guard_msgs in
#print Nat.instDvd
```

`Dvd ℕ` says that ℕ has a "divides" relation, and `Nat.instDvd` is the definition that supplies it; ignore the attribute in square brackets. Read the last line aloud: `dvd` is the function that takes `a` and `b` and returns the statement `∃ c, b = a * c`, "there is a `c` with `b` equal to `a` times `c`". The symbol `∣` (read "divides", typed `\mid`; never the keyboard bar `|`, {{lesson 03-04}}) is notation for this `dvd`.

So `59 ∣ 30031` *is* `∃ c, 30031 = 59 * c`. Lean treats the two as one statement by definition, which is why `Iff.rfl`, the proof that a statement is equivalent to itself, proves them equivalent. The integers use the same shape:

```lean src=math/chapters/33-number-theory/demos/DvdUnfolds.lean
/-- `59 ∣ 30031` and the existence claim are the same statement, by definition. -/
example : 59 ∣ 30031 ↔ ∃ c, 30031 = 59 * c := Iff.rfl

/-- On `ℤ` the definition has the same shape. -/
example : (-3 : ℤ) ∣ 12 ↔ ∃ c, (12 : ℤ) = -3 * c := Iff.rfl
```

:::figure I138 caption="What you're looking at: 59 ∣ 30031 as a statement whose proof is a witness with its equation, and 30031 / 60 as a computation that rounds down and drops the remainder 31." misread="`∣` is division"

Now the three cases with zero, from the definition alone:

- `0 ∣ 0` asks for a `c` with `0 = 0 * c`. Every `c` works, so it holds. Nothing is divided, so no junk value enters.
- `0 ∣ 5` asks for a `c` with `5 = 0 * c`. Zero times anything is zero, so no `c` works: false.
- `5 ∣ 0` asks for a `c` with `0 = 5 * c`. Take `c = 0`. The same witness shows that every number divides 0.

`/` is the other kind of thing: a function that returns a number for every input. Mathlib states what it returns as a law. Read `Nat.div_add_mod` as "the divisor times the quotient, plus the remainder, gives the number back":

```lean src=math/chapters/33-number-theory/demos/FloorDivision.lean
/-- info: Nat.div_add_mod (m n : ℕ) : n * (m / n) + m % n = m -/
#guard_msgs in
#check Nat.div_add_mod
```

Nothing is lost as long as you keep the remainder. Drop it, and you need a hypothesis:

```lean src=math/chapters/33-number-theory/demos/FloorDivision.lean
/-- info: Nat.div_mul_cancel {n m : ℕ} (H : n ∣ m) : m / n * n = m -/
#guard_msgs in
#check Nat.div_mul_cancel
```

`m / n * n = m` holds only under `H : n ∣ m`. That is commit b's lesson again: `30031 / 59 * 59` gives back {{fact 33-number-theory/demos/FloorDivision#back59 eval}}, and `30031 / 60 * 60` does not. At divisor 0, `30031 / 0` is {{fact 33-number-theory/demos/FloorDivision#divZero eval}} and `30031 % 0` is {{fact 33-number-theory/demos/FloorDivision#modZero eval}}: junk values ({{lesson 12-03}}), and `Nat.div_add_mod` still holds there, since 0 times anything, plus 30031, is 30031.

:::fold Write something before opening: is the statement `n / d * d = n` true for every `n` and `d` in ℕ? If not, give the smallest counterexample you can.
No. `n = 1`, `d = 2` already fails: `1 / 2` is 0, and `0 * 2` is 0, not 1. With `d = 0` it fails too, for every `n` other than 0: `n / 0 * 0` is 0. The statement holds exactly when `d ∣ n`, which is the hypothesis `Nat.div_mul_cancel` asks for.
:::

### Prove `∣` with a witness, use it with `obtain`

Since `a ∣ b` is an `∃`, the moves from chapter 06 work unchanged. To prove it, give a witness and a proof of its equation, as a pair `⟨c, proof⟩` or with `use c` ({{lesson 30-01}}). To use one, take it apart with `obtain ⟨c, hc⟩ := h` ({{lesson 06-04}}). Two examples of the same shape follow, one from code and one from mathematics.

:::two-handed code name="the witness function"
A program tests divisibility with the remainder: is `n % d` zero? A test answers yes or no and forgets why. A program that also wants the quotient can hand it back inside an `Option`, which holds either `some` value or `none`:

```lean src=math/chapters/33-number-theory/examples/QuotientWitness.lean
/-- The quotient `n / d` when `d` leaves no remainder on `n`, and `none` otherwise. It tests with
`%` and computes with `/`; it says nothing about `∣` until a theorem connects them. -/
def quotientIfDivides (d n : ℕ) : Option ℕ :=
  if n % d = 0 then some (n / d) else none
```

`quotientIfDivides 59 30031` evaluates to {{fact 33-number-theory/examples/QuotientWitness#q59 eval}}, `quotientIfDivides 60 30031` to {{fact 33-number-theory/examples/QuotientWitness#q60 eval}}, and `quotientIfDivides 0 0` to {{fact 33-number-theory/examples/QuotientWitness#q00 eval}} (`n % 0` is `n`, a junk value: `30031 % 0` is {{fact 33-number-theory/demos/FloorDivision#modZero eval}}, so `0 % 0` is 0). The `some` answer carries a witness. The theorem says what it witnesses:

```lean src=math/chapters/33-number-theory/examples/QuotientWitness.lean
/-- When the function answers `some q`, the number `n` is `d` times `q`. Which branch of the `if`
produced the `some`, and what does that branch know? -/
theorem eq_mul_of_quotientIfDivides (d n q : ℕ) (h : quotientIfDivides d n = some q) :
    n = d * q := by
  unfold quotientIfDivides at h -- @at w1
  split at h -- @at w2
  case isFalse => contradiction -- @at w3
  case isTrue hmod =>
    cases h -- @at w4
    have hdvd : d ∣ n := Nat.dvd_of_mod_eq_zero hmod -- @at w5
    have heq : d * (n / d) = n := Nat.mul_div_cancel' hdvd -- @at w6
    exact heq.symm -- @at w7
```

Each line adds one idea; the next section reads them one at a time.
:::

:::two-handed math name="the multiple of six"
Every multiple of six is a multiple of three. On paper: if n = 6c, then n = 3(2c). In Lean the hypothesis `6 ∣ n` is a pair, and `obtain` takes it apart into its witness `c` and its equation `hc`:

```lean src=math/chapters/33-number-theory/examples/MultipleOfSix.lean
/-- Every multiple of six is a multiple of three. -/
theorem three_dvd_of_six_dvd (n : ℕ) (h : 6 ∣ n) : 3 ∣ n := by
  obtain ⟨c, hc⟩ := h -- @at m1
  exact ⟨2 * c, by rw [hc]; ring⟩ -- @at m2
```

The new witness is `2 * c`. Its equation, `n = 3 * (2 * c)`, becomes `6 * c = 3 * (2 * c)` after `rw [hc]`, and `ring` regroups the product. Because the divisors are numerals, `omega` proves the same statement in one line:

```lean src=math/chapters/33-number-theory/examples/MultipleOfSix.lean
/-- The same statement again. The divisors are numerals: which tactic from chapter 07 reads that? -/
theorem three_dvd_of_six_dvd_by_omega (n : ℕ) (h : 6 ∣ n) : 3 ∣ n := by
  omega -- @at m3
```
:::

In the multiple of six, after `obtain ⟨c, hc⟩ := h` the hypothesis has become a witness and an equation; the goal still says `3 ∣ n`:

:::state 33-number-theory/examples/MultipleOfSix@m1 after

In the witness function, `unfold quotientIfDivides at h` replaces the function's name in `h` by its body, an `if`. The new step is `split at h`. Lean's `split` takes apart an `if` (or a `match`) that appears in the goal, or with `at h` in a hypothesis: one goal per branch, each holding the branch's condition as a new hypothesis. (On the core paths you met it in {{lesson 09-01}}; on Mathematics express it is new here.) After it:

:::state 33-number-theory/examples/QuotientWitness@w2 after

Two goals, named `isTrue` and `isFalse` after the two answers to the test. Each holds the condition, or its negation, as a hypothesis Lean named for itself, `h✝`. `case isFalse =>` picks a goal by its name ({{lesson 05-04}}). There `h` says `none = some q`, which can never hold, and `contradiction` closes the goal. `case isTrue hmod =>` takes the other goal and names its condition `hmod`, "the remainder is 0". Four lines turn that into the goal, with two of the three library facts below; the deeper box "the isTrue branch, line by line" reads them one at a time. The third goes the other way, and the Core exercise needs it. Their types, as Lean prints them:

```lean src=math/chapters/33-number-theory/demos/WitnessCards.lean
/-- info: Nat.dvd_of_mod_eq_zero {m n : ℕ} (H : n % m = 0) : m ∣ n -/
#guard_msgs in
#check Nat.dvd_of_mod_eq_zero

/-- info: Nat.mod_eq_zero_of_dvd {m n : ℕ} (H : m ∣ n) : n % m = 0 -/
#guard_msgs in
#check Nat.mod_eq_zero_of_dvd

/-- info: Nat.mul_div_cancel' {n m : ℕ} (H : n ∣ m) : n * (m / n) = m -/
#guard_msgs in
#check Nat.mul_div_cancel'
```

The first two say that on ℕ, `m ∣ n` holds exactly when `n % m` is 0. That is how the remainder test and the `∃` meet: a theorem links them, and the theorem is not the definition.

`split at h` took apart an `if` inside a hypothesis. When the `if` is in the goal, there is a second way out: split on its condition yourself with `by_cases` ({{lesson 05-06}}), then let `simp` pick the branch. The same file says that the function always answers `some (n / d)` or `none`:

```lean src=math/chapters/33-number-theory/examples/QuotientWitness.lean
theorem quotientIfDivides_some_or_none (d n : ℕ) :
    quotientIfDivides d n = some (n / d) ∨ quotientIfDivides d n = none := by
  unfold quotientIfDivides -- @at b1
  by_cases hmod : n % d = 0 -- @at b2
  · simp [hmod] -- @at b3
  · simp [hmod] -- @at b4
```

After `by_cases hmod : n % d = 0` there are two goals. The `if` is still in each; what differs is `hmod`, the condition in one goal and its negation in the other:

:::state 33-number-theory/examples/QuotientWitness@b2 after

`simp [h]` rewrites the condition to `True` or `False` and picks that branch. Here is the first goal before and after `simp [hmod]`:

:::state 33-number-theory/examples/QuotientWitness@b3 both

`hmod` says the condition holds, so each `if` becomes `some (n / d)`, the left side of the `∨` reads `some (n / d) = some (n / d)`, and no goal is left. In the second goal `hmod` says the condition fails, so the second `simp [hmod]` picks `none` in each `if`, and the right side of the `∨` holds.

:::fold Write something before opening: in the multiple of six the witness is `2 * c`. What would the witness for `3 ∣ n` be if the hypothesis were `9 ∣ n`, with `hc : n = 9 * c`?
`3 * c`, since `9 * c = 3 * (3 * c)`. The witness is always "what you multiply the divisor by to get `n`", written with the witness you were given.
:::

:::deeper the isTrue branch, line by line
In the `isFalse` goal, `h` says `none = some q`. Both sides are built by a *constructor*, one of the ways a value of a type can be built: an `Option ℕ` is either `none` or `some` of a number. Values built by different constructors are never equal, which is why `contradiction` sees that `h` is impossible.

In the `isTrue` goal, `h` says `some (n / d) = some q`: one constructor on both sides, so the contents must be equal. `cases h` uses that and replaces `q` by `n / d` everywhere; the goal becomes {{goals 33-number-theory/examples/QuotientWitness@w4}}. The two `have` lines record `hdvd : d ∣ n` from `hmod`, then `heq : d * (n / d) = n` from `hdvd`, so that every step shows its type. `heq` is the goal read right to left, and `.symm` flips an equation.

`cases h` used a fact about constructors: `some a = some b` holds only when `a = b`. The library states it as `Option.some.inj`, and with it the branch's first line can be `obtain rfl : n / d = q := Option.some.inj h`: the pattern `rfl` replaces `q` by `n / d`, as `cases h` did. `demos/WitnessCards.lean` pins its card:

```lean src=math/chapters/33-number-theory/demos/WitnessCards.lean
/-- info: Option.some.inj.{u} {α : Type u} {val val✝ : α} : some val = some val✝ → val = val✝ -/
#guard_msgs in
#check Option.some.inj
```
:::

### Which tool closes which goal

The lab ran three or four candidate tactics on each goal. Two more failures matter, and the lab cannot run them, so here they are as Lean prints them, pinned from `demos/DecideLimits.lean`. `Nat.Prime p`, read "p is prime", is Mathlib's primality predicate:

```lean src=math/chapters/33-number-theory/demos/WitnessCards.lean
/-- info: Nat.Prime (p : ℕ) : Prop -/
#guard_msgs in
#check Nat.Prime
```

`decide` and `norm_num` both prove `59 ∣ 30031` (the first two theorems of `demos/DecideLimits.lean`): the statement is closed, and whether a known number divides another comes down to one remainder. Primality is a different size of question. `decide` gives up on it, and `norm_num` (Mathlib's evaluator for numerals) does not:

```lean src=math/chapters/33-number-theory/demos/DecideLimits.lean
/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
theorem not_prime_by_decide : ¬ Nat.Prime 30031 := by
  decide

theorem not_prime_by_norm_num : ¬ Nat.Prime 30031 := by
  norm_num
```

And a statement about every natural number is out of `decide`'s reach however small it looks:

```lean src=math/chapters/33-number-theory/demos/DecideLimits.lean
/--
error: failed to synthesize
  Decidable (∀ (n : ℕ), n ∣ n)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
theorem dvd_refl_by_decide : ∀ n : ℕ, n ∣ n := by
  decide
```

:::misconception M45 src=math/chapters/33-number-theory/demos/DecideLimits.lean
`decide` does not prove every true statement about numbers. It evaluates one closed statement through a `Decidable` instance ({{lesson 10-02}}), and the evaluation must finish inside Lean's limits. `¬ Nat.Prime 30031` is closed and decidable, and the evaluation still runs past the recursion limit. `∀ n : ℕ, n ∣ n` ranges over infinitely many numbers, and Lean finds no `Decidable` instance for it at all.
:::

`omega` closed the multiple of six. With numeral divisors, `6 ∣ n` and `3 ∣ n` are linear arithmetic, which is `omega`'s territory ({{lesson 07-05}}). The lab's last goal has a variable divisor, and `demos/OmegaVariableDivisor.lean` runs `omega` on it:

```lean src=math/chapters/33-number-theory/demos/OmegaVariableDivisor.lean
theorem dvd_two_mul_of_dvd (a n : ℕ) (h : a ∣ n) : a ∣ 2 * n := by
  omega
```

:::read-the-error 33-number-theory/demos/OmegaVariableDivisor
- Lean reports the error on line {{fact 33-number-theory/demos/OmegaVariableDivisor first_error_line}}, the `omega` line of the second theorem. The first theorem in the file, the multiple of six with its numeral divisors, has no error.
- "a possible counterexample may satisfy the constraints `b ≥ 1`" means: with what `omega` could read, it found no contradiction in assuming the goal false. `b` is a name it made up for an expression it could not take apart.
- The real cause is in the `where` line. `omega` turned `a ∣ 2 * n` into a remainder claim and treats `↑(2 * n) % ↑a` (the `↑` is read "cast": `omega` works in ℤ) as an atom, one opaque number ({{lesson 07-05}}). A remainder by a variable is not linear, so nothing links that atom to `h`.
- The fix: unfold to the `∃` yourself. `obtain ⟨c, hc⟩ := h` gives `hc : n = a * c`, and the pair `⟨2 * c, by rw [hc]; ring⟩` proves `a ∣ 2 * n`, as in the lab's last goal. Or apply the library fact the lab offered, `Dvd.dvd.mul_left h 2`.
:::

### Try to break it first: `plausible`

Before you prove a claim about divisibility, test it. The tactic {{tactic plausible}} draws random values for the variables, checks the hypotheses, and reports any values where the conclusion fails. Here it meets Euclid's lemma with the word "prime" left out, the claim {{lesson 12-05}} declared as an axiom:

```lean src=math/chapters/33-number-theory/demos/PlausibleRuns.lean
/--
error:
===================
Found a counter-example!
a := 12
b := 18
c := 6
guard: ⋯
issue: ⋯ does not hold
issue: ⋯ does not hold
(0 shrinks)
-------------------
-/
#guard_msgs in
example (a b c : ℕ) (h : a ∣ b * c) : a ∣ b ∨ a ∣ c := by
  plausible (config := { randomSeed := some 42 })
```

`guard: ⋯` is the hypothesis `h`, which held for these values; the two `issue:` lines are the two sides of the `∨`, and both are false; `⋯` hides the long expressions. Check it by hand: 18 · 6 = 108 = 12 · 9, so 12 divides the product, but 12 divides neither 18 nor 6. The `config` fixes the random seed so that this page can show one run; your own runs, without it, draw other numbers and may find other counterexamples, or none.

On a true claim, `plausible` finds nothing, and this is what Lean records:

```lean src=math/chapters/33-number-theory/demos/PlausibleRuns.lean
/--
info: Unable to find a counter-example
---
warning: declaration uses `sorry`
-/
#guard_msgs in
theorem le_of_dvd_guess (a b : ℕ) (h : a ∣ b) (hb : 0 < b) : a ≤ b := by
  plausible
```

"declaration uses `sorry`": `plausible` closed the goal with `sorry`, a placeholder that proves anything and marks the theorem unproved. The axiom list says so:

```lean src=math/chapters/33-number-theory/demos/PlausibleRuns.lean
/-- info: 'PlausibleRuns.le_of_dvd_guess' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms le_of_dvd_guess
```

`sorryAx` is the axiom behind every `sorry`. `plausible` tested the claim. It did not prove it. Use it before a proof, to avoid spending an hour on a false statement, and never as the proof.

:::misconception M1 src=math/chapters/33-number-theory/demos/Hook30031.lean
Lean accepting a statement says nothing about whether it is true. The chapter's opening wrote a careless reading of Euclid, `ProductPlusOneIsPrime`, and Lean accepted that false statement as a definition, without proving or refuting it. Only its refutation in the same file shows that it is false. {{lesson 33-03}} states the claim Euclid made and proves it.
:::

:::paper
The multiple of six, as you would write it. Suppose 6 divides n. Then n = 6c for some natural number c. Hence n = 3(2c), and 2c is a natural number, so 3 divides n, with witness 2c.
:::

:::not-proved
`three_dvd_of_six_dvd` is about natural numbers only; the same fact over ℤ is a different theorem, though its proof has the same shape. `eq_mul_of_quotientIfDivides` says what an answer `some q` means; it says nothing when the function answers `none`, and nothing about whether it ever answers `some`. That direction is this lesson's Core exercise. Both theorems rest on Lean's core definitions of `∣`, `/` and `%` on ℕ. `three_dvd_of_six_dvd`'s axioms: {{fact 33-number-theory/examples/MultipleOfSix axioms}}.
:::

:::from-code
`n % d == 0` is a test: it returns a `Bool` and forgets why. `d ∣ n` is a claim, and its proof carries the answer, the quotient `c`, inside it. The witness function sits between the two: `Option` is how a program returns a value "only when it exists", and `eq_mul_of_quotientIfDivides` is the contract that makes the `some` trustworthy.
:::

:::from-math
Mathlib gives every semigroup (a type with an associative multiplication) the definition `∃ c, b = a * c`, as `semigroupDvd`; ℕ and ℤ have their own instances, `Nat.instDvd` and `Int.instDvd`, which say the same. `demos/DvdUnfolds.lean` prints all three; Mathlib's reads:

```lean src=math/chapters/33-number-theory/demos/DvdUnfolds.lean
/--
info: @[instance_reducible] def semigroupDvd.{u_1} : {α : Type u_1} → [Semigroup α] → Dvd α :=
fun {α} [Semigroup α] => { dvd := fun a b => ∃ c, b = a * c }
-/
#guard_msgs in
#print semigroupDvd
```

So one shape covers ℕ, ℤ, polynomials and rings in general. On ℤ it allows negative divisors and witnesses: `(-3 : ℤ) ∣ 12` holds with witness `-4`, from the same `∃ c, b = a * c`. Units, such as 1 and −1 in ℤ, divide everything.
:::

## IN YOUR EDITOR

Open `math/chapters/33-number-theory/examples/MultipleOfSix.lean` and put the cursor at the end of the `obtain` line (line {{fact 33-number-theory/examples/MultipleOfSix#m1 line}}): the Infoview shows the witness `c` and its equation `hc`, as REASON did. Then open `math/chapters/33-number-theory/examples/QuotientWitness.lean` and put the cursor at the end of the `split at h` line (line {{fact 33-number-theory/examples/QuotientWitness#w2 line}}). The Infoview shows:

:::state 33-number-theory/examples/QuotientWitness@w2 after

Two goals, one per branch. Move the cursor down a line at a time and watch the `isFalse` goal close, then the `isTrue` goal change at each line until it closes. Then check this lesson's exercises from the repository root:

```sh
./prove check 33-01
```

To check the worked file on its own, run `./prove check math/chapters/33-number-theory/examples/QuotientWitness.lean`. You should see:

:::expected 33-number-theory/examples/QuotientWitness

## PRACTICE

**Warm-up** (`33-01-ex1`): adapt the multiple of six to multiples of ten, then prove that `a ∣ b` gives `a ∣ b * c`. `omega` is turned off, so each proof hands back a witness.

**Core** (`33-01-ex2`): the other direction of the witness function. When `d ∣ n`, `quotientIfDivides d n` answers `some (n / d)`. The proof is blank. The checker for this item does not accept `split` yet, although the worked example uses it. Split on the condition with `by_cases hmod : n % d = 0` instead, as `quotientIfDivides_some_or_none` does; it reaches the same two goals.

**Read the proof state** (`33-01-st`, off the clock): a teammate gives `use` the wrong witness. Find the step after which the proof could no longer be finished, name the witness that works, and finish the proof with it.

:::exercises

## EXPLAIN IT

Open `math/chapters/33-number-theory/NOTES.md` (run `./prove notes 33` first if it does not exist yet) and answer the three prompts under 33-01, about the Core exercise (`33-01-ex2`).

Compare your answers with "33-01 check your explanation" in `math/chapters/33-number-theory/HINTS.md`.

## CARDS

```card
id: 33-01-a
q: What does `a ∣ b` unfold to in Lean, and why does `0 ∣ 0` hold?
a: `∃ c, b = a * c`; `0 = 0 * c` holds with c = 0.
```

```card
id: 33-01-b
q: `plausible` found no counterexample. What happened to the goal, and how can you tell?
a: It closed the goal with `sorry`: Lean warns "declaration uses `sorry`", and `#print axioms` lists `sorryAx`. It tested; it did not prove.
```
