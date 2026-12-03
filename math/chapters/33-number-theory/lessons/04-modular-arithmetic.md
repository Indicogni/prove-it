---
id: 33-04
title: Modular arithmetic
minutes: 41
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [interval_cases]
constructs: ["ZMod n", Nat.pow_mod, ZMod.natCast_eq_natCast_iff', "≡ [MOD n]", Nat.ModEq, Nat.ModEq.add, Nat.ModEq.mul, Nat.ModEq.pow, "≡ [ZMOD n]", Int.ModEq, ZMod.natCast_eq_natCast_iff, ZMod.intCast_zmod_eq_zero_iff_dvd]
requires: []
lens: both
lab: proof-theater
lab_model: 33-number-theory/examples/LastDigitSquares
figures: [I105, I3302]
recall: [10-02-a, 02-05-b, 33-01-a]
skills: [intent, search]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: why `decide` refuses a statement with a variable in it while `omega` proves it ({{lesson 10-02}}), what a numeral means at a type of your own, `Mod5` ({{lesson 02-05}}), and what `a ∣ b` unfolds to ({{lesson 33-01}}). Today Mathlib's version of `Mod5` arrives, for every modulus at once, and the first card decides which claims about it a machine can check by running through the cases.

## COMMIT

`%` is read "mod": `7 % 4` is the remainder when 7 is divided by 4. Mathematicians also say "7 is 3 mod 4", and mean something else: counting in fours, 7 and 3 land in the same place. Lean has both meanings. The second one is a type, `ZMod 4`, read "the integers modulo 4". You built a small version of it in {{lesson 02-05}}, `Mod5`, where a numeral kept its remainder on division by 5.

```commit
id: a
kind: choice
prompt: Mathlib's `ZMod 4` is the integers modulo 4. Lean is asked `(7 : ZMod 4) = 3`. What happens?
choice: y | It is false: 7 and 3 are different numbers. | misc=mod-is-zmod
choice: x | `decide` proves it: in `ZMod 4`, 7 and 3 are the same element. | correct
choice: z | Lean rejects the numeral 7: only 0 to 3 exist in `ZMod 4`. | misc=zmod-literal-range
choice: w | It holds because Lean computes `7 % 4` and compares the results in ℕ. | misc=mod-is-zmod
feedback: x | Right. The numeral 7 at type `ZMod 4` is the number 7 sent into `ZMod 4`, and there it wraps round to the element 3, as `(7 : Mod5)` wrapped to 2 in {{lesson 02-05}}. Both sides name one element, and `decide` can check an equation between two of the four elements.
feedback: y | As natural numbers they are different, and Lean agrees: `(7 : ℕ) ≠ 3` is provable too. But the type in the brackets is `ZMod 4`, not ℕ. There, 7 is one full turn of four plus 3 more, so it lands on the same element as 3.
feedback: z | Only four elements exist, but every numeral is allowed. Lean sends the numeral into `ZMod 4`, and it wraps round, as numerals at type `Mod5` did in {{lesson 02-05}}.
feedback: w | Right verdict, wrong reason. No `%` and no ℕ take part: the equation is between two elements of `ZMod 4`. A theorem links it to `7 % 4 = 3 % 4` in ℕ, and REASON names it, but `decide` never uses it here.
```

The second question is about a numeral with a minus sign. In ℕ, `0 - 1` is 0 ({{lesson 12-03}}). `ZMod 4` has a subtraction of its own.

```commit
id: b
kind: number
prompt: `#eval (-1 : ZMod 4)`. What does Lean print?
answer: {{fact 33-number-theory/demos/ZModBasics#zmodMinusOne eval}}
band: exact | Right. −1 is the element that gives 0 when you add 1. On a clock of four, one step back from 0 lands on 3, and 3 + 1 wraps round to 0.
band: =-1 | `ZMod 4` keeps no negative elements. It has four elements, 0 to 3, and every numeral lands on one of them, a negative numeral included. | misc=mod-is-zmod
band: =1 | 1 is one step forward from 0 on the clock; −1 is one step back. The two land on different elements, because 1 + 1 is 2, not 0. | misc=mod-is-zmod
band: =0 | That is ℕ's answer: on ℕ, `0 - 1` stops at 0. `ZMod 4` is not ℕ. Its subtraction wraps round, so one step back from 0 is a real step. | misc=mod-is-zmod
band: low | Too low. The elements of `ZMod 4` are 0, 1, 2 and 3; whatever you write at type `ZMod 4` lands on one of them. | misc=zmod-literal-range
band: high | Too high. `ZMod 4` has no element above 3: anything larger wraps round to one of 0 to 3. | misc=zmod-literal-range
band: other | Count on the clock of four: −1 is one step back from 0. If you said 4, you counted a fifth position; there are only four, 0 to 3, and 4 is 0 again. | misc=zmod-literal-range
```

## LAB

Settle both commits first. Open `math/chapters/33-number-theory/demos/ZModBasics.lean` in your editor. Its first lines are `#eval`s of `(7 : ℕ) % 4`, `(7 : ZMod 4)`, `(3 : ZMod 4) + 2` and `(-1 : ZMod 4)`, and further down two `example`s try `(7 : ZMod 4) = 3` and `(7 : ℕ) ≠ 3` with `decide`. Put the cursor on each line and read what the Infoview prints before you open the reveals. From the shell:

```sh
./prove check math/chapters/33-number-theory/demos/ZModBasics.lean
```

:::expected 33-number-theory/demos/ZModBasics

Then step through the lesson's first proof:

:::lab proof-theater model=33-number-theory/examples/LastDigitSquares caption="What you're looking at: a proof that no square ends in 7, one tactic at a time, with the goals Lean prints after each step."
"No square ends in 7" is a claim about every natural number. The last digit of a number is its remainder on division by 10, so the claim says `n ^ 2 % 10 ≠ 7`; `n ^ 2` is read "n squared". Step through `sq_last_digit_ne_seven`. Before the `interval_cases` line, predict how many goals it leaves. At the line that starts with `·`, read the one case it handles and say why `omega` can close it.
:::

:::reveal a
`decide` proves it. Both lines of `demos/ZModBasics.lean` go through: the same two numerals are one element in `ZMod 4` and two different numbers in ℕ.

```lean
example : (7 : ZMod 4) = 3 := by
  decide

example : (7 : ℕ) ≠ 3 := by
  decide
```

`#eval (7 : ZMod 4)` prints {{fact 33-number-theory/demos/ZModBasics#zmodSeven eval}}: Lean shows each element by its name between 0 and 3.
:::

:::reveal b
{{fact 33-number-theory/demos/ZModBasics#zmodMinusOne eval}}. In `ZMod 4`, −1 is the element that gives 0 when 1 is added, and 3 + 1 wraps round to 0. On ℕ the same expression would have stopped at 0 before any remainder was taken; REASON puts the two side by side.
:::

## REASON

### Two meanings of "mod"

If you picked "they are different numbers" or "Lean computes `7 % 4`" in commit a, you read the two meanings of "mod" as one. Lean keeps them apart, and every proof in this lesson moves between them on purpose.

:::familiar code
**`%` is a function.** `a % n` takes two numbers and returns one: the remainder of `a` on division by `n`. Its answer is a number, and the numbers it started from are untouched: 7 is still 7, and it is still different from 3.
:::

**`ZMod n` is a type.** Its values are `n` elements, and its arithmetic wraps round: in `ZMod 4`, 3 + 2 lands on 1. A numeral at type `ZMod 4` is a natural number sent into `ZMod 4`, so it wraps too. In `ZMod 4`, `7 = 3` is an equation between elements, and it holds because both numerals name the same element. Here are both meanings, each `#eval` pinned in `demos/ZModBasics.lean`:

| Expression | Its type | Lean prints |
|---|---|---|
| `(7 : ℕ) % 4` | ℕ | {{fact 33-number-theory/demos/ZModBasics#natSeven eval}} |
| `(0 - 1 : ℕ) % 4` | ℕ | {{fact 33-number-theory/demos/ZModBasics#natMinusOne eval}} |
| `(-1 : ℤ) % 4` | ℤ | {{fact 33-number-theory/demos/ZModBasics#intMinusOne eval}} |
| `(7 : ZMod 4)` | `ZMod 4` | {{fact 33-number-theory/demos/ZModBasics#zmodSeven eval}} |
| `(3 : ZMod 4) + 2` | `ZMod 4` | {{fact 33-number-theory/demos/ZModBasics#zmodSum eval}} |
| `(-1 : ZMod 4)` | `ZMod 4` | {{fact 33-number-theory/demos/ZModBasics#zmodMinusOne eval}} |

The second row is truncated subtraction ({{lesson 12-03}}): `0 - 1` stops at 0 before `%` runs. On ℤ the remainder of −1 is 3, because −1 = 4 · (−1) + 3. Two rows print 3 and mean different things: in the `%` rows, 3 is a number that a function returned; in the `ZMod 4` rows, 3 is the name of an element.

:::figure I105 caption="What you're looking at: ZMod 4 as a clock whose elements are each named by many numerals, and % as an arrow on the number line from a number to its remainder; a cast lemma links the two." misread="`%` and `ZMod` are the same thing"

What is `ZMod 4` made of? For a modulus other than 0, the natural numbers below it. Both lines are definitions that Lean checks by `rfl`:

```lean
/-- `ZMod 4` is, by definition, `Fin 4`: the numbers 0, 1, 2, 3 with arithmetic that wraps. -/
example : ZMod 4 = Fin 4 := rfl

/-- `ZMod 0` is, by definition, `ℤ`: nothing wraps. -/
example : ZMod 0 = ℤ := rfl
```

`Fin 4` is the type of natural numbers below 4. So `ZMod n` is the idea of `Mod5`, built once for every `n`. `ZMod 0` is the edge case: counting in zeros never wraps, so it is ℤ itself.

One theorem links the two meanings. `↑` is read "cast" ({{lesson 31-02}}): here `↑a` is the natural number `a` sent into `ZMod c`.

```lean
/-- info: ZMod.natCast_eq_natCast_iff' (a b c : ℕ) : ↑a = ↑b ↔ a % c = b % c -/
#guard_msgs in
#check ZMod.natCast_eq_natCast_iff'
```

Two natural numbers are equal as elements of `ZMod c` exactly when they leave the same remainder on division by `c`. This is the dashed link in the figure. An equation in `ZMod 4` says nothing about `%` until a proof uses this lemma, and the next section uses it.

### Every square, two ways

A claim about every natural number covers infinitely many cases. Remainders cut them down to finitely many, because the remainder of `n ^ 2` depends only on the remainder of `n`. Here is that idea twice: once inside a finite type, once with `%`.

:::two-handed math name="the squares mod 4"
Every square is 0 or 1 modulo 4. In `ZMod 4` that is a claim about four elements, and `decide` checks all four:

```lean
/-- Every square in `ZMod 4` is 0 or 1. -/
theorem sq_zmod_four : ∀ x : ZMod 4, x ^ 2 = 0 ∨ x ^ 2 = 1 := by
  decide -- @at z1
```

`decide` needs a procedure that answers the statement true or false ({{lesson 10-02}}). A "for all" over a type with finitely many elements has one: try every element. Here that means 0² = 0, 1² = 1, 2² = 4, which is 0 again, and 3² = 9, which is 1.
:::

:::two-handed code name="the last digit"
A last digit is a remainder on division by 10, and the last digit of `n ^ 2` depends only on the last digit of `n`. So ten cases cover every `n`:

```lean
/-- No square ends in 7. -/
theorem sq_last_digit_ne_seven (n : ℕ) : n ^ 2 % 10 ≠ 7 := by
  have h : n % 10 < 10 := Nat.mod_lt n (by norm_num) -- @at s1 -- @safe
  have hp := Nat.pow_mod n 2 10 -- @at s2 -- @safe
  interval_cases hr : n % 10 -- @at s3 -- @safe
  · omega -- @at s4 -- @safe
  all_goals omega -- @at s5 -- @safe
```

`h` bounds the last digit. `hp` is the library's fact that a power's remainder depends only on the base's remainder; the `have` line gives no type, so Lean states the fact itself. The general form, from the card:

```lean
/-- info: Nat.pow_mod (a b n : ℕ) : a ^ b % n = (a % n) ^ b % n -/
#guard_msgs in
#check Nat.pow_mod
```

`interval_cases` then makes one goal per possible last digit, and `omega` closes each.
:::

In the last digit, `have hp := Nat.pow_mod n 2 10` names no type. Lean states the fact at the base `n`, the exponent 2 and the modulus 10, and the Infoview shows it after the line:

:::state 33-number-theory/examples/LastDigitSquares@s2 after

A teammate tried the squares mod 4 over ℕ directly, with `decide`, in `demos/SquaresDecideNat.lean`:

```lean
theorem sq_mod_four_nat : ∀ n : ℕ, n ^ 2 % 4 = 0 ∨ n ^ 2 % 4 = 1 := by
  decide
```

:::read-the-error 33-number-theory/demos/SquaresDecideNat
- Lean underlines `decide` on line {{fact 33-number-theory/demos/SquaresDecideNat first_error_line}}, in `sq_mod_four_nat`. The claim over `ZMod 4` in the same file goes through.
- "failed to synthesize `Decidable (∀ (n : ℕ), …)`": `decide` looked for a procedure, a `Decidable` instance, that answers this statement, and found none.
- The cause is the type after `∀`. `ZMod 4` has four elements, so trying each one is a finite run. ℕ has infinitely many, so trying each one never ends, and Lean has no instance for a `∀` over all of ℕ.
- Two fixes. Split ℕ by remainder, as the last digit does. Or prove the claim in a finite type and move it back to ℕ with the cast lemma.
:::

The second fix, on the last digit, is in `examples/LastDigitResidues.lean`. First the claim about the ten elements of `ZMod 10`, which `decide` checks one by one:

```lean src=math/chapters/33-number-theory/examples/LastDigitResidues.lean
/-- In `ZMod 10`, no square is 7. -/
theorem sq_zmod_ten_ne_seven : ∀ x : ZMod 10, x ^ 2 ≠ 7 := by
  decide -- @at r1
```

Then the cast lemma carries it to every `n`:

```lean
/-- No square ends in 7, by way of `ZMod 10`. -/
theorem sq_last_digit_ne_seven (n : ℕ) : n ^ 2 % 10 ≠ 7 := by
  intro h -- @at r2
  have h7 := (ZMod.natCast_eq_natCast_iff' _ 7 10).mpr h -- @at r3
  push_cast at h7 -- @at r4
  exact sq_zmod_ten_ne_seven n h7 -- @at r5
```

`intro h` assumes the opposite of the claim, names it `h`, and leaves `False` to prove. The next line uses the cast lemma from right to left: `.mpr` turns a fact about remainders into the matching fact in `ZMod 10` (`.mp` goes left to right). The `_` stands for the number whose cast the lemma talks about. Lean reads it off `h`, so you never type `n ^ 2`. The lemma's right side ends in `7 % 10` where `h` ends in `7`, and Lean accepts `h` anyway, because `7 % 10` computes to `7`. Lean inserts the casts into `ZMod 10` for you, and `h7` reads:

:::state 33-number-theory/examples/LastDigitResidues@r3 after

`push_cast` ({{lesson 31-02}}) moves each cast inward and tidies the numerals, so that `h7` has the shape of the statement about `ZMod 10`:

:::state 33-number-theory/examples/LastDigitResidues@r4 after

The last line applies `sq_zmod_ten_ne_seven` to the element `↑n`, which Lean inserts when you write `n` where an element of `ZMod 10` is expected. It says `↑n ^ 2 ≠ 7`, a negation, so applied to `h7` it gives `False`.

### What `interval_cases` needs

:::figure I3302 caption="What you're looking at: the numbers 0 to 39 in ten columns by last digit, and a bound on the last digit turned into ten case cards, one per column." misread="interval_cases checks infinitely many numbers one by one"

{{tactic interval_cases}} splits a goal into one case per value of a natural number or integer expression. It needs a lower and an upper bound on the expression among the hypotheses. On ℕ the lower bound 0 comes for free; the upper bound you supply. In the last digit, `h : n % 10 < 10` is that bound, and `Nat.mod_lt` proves it:

```lean
/-- info: Nat.mod_lt (x : ℕ) {y : ℕ} (hy : 0 < y) : x % y < y -/
#guard_msgs in
#check Nat.mod_lt
```

The argument `(by norm_num)` proves `0 < 10`. In `interval_cases hr : n % 10`, the name `hr` labels the hypothesis that records each case's value. After the line there are {{fact 33-number-theory/examples/LastDigitSquares#s3 goals_after}} goals, named after the values. The line that starts with `·` handles the first one:

:::state 33-number-theory/examples/LastDigitSquares@s4 before

`interval_cases` put the value into every hypothesis that mentions `n % 10`: `h` has become `0 < 10`, and `hp` says the last digit of `n ^ 2` is the last digit of `0 ^ 2`. `omega` reads `n ^ 2` as one unknown number, works out `0 ^ 2 % 10` itself, and finds `n ^ 2 % 10 = 0`, which is not 7. The other cases go the same way, and `all_goals omega` closes them.

:::fold Write something before opening: why does the last digit of n² depend only on the last digit of n?
Write n = 10q + d, where d is the last digit. Then n² = 100q² + 20qd + d² = 10(10q² + 2qd) + d², so n² and d² leave the same remainder on division by 10. That is {{name Nat.pow_mod}} for the exponent 2 and the modulus 10.
:::

Without a bound, `interval_cases` has nothing to count up to. From `demos/IntervalCasesBounds.lean`:

```lean
/-- error: interval_cases failed: could not find upper bound on n -/
#guard_msgs in
theorem mod_four_cases (n : ℕ) : n % 4 = 0 ∨ n % 4 = 1 ∨ n % 4 = 2 ∨ n % 4 = 3 := by
  interval_cases n
```

It does not split "any natural number"; it splits an expression that the context has already fenced in. The expression to split is `n % 4`, because only it has an upper bound: with `h : n % 4 < 4` in the context, `interval_cases n` still fails with the same message, since nothing bounds `n` itself (`mod_four_cases_on_n` in the same demo). The demo's last proof adds `have h : n % 4 < 4 := Nat.mod_lt n (by norm_num)` and splits `n % 4`, and then `interval_cases n % 4` goes through.

### Congruence: `≡` and `[MOD n]`

On paper, "7 is 3 mod 4" is written 7 ≡ 3 (mod 4). Lean writes `7 ≡ 3 [MOD 4]`, read "7 is congruent to 3 modulo 4"; `≡` is typed `\equiv`. The statement is {{name Nat.ModEq}}, and its definition is the remainder equation, from `demos/ModEqCards.lean`:

```lean
/--
info: def Nat.ModEq : ℕ → ℕ → ℕ → Prop :=
fun n a b => a % n = b % n
-/
#guard_msgs in
#print Nat.ModEq
```

So `7 ≡ 3 [MOD 4]` holds by `rfl`, and `unfold Nat.ModEq` turns a congruence goal into a `%` equation, where the last digit's `interval_cases` route runs as before. What the notation adds is algebra. A congruence survives the steps an equation survives: add two with the same modulus ({{name Nat.ModEq.add}}), multiply two ({{name Nat.ModEq.mul}}), raise both sides to a power:

```lean
/-- info: Nat.ModEq.pow {n a b : ℕ} (m : ℕ) (h : a ≡ b [MOD n]) : a ^ m ≡ b ^ m [MOD n] -/
#guard_msgs in
#check Nat.ModEq.pow

/-- Ten is one more than nine, so every power of ten is congruent to a power of one. -/
theorem ten_pow_modEq (n : ℕ) : 10 ^ n ≡ 1 ^ n [MOD 9] :=
  Nat.ModEq.pow n rfl
```

`rfl` proves `10 ≡ 1 [MOD 9]`, and `1 ^ n` is 1: every power of ten leaves remainder 1 on division by 9, which is why a number and the sum of its digits leave the same remainder. Over ℤ the same idea is {{name Int.ModEq}}, written `a ≡ b [ZMOD n]`, with ℤ's `%`: `(-1 : ℤ) ≡ 3 [ZMOD 4]` holds by `rfl`.

Congruence is also the bridge to `ZMod n`. {{name ZMod.natCast_eq_natCast_iff}} is the cast lemma in congruence form, `↑a = ↑b ↔ a ≡ b [MOD c]`, and for a divisibility in ℤ there is this one:

```lean
/-- info: ZMod.intCast_zmod_eq_zero_iff_dvd (a : ℤ) (b : ℕ) : ↑a = 0 ↔ ↑b ∣ a -/
#guard_msgs in
#check ZMod.intCast_zmod_eq_zero_iff_dvd
```

Together they give a third route to a claim about every number: prove it for every residue with `decide`, then carry it back. In `examples/CubeResidues.lean`, 6 divides `n ^ 3 - n` for every integer `n`:

```lean src=math/chapters/33-number-theory/examples/CubeResidues.lean
/-- In `ZMod 6`, every cube minus the number is 0. -/
theorem cube_sub_zmod_six : ∀ x : ZMod 6, x ^ 3 - x = 0 := by
  decide -- @at c1

/-- `6` divides `n ^ 3 - n` for every integer `n`, by way of `ZMod 6`. -/
theorem six_dvd_cube_sub (n : ℤ) : (6 : ℤ) ∣ n ^ 3 - n := by
  apply (ZMod.intCast_zmod_eq_zero_iff_dvd _ 6).mp -- @at c2
  push_cast -- @at c3
  exact cube_sub_zmod_six n -- @at c4
```

`apply … .mp` reads the lemma from right to left: to show that 6 divides the integer, show that its cast into `ZMod 6` is 0.

:::state 33-number-theory/examples/CubeResidues@c2 after

`push_cast` moves the cast inward:

:::state 33-number-theory/examples/CubeResidues@c3 after

That is `cube_sub_zmod_six` at the element `↑n`. No bound, no `Nat.pow_mod` and no `omega`: the six cases are `decide`'s.

### A bounded check covers its bound

`decide` and `interval_cases` both work by running through finitely many cases. Neither one reaches past what it ran on. `demos/DecideBounded.lean` tries three kinds of evidence for "the last digit of `n ^ 5` is the last digit of `n`":

```lean
#guard (List.range 1001).all (fun n => n ^ 5 % 10 == n % 10)

theorem below_100 : ∀ n < 100, n ^ 5 % 10 = n % 10 := by
  decide

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
theorem below_1000 : ∀ n < 1000, n ^ 5 % 10 = n % 10 := by
  decide
```

The `#guard` runs the claim on the numbers below 1001 and passes: a test, which covers the inputs it ran. `below_100` is a theorem, checked by the kernel, about `n < 100` and nothing more. `below_1000` never reaches the kernel: `decide` stopped at Lean's maximum recursion depth while it evaluated the statement. None of the three says anything about 1001. This is the evidence table of {{lesson 12-05}} again: a test covers the inputs tried, and `decide` covers the one closed statement it was given. The chapter's second AI item, 33-ai2, shows an assistant who checked to 1000 and claimed every `n`. The cover for every `n` is the last digit's route: ten cases, each about infinitely many numbers.

:::paper
No square ends in 7. Let n be a natural number and d its last digit, so n = 10q + d with 0 ≤ d ≤ 9. Then n² = 10(10q² + 2qd) + d², so n² ends in the last digit of d². The squares of 0 to 9 are 0, 1, 4, 9, 16, 25, 36, 49, 64 and 81, which end in 0, 1, 4, 9, 6, 5, 6, 9, 4 and 1. None of these is 7, so no square ends in 7.
:::

:::not-proved
`sq_last_digit_ne_seven` is about natural numbers written in base 10, with "last digit" meaning `% 10`; it says nothing about other bases or about which digits squares do end in. `sq_zmod_four` is about the four elements of `ZMod 4` and says nothing about ℕ until the cast lemma moves it. Both rest on the definitions of `%` and `^` on ℕ and on Mathlib's `ZMod`. The last digit's axioms: {{fact 33-number-theory/examples/LastDigitSquares axioms}}.
:::

:::from-code
Languages disagree about `%` on negative numbers. `-1 % 4` is −1 in C, Java and Go, which round the quotient toward zero, and 3 in Python, which rounds it down. Lean's `%` on ℤ gives {{fact 33-number-theory/demos/ZModBasics#intMinusOne eval}}: for a positive divisor the remainder is never negative. `ZMod 4` avoids the question: it has no negative elements to return.
:::

:::from-math
`ZMod n` is built from the representatives 0 to n − 1 (`Fin n`) with arithmetic that wraps, and it is isomorphic as a ring to ℤ/nℤ, the integers modulo the ideal generated by n. Mathlib states the isomorphism (`≃+*` is read "ring isomorphism"):

```lean src=math/chapters/33-number-theory/demos/ZModIsARing.lean
/-- info: Int.quotientSpanNatEquivZMod (n : ℕ) : ℤ ⧸ Ideal.span {↑n} ≃+* ZMod n -/
#guard_msgs in
#check Int.quotientSpanNatEquivZMod
```

Mathlib gives `ZMod n` a commutative ring structure for every `n`, so `ring` works inside it. From `demos/ZModIsARing.lean`:

```lean
/-- info: ZMod.commRing (n : ℕ) : CommRing (ZMod n) -/
#guard_msgs in
#check ZMod.commRing

/-- The square of a sum, in `ZMod 4`. -/
example (x y : ZMod 4) : (x + y) ^ 2 = x ^ 2 + 2 * x * y + y ^ 2 := by
  ring
```

For `n ≠ 0` it has `n` elements (`ZMod.card`); `ZMod 0` is ℤ. It is not a field in general: in `ZMod 4`, `2 * 2` evaluates to {{fact 33-number-theory/demos/ZModIsARing#twoTimesTwo eval}}. {{lesson 33-05}} needs a prime modulus for that reason.
:::

## IN YOUR EDITOR

Open `math/chapters/33-number-theory/examples/LastDigitSquares.lean` and put the cursor at the start of the `interval_cases` line (line {{fact 33-number-theory/examples/LastDigitSquares#s3 line}}). The Infoview shows the goal before the split:

:::state 33-number-theory/examples/LastDigitSquares@s3 before

Move the cursor to the end of the line and count the goals: one per last digit. Then step down through the two `omega` lines and watch the list empty. To check the file on its own, run `./prove check math/chapters/33-number-theory/examples/LastDigitSquares.lean`. You should see:

:::expected 33-number-theory/examples/LastDigitSquares

Then check this lesson's exercises from the repository root:

```sh
./prove check 33-04
```

## PRACTICE

**Warm-up** (`33-04-ex1`): adapt the last digit to division by 3. Every square leaves remainder 0 or 1.

**Core** (`33-04-ex2`): a blank proof that every fourth power leaves remainder 0 or 1 on division by 5. {{lesson 33-05}} meets this pattern again, with a prime in place of 5.

**Read the proof state** (`33-04-st`, off the clock): a teammate names a remainder `r` and asks `interval_cases r` for the cases. Find what is missing from their context, name the lemma that supplies it, and finish the proof.

**Mixed** (`33-mx`, off the clock): a divisibility for every natural number, stated in ℤ. It draws on chapter 31 as well as this lesson, and more than one route reaches it.

When you need a power fact, state it in a `have`, or let Lean state it, as the last digit does: `have hp := Nat.pow_mod n 2 10` with no type, then read it in the Infoview. For the cast lemma, write `_` for the number and let Lean read it off the goal or a hypothesis, as `examples/LastDigitResidues.lean` does.

:::exercises

## EXPLAIN IT

Open `math/chapters/33-number-theory/NOTES.md` (run `./prove notes 33` first if it does not exist yet) and answer the three prompts under 33-04, about the Core exercise (`33-04-ex2`).

Compare your answers with "33-04 check your explanation" in `math/chapters/33-number-theory/HINTS.md`.

## CARDS

```card
id: 33-04-a
q: `7 % 4`, `(7 : ZMod 4)` and `7 ≡ 3 [MOD 4]`: what is each, and what links them?
a: `7 % 4 : ℕ` is the number 3; `(7 : ZMod 4)` is an element of `ZMod 4` that equals 3 there; `7 ≡ 3 [MOD 4]` is a statement, `Nat.ModEq`, that unfolds to `7 % 4 = 3 % 4`. The cast lemmas `ZMod.natCast_eq_natCast_iff'` and `ZMod.natCast_eq_natCast_iff` link the element to the remainder and to the congruence.
```

```card
id: 33-04-b
q: What does `interval_cases` need before it splits a natural number r?
a: An upper bound on r in the context (the lower bound 0 is automatic on ℕ), such as `r < 10` from `Nat.mod_lt`.
```
