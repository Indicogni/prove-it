---
id: 31-01
title: Four number systems, one notation
minutes: 41
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [pp.numericTypes, ℝ, "#eval"]
requires: []
lens: both
lab: evaluation-stepper
lab_model: 31-numbers-and-casts/demos/MidpointFrames
figures: [I19, I97, I3101]
recall: [01-02-a|01-00-a, 10-02-a, 02-05-b]
skills: [adversarial-inputs, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. The first is from {{lesson 01-02}} (or {{lesson 01-00}} on the fast lane): why `(5 : Nat) - 7` and `(5 : Int) - 7` differ. That card is this lesson in small: the same marks on the page, two types, two answers. The second is from {{lesson 10-02}}: what `decide` needs before it can settle a statement; today you meet a type where it gets nothing to run. The third is from {{lesson 02-05}}: who decides what the numeral `7` means at the type `Mod5`. Today the same question is asked of four number types.

## COMMIT

Chapter 30 gave you four symbols: `ℕ`, `ℤ`, `ℚ` and `ℝ`, typed `\N`, `\Z`, `\Q` and `\R`, read "natural number", "integer", "rational number" and "real number". Here is the chapter's opening statement:

```lean
example : ((2 - 3 : ℕ) : ℤ) ≠ (2 : ℤ) - 3 := by decide
```

`≠` is read "is not equal to" and typed `\ne`. Both sides read "2 minus 3, as an integer", and Lean proves that they differ.

```commit
id: a
kind: choice
prompt: Lean accepts `theorem zero_lt_one_nat : (0 : ℕ) < 1 := by decide`. The next line is `theorem zero_lt_one_int : (0 : ℤ) < 1 := zero_lt_one_nat`. What happens?
choice: x | It compiles: `0 < 1` is the same fact whatever kind of number 0 and 1 are. | misc=M9
choice: y | It compiles, because Lean turns the proof about natural numbers into one about integers by itself. | misc=proof-crosses-types
choice: z | An error: the two statements are about two different types. | correct
feedback: x | `0 < 1` is not one fact here. The annotation `(0 : ℕ)` or `(0 : ℤ)` fixes the type of each numeral when Lean reads the statement, so the two lines state two propositions, about two different `<` relations. A proof is accepted only for the proposition it proves.
feedback: y | Lean does not rewrite a proof to fit another type. Carrying a fact from ℕ to ℤ is a step of its own, done with a lemma about casts or a cast tactic; that is the subject of {{lesson 31-02}}.
feedback: z | Right. The numerals in each statement got their type when Lean read it, so the proof of `zero_lt_one_nat` proves the ℕ statement, and the ℤ statement asks for a different one. The message shows the two types side by side.
```

The second prediction is about *binary search*, the way you play guess-my-number. Someone picks a number from 1 to 100. You keep an interval, from `lo` to `hi`, that you know contains it, and guess its middle, the *midpoint*; the answer "higher" or "lower" tells you which half to keep. Seven guesses are enough for a hundred numbers. The method works only while every guess lies between `lo` and `hi`: a guess outside tests a number already ruled out, and the search can loop for ever. A mathematician knows the same loop as *bisection*, which halves an interval known to contain a root.

A program does the same with the indices of a sorted list. Here is the usual formula for the midpoint, on natural numbers, as code often writes it:

```commit
id: b
kind: number
prompt: `def mid (lo hi : ℕ) : ℕ := lo + (hi - lo) / 2` is the midpoint a binary search probes. What does `#eval mid 8 3` print?
answer: {{fact 31-numbers-and-casts/demos/MidpointFrames#e2 eval}}
band: exact | Right. The gap `3 - 8` stops at 0 in ℕ, half of 0 is 0, and the probe lands on `lo` = 8, which is above `hi` = 3. A midpoint must lie between `lo` and `hi`. A call with `lo` above `hi` comes from swapped arguments, or from a search loop that forgot to stop when `lo ≤ hi` fails.
band: low | Less than the correct value. If you said 0, you let the whole formula collapse the way `3 - 8` does on ℕ; only the gap stops at 0, and `lo` is added after it. If you said 3, you expected the probe to stay inside the interval, and nothing in the formula checks that. | misc=M51
band: high | More than the correct value. If you expected `3 - 8` to become a huge number: ℕ has no largest number, so nothing can wrap around to the top. Below 0, its subtraction stops at 0. | misc=M51
band: other | If you said 5, you averaged 8 and 3 and rounded down, or you took `3 - 8` as -5, as integers do: on ℕ it is 0. If you said 6, you also took the gap as -5, and halved it to -2 by dropping the half (-2.5 rounded toward zero), so 8 + (-2) = 6. | misc=M51
```

## LAB

:::lab evaluation-stepper model=31-numbers-and-casts/demos/MidpointFrames caption="What you're looking at: the midpoint with lo below hi, then with the two swapped, unfolded frame by frame, then an integer division put back together; Lean checked every pair of neighbouring frames with rfl."
Step through `mid 3 8` first, and say each next frame before you press Next. Then do the same for `mid 8 3`, and find the frame where Lean's answer and the paper answer part ways. Keep the third trace for REASON.
:::

:::reveal a
An error. In Lean a numeral such as `0` is not one object but one of several, and which one is decided when Lean reads the line: in `zero_lt_one_nat` the numbers are natural numbers, in `zero_lt_one_int` integers. The two statements print alike but are different propositions, so the proof of one does not fit the other:
:::

:::read-the-error 31-numbers-and-casts/demos/NatProofIsNotIntProof
- Lean underlines the proof term `zero_lt_one_nat` on line {{fact 31-numbers-and-casts/demos/NatProofIsNotIntProof first_error_line}}, the line that offers it as a proof of the integer statement. The first theorem is fine.
- "has type" is what the term proves; "is expected to have type" is what the statement asks for. Lean writes `(0 : ℕ)` and `(0 : ℤ)` into the message on its own, because without the annotations the two lines would print the same.
- The cause sits in the statements, not in the proof: each annotation fixed the type of its numerals when Lean read the line, so the two `<` are two different relations.
- The fix: prove the integer statement on its own (here `decide` does it), or carry the natural-number fact over with a cast tactic, which {{lesson 31-02}} teaches.
:::

:::misconception M9 src=math/chapters/31-numbers-and-casts/demos/NatProofIsNotIntProof.lean
A numeral is not typeless. Lean gives `0` and `1` a type when it reads the statement, and a proof proves exactly its own statement, with those types. `(0 : ℕ) < 1` and `(0 : ℤ) < 1` look the same on paper and are different theorems in Lean.
:::

:::reveal b
`mid 8 3` prints {{fact 31-numbers-and-casts/demos/MidpointFrames#e2 eval}}. The second trace of the lab shows where: the gap `3 - 8` becomes 0, because ℕ has nothing below 0, so `lo` gets nothing added and the probe lands on `lo` = 8, above `hi` = 3. A midpoint must lie between `lo` and `hi`; this one does not, because the call itself broke the rule `lo ≤ hi` that the search is meant to keep. With the arguments in the usual order, `mid 3 8` prints {{fact 31-numbers-and-casts/demos/MidpointFrames#e1 eval}}, between 3 and 8.
:::

:::misconception M51 src=math/chapters/31-numbers-and-casts/demos/OneExpressionFourTypes.lean
Subtraction of natural numbers is not the subtraction of school arithmetic. When the second number is larger, the result is 0: not a negative number and not an error. A formula written with `-` on ℕ means something else at exactly those inputs.
:::

## REASON

### The hook, read slowly

The opening statement has two sides that both read "2 minus 3, as an integer". Lean evaluates them to two values:

```lean
/-- info: 0 -/
#guard_msgs in
#eval ((2 - 3 : ℕ) : ℤ)

/-- info: -1 -/
#guard_msgs in
#eval (2 : ℤ) - 3
```

`#eval` evaluates an expression and prints the value; `#guard_msgs` checks that the comment above it is exactly what Lean printed. A new option, `pp.numericTypes`, shows the reason. Read `set_option pp.numericTypes true in` as "for the next command, show the type of every numeral":

```lean
/-- info: ↑((2 : ℕ) - (3 : ℕ)) : ℤ -/
#guard_msgs in
set_option pp.numericTypes true in
#check ((2 - 3 : ℕ) : ℤ)

/-- info: (2 : ℤ) - (3 : ℤ) : ℤ -/
#guard_msgs in
set_option pp.numericTypes true in
#check (2 : ℤ) - 3
```

On the left, 2 and 3 are natural numbers, the subtraction happens in ℕ, and only its result becomes an integer; the arrow `↑`, read "cast" and typed `\u`, marks that step, a function from one number type to another ({{lesson 31-02}}). On the right, 2 and 3 are integers from the start.

:::lean src=math/chapters/31-numbers-and-casts/examples/GapThenCast.lean
The option changes only how Lean prints the next command, not the proposition or its proof.
:::

### A numeral waits for a type

If you picked "`0 < 1` is the same fact whatever kind of number 0 and 1 are" in commit a, you read a numeral as an object with no type; if you picked "Lean turns the proof … by itself", you expected Lean to repair a mismatch it only reports. Both miss that Lean settles which `2` you mean before any proof is checked. {{lesson 02-05}} showed the mechanism: a numeral becomes an `OfNat` value for whichever type the context asks for. These pins from `NumeralsHaveTypes.lean` show the three ways the type gets chosen:

```lean
/-- info: 2 : ℕ -/
#guard_msgs in
#check 2

/-- info: 2 - 3 : ℕ -/
#guard_msgs in
#check 2 - 3

/-- info: 2 : ℝ -/
#guard_msgs in
#check (2 : ℝ)

/-- info: (2 : ℝ) + (1 / 3 : ℝ) : ℝ -/
#guard_msgs in
set_option pp.numericTypes true in
#check (2 : ℝ) + 1 / 3

/-- info: fun n x => x + ↑n : ℕ → ℝ → ℝ -/
#guard_msgs in
#check fun (n : ℕ) (x : ℝ) => x + n
```

The rule, in plain words:

1. **An annotation decides.** `(2 : ℝ)` is the real number 2.
2. **Otherwise a neighbour of known type decides.** In `(2 : ℝ) + 1 / 3`, the `1` and the `3` sit next to a real number in `+`, so they are real too, and `1 / 3` is the real number one third.
3. **Otherwise the default: ℕ.** `#check 2` and `#check 2 - 3` say so. (A decimal point gives `Float` instead; see "A decimal point means Float".)

In `x + n`, with `x` real and `n` natural, Lean needs one type for `+`. It takes `x`'s type and wraps `n` in a cast: `x + ↑n`.

:::figure I97 caption="What you're looking at: one numeral, 2, in four number systems, and the order in which Lean chooses: an annotation, else a neighbour of known type, else ℕ. A decimal point with nothing else deciding gives Float." misread="`2` means the same thing everywhere"

:::fold Write something before opening: in `fun (n : ℕ) (x : ℝ) => n + x`, the natural number comes first. Which type does `+` work in now?
Still ℝ. Lean wraps the natural number in a cast whichever side it is on:

```lean
/-- info: fun n x => ↑n + x : ℕ → ℝ → ℝ -/
#guard_msgs in
#check fun (n : ℕ) (x : ℝ) => n + x
```

Lean casts upward, toward the type that can hold both: every natural number is a real number, but not the other way round.
:::

### One expression, four values

Now evaluate the same expressions in different types. These pins come from `OneExpressionFourTypes.lean`; cover each comment, read the line under it, predict the value, then uncover it:

```lean
/-- info: 3 -/
#guard_msgs in
#eval (7 / 2 : ℕ)

/-- info: 3 -/
#guard_msgs in
#eval (7 / 2 : ℤ)

/-- info: 7 / 2 -/
#guard_msgs in
#eval (7 / 2 : ℚ)

/-- info: -4 -/
#guard_msgs in
#eval (-7 / 2 : ℤ)

/-- info: 1 -/
#guard_msgs in
#eval (-7 % 2 : ℤ)

/-- info: 0 -/
#guard_msgs in
#eval (2 - 3 : ℕ)

/-- info: -1 -/
#guard_msgs in
#eval (2 - 3 : ℤ)

/-- info: -1 -/
#guard_msgs in
#eval (2 - 3 : ℚ)
```

Each value follows from one rule, and each rule follows from one requirement: in Lean, `/` and `-` are functions, so they return a value of their type for every pair of inputs. Nothing is left undefined and nothing raises an error.

| Operation | ℕ | ℤ | ℚ |
|---|---|---|---|
| `a - b` with `a < b` | stops at 0: ℕ has nothing below it | the school answer | the school answer |
| `a / b` | rounds down | Euclidean: the remainder `a % b` is at least 0 and below the size of `b` | exact: a fraction |

**Subtraction in ℕ.** The answer must be a natural number, and below 0 there is none, so `2 - 3` stops at 0. This is truncated subtraction, from {{lesson 01-02}} (or {{lesson 01-00}} on the fast lane). If you answered 5 in commit b, you took the gap `3 - 8` as -5, the integer answer.

<!-- lint-allow: number reason=the misread text is the I19 register row, and its 0 is a point on the number line, not a count -->
:::figure I19 caption="What you're looking at: the subtraction 5 − 7 as a walk to the left on two number lines; on ℤ it lands on −2, on ℕ it stops at 0, against the wall below which ℕ has nothing." misread="ℕ subtraction is an error at 0"

**Division in ℕ and ℤ.** The answer must be a whole number, so `7 / 2` rounds. On ℤ, Lean chooses the quotient so that the remainder is never negative and stays below the size of the divisor. This is *Euclidean division*. `-7` is `2 * (-4) + 1`, so `-7 / 2` is -4 and `-7 % 2` is 1 (`%` is read "mod"). For a positive divisor that is the same as rounding down. For a negative divisor it is not: the last two pins of `OneExpressionFourTypes.lean` give `7 / -2` as {{fact 31-numbers-and-casts/demos/OneExpressionFourTypes#d1 eval}} and `7 % -2` as {{fact 31-numbers-and-casts/demos/OneExpressionFourTypes#d2 eval}}, because `7` is `-2 * (-3) + 1`; rounding down would give -4 and a negative remainder. The lab's third trace puts quotient and remainder back together: they rebuild -7.

**Division in ℚ.** A rational number is a fraction, so nothing needs to round: `7 / 2` is printed as the fraction it is.

The same formula in two types, once on each side:

:::two-handed code name="the midpoint"
`mid` from commit b, and the same formula over ℚ, from `NumberSystems.lean`:

```lean
/-- The midpoint a binary search probes: `lo` plus half the gap. -/
def mid (lo hi : ℕ) : ℕ := lo + (hi - lo) / 2

/-- The same formula over the rational numbers. -/
def midQ (lo hi : ℚ) : ℚ := lo + (hi - lo) / 2

#eval mid 8 3 -- @at n83

#eval midQ 3 8 -- @at q38

#eval midQ 8 3 -- @at q83
```

`mid 8 3` is {{fact 31-numbers-and-casts/examples/NumberSystems#n83 eval}}, above `hi` = 3. Over ℚ, `midQ 3 8` is {{fact 31-numbers-and-casts/examples/NumberSystems#q38 eval}} and `midQ 8 3` is {{fact 31-numbers-and-casts/examples/NumberSystems#q83 eval}}: the exact middle, whichever argument comes first. Same text, two types, two functions.
:::

:::two-handed math name="the half"
The half of 7, from `NumberSystems.lean`:

```lean
#eval (7 / 2 : ℕ) -- @at halfNat

#eval (7 / 2 : ℚ) -- @at halfRat
```

In ℕ it is {{fact 31-numbers-and-casts/examples/NumberSystems#halfNat eval}}; in ℚ it is {{fact 31-numbers-and-casts/examples/NumberSystems#halfRat eval}}. The division in ℕ dropped a half. Not every division by 2 loses something. The triangle numbers `n * (n + 1) / 2` divide a product of two consecutive numbers, one of which is even, so the product is even and nothing is dropped:

```lean
#eval sumTo 7 -- @at sum7

#eval triangle 7 -- @at tri7

#eval (7 * (7 + 1) / 2 : ℚ) -- @at tri7Rat
```

`sumTo 7` adds the terms one at a time, `triangle 7` uses the formula in ℕ, and the last line in ℚ: {{fact 31-numbers-and-casts/examples/NumberSystems#sum7 eval}}, {{fact 31-numbers-and-casts/examples/NumberSystems#tri7 eval}} and {{fact 31-numbers-and-casts/examples/NumberSystems#tri7Rat eval}}. Three evaluations prove nothing about other inputs; {{lesson 31-02}} moves a division from ℕ to ℚ safely.
:::

### What a real number is

ℝ is missing from the table. Ask Lean to evaluate a real number, and it prints something that is not a number:

```lean
/-- info: Real.ofCauchy (sorry /- 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, ... -/) -/
#guard_msgs in
#eval (2 : ℝ)

/-- info: Real.ofCauchy (sorry /- 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, ... -/) -/
#guard_msgs in
#eval (1 + 2 : ℝ)
```

:::familiar math
A real number such as √2 has no finite decimal and is no fraction. What you can write down are rationals that close in on it: 1, 1.4, 1.41, 1.414, … A **Cauchy sequence** is a sequence of rationals whose terms eventually stay as close to each other as you like. Many sequences close in on √2: 2, 1.5, 1.42, … does too. Two sequences name the same real number when the gap between their terms shrinks below any size you choose; we picture that number as the point they all close in on.
:::

Mathlib builds ℝ this way; `Real.ofCauchy` wraps such a sequence, and `#eval` prints its first terms. The `sorry` belongs to the printout only, marking it as a display you could not paste back: it sits in no definition and no proof. Addition and multiplication work term by term on the sequences, which is why `1 + 2` prints a sequence of threes.

:::math src=math/chapters/31-numbers-and-casts/demos/RealsAsSequences.lean
This is Cantor's construction of ℝ: a real number is an *equivalence class* of Cauchy sequences, two sequences being equivalent when their difference tends to 0. Mathlib's `Real` is a structure around that quotient.
:::

Division is another matter:

:::read-the-error 31-numbers-and-casts/demos/RealNoEval
- Lean underlines the `#eval` line itself, line {{fact 31-numbers-and-casts/demos/RealNoEval first_error_line}}. To run an expression, `#eval` first wraps it in a hidden definition and *compiles* it, that is, translates it into instructions the computer runs. "failed to compile definition" is about that hidden definition, not about anything you wrote.
- `Real.instDivInvMonoid` is Mathlib's division and inverse on ℝ. "depends on … which is 'noncomputable'" says the hidden definition uses it, and it has no compiled code.
- "consider marking it as 'noncomputable'" is advice for a `def` you write yourself, which is then accepted without code. It cannot make `#eval` run.
- No fix makes `#eval` compute a real division. Prove the fact instead, with `norm_num` ({{lesson 31-03}}).
:::

:::deeper Why does the inverse on ℝ have no code?
To compute `1 / 3`, Lean computes the inverse of 3, and Mathlib defines the inverse once for every real number. That definition must first ask whether the number is 0, because 0 is treated separately ({{lesson 31-04}} shows how). For a number given by a sequence, no finite part of the sequence settles that question: the terms you have seen may all be 0 while later ones settle away from it. So Mathlib answers the question with classical logic, which says that an answer exists without computing it ({{lesson 05-06}} met classical reasoning; {{lesson 32-04}} returns to it and to `noncomputable`). The definition is marked `noncomputable`, and `#eval` has no program to run, even for 3, whose answer you know.
:::

:::figure I3101 caption="What you're looking at: a real number as rationals closing in, with no last term; two different sequences with one limit; and two sequences that share their first terms, one with limit 0 and one without." misread="ℝ is a more precise `Float`"

Proving is no easier with the moves you know. `RealsDoNotCompute.lean` proves `(2 : ℕ) + 2 = 4` with `decide`, then tries `decide`, `rfl` and `simp` on the same equation over ℝ:

:::expected 31-numbers-and-casts/demos/RealsDoNotCompute

Each move fails for its own reason. `decide` looks for the decision procedure for equality of reals, and the one Mathlib gives is classical, so reduction gets stuck at `Classical.choice`, as the message's Hint says (its `open scoped Classical` would not help: the classical instance comes from Mathlib's definition of ℝ). `rfl` finds that unfolding definitions does not take Lean from `2 + 2` to `4` on ℝ. `simp`'s default set adds numerals in ℕ and ℤ (with *simprocs*, small procedures for numerals; the file's first lines show it), but has no such rule for ℝ, so it makes no progress here. The equation is true; these moves cannot see it.

:::preview
{{lesson 31-03}} brings a tactic that works with numerals in every one of these types. `norm_num` proves both of these from `NormNumNumerals.lean`:

```lean
theorem two_add_two : (2 : ℝ) + 2 = 4 := by
  norm_num

theorem tenths : (0.1 + 0.2 : ℝ) = 0.3 := by
  norm_num
```
:::


### A decimal point means Float

One more numeral. The last pin of `NumeralsHaveTypes.lean` has no annotation and no neighbour of known type, only a decimal point:

```lean
/-- info: ((3 : Float) + (4 : Float)) / (2 : Float) = 3.5 : Prop -/
#guard_msgs in
set_option pp.numericTypes true in
#check (3 + 4) / 2 = 3.5
```

`3.5` became a `Float`, and its neighbours with it. `Float` is the machine's floating-point type, the double-precision binary numbers of hardware, not the real numbers. It computes fast and rounds at almost every step:

```lean
/-- info: 0.300000 -/
#guard_msgs in
#eval (0.1 + 0.2 : Float)

/-- info: false -/
#guard_msgs in
#eval (0.1 + 0.2 : Float) == 0.3

/-- info: 3 / 10 -/
#guard_msgs in
#eval (0.1 + 0.2 : ℚ)

/-- info: true -/
#guard_msgs in
#eval (0.1 + 0.2 : ℚ) == 0.3
```

`==` is the Boolean equality test. In `Float`, 0.1 and 0.2 are stored as the nearest binary numbers, and the rounding errors do not cancel: the printed sum looks right, and the test says `false`. In ℚ, `0.1` is the fraction one tenth, and the sum is exactly three tenths. Over ℝ, `tenths` in the preview proves the same equation: ℝ is not a more precise `Float`, but a different kind of object.

:::from-code
`Float` is what your language calls `double`: finite, fast and rounded. ℝ is a mathematical object; no program holds a real number in full, which is why `#eval` shows a prefix or refuses. The midpoint as code writes it, `lo + (hi - lo) / 2`, avoids overflow on fixed-width integers. With unsigned machine integers, `3 - 8` wraps around to a huge number or traps; ℕ does neither, but it truncates instead, as `mid 8 3` showed. On negative integers, C and Java round `/` toward zero (`-7 / 2` is -3), and Python's `//` rounds down (floor). Lean's `Int` division is Euclidean: it agrees with Python's `//` only for a positive divisor; for `7 / -2` it gives {{fact 31-numbers-and-casts/demos/OneExpressionFourTypes#d1 eval}}, where floor division gives -4.
:::

:::from-math
On paper ℕ ⊂ ℤ ⊂ ℚ ⊂ ℝ, and 2 is the same 2 in each. In Lean they are four types, and the maps between them are functions you can see as `↑`. A statement over ℕ and the same-looking statement over ℝ are different theorems, and a theorem about ℝ needs no computation behind it.
:::

:::paper
Why ((2 − 3 : ℕ) : ℤ) ≠ (2 : ℤ) − 3. On the left, the subtraction happens in the natural numbers. There is no natural number below 0, so 2 − 3 stops at 0, and the cast to the integers gives the integer 0. On the right, 2 and 3 are integers before anything happens, and 2 − 3 is −1. Since 0 ≠ −1, the two sides differ. The cast did not change any value; where it stands decided which subtraction ran.
:::

:::not-proved
`gap_then_cast` and the exercises' `decide` proofs are about closed expressions in ℕ and ℤ, checked by the kernel; their axioms: {{fact 31-numbers-and-casts/examples/GapThenCast axioms}}. They say nothing about any other numbers. The `#eval` lines are evidence from compiled code, not proofs. And no theorem about ℝ says anything about a program computing with `Float`: the hardware rounds, and the reals do not. Code that computes with `Float` needs its own argument about rounding.
:::

## IN YOUR EDITOR

Open `math/chapters/31-numbers-and-casts/examples/GapThenCast.lean` and put the cursor at the start of the `decide` line of `gap_then_cast_typed`, line {{fact 31-numbers-and-casts/examples/GapThenCast#s1 line}}. The `set_option` line above the theorem is in force, so the Infoview shows every numeral's type:

:::state 31-numbers-and-casts/examples/GapThenCast@s1 before

Now move to the `decide` line of `gap_then_cast`, line {{fact 31-numbers-and-casts/examples/GapThenCast#s2 line}}. Same statement, and the option's scope has ended:

:::state 31-numbers-and-casts/examples/GapThenCast@s2 before

The `↑` is all that is left of the types. Then check this lesson's exercises from the repository root:

```sh
./prove check 31-01
```

To check the worked file on its own, run `./prove check math/chapters/31-numbers-and-casts/examples/GapThenCast.lean`. You should see:

:::expected 31-numbers-and-casts/examples/GapThenCast

## PRACTICE

**Warm-up** (`31-01-ex1`): predict four values on numbers this lesson did not evaluate, two quotients, a remainder and a subtraction, then prove each statement the way the supplied model does.

**Core** (`31-01-ex2`): three prove-or-refute pairs about every natural number. When `lo ≤ hi`, is the midpoint at most `hi`? Strictly below it? Does halving and doubling give a number back? For each pair, find the true statement and prove it.

**Read the proof state** (`31-01-st`, off the clock): read Lean's three refusals on `(2 : ℝ) + 2 = 4` and say why all three moves fail.

:::exercises

## EXPLAIN IT

Open `math/chapters/31-numbers-and-casts/NOTES.md` (run `./prove notes 31` first if it does not exist yet) and answer the three prompts under 31-01, about the Core exercise `31-01-ex2`.

Compare your answers with "31-01 check your explanation" in `math/chapters/31-numbers-and-casts/HINTS.md`.

## CARDS

```card
id: 31-01-a
q: With no annotation and no neighbour of known type, which type does Lean give `2`, and which does it give `3.5`?
a: `2` is a natural number, `ℕ` (`#check 2` in `demos/NumeralsHaveTypes.lean`). `3.5` is a `Float`, the machine's floating-point type, not a real number (the last pin of the same file).
```

```card
id: 31-01-b
q: Why does `#eval (2 : ℝ)` print something while `#eval (1 / 3 : ℝ)` is refused?
a: A real number is stored as a Cauchy sequence of rationals, and `+` and `*` work on the sequences, so `#eval` can print the first terms. The inverse must first decide whether the number is 0, which no finite part of a sequence can settle; Mathlib decides it with classical logic, so the inverse is noncomputable and `#eval` has nothing to run.
```
