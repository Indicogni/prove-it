<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 31 · Numbers and the casts between them

A recap of each lesson in plain words, for coming back to. It is not the lesson: each section starts from the one requirement the lesson's behaviour follows from, works one example that is not an exercise, gives a paragraph for readers who come from code and one for readers who come from mathematics, shows the real mistakes with Lean's real messages, and points to primary sources.

## The chapter on one card

Two tables for the whole chapter. Every cell comes from a demo or example of this chapter, named in the cell or under the table; open the file to see Lean say it.

**The four number systems.** The same text means four different things.

| | `ℕ` natural | `ℤ` integer | `ℚ` rational | `ℝ` real |
|---|---|---|---|---|
| `2 - 3` | `0`: stops at 0 | `-1` | `-1` | `-1`, by proof (`norm_num`) |
| `7 / 2` | `3`: rounds down | `3` | `7 / 2`, exact | `3.5`, by proof (`norm_num`) |
| `-7 / 2` | (no negatives) | `-4`, with remainder `-7 % 2` equal to `1` | — | — |
| `x / 0` | `0` | `0` | `0` | `0`, by proof |
| `#eval` | computes | computes | computes, exact fractions | prints the start of a sequence of rationals for `2`; refuses `1 / 3` |
| `decide` | works on closed claims | works on closed claims | stuck inside `ℚ`'s addition | stuck |

Sources: `demos/OneExpressionFourTypes.lean` (subtraction and division), `demos/NormNumNumerals.lean` (the `ℝ` column), `demos/JunkValues.lean` (division by zero), `demos/RealsAsSequences.lean` and `demos/RealNoEval.lean` (`#eval` on `ℝ`), `demos/CastHook.lean` and `demos/RealsDoNotCompute.lean` (`decide` on `ℤ`, `ℕ` and `ℝ`; `rfl` fails on `(2 : ℝ) + 2 = 4` too), `demos/RationalsEvaluateButDoNotDecide.lean` (`ℚ`: `#guard` passes, `decide` is stuck). A cast `↑` between the columns is a function: it passes through `+` and `*` always, through `-` only when the subtraction does not stop at 0, through `/` when the divisor divides and is not zero (`Nat.cast_div`) (`demos/CastLemmas.lean`, `demos/CastSubNeedsLe.lean`).

**The tools and their territories.**

| Tool | Proves | You supply | Outside its territory (demo) |
|---|---|---|---|
| `push_cast`, `norm_cast`, `exact_mod_cast` | moves casts down to the variables, or up and away | the facts a cast lemma needs, such as `lo ≤ hi` | `push_cast` leaves even `x = x` open (`PushCastDoesNotClose`) |
| `zify`, `qify`, `lift` | moves a goal from `ℕ` into `ℤ` or `ℚ`, or a nonnegative integer into `ℕ` | the facts that make `-` and `/` exact | a subtraction without its fact stays a cast (`ZifyNeedsTheFact`) |
| `ring` | equations true in every commutative ring | nothing; it reads no hypothesis | `ℕ` subtraction; any use of `h` (`RingTerritory`) |
| `linarith` | linear `≤`, `<`, `=` from the hypotheses, over ordered fields | the hypotheses, or facts in brackets | `0 ≤ x ^ 2` (`LinarithIsLinear`); rounding `/` on `ℕ` (`MidpointWrongTool`) |
| `nlinarith` | `linarith` after multiplying pairs of facts | the useful square, in brackets | the two-square inequality with no hint (`NlinarithNeedsAHint`) |
| `norm_num` | arithmetic on numerals, exact in every type | nothing | algebra with unknowns (`TerritoryBorders`) |
| `positivity` | `0 < e`, `0 ≤ e` from the shape of `e` | for a variable `x`, a fact `c < x`, `c ≤ x` or `x ≠ 0` with a numeral `c` at least 0; for `a - b`, `b < a` or `b ≤ a` as written | `0 < x ^ 2`, false at `x = 0`; `0 < x - 1` from `2 < x` (`PositivityReadsShape`) |
| `field_simp` | clears denominators it can show nonzero | the guards `x ≠ 0` | `x / x = 1` with no guard (`FieldSimpNeedsGuard`) |
| `gcongr` | an inequality between two sides of the same shape | the side conditions, such as `0 ≤ c` | sides with parts in different places (`GcongrWrongShape`) |
| `linear_combination e` | an equation from equations | the coefficients in `e` | wrong coefficients: a residue (`LinearCombinationResidue`) |
| `ring_nf`, `nth_rw` | show a normal form; rewrite one occurrence | the hypothesis, or the position | a reshaped goal that is still false stays open (`RingNfShowsWhatIsLeft`, `RwEveryOccurrence`) |
| `omega` | linear facts over `ℕ` and `ℤ` | nothing | anything about `ℝ` (`MidpointWrongTool`) |

## 31-01 · Four number systems, one notation

**The idea.** In Lean, ℕ, ℤ, ℚ and ℝ (natural numbers, integers, rationals, reals) are four separate types, and a numeral such as `2` belongs to exactly one of them. Lean chooses when it reads the expression: an annotation decides (`(2 : ℝ)`), otherwise a neighbour of known type decides (`x + 2` with `x : ℝ`), otherwise the default is ℕ. A decimal numeral with no annotation, such as `3.5`, is a `Float`. `set_option pp.numericTypes true in` prints the type of every numeral in the next command's output, and the arrow `↑` (read "cast") marks a number moved from one type to another.

Every rule in the first table follows from one requirement: `-` and `/` are functions, so they return a value of their type for every pair of inputs. In ℕ there is nothing below 0, so subtraction stops there. In ℕ and ℤ the answer must be whole, so division rounds; on ℤ Lean picks the quotient that keeps the remainder `%` at least 0 and below the size of the divisor (Euclidean division), so `-7 / 2` is -4, and `7 / -2` is -3 with remainder 1. For a positive divisor that is rounding down; for a negative one it is not. In ℚ a quotient is a fraction, and nothing rounds.

ℝ cannot be evaluated in full. Mathlib builds a real number from a Cauchy sequence of rationals, so `#eval (2 : ℝ)` prints the first terms of a sequence. The inverse must first decide whether a number is 0, which no finite part of a sequence settles; Mathlib decides it with classical logic, so division on ℝ is `noncomputable` and `#eval` refuses it. `(2 : ℝ) + 2 = 4` involves no inverse, and three moves still fail on it, each for its own reason: `decide` needs a decision procedure for equality of reals, and Mathlib's is classical (reduction gets stuck at `Classical.choice`); `rfl` needs the two sides to unfold to one term, and on ℝ they do not; `simp`'s default set adds numerals in ℕ and ℤ (simprocs), but has no such rule for ℝ, so it makes no progress (`demos/RealsDoNotCompute.lean` shows both). `norm_num` proves it (lesson 31-03).

**A worked example (not an exercise).** Is `((5 - 2 : ℕ) : ℤ)` equal to `(5 : ℤ) - 2`? On the left the subtraction runs in ℕ, and since 2 is at most 5 nothing is cut off: 3, cast to the integer 3. On the right it runs in ℤ and gives 3. Equal, and `decide` proves it. Swap 5 and 2 and they differ: the left side stops at 0, the right side is -3. The cast changed no value; its position decided which subtraction ran.

**For programmers.** `Float` is your language's `double`: finite, fast, rounded. ℝ is not a more precise `Float`; it is a mathematical object no program holds in full. Integer division in Lean is Euclidean. It agrees with floor division (Python's `//`) only for a positive divisor, as in `-7 // 2`; for `7 / -2` Lean gives -3 where Python's `7 // -2` gives -4. C and Java round toward zero, so they disagree with Lean on `-7 / 2`. And ℕ never overflows: where unsigned machine subtraction wraps around, ℕ subtraction stops at 0.

**For mathematicians.** The chain ℕ ⊂ ℤ ⊂ ℚ ⊂ ℝ is not literal subsets here; the casts play the role of the inclusions, as maps: each type is constructed on its own, and the maps between them are functions you can see. A statement over ℕ and the same-looking statement over ℝ are different theorems with different proofs.

**Real mistakes, with Lean's words.**

- Offering a proof about natural numbers for the same-looking statement about integers (`demos/NatProofIsNotIntProof.lean`):

```text
Type mismatch
  zero_lt_one_nat
has type
  (0 : ℕ) < 1
but is expected to have type
  (0 : ℤ) < 1
```

- Evaluating a real division with `#eval` (`demos/RealNoEval.lean`):

```text
failed to compile definition, consider marking it as 'noncomputable' because it depends on 'Real.instDivInvMonoid', which is 'noncomputable'
```

- Reading `0.1 + 0.2 = 0.3` as a fact about real numbers when nothing says ℝ: unannotated, it is about `Float`, where `(0.1 + 0.2 : Float) == 0.3` evaluates to `false` (`demos/OneExpressionFourTypes.lean`; `demos/NumeralsHaveTypes.lean` shows the decimal point choosing `Float`).

**Beyond the lesson: evaluating is not deciding.** Rational numbers do compute. In `demos/RationalsEvaluateButDoNotDecide.lean`, `#guard (1 / 2 + 1 / 2 : ℚ) = 1` passes and `example : (1 / 2 + 1 / 2 : ℚ) = 1 := by decide` fails. `#guard` compiles the claim to a program and runs it. `decide` instead asks Lean to reduce the decision procedure by unfolding definitions, as the kernel does when it checks a proof, and on ℚ that unfolding gets stuck inside the definition of addition. So "evaluates" and "decides" are different things. On the trust ladder of lesson 12-05, a passing `#guard` is evidence from compiled code, a lower rung than a kernel-checked proof.

**Read more.** [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), chapter "Basics", for numerals and their types; [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/), the section on numbers, for `Nat`, `Int` and `Float`; the [Mathlib documentation](https://leanprover-community.github.io/mathlib4_docs/) entry for `Real`, which states the Cauchy-sequence construction.

## 31-02 · Casts are functions

**The idea.** A cast is a function from one number type to another: `Nat.cast` from ℕ, `Int.cast` from ℤ, `Rat.cast` from ℚ. `Nat.cast` is required to send 0 to 0 and `n + 1` to `(cast n) + 1` (the laws of `AddMonoidWithOne`), so its value at `n` is `1 + ⋯ + 1` (`n` ones) in the target; how it is computed depends on the target (`Int.ofNat` into ℤ, `demos/CastRflDependsOnTarget.lean`; a constant Cauchy sequence into ℝ). Lean prints every cast as `↑` (typed `\u`); a cast Lean inserts by itself, when types disagree, is a coercion. Because the arrow is a function, `↑(a + b)` (add in ℕ, then cast) and `↑a + ↑b` (cast each, then add) are different terms, two paths around a square. Mathlib's lemmas say when the paths meet: `Nat.cast_add` and `Nat.cast_mul` always, `Nat.cast_sub` only under `m ≤ n`, `Nat.cast_div` only when the divisor divides and is nonzero. `Nat.cast_inj` and `Nat.cast_le` say that into a type of characteristic zero (`[CharZero R]`: ℤ, ℚ, ℝ) the cast loses nothing: it is injective and keeps order both ways. Those two are why a fact can travel from ℕ to ℝ and back. Without characteristic zero it can lose information: in `ZMod 5`, clock arithmetic, the cast of 5 is 0 (`demos/CastLemmas.lean`).

**Four tactics.** `push_cast` moves casts down toward the variables and only rewrites; it never closes a goal, not even `x = x`. `norm_cast` moves them up toward the root, removes them when both sides are casts, then tries `trivial`. `exact_mod_cast h` brings `h` and the goal to the same form and compares, in either direction. `zify` restates a goal about ℕ as one about ℤ; it runs `simp only`, so it closes a goal that becomes reflexive (`gap_cast_of_le` in `demos/ZifyNeedsTheFact.lean`). For a subtraction, `push_cast` and `zify` need the fact in brackets (`push_cast [h]`, `zify [h]`); `norm_cast` and `exact_mod_cast` find it in the context.

**A worked example (not an exercise).** Show `((n * (n + 1) : ℕ) : ℝ) = (n : ℝ) * (n + 1)`, the numerator of the triangle numbers carried into ℝ. Only `*`, `+` and the numeral 1 appear, so `push_cast` moves the cast down to `n` with no fact, and `rfl` closes what is left. Replace `n + 1` by `n - 1` and the cast no longer passes: at `n = 0`, `0 - 1` is 0 in ℕ, while `(0 : ℝ) - 1` is negative. With `h : 1 ≤ n`, `push_cast [h]` splits it again.

**For programmers.** A cast is an explicit conversion, like `(double) n`, but exact: ℕ and ℤ are unbounded, so nothing overflows or truncates on the way up. The danger sits in the operation before the cast. `(hi - lo) as i64` with unsigned `hi < lo` has already wrapped before the conversion; `((hi - lo : ℕ) : ℤ)` has already stopped at 0.

**For mathematicians.** ℕ ⊂ ℤ ⊂ ℚ ⊂ ℝ are not literal subsets here; the casts play the role of the inclusions, as maps, and `Nat.cast_add` and `Nat.cast_mul` say that they respect `+` and `×`. Truncated subtraction is not a ring operation, so the inclusion ℕ → ℤ does not respect it; `Nat.cast_sub` is the statement that it does on the pairs where nothing is truncated.

**Real mistakes, with Lean's words.**

- Offering a hypothesis about the cast of a sum for a goal about the sum of the casts (`demos/SumCastMismatch.lean`):

```text
has type
  ↑(a + b) = 5
but is expected to have type
  ↑a + ↑b = 5
```

- Running `push_cast` on the cast of a difference with no fact about the two numbers (`demos/CastSubNeedsLe.lean`). The goal is left as it was:

```text
⊢ ↑(hi - lo) = ↑hi - ↑lo
```

- Expecting `zify` to use `h : lo ≤ hi` from the context without being told (`demos/CastTacticsAndTheContext.lean`): the cast of the difference stays whole.

**Read more.** Robert Y. Lewis and Paul-Nicolas Madelaine, "Simplifying Casts and Coercions" (arXiv:2001.10594), for the design of `norm_cast`; [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), chapter "Basics"; the [Mathlib documentation](https://leanprover-community.github.io/mathlib4_docs/) entries for `Nat.cast_sub` and `Mathlib.Tactic.Zify`.

## 31-03 · The algebra toolbox, part 1

**The idea.** Mathlib has a tool for each kind of algebra goal, and each tool has a *territory*, the goals it is built to settle. Pick the tool by the shape of the goal, not by trying them in turn.

- `ring` proves equations that hold in every commutative ring. It multiplies both sides out into one normal form and compares. It reads no hypothesis, and on ℕ it treats the truncated `a - b` as an unknown.
- `linarith` proves linear `<`, `≤` and `=` that follow from the hypotheses. It negates the goal, writes every fact as "something compared with 0", and looks for nonnegative weights that make the facts add up to `0 < 0`. A product of unknowns, a power, and a rounding division on ℕ are single unknowns to it. Over ordered fields it is complete for what it reads; it does not look inside `∧`, `∨`, `∀`, `≠` or definitions, and on a false goal it only fails. To let numbers standing alone cancel, it always counts the fact `-1 < 0` among its facts.
- `norm_num` does arithmetic on numerals in every number type, with exact fractions, so it proves `(0.1 + 0.2 : ℝ) = 0.3`.
- `positivity` proves `0 < e`, `0 ≤ e` and `e ≠ 0` from the shape of `e`. For a bare variable `x` it accepts a hypothesis `c < x`, `c ≤ x` or `x ≠ 0` with a numeral `c` it can check is at least 0, so `2 < x` gives it `0 < x`. For a difference `a - b` it needs `b < a` or `b ≤ a` as written and does not combine facts, so `2 < x` does not give it `0 < x - 1` (`demos/PositivityReadsShape.lean`).
- `omega` (lessons 07-05 and 10-02) keeps its territory, linear facts over ℕ and ℤ, and finds nothing to use in a goal about ℝ.

Territories overlap: three tools close the tenths (`demos/ToolsOverlap.lean`).

**A worked example (not an exercise).** Is `x + 1 ≤ 2 * x + 3` true for every real `x` with `0 ≤ x`? It is linear, so `linarith`. It negates the goal: `2 * x + 3 < x + 1`, that is `x + 2 < 0`. It adds `-x ≤ 0` (the hypothesis) with weight 1, which gives `2 < 0`, and the fact `-1 < 0`, which it always has, with weight 2: `0 < 0`. `ring` does not close it (not an equation), `positivity` fails (not `0 < e`), and `omega` fails (`x` is real).

**For programmers.** `ring` is a computer algebra system's expand-and-compare that also emits a proof. `linarith` is a linear-programming solver that returns its certificate, the weights, instead of a yes or no. None of these tools needs to be trusted: each builds a proof term, and the kernel checks it.

**For mathematicians.** The weights are a Farkas certificate: an infeasible system of linear inequalities has a nonnegative combination that reads `0 < 0`. This is the certifying-algorithm pattern: an untrusted search, a small trusted check.

**Real mistakes, with Lean's words.**

- `linarith` on an inequality that is true but not linear (`demos/LinarithIsLinear.lean`). The `a✝` line is the negated goal; "failed" means no weights, not a false claim:

```text
linarith failed to find a contradiction
x : ℝ
a✝ : x ^ 2 < 0
⊢ False
failed
```

- `ring` on commit b's claim over ℕ, with the guard `h : b ≤ a` in the context (`demos/RingTerritory.lean`). The claim is true given `h`, but `ring` reads no hypothesis and treats `a - b` as an unknown:

```text
error: unsolved goals
a b : ℕ
h : b ≤ a
⊢ a - b + b = a
```

- `positivity` on `0 < x ^ 2`, false at `x = 0` (`demos/PositivityReadsShape.lean`):

```text
failed to prove strict positivity, but it would be possible to prove nonnegativity if desired
```

**Read more.** [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), chapter "Basics", sections on calculating and on using theorems and lemmas; the [Mathlib documentation of `linarith`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/Linarith/Frontend.html), which describes the certificate and the simplex oracle; the [Mathlib documentation of `positivity`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/Positivity/Core.html).

## 31-04 · Junk values in fields

**The idea.** Every function in Lean returns a value at every input of its type. Division on ℕ, ℤ, ℚ and ℝ is no exception: a zero divisor gives the junk value `0`, so `(1 : ℚ) / 0` is `0` and the inverse of `0` is `0`. Over ℝ, `Real.sqrt x` is `0` for every `x ≤ 0` (`Real.sqrt_eq_zero'`) and `Real.log 0` is `0`; for a negative `x`, Mathlib's `Real.log x` is not `0` but `log |x|` (`Real.log_neg_eq_log`) (`demos/JunkValues.lean`). `0⁻¹ = 0` is an axiom of a *group with zero* (`GroupWithZero.inv_zero`), the structure behind `div_self`. The choice moves the burden from every formula to the few theorems that need it:

- A law that stays true at a zero divisor carries no hypothesis: `add_div` holds at `c = 0` because both sides are `0`.
- A law that would be false there carries a guard: `div_self` needs `a ≠ 0`, `div_mul_cancel₀` needs `b ≠ 0` (`demos/GuardsAtZero.lean`).

A guarded theorem says nothing at the point it excludes and means what paper means everywhere else. An unguarded statement is decided at the junk point by the junk value; the paper-reading rule of 12-03 tells you whether to add a guard.

**Four tools.** `field_simp` clears every denominator it can prove nonzero from the context, and is usually followed by `ring`. `nlinarith` multiplies pairs of facts (hypotheses, the negated goal, hints you give it; each one times itself included), adds the squares of terms that appear squared, and then runs `linarith`. `qify` moves a goal about ℕ or ℤ into ℚ, given the facts that make subtraction and division exact. `lift n to ℕ using hn` replaces an integer `n` with `hn : 0 ≤ n` by the cast of a natural number.

**A worked example (not an exercise).** If every request took exactly `b` milliseconds, the average is `b`: `average (count * b) count = b`. With no requests the average is `0`, so the statement needs `h : count ≠ 0`. The proof is `unfold average`, `push_cast`, `field_simp`; `field_simp` reads `h`, although `h` is about the natural number `count` and the denominator is its cast (`average_const` in `examples/GuardedAverage.lean`).

**For programmers.** A total `/` returns a default instead of throwing, like `dict.get(key, 0)`. The guard on a theorem is the check a careful caller makes before the call, moved into the statement, where every user must discharge it. Hardware floats follow a different convention (IEEE 754 answers with an infinity or NaN), so nothing here describes `Float`.

**For mathematicians.** The convention costs nothing in the statements of standard theorems: every division theorem that matters already carries `≠ 0`, because without it the statement is false in Lean as well as meaningless on paper. The cost moves to your own definitions and statements, where a missing guard lets the junk value decide; milestone 6 audits them. Read `√(-1) = 0`, `log 0 = 0` and `log (-x) = log x` the same way.

**The real mistakes.**

1. Expecting `field_simp` to clear a denominator with no guard. On `x / x = 1` with no hypothesis it changes nothing (`demos/FieldSimpNeedsGuard.lean`):

```text
⊢ x / x = 1
```

That is correct: at `x = 0` the goal says `0 = 1`. Add `hx : x ≠ 0`.

2. Using `ring` to cancel. `ring` reads `t / c` as `t * c⁻¹` and never uses `c * c⁻¹ = 1`, which needs `c ≠ 0` (`demos/RingDoesNotCancel.lean`):

```text
⊢ ↑count * ↑b * (↑count)⁻¹ = ↑b
```

3. Expecting `nlinarith` to find the square. On `2 * a * b ≤ a ^ 2 + b ^ 2` with no hint it fails (`demos/NlinarithNeedsAHint.lean`):

```text
linarith failed to find a contradiction
```

Give it the square whose expansion is the goal rearranged: `nlinarith [sq_nonneg (a - b)]`.

**Read more.** Kevin Buzzard, ["Division by zero in type theory: a FAQ"](https://xenaproject.wordpress.com/2020/07/05/division-by-zero-in-type-theory-a-faq/), Xena project blog; [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/C02_Basics.html), chapter "Basics", section "Calculating"; the [Mathlib documentation of `field_simp`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/FieldSimp.html).

## 31-05 · Inequalities and targeted algebra

**The idea.** "Doing the same thing to both sides" means applying one function `f` to both sides, and it keeps `a ≤ b` exactly when `f` is monotone: adding `c` always is, multiplying by `c` is when `0 ≤ c`, squaring is on numbers that are not negative. Each such step is a theorem with side conditions. Four tools act on a part of a problem you choose.

- `gcongr` reads the two sides as trees of operations, pairs them position by position, drops equal parts, and turns each differing pair into a goal with the same relation. Main goals are closed by a hypothesis that states them, or a strict version (`a < b` closes `a ≤ b`); side conditions are tried with `positivity`, so `0 ≤ c` stays only for a bare `c` with no bound. It compares shapes, not values: on the true `c * a ≤ b * c` it pairs `c` with `b` (`demos/GcongrWrongShape.lean`).
- `calc` chains (lesson 07-05) may mix `=` and `≤` links; the chain proves `≤`. The two-square inequality `2 * a * b ≤ a ^ 2 + b ^ 2` (the algebraic core of AM–GM, which needs nonnegative numbers) is an equation link (`ring`) and an inequality link (`linarith`, given that `(a - b) ^ 2` is not negative) (`examples/AmGmCalc.lean`).
- `linear_combination e` proves an equation from equations. You choose the coefficients in `e`; `ring` checks that the goal minus `e` is `0`.
- `ring_nf` shows the goal, or `h` with `at h`, in `ring`'s normal form. `nth_rw k [h]` rewrites only the `k`-th occurrence, where `rw` rewrites them all.

**A worked example (not an exercise).** From `2 * x + y = 7` and `x - y = 2`, show `x = 3`. Adding the equations removes `y`: `3 * x = 9`; dividing by 3 gives `x = 3`. So `linear_combination (h1 + h2) / 3` proves it (`x_eq_three_again` in `examples/TargetedAlgebra.lean`).

**For programmers.** `gcongr` is a structural diff of two expression trees that reports each place they differ as an obligation. `linear_combination` checks a certificate you supply, as a solver would after Gaussian elimination (removing one unknown at a time); nothing is searched.

**For mathematicians.** Behind the two-square inequality, Cauchy–Schwarz for two pairs and the three-square inequality sits one fact: the difference of the two sides is a sum of squares, up to a positive factor (for the two-square inequality, `(a - b) ^ 2`; for Cauchy–Schwarz, `(a * d - b * c) ^ 2`, Lagrange's identity). Handing that square to `nlinarith` is writing down the certificate.

**The real mistakes.**

1. Forgetting the side condition. `gcongr` on `a * c ≤ b * c` with only `h : a ≤ b` leaves (`demos/GcongrSideGoal.lean`):

```text
case ha
a b c : ℝ
h : a ≤ b
⊢ 0 ≤ c
```

Add `hc : 0 ≤ c`: without it the claim is false at `c = -1`.

2. The wrong coefficients. `linear_combination h1 + h2` for `x = 3` from `x + y = 5` and `x - y = 1` (`demos/LinearCombinationResidue.lean`):

```text
error: ring failed, ring expressions not equal
x y : ℝ
h1 : x + y = 5
h2 : x - y = 1
⊢ 3 - x = 0
```

The residue is minus the goal: the combination holds it twice. Use `(h1 + h2) / 2`.

3. Rewriting every occurrence when one was meant. `rw [h]` with `h : a = 2` on `a + a = 2 * a` (`demos/RwEveryOccurrence.lean`):

```text
h : a = 2
⊢ 2 + 2 = 2 * 2
```

`nth_rw 2 [h]` changes only the second `a`.

**Read more.** The Mathlib documentation of [`gcongr`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/GCongr/Core.html), which lists the lemmas behind multiplication and their side conditions; of [`linear_combination`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/LinearCombination.html); and of [`nth_rewrite`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/NthRewrite.html). [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), chapter "Basics", for `calc` with inequalities.
