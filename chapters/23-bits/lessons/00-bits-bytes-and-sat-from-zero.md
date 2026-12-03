---
id: 23-00
title: Bits, bytes and SAT from zero
minutes: 41
track: core
branch: software
lane: first-time
for_paths: []
experimental: false
explain: program
introduces: []
constructs: ["0b…", "0x…", "^", "Nat.toDigits"]
requires: []
lens: math
lab: truth-table
lab_model: 23-bits/sat-from-zero
figures: [I162, I2301]
recall: [01-02-a, 01-02-b, 10-02-b]
skills: [adversarial-inputs, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back, and each returns in this lesson in a new form. From {{lesson 01-02}}: `Nat` subtraction stops at zero, and `Int` goes below it; today a third behaviour joins them, the one a computer's hardware has. Also from {{lesson 01-02}}: `/` on `Nat` rounds down, and `%` gives the remainder; today those two split a number into bytes. From {{lesson 10-02}}: `decide` answers a question by computing a yes or no; today you meet a tool that answers a yes-or-no question about switches far too large to compute row by row.

This lesson proves nothing, and it adds no new Lean beyond a few new ways to write numbers. It teaches the words chapter 23 is built on: bits, bytes, what happens when a number does not fit, byte order, and what a SAT solver answers.

## COMMIT

If you already read hexadecimal, know what byte order is, and know what a SAT solver's "unsatisfiable" establishes, make the two predictions; if both are right at 90 %, go on to {{lesson 23-01}}, which starts fixed-width arithmetic from the beginning.

A **byte** is eight binary digits, a number from 0 to 255. A numeral that starts with `0x` is written in **hexadecimal**, base sixteen: its digits are 0 to 9, then `A` to `F` for ten to fifteen, and each position is worth sixteen times the one to its right. A number too large for one byte takes several, and **little-endian** order stores the least significant byte first; the byte after it counts 256 times its value, as the next decimal digit counts ten times.

```commit
id: a
kind: number
prompt: A file stores a length as two bytes, `0xBB` then `0x01`, in little-endian order. What number is the length?
answer: {{fact 23-bits/examples/BinaryByHand#leHexBytes eval}}
band: exact | Right: `0xBB` is 11 ⋅ 16 + 11, 187, and as the first byte it counts once; `0x01` comes second and counts 256 times. 187 + 256.
band: close | Close, but byte arithmetic is exact. `0xBB` is 11 ⋅ 16 + 11; the first byte counts its value once, the second 256 times.
band: =188 | That adds the two bytes at face value, 187 + 1. A byte's place counts, as a digit's does: in little-endian order the second byte is worth 256 times its value. | misc=place-value-ignored
band: =47873 | That is 187 ⋅ 256 + 1: you read the first byte as the most significant, which is big-endian order. Little-endian stores the least significant byte first, so `0xBB` counts once and `0x01` counts 256 times. | misc=little-endian-read-big
band: low | Too low. Work it in two steps: `0xBB` is 11 ⋅ 16 + 11, since the left hex digit counts sixteen times; then the second byte counts 256 times its value. | misc=place-value-ignored
band: high | Too high. If you read the first byte as the high one, that is big-endian order; little-endian stores the least significant byte first, so `0x01`, the second, is the one worth 256 times its value. | misc=little-endian-read-big
band: other | If you added the hex digits, B + B, each hex position counts sixteen times the one to its right, so `0xBB` is 11 ⋅ 16 + 11; then the second byte counts 256 times its value. | misc=place-value-ignored
```

A **SAT solver** is a program that takes a formula built from yes-or-no switches with "and", "or" and "not", and looks for a setting of the switches that makes the formula true. When no setting does, it answers **unsatisfiable**, and it can attach a **certificate**: a record of its reasoning that a separate small program, a **checker**, verifies step by step.

```commit
id: b
kind: choice
prompt: A formula has 128 switches. The solver answers "unsatisfiable" within a second and attaches a certificate, and the checker accepts it. What do you now know?
choice: w | The solver tried all `2 ^ 128` settings of the switches, and each one made the formula false. | misc=solver-tried-every-row
choice: y | No setting of the switches makes the formula true, and you know it without trusting the solver. | correct
choice: z | The solver found a problem: some setting of the switches makes the formula fail. | misc=unsat-means-bug
choice: x | The certificate lists every setting of the switches, each with the part of the formula it makes false. | misc=certificate-lists-assignments
feedback: y | Right. "Unsatisfiable" says no setting works, and the checker, not the solver, is what makes you believe it: it checks each step of the certificate on its own.
feedback: w | `2 ^ 128` settings are far too many to try one at a time, in a second or in a lifetime. A solver searches instead, rules out whole families of settings at once, and records why; the certificate is that record, not a list of tries.
feedback: z | A setting that makes the formula true is the other answer, "satisfiable", and the solver then hands you that setting. "Unsatisfiable" says the search came back empty: no such setting exists. A tool that hunts bugs asks for an input that breaks a claim, so for it "unsatisfiable" means no bug.
feedback: x | A list of every setting would be `2 ^ 128` lines long, and nobody could check it. The certificate lists derived facts instead, each following from earlier ones and ending in one that no setting can make true; the checker checks each step on its own.
```

## LAB

:::lab truth-table model=23-bits/sat-from-zero caption="What you're looking at: truth tables of clauses over p, q and r, computed in your browser; each verdict is re-checked in Lean by decide on Booleans."
The lab belongs to the second half of REASON, but you can try its first two formulas now. The symbols are the ones from chapter 05: `∨` is read "or", `∧` "and", `¬` "not", `→` "implies". Each row gives `p`, `q` and `r` a value, true or false. The first formula is four "or"s joined by "and" (the last "or" has one item, `¬r`): predict before you look, is any row true? The second drops `¬r`: find every true row and say what they share. Leave the last three formulas for later: REASON comes back to them once it has named the rule they check.
:::

## REASON

### Bits and place value

A **numeral** is a number written in a program's text, such as `42`. Start with decimal: in 305, each position is worth ten times the one to its right, 3 ⋅ 100 + 0 ⋅ 10 + 5 ⋅ 1. A **bit** is one binary digit, 0 or 1: one switch, off or on. A numeral that starts with `0b` is **binary**, in Lean as in most programming languages: each position is worth *twice* the one to its right, so the values from the right are 1, 2, 4, 8, 16, and so on.

:::fold Write something before opening: what number is the binary numeral `0b1011`?
{{fact 23-bits/examples/BinaryByHand#bin eval}}: from the right, 1 one, 1 two, 0 fours and 1 eight. One thousand and eleven reads the digits as decimal, 13 reads them from the wrong end, and 3 or 4 counts digits instead of adding their values. The same digits in the other order, `0b1101`, are {{fact 23-bits/examples/BinaryByHand#binReversed eval}}: order matters, as in decimal.
:::

Lean writes a number in a base with `Nat.toDigits`. Its `#check` card (`demos/ToDigitsCard.lean`):

```lean src=chapters/23-bits/demos/ToDigitsCard.lean
/-- info: Nat.toDigits (base n : Nat) : List Char -/
#guard_msgs in
#check Nat.toDigits
```

It returns the digits of a number in a base, as characters, **most significant** (worth the most, leftmost) first; the **least significant** digit is the rightmost, worth 1. So `Nat.toDigits 2 11` is {{fact 23-bits/examples/BinaryByHand#digits eval}}. In a demo, the comment above a `#check` or `#eval` line is Lean's answer, locked by `#guard_msgs`: a changed answer fails the build. The symbol `^` is read "to the power": `2 ^ 3` is 2 ⋅ 2 ⋅ 2.

Binary numbers add column by column from the right, as decimal ones do. A column total of 2 writes 0 and **carries** 1 into the next column; a total of 3 writes 1 and carries 1. Six plus seven, `0b0110 + 0b0111`, right to left: 0 + 1, write 1; 1 + 1, write 0, carry 1; 1 + 1 + 1, write 1, carry 1; 0 + 0 + 1, write 1. The digits written are {{fact 23-bits/examples/BinaryByHand#thirteenBits eval}}, and Lean's sum is {{fact 23-bits/examples/BinaryByHand#sixPlusSeven eval}}. Figure I162's middle panel adds two bytes this way, with the carries in their own row.

:::familiar code
Long binary numerals are hard to read, so programmers write **hexadecimal** (prefix `0x`), base sixteen, with `a` to `f` (or `A` to `F`) as the digits ten to fifteen:

| Hex numeral `0x01BB` | `0` | `1` | `B` | `B` |
|---|---|---|---|---|
| Place value | `16 ^ 3` | `16 ^ 2` | `16` | `1` |
| Digit value | 0 | 1 | 11 | 11 |

So `0xBB` is `11 * 16 + 11`, {{fact 23-bits/examples/BinaryByHand#hexBBByHand eval}}, and Lean agrees: {{fact 23-bits/examples/BinaryByHand#hexBB eval}}. `0x01BB` is `1 * 256 + 11 * 16 + 11`, {{fact 23-bits/examples/BinaryByHand#hex443ByHand eval}} (Lean: {{fact 23-bits/examples/BinaryByHand#hex443 eval}}). Sixteen is `2 ^ 4`, so one hex digit stands for four bits, and each pair of hex digits for one byte: that is why raw memory, file contents and network packets are written in hex. `0xFF`, read "hex F F", is 15 ⋅ 16 + 15:

```lean src=chapters/23-bits/demos/ByteArithmetic.lean
/-- info: 255 -/
#guard_msgs in
#eval 0xFF
```
:::

:::from-math
Every natural number is a sum of distinct powers of 2 in exactly one way: 10 is 8 + 2, so 10 is `0b1010`, as 305 is 3 ⋅ 100 + 5. Dividing by 2 again and again gives the digits from the right, as remainders; since the last digit of any expansion must be that remainder, the expansion is unique.

```lean src=chapters/23-bits/demos/ByteArithmetic.lean
/-- info: ['1', '0', '1', '0'] -/
#guard_msgs in
#eval Nat.toDigits 2 10
```
:::

What does Lean do with a digit that binary lacks? Here is `#eval 0b102`:

:::read-the-error 23-bits/demos/BinaryDigitTwo
- **Where:** line {{fact 23-bits/demos/BinaryDigitTwo first_error_line}}, at the `2`, not at the start of the numeral.
- **What it means:** a binary numeral ends at the first character that is not 0 or 1. Lean runs `#eval 0b10` (the Infoview shows {{fact 23-bits/examples/BinaryByHand#binTwoDigits eval}}), then expects a new command and finds the token (one unit of text) `2`.
- **The real cause:** a decimal digit in a binary numeral. Lean split the numeral and evaluated something you did not write.
- **The fix:** keep binary numerals to 0 and 1.
:::

### A byte, and what fixed width does

A **byte** is eight bits: `2 ^ 8` patterns, {{fact 23-bits/examples/BinaryByHand#byteValues eval}}, so a byte holds 0 to 255. The **width** of a storage place is its number of bits, **fixed** when it never changes; width w holds `2 ^ w` values, 0 to `2 ^ w - 1`. A fixed-width number that a processor handles as one unit, such as 64 bits, is called a **word**. The **low bits** of a number are its least significant ones.

:::fold Write something before opening: a **register** is a fixed-size storage place inside a processor. An 8-bit register holds 200, the program adds 100, and the register keeps 8 bits. What does it hold now: 300, 255, or something else?
44. The true sum needs a ninth bit, the register has eight, and the ninth bit is dropped; the next paragraphs show why that leaves 44. The register does not grow a ninth bit: its width is fixed when it is built, or when the program declares the field. Nor does it stop at 255: stopping at the top is a real operation, called saturation, but code must ask for it by name.
:::

The true sum of 200 and 100 is {{fact 23-bits/examples/BinaryByHand#trueSum eval}}, which needs nine bits. When the true result does not fit the width, the operation **overflows**. A register adds column by column, as figure I162 does, and the carry out of the top bit has nowhere to go: it is dropped.

:::figure I162 caption="What you're looking at: a byte's eight bits with their values; 200 + 100 added in binary, the carry out of the top bit dropped, leaving 44; and one 32-bit value stored in big-endian and in little-endian order." misread="fixed-width numbers are small integers"

Dropping the ninth bit, worth 256, leaves the remainder of the true sum divided by 256:

```lean src=chapters/23-bits/demos/ByteArithmetic.lean
/-- info: 44 -/
#guard_msgs in
#eval (200 + 100) % 256
```

Lean computes this on `Nat`; {{lesson 23-01}} meets a type that drops the bit by itself.

**Modulo**, written `%` and read "mod", gives the remainder after division: 300 divided by 256 is {{fact 23-bits/examples/BinaryByHand#quot300 eval}}, with {{fact 23-bits/examples/BinaryByHand#rem300 eval}} left over, so `300 % 256` is {{fact 23-bits/examples/BinaryByHand#rem300 eval}}. This is **wrap**: a fixed-width result is the true result modulo `2 ^ w`, its low w bits. Like a clock, it passes the top and starts again from zero.

Below zero it wraps to the top: on eight bits, `3 - 5` lands as far below 256 as 5 is above 3. `Nat` subtraction stops at zero (`3 - 5` gives {{fact 23-bits/examples/BinaryByHand#natSub eval}}), so add 256 first, which does not change a remainder modulo 256:

```lean src=chapters/23-bits/demos/ByteArithmetic.lean
/-- info: 254 -/
#guard_msgs in
#eval (3 + 256 - 5) % 256
```

Compare the recall card: `Nat` subtraction **truncates** at 0, and `Int` gives −2. A machine could also **saturate**, stopping at 255 on eight bits, or stop with an **error**; code gets those only when it asks. Plain processor arithmetic wraps. At 64 bits this is the chapter's hook: a price plus a fee wrapped to a small number, and the balance check approved it.

:::from-code
Go's `uint8` arithmetic wraps; C keeps the low eight bits when it stores a result in a `uint8_t`; Rust's `u8` stops the program on overflow in debug builds and wraps in release builds, unless the code calls `wrapping_add`, `saturating_add` or `checked_add`. The same expression can mean two numbers, depending on whether you read it with a fixed width or as mathematics.
:::

### Byte order

A number wider than a byte occupies several bytes, each at its own **address** in memory. **Big-endian** puts the most significant byte first: this is **network order**, used in TCP/IP headers. **Little-endian** puts the least significant byte first: x86 and, as usually configured, ARM processors use it in memory, as do many file formats.

:::familiar code
The secure web port, 443, is `0x01BB`. In network order its bytes are 1, 187; in an x86 program's memory, 187, 1. Dividing by 256 drops the low byte, as dividing by 10 drops a decimal digit, and `% 256` keeps it:

```lean src=chapters/23-bits/demos/ByteArithmetic.lean
/-- info: [1, 187] -/
#guard_msgs in
#eval [443 / 256, 443 % 256]

/-- info: [187, 1] -/
#guard_msgs in
#eval [443 % 256, 443 / 256]
```
:::

Four bytes work the same way, with one more division for each byte further from the end.

Byte order does not change the number, only where its bytes sit (figure I162, last panel). Reading them in the wrong order does: a parser that reads a length field in the wrong order gets a wrong length; the exercises convert both ways.

:::reveal a
`0xBB` is 11 ⋅ 16 + 11, {{fact 23-bits/examples/BinaryByHand#hexBBByHand eval}}, and `0x01` is 1: port 443's bytes in little-endian order. Read in that order, 187 + 1 ⋅ 256, they give {{fact 23-bits/examples/BinaryByHand#leHexBytes eval}}; read big-endian, 187 ⋅ 256 + 1, they give {{fact 23-bits/examples/BinaryByHand#wrongOrder eval}}.
:::

### SAT: a question about switches

A **Boolean variable** is one switch: true or false. A **clause** is an "or" of variables, each possibly negated, such as `¬p ∨ r`. A formula in **CNF** (conjunctive normal form) is an "and" of clauses. An **assignment** gives each variable a value, and **satisfies** the formula if it makes it true. The **SAT problem** asks whether a formula has a satisfying assignment: is it **satisfiable** or **unsatisfiable**?

The lab's first formula, in Lean on `Bool` (`||` is "or", `&&` "and", `!` "not"), is a function of the three switches (`examples/TruthTableRows.lean`):

```lean src=chapters/23-bits/examples/TruthTableRows.lean
def clauses (p q r : Bool) : Bool := (p || q) && (!p || r) && (!q || r) && !r
```

The second formula drops the last clause, `¬r`:

```lean src=chapters/23-bits/examples/TruthTableRows.lean
def threeClauses (p q r : Bool) : Bool := (p || q) && (!p || r) && (!q || r)
```

Here are both, evaluated by Lean on all eight assignments. Write false as 0 and true as 1, and the rows count from 0 to 7 in binary: row 5 is `101`, so `p` and `r` are true and `q` is false.

| Row | `p` | `q` | `r` | `clauses` | `threeClauses` |
|---|---|---|---|---|---|
| 0 | false | false | false | {{fact 23-bits/examples/TruthTableRows#c0 eval}} | {{fact 23-bits/examples/TruthTableRows#t0 eval}} |
| 1 | false | false | true | {{fact 23-bits/examples/TruthTableRows#c1 eval}} | {{fact 23-bits/examples/TruthTableRows#t1 eval}} |
| 2 | false | true | false | {{fact 23-bits/examples/TruthTableRows#c2 eval}} | {{fact 23-bits/examples/TruthTableRows#t2 eval}} |
| 3 | false | true | true | {{fact 23-bits/examples/TruthTableRows#c3 eval}} | {{fact 23-bits/examples/TruthTableRows#t3 eval}} |
| 4 | true | false | false | {{fact 23-bits/examples/TruthTableRows#c4 eval}} | {{fact 23-bits/examples/TruthTableRows#t4 eval}} |
| 5 | true | false | true | {{fact 23-bits/examples/TruthTableRows#c5 eval}} | {{fact 23-bits/examples/TruthTableRows#t5 eval}} |
| 6 | true | true | false | {{fact 23-bits/examples/TruthTableRows#c6 eval}} | {{fact 23-bits/examples/TruthTableRows#t6 eval}} |
| 7 | true | true | true | {{fact 23-bits/examples/TruthTableRows#c7 eval}} | {{fact 23-bits/examples/TruthTableRows#t7 eval}} |

Every row of `clauses` is false: unsatisfiable. Each `true` in the last column is a satisfying assignment of `threeClauses`, and every one has `r` true.

Three variables give `2 ^ 3` rows, {{fact 23-bits/examples/BinaryByHand#rows3 eval}}; each extra variable doubles that. A claim about two 64-bit numbers becomes a formula about bits, by a translation called **bit-blasting** ({{lesson 23-03}}). Each operation, such as `+`, becomes a **circuit**: a fixed arrangement of "and", "or" and "not" on bits, like the column-by-column addition above; each intermediate bit it produces, such as a carry, is a **wire**. The formula has one variable per input bit, 128 in all, and one per wire. The wires add rows too, but each choice of the input bits leaves at most one setting of the wires that satisfies the circuits' clauses, so the choices that matter are the `2 ^ 128` input values, {{fact 23-bits/examples/BinaryByHand#rows128 eval}}. A **SAT solver** searches instead, and learns from each dead end. It often finishes quickly on formulas from real programs, though no known method is fast on every formula.

:::fold Write something before opening: a tool wants to show that a claim about bits holds for every input. Which SAT question should it ask?
Whether the *negation* of the claim is satisfiable: "is there an input on which the claim is false?" A satisfying assignment is an input that breaks the claim, a **counterexample**. "Unsatisfiable" means no such input exists, so the claim holds for every input: the solver has ruled a bug out, not found one. {{lesson 23-02}} uses this to find inputs that break code.
:::

:::deeper
How a solver searches without listing rows: it sets one variable at a time and follows the consequences. When every variable of a clause but one is false, the last one is forced. When a clause comes out false, the solver works out which earlier choices caused it, adds a new clause that rules out that combination, and backs up. Each added clause is implied by the formula: every assignment that satisfies the formula satisfies it too. That is why a solver can report its added clauses, in order, as the certificate of the next section; {{lesson 23-03}} names the format real solvers use for it, LRAT.
:::

### A certificate of "no solution"

A "yes" is quick to check: evaluate the formula at the assignment. Why believe a "no", when nobody looked at every row?

Because a solver can return a **certificate**: new clauses, each derived from earlier ones, ending in the **empty clause**, an "or" of nothing, which no assignment makes true. The simplest system has one rule, **resolution**: from two clauses where one contains a variable and the other its negation, such as `p ∨ q` and `¬p ∨ r`, derive the rest, `q ∨ r`. Every row that makes both true makes `q ∨ r` true: if `p` is true, `¬p` is false, so `r` holds; if `p` is false, `q` holds. The lab's last three formulas check the three steps of figure I2301 this way: each is true in every row. So resolution never loses a satisfying assignment.

:::figure I2301 caption="What you're looking at: the four clauses resolved step by step: q ∨ r from the first two, then r, then the empty clause from r and ¬r, which no assignment satisfies." misread="a certificate lists every assignment and shows that each one fails"

Figure I2301 contains no rows: a certificate never lists assignments. A **checker** confirms each step alone: both parents come earlier, and the new clause is what remains of them. The check needs no search and no trust in the solver.

:::paper
Suppose an assignment satisfies all four clauses. It makes `p ∨ q` and `¬p ∨ r` true, so it makes `q ∨ r` true. With `¬q ∨ r`, it makes `r` true. With `¬r`, it makes the empty clause true, which no assignment does. So no assignment satisfies the four clauses: they are unsatisfiable.
:::

Finding is hard; checking is cheap.

:::reveal b
"No setting of the switches makes the formula true, and you know it without trusting the solver." A setting is an assignment. The solver did not try `2 ^ 128` of them, and its certificate lists none: like figure I2301, it is a chain of clauses ending in the empty one, each step checked on its own.
:::

:::from-math
Is 91 composite? Finding out takes a search: try 2, 3, 5, 7. Handed the factor 7, you check it with one multiplication, `7 * 13`, which is {{fact 23-bits/examples/BinaryByHand#factorCheck eval}}. The factor plays the part of a satisfying assignment: an object that makes a "there is one" answer checkable. A resolution refutation does the same for "there is none", a claim about every row. Complexity theory calls such "for every row" claims about formulas coNP, and resolution is a proof system for them, though some of them have no short refutation.
:::

:::from-code
A client sends a job to a service it does not trust, and accepts the result only when a small local check of the attached receipt passes, such as a hash it can recompute. A buggy or lying service then costs time, never correctness.
:::

Lean's standard library contains a certificate checker, written and proved correct in Lean. {{lesson 23-03}} shows how the tactic `bv_decide` uses it, and what the check itself trusts.

:::deeper
Real solvers write certificates in a format called LRAT, in which each derived clause lists the earlier clauses that justify it, so a checker never searches for a step's parents. Checkers for LRAT have themselves been verified in proof assistants (Cruz-Filipe, Heule, Hunt, Kaufmann and Schneider-Kamp, CADE 2017). SAT was the first problem shown NP-complete (Cook, 1971), and some unsatisfiable formulas, such as the pigeonhole formulas, need resolution certificates of exponential length (Haken, 1985): "the solver finished quickly" depends on the formula, never on a guarantee.
:::

## IN YOUR EDITOR

Open `chapters/23-bits/examples/BinaryByHand.lean` and put the cursor at the end of line {{fact 23-bits/examples/BinaryByHand#bin line}}, the `#eval 0b1011` line. The Infoview shows the value, the one the first fold of REASON asked for. Work out each later line on paper before you move the cursor to it: six plus seven in binary, the hex place values, the wrapped sum and its remainder, port 443 read both ways, commit a's two bytes, and the number of rows of a truth table over 128 bits. A few lines in between (the four bytes of `0x0A0B0C0D`, a PNG file's first bytes) belong to "More from the lesson" in `CONCEPTS.md`.

Check this lesson's exercises from the repository root:

```sh
./prove check 23-00
```

Before you write anything, it reports both items in starter state. For the example file, a passing check reports this:

:::expected 23-bits/examples/BinaryByHand

## PRACTICE

**Warm-up** (`23-00-ex1`, 5 minutes): split a 32-bit number into its four bytes in network order. You write a function body; hidden checks evaluate it on many numbers.

**Core** (`23-00-ex2`, 8 minutes): decode a little-endian length field from a list of bytes of any length.

This lesson has no read-the-proof-state item: there is no proof to read.

:::exercises

## EXPLAIN IT

Open `chapters/23-bits/NOTES.md` (run `./prove notes 23` first if it does not exist yet) and answer the three prompts under 23-00, about your `fromBytesLE` from the Core exercise:

1. What this code computes, in my own words.
2. On which inputs it might surprise me.
3. What a test of it can and cannot tell me.

Compare your answers with "23-00 check your explanation" in `chapters/23-bits/HINTS.md`.

## CARDS

```card
id: 23-00-a
q: What does an 8-bit register hold after 200 + 100, and why?
a: 44: it keeps the remainder modulo 256; the ninth bit is dropped.
```

```card
id: 23-00-b
q: A solver says a formula has no satisfying assignment and returns a certificate. What does checking it involve?
a: Replaying the derived clauses one at a time, each from earlier clauses (in the simplest system, two at a time by resolution), until the empty clause; no search, and no trust in the solver.
```
