---
id: 43-02
title: "`notation` and `infix`"
minutes: 38
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [notation, infix]
requires: []
lens: both
lab: none
figures: [I123, I4303]
recall: [43-01-a, 43-01-b, 05-03-a]
skills: [abstraction, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: two from {{lesson 43-01}}, about the stages one command goes through and a notation used before its declaration, and one from {{lesson 05-03}}, about what `¬p` is. Keep the last one in mind: `¬` is itself a notation, and today you see the number inside it.

## COMMIT

In {{lesson 43-01}}, `#check` with `pp.notation` off showed that `2 + 3 * 4` is stored as `HAdd.hAdd 2 (HMul.hMul 3 4)`. Before Lean knows what any symbol means, it has decided which operator takes which arguments. This lesson is about who makes that decision.

A first example from logic. On paper, `p → q → r` means "if `p`, then if `q`, then `r`", and it says the same as `p ∧ q → r` ({{lesson 05-01}}). Booleans have the same law, and programmers meet it in property tests: a **property test** is a check that a testing library runs on many generated inputs, written as a condition and a check joined by an arrow read "implies". Here is that implication for Booleans, from `demos/ImpliesAssoc.lean`:

```lean
/-- Boolean implication: false only when `a` is true and `b` is false. -/
def implies (a b : Bool) : Bool := !a || b
```

The file gives `implies` an operator twice, each time in its own section (`local` keeps a declaration inside its section). `infixr` declares an operator that groups a chain to the right; `infixl` declares one that groups a chain to the left. The number after the colon is the operator's precedence level.

```lean
local infixr:25 " ==> " => implies
```

```lean
local infixl:25 " ==> " => implies
```

`==>` is read "implies" and typed as the three characters `=`, `=`, `>`. Under each declaration, the file states the same line and asks `decide` to check it for every choice of `a`, `b` and `c`:

```lean
∀ a b c : Bool, (a ==> b ==> c) = (a && b ==> c) := by
  decide
```

```commit
id: a
kind: choice
prompt: Which declarations make `(a ==> b ==> c) = (a && b ==> c)` a true theorem for all Booleans?
choice: x | Both: a declaration only changes how the operator looks. | misc=M81
choice: y | Only the left-associative one, `infixl`. | misc=left-to-right-reading
choice: z | Only the right-associative one, `infixr`. | correct
choice: w | Neither: `==>` and `&&` at these levels cannot share a line. | misc=levels-cannot-mix
feedback: x | The declaration decides which term the characters stand for. Under `infixl`, `a ==> b ==> c` is `(a ==> b) ==> c`; under `infixr` it is `a ==> (b ==> c)`. Those are different Boolean functions, and only one of them equals `a && b ==> c`.
feedback: y | Grouping from the left is what `infixl` does: `(a ==> b) ==> c`. Try `a`, `b` and `c` all `false`. `false ==> false` is `true`, and `true ==> false` is `false`; but `false && false ==> false` is `true`. The left grouping breaks the law.
feedback: z | Right. `a ==> (b ==> c)` says: if `a`, then if `b`, then `c`. It fails only when `a` and `b` are true and `c` is false, which is exactly when `a && b ==> c` fails. This is the curry law, the Boolean twin of `p → q → r` and `p ∧ q → r` from {{lesson 05-01}}.
feedback: w | `&&` has a higher level than `==>`, so it takes its arguments first: `a && b ==> c` is `(a && b) ==> c` under both declarations. A higher level binds tighter, not looser, and nothing stops two operators sharing a line.
```

The same mechanism serves mathematics. `demos/ModNotation.lean` defines congruence modulo `n` and gives it the notation mathematicians write:

```lean
/-- `a` and `b` leave the same remainder when divided by `n`. -/
def ModEq (n a b : Nat) : Prop := a % n = b % n

notation:50 a " ≡ " b " [MOD " n "]" => ModEq n a b
```

`≡` is read "is congruent to" and typed `\==` (not `\equiv`, which gives `≃`), so `17 ≡ 5 [MOD 12]` is read "17 is congruent to 5 modulo 12". A `notation` line lists the pieces of the new syntax: text in quotes is fixed, and `a`, `b` and `n` are slots for terms. After `=>` comes what the whole stands for. The `:50` is the level, the level of `=`.

```commit
id: b
kind: choice
prompt: `demos/PrecedenceTooHigh.lean` declares the same notation at level `max`, the highest level, instead of 50. What happens to `theorem seventeen_mod : 10 + 7 ≡ 5 [MOD 12] := rfl`?
choice: x | It is accepted, and it means `(10 + 7) ≡ 5 [MOD 12]`. | misc=M81
choice: y | An error: Lean reads it as `10 + (7 ≡ 5 [MOD 12])`. | correct
choice: z | It is accepted, but it means `10 + (7 ≡ 5 [MOD 12])`. | misc=wrong-level-is-silent
choice: w | An error on the `notation` line: a notation with three slots cannot sit at the highest level. | misc=macro-checked-at-declaration
feedback: x | The level is not decoration. At `max`, the congruence takes its arguments before `+` does, so it grabs `7` alone and never sees `10 + 7`.
feedback: y | Right. The congruence grabbed `7` and `5`, and `+` is left adding the number `10` to the statement `7 ≡ 5 [MOD 12]`. There is no way to add a number and a statement, so Lean stops there.
feedback: z | That is the reading Lean builds, but a number plus a statement has no meaning, so elaboration fails. A wrong level stays silent only when both readings make sense, as with `==>` in the first commitment.
feedback: w | Any level is allowed on the declaration line. A notation is checked where it is used, so the error appears on the theorem.
```

## LAB

The file of the first commitment, `demos/ImpliesAssoc.lean`, states the line under each declaration and pins what Lean said. Each section also prints its chain with `pp.notation` off. The right-associative section:

```lean
local infixr:25 " ==> " => implies

/-- info: implies a (implies b c) : Bool -/
#guard_msgs in
set_option pp.notation false in
variable (a b c : Bool) in
#check a ==> b ==> c
```

The left-associative section, where `decide` answered:

```lean
local infixl:25 " ==> " => implies

/-- info: implies (implies a b) c : Bool -/
#guard_msgs in
set_option pp.notation false in
variable (a b c : Bool) in
#check a ==> b ==> c

/--
error: Tactic `decide` proved that the proposition
  ∀ (a b c : Bool), (a ==> b ==> c) = (a && b ==> c)
is false
-/
#guard_msgs in
theorem curry_left : ∀ a b c : Bool, (a ==> b ==> c) = (a && b ==> c) := by
  decide
```

`decide` tried all eight combinations of `a`, `b` and `c` and found one where the two sides differ. Check the file from the repository root:

```sh
./prove check chapters/43-macros/demos/ImpliesAssoc.lean
```

:::expected 43-macros/demos/ImpliesAssoc

"As expected" means the file behaves as its maintainers pinned it. `sorry curry_left` names the one theorem left without a proof: `curry_left`, the theorem of the left-associative section, which `decide` refuted. When a tactic fails, Lean records the theorem with a `sorry` in place of the proof and carries on reading the file.

:::reveal a
Only `infixr` makes the line true. The two `#check` lines show the two terms Lean built from one text, `implies a (implies b c)` and `implies (implies a b) c`. `decide` proved the first version and refuted the second. `&&` took its arguments first in both sections, so the right-hand side `a && b ==> c` was the same term each time.
:::

:::misconception M81 src=chapters/43-macros/demos/ImpliesAssoc.lean
Notation is not cosmetic. A declaration's level and associativity decide which term a line of text stands for, and Lean checks that term, not your text. In `ImpliesAssoc`, one letter (`l` or `r`) turns a true theorem into a false one, and the printed statement looks the same in both sections.
:::

Now try it yourself. Copy `ImpliesAssoc.lean` to `my-proofs/` (run `./prove my-proofs init` first if that folder does not exist), swap `infixl` and `infixr` in the copy, and predict which `#guard_msgs` blocks fail before you check it. Then run the file of the second commitment:

```sh
./prove check chapters/43-macros/demos/PrecedenceTooHigh.lean
```

:::expected 43-macros/demos/PrecedenceTooHigh

:::reveal b
An error. At level `max`, the congruence took `7` and `5` before `+` could, and Lean was left adding `10` to a statement. It found no way to do that ("failed to synthesize instance"). REASON reads this message line by line.
:::

## REASON

### The parser decides the grouping

If you picked "Both", you read a declaration as cosmetic: a shorter way to write `implies a b`. It decides more than the look. Lean reads each command in stages ({{lesson 43-01}}): the parser turns characters into a syntax tree, then the elaborator gives the tree its meaning. A notation line instructs the parser. It decides the tree, and the tree decides the statement.

Here is the tree of `2 + 3 * 4`, pinned in `demos/SugarUnfolded.lean`:

```lean
/-- info: HAdd.hAdd 2 (HMul.hMul 3 4) : Nat -/
#guard_msgs in
set_option pp.notation false in
#check 2 + 3 * 4
```

`*` took `3` and `4` before `+` could. Each operator has a **precedence level**, a number; the operator with the higher level takes its arguments first, and is said to bind tighter. School arithmetic follows the same convention, multiplication before addition. Lean writes the convention down as numbers, and one rule turns the numbers into trees:

:::lean src=chapters/43-macros/demos/PrecedenceProbe.lean
Every piece of syntax has a level: the level of the rule that built it. A name or a numeral has the highest level, `max`; `2 + 3` was built by the rule for `+`, so it has the level of `+`. Each slot of a rule asks for a level, written `:k`, and accepts only a piece whose level is at least `k`.
:::

Here is the rule at work on `¬ a = b`. `¬` is a rule of level `max` whose one slot asks for level 40. The piece `a = b`, built by `=`, has level 50, and 50 is at least 40, so it fits: `¬ a = b` is `¬ (a = b)`. A piece of level 39 would not fit. `demos/PrecedenceProbe.lean` checks this boundary with a two-argument function `probe`, given an operator at level 39 and another at level 40: `¬ True ◇₃₉ True` printed as `probe (Not True) True`, the piece of level 39 left outside, and `¬ True ◇₄₀ True` as `Not (probe True True)`, the piece of level 40 taken in. So the slot asks for exactly 40.

You can locate `+` the same way, without reading any source. The first half of the probe declares three copies of addition at levels 64, 66 and 51 and puts each next to `+` or `=`. `infixl:k` gives an operator's right slot the level `k + 1` (the next section says why):

```lean
infixl:64 " +₆₄ " => Nat.add
infixl:66 " +₆₆ " => Nat.add
infixl:51 " +₅₁ " => Nat.add

/-- info: Nat.add 1 (HAdd.hAdd 2 3) : Nat -/
#guard_msgs in
set_option pp.notation false in
#check 1 +₆₄ 2 + 3

/-- info: HAdd.hAdd (Nat.add 1 2) 3 : Nat -/
#guard_msgs in
set_option pp.notation false in
#check 1 +₆₆ 2 + 3

/-- info: Eq (Nat.add 1 2) 3 : Prop -/
#guard_msgs in
set_option pp.notation false in
#check 1 +₅₁ 2 = 3
```

| Probe | Tree printed | What the rule concludes |
|---|---|---|
| `1 +₆₄ 2 + 3` | `Nat.add 1 (HAdd.hAdd 2 3)` | the right slot of `+₆₄` asks for 65, and `2 + 3` fit: `+` is at least 65 |
| `1 +₆₆ 2 + 3` | `HAdd.hAdd (Nat.add 1 2) 3` | the right slot of `+₆₆` asks for 67, and `2 + 3` did not fit: `+` is below 67 |
| `1 +₅₁ 2 = 3` | `Eq (Nat.add 1 2) 3` | `1 +₅₁ 2` became the left side of `=`: `=` binds more loosely than 51 |

So `+` is 65 or 66. The second half of the probe closes the gap with a copy at 65, whose right slot asks for 66: there `2 + 3` no longer fits, so `+` is exactly 65. Lean's source states the same levels outright, in [`Init/Notation.lean` at the v4.36.0 tag](https://github.com/leanprover/lean4/blob/v4.36.0/src/Init/Notation.lean), with `→` in [`Lean/Parser/Term.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Parser/Term.lean#L1046-L1047):

| Operators | Level | A chain groups |
|---|---|---|
| `*`, `/`, `%` | 70 | to the left |
| `+`, `-` | 65 | to the left |
| `=`, `<`, `≤`, `∣` | 50 | does not chain |
| `∧` / `&&` | 35 | to the right / to the left |
| `∨` / `\|\|` | 30 | to the right / to the left |
| `→` | 25 | to the right |

The chains at the end of the probe file show each grouping: `1 - 2 - 3` prints as `HSub.hSub (HSub.hSub 1 2) 3`, and `True ∧ True ∧ True` as `And True (And True True)`. `¬` and `!` are rules at level `max` whose argument slot asks for 40, as the `¬ a = b` example showed.

:::deeper How the probe file checks every row
You do not have to take the table on trust. `demos/PrecedenceProbe.lean` brackets each row the way it bracketed `+`: two copies of `probe` at neighbouring levels, whose trees differ next to the operator. For the operators that group to the right or do not chain, the probes stand on the operator's right-hand side, where the slot's level shows.

| Operators | Probe pair in the demo |
|---|---|
| `*`, `/`, `%` | `◇₆₉`, `◇₇₀` |
| `+`, `-` | `◇₆₄`, `◇₆₅` |
| `=`, `<`, `≤`, `∣` | `◇₅₀`, `◇₅₁` |
| `∧` / `&&` | `◇₃₄`, `◇₃₅` |
| `∨` / `\|\|` | `◇₂₉`, `◇₃₀` |
| `→` | `◇₂₄`, `◇₂₅` |
| the argument of `¬` | `◇₃₉`, `◇₄₀` |
:::

### Associativity: what a chain does

Precedence settles a contest between two different operators. A chain of one operator, such as `a ==> b ==> c`, needs a second rule. **Associativity** says which way a chain groups, and the command names it: `infixl` groups to the left, `infixr` to the right, and `infix` refuses to chain. `prefix` and `postfix` declare operators of one argument, written before or after it.

Why does one letter do this? Each command is a `notation` with a level on each slot (Lean's source does the rewriting, in [`Lean/Elab/Mixfix.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Elab/Mixfix.lean#L16-L32)). `infixl:25 " ==> " => implies` is a rule of level 25 whose left slot asks for 25 and whose right slot asks for 26. `demos/SlotLevels.lean` writes that notation out by hand, `notation:25 a:25 " ==> " b:26 => implies a b`, and `#check fun (a b c : Bool) => a ==> b ==> c` prints the same tree under both: `fun a b c => implies (implies a b) c`. Now apply the rule. In `a ==> b ==> c`, the piece `b ==> c` has level 25, and the right slot of the first `==>` asks for 26, so it cannot hold it; the left slot of the second `==>` asks for 25, and `a ==> b` fits there. `infixr` swaps the two demands, and the chain groups to the right (the third section of `SlotLevels` writes `a:26 … b:25` and gets `implies a (implies b c)`). `infix` asks for 26 on both sides, so a second operator of the same level fits on neither.

:::figure I4303 caption="What you're looking at: the two slots of infixl:25 and the levels they accept, and the two ways of reading a ==> b ==> c. Only one reading puts every piece in a slot that accepts it." misread="a chain of one operator always groups to the left"

Lean's `=` is declared with `infix`, as `demos/EqualsDoesNotChain.lean` shows:

```lean
/-- Two equals signs in a row. -/
theorem chained : 2 + 2 = 4 = True := by
```

:::expected 43-macros/demos/EqualsDoesNotChain

The parser stops at the second equals sign. On paper `a = b = c` means two equations; in Lean you write `a = b ∧ b = c`.

:::figure I123 caption="What you're looking at: two lines of text, each read as two trees: a ==> b ==> c under infixl and under infixr, and 10 + 7 ≡ 5 [MOD 12] at level 50 and at level max." misread="notation is cosmetic"

### One number, two statements

:::two-handed math name="the congruence notation"
The congruence sits at level 50, the level of `=`. `+` (65) and `*` (70) inside its sides take their arguments first, so `10 + 7 ≡ 5 [MOD 12]` stands for the congruence of `10 + 7` and `5`:

```lean
/-- info: ModEq 12 (HAdd.hAdd 10 7) 5 : Prop -/
#guard_msgs in
set_option pp.notation false in
#check 10 + 7 ≡ 5 [MOD 12]
```

`∧` (35) and the argument of `¬` (40) sit lower, so they wait for the whole congruence. `rfl` proves `17 ≡ 5 [MOD 12]`, because `ModEq` unfolds to `17 % 12 = 5 % 12` and both sides compute to the same number:

```lean
theorem seventeen_five : 17 ≡ 5 [MOD 12] := rfl
```

Mathlib defines `Nat.ModEq` with the same body and declares the same notation at the same level ([`Mathlib/Data/Nat/ModEq.lean` at v4.36.0](https://github.com/leanprover-community/mathlib4/blob/v4.36.0/Mathlib/Data/Nat/ModEq.lean#L36-L41)). On paper, too, the congruence is the loosest part of `a + n ≡ a (mod n)`; Lean makes that convention a number you write.
:::

:::two-handed code name="the test implication"
A property test states that a check holds for every input that meets a condition: `valid x ==> safe x`. Conditions pile up. `valid x ==> small x ==> safe x` should mean "if valid, then if small, then safe", which says the same as `valid x && small x ==> safe x`. That needs `infixr`. The operator must also sit below `&&` and `||`, so that a condition built from them stays whole: level 25, the level of `→`. In `ImpliesAssoc`, the left-associative declaration made `decide` refute the same text. A test author who picks the wrong letter gets tests that check something else, and the text of the test does not show it.
:::

:::deeper What a notation is made of
{{lesson 43-01}} promised that a notation is syntax plus a macro. `demos/NotationAsSyntax.lean` builds the congruence from those two halves without the word `notation`: a `syntax` line gives the shape, at level 50 with each side at 51, and a `macro_rules` line gives its meaning, `ModEq n a b` ({{lesson 43-03}} teaches both commands):

```lean
syntax:50 term:51 " ≡ " term:51 " [MOD " term "]" : term

macro_rules
  | `($a ≡ $b [MOD $n]) => `(ModEq $n $a $b)

/-- info: ModEq 12 17 5 : Prop -/
#guard_msgs in
#check 17 ≡ 5 [MOD 12]
```

With notation printing on, Lean shows `ModEq 12 17 5`: the term `ModNotation` builds, not written back as a congruence, because a bare `syntax` plus `macro_rules` makes no printer rule. `ModNotation`'s `#check` printed `17 ≡ 5 [MOD 12]` back: a `notation` command makes a third part as well, a rule for the printer. And because a notation is syntax with a rule, a later `macro_rules` can match its shape. In `demos/NotationThenRules.lean`, after the notation and a theorem `seventeen_five`, one more rule sends the same shape to the equation:

```lean
macro_rules
  | `($a ≡ $b [MOD $n]) => `($a % $n = $b % $n)

/-- info: 17 % 12 = 5 % 12 : Prop -/
#guard_msgs in
#check 17 ≡ 5 [MOD 12]
```

The same text now means the equation. `#check seventeen_five`, stated before the rule, still prints `NotationThenRules.seventeen_five : 17 ≡ 5 [MOD 12]`: the rule changes how later text is read, not what was stored. {{lesson 43-05}} uses exactly this on `∣`.
:::

### What the printer shows

Lean prints a stored term back in your notation when it can recognise it. Two files declare the congruence, and each proves `seventeen_five : 17 ≡ 5 [MOD 12]` by `rfl`. `demos/ModNotation.lean` puts the definition `ModEq` behind the notation; `demos/NotationIsAMacro.lean` writes the equation itself after `=>`. Their pinned `#check seventeen_five`:

| File | Right-hand side of the notation | `#check seventeen_five` prints |
|---|---|---|
| `ModNotation.lean` | `ModEq n a b` | `ModNotation.seventeen_five : 17 ≡ 5 [MOD 12]` |
| `NotationIsAMacro.lean` | `a % n = b % n` | `NotationIsAMacro.seventeen_five : 17 % 12 = 5 % 12` |

The notation whose right-hand side is a named definition applied to its slots printed back; the one whose right-hand side is an equation did not. The reason is a rule in Lean's source ([`Lean/Elab/Notation.lean`, `mkUnexpander`, at v4.36.0](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Elab/Notation.lean#L106-L124)): a `notation` gets a printer rule only when its right-hand side is a named constant applied to arguments, with each slot used at most once. `ModEq n a b` is such a term. `a % n = b % n` is not: its head is `=`, itself a notation rather than a named constant, and it uses the slot `n` twice. Give a notation a definition behind it: the display keeps your words, and `unfold ModEq` has something to unfold.

The printer can also hide what you most need. `demos/GroupingStates.lean` states a chain under each declaration and unfolds `implies` first. The two theorems have different right-hand sides: `chain_right` states the curry law, and `chain_left` states the left grouping's own value, because the curry law is false there. Before the step, their left-hand chains print alike:

:::state 43-macros/demos/GroupingStates@r1 both

:::state 43-macros/demos/GroupingStates@l1 both

The printer writes a chain without parentheses whenever the operator's own associativity produces it, so `a ==> b ==> c` looks the same under both declarations. After `unfold implies`, the grouping shows. In the right-associative section the inner parentheses hold the part that came from `b ==> c`; in the left-associative one, a `!` stands in front of the part that came from `a ==> b`.

### Two meanings for one symbol

Declare a symbol twice with different meanings, and use it where both meanings fit: Lean refuses to choose. `demos/AmbiguousNotation.lean` makes `+++` mean addition and multiplication at once:

```lean
infixl:65 " +++ " => Nat.add
infixl:65 " +++ " => Nat.mul

/--
error: Ambiguous term
  2 +++ 3
Possible interpretations:
  2 +++ 3 : Nat
  ⏎
  2 +++ 3 : Nat
-/
#guard_msgs in
#eval 2 +++ 3
```

The two interpretations print identically, because the printer shows the notation, not the function behind it.

### Reading the error of the second commitment

:::read-the-error 43-macros/demos/PrecedenceTooHigh
- Lean underlines line {{fact 43-macros/demos/PrecedenceTooHigh first_error_line}} from the start of `10 + 7 ≡ 5 [MOD 12]`: the parser built a tree for the whole statement, and the elaborator could not give it a meaning.
- "failed to synthesize instance of type class `HAdd Nat Prop Prop`": Lean looked for a way to add (`HAdd`) a `Nat` and a `Prop` and found none. The `Prop` is the statement `7 ≡ 5 [MOD 12]`.
- The cause is the `notation:max` line, which let the congruence grab `7` alone. The second error prints the expected type as `10 + 7 ≡ 5 [MOD 12]`: printed with the same wrong level, the text reads back the same wrong way, so it looks right.
- The fix: declare the notation at level 50.
:::

:::paper
The curry law for Boolean implication. For all Booleans a, b and c, "a implies (b implies c)" equals "(a and b) implies c", where "x implies y" is false only when x is true and y is false. If a is false, the left side is true, since a false condition makes an implication true; and "a and b" is false, so the right side is true as well. If a is true, "true implies y" equals y, so the left side is "b implies c"; and "true and b" equals b, so the right side is also "b implies c". The two sides agree in both cases. The grouping is part of the claim: with a, b and c all false, "(a implies b) implies c" is false, while "(a and b) implies c" is true.
:::

:::not-proved
`decide` checked the curry law by trying every combination of three Booleans. The result is about `implies` on `Bool`; it says nothing about another library's `==>`. QuickCheck's, for one, [discards a test case whose condition is false](https://github.com/nick8325/quickcheck/blob/2.15.0.1/src/Test/QuickCheck/Property.hs#L824-L831) rather than passing it. This lesson's exercises test your notation on the statements their hidden checks contain; a level that reads those the same way passes, whatever it does to statements nobody wrote. Axioms of the two theorems in `demos/GroupingStates.lean`: {{fact 43-macros/demos/GroupingStates axioms}}.
:::

:::from-code
Haskell has the same three commands. The Haskell 2010 Report ([§4.4.2](https://www.haskell.org/onlinereport/haskell2010/haskellch4.html#x10-820004.4.2)) declares fixity with `infixl`, `infixr` and `infix` at levels 0 to 9: `+` is `infixl 6`, `++` is `infixr 5`, and `==` is `infix 4`, so it does not chain either. QuickCheck [declares `infixr 0 ==>`](https://github.com/nick8325/quickcheck/blob/2.15.0.1/src/Test/QuickCheck/Property.hs#L44): right-associative at the lowest level, the same two choices the test implication makes here. C++ lets you overload an operator but [not change its precedence or grouping](https://en.cppreference.com/w/cpp/language/operators). Lean's levels are open numbers, so a new operator can slot between two old ones, as the probe's 64 and 66 do.
:::

:::from-math
Papers rely on the reader knowing that the congruence in "a + n ≡ a (mod n)" binds loosest, and that "a = b = c" is two equations. Lean has no reader to rely on. The convention becomes a number in the declaration, and "a = b = c" has to be written as the two equations it abbreviates. Mathlib writes `[MOD n]` in brackets where papers write "(mod n)".
:::

## IN YOUR EDITOR

Open `chapters/43-macros/demos/GroupingStates.lean` and put the cursor at the end of line {{fact 43-macros/demos/GroupingStates#l1 line}}, the `unfold implies` of `chain_left`. The Infoview shows:

:::state 43-macros/demos/GroupingStates@l1 after

Put the cursor at the start of that line instead, and the Infoview shows the goal before the step, with no sign of how the chain grouped. Then put the cursor on `#check a ==> b && c ==> d` in each section and compare the two terms. To check the demo on its own, run `./prove check chapters/43-macros/demos/GroupingStates.lean`. You should see:

:::expected 43-macros/demos/GroupingStates

Check this lesson's exercises from the repository root:

```sh
./prove check 43-02
```

## PRACTICE

In each exercise you declare an operator or a notation, and the course's hidden checks use it in statements whose truth depends on its level and grouping: they play the teammates who will write with your notation. Write it without `local`: the hidden checks come after the end of your file's namespace. The locked statements you prove name the function (`monus n n`, `implies a b`, `ModEq n a b`), and the statement lock compares them, outside your file, with the course's text. A macro or notation you write runs while Lean reads the file, during your check too.

**Warm-up** (`43-02-ex1`): truncated subtraction, `monus`, gets an operator `-.` (read "monus") that groups to the left at the level of `-`. Prove that a number minus itself is 0.

**Core, code** (`43-02-ex2`): the test implication. Choose the grouping and the level of `==>` so that chains and conditions built with `&&` and `||` read as property tests mean them, then prove the curry law about `implies`.

**Core, math** (`43-02-ex2m`): the congruence. Choose the level of `a ≡ b [MOD n]` so that it reads as a paper reads it, then prove that adding the modulus, or multiplying by it, leaves the remainder unchanged.

Do either Core variant; both count.

**Read the proof state** (`43-02-st`, off the clock): in `demos/GroupingStates.lean`, read the outputs and the goals after `unfold implies`, answer four questions about which grouping Lean built, then prove that two groupings of one chain give different values.

:::exercises

## EXPLAIN IT

Open `chapters/43-macros/NOTES.md` (run `./prove notes 43` first if it does not exist yet) and answer the three prompts under 43-02, about the Core exercise you did (`43-02-ex2` or `43-02-ex2m`).

Compare your answers with "43-02 check your explanation" in `chapters/43-macros/HINTS.md`.

## CARDS

```card
id: 43-02-a
q: How does `a ==> b ==> c` group under `infixl` and under `infixr`, and does it matter?
a: `infixl`: `(a ==> b) ==> c`; `infixr`: `a ==> (b ==> c)`. They are different statements: the curry law, `a ==> b ==> c` equals `a && b ==> c`, holds only for the second (`demos/ImpliesAssoc.lean`).
```

```card
id: 43-02-b
q: Declaring the congruence notation at level `max`, Lean reports "failed to synthesize instance of type class `HAdd Nat Prop Prop`" for `10 + 7 ≡ 5 [MOD 12]` (`demos/PrecedenceTooHigh.lean`). An assistant summarises: "Lean cannot add natural numbers here; switch to Int." Is the summary accurate?
a: No. Lean read `10 + (7 ≡ 5 [MOD 12])`, a number plus a statement, because the notation's level was `max`. The fix is the level (50), not the number type.
```
