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

If you already read hexadecimal, know what a byte and byte order are, and know what a SAT solver answers, make the two predictions; if both are right at 90 %, go on to {{lesson 23-01}}.

A **numeral** is a number written out in the text of a program, such as `42`. A numeral that starts with `0b` is written in binary, base two: its digits are only 0 and 1. Lean reads it this way, as most programming languages do.

```commit
id: a
kind: number
prompt: What number is the binary numeral `0b1011`?
answer: {{fact 23-bits/examples/BinaryByHand#bin eval}}
band: exact | Right: the rightmost digit is worth 1, the next 2, then 4, then 8, and the digits that are 1 add up to 8 + 2 + 1.
band: close | Close, but conversions are exact: every digit of a numeral has one fixed value. Add the place values of the digits that are 1.
band: =3 | That is how many digits are 1. Each 1 is worth the place it sits in, and the places are worth 1, 2, 4 and 8 from the right, so the three 1s are not worth 1 each. | misc=binary-digits-counted
band: =4 | That is how many digits the numeral has. A numeral's value is not its length: each digit is worth its place, 1, 2, 4 or 8 from the right, and you add the places that hold a 1. | misc=binary-digits-counted
band: low | Too low. Each position has its own value, and the values double from right to left: 1, 2, 4, 8. Add the values of the positions that hold a 1. | misc=binary-digits-counted
band: high | Too high. The prefix `0b` says the digits are binary, so `1011` is not one thousand and eleven: each position is worth twice the one to its right, not ten times. | misc=binary-read-as-decimal
band: other | If you said 13, you gave the leftmost digit the value 1 and read `1101`; in binary, as in decimal, the rightmost digit is worth 1. | misc=bits-read-backwards
```

A **register** is a storage place of fixed size inside a processor: it holds a fixed number of bits and no more. A field of fixed size in a file or a network message behaves the same way.

```commit
id: b
kind: choice
prompt: An 8-bit register holds 200. The program adds 100, and the register keeps 8 bits. What does it hold now?
choice: z | 300: the register grows a ninth bit to hold the sum. | misc=register-widens
choice: y | 255: the register stops at the largest value it holds. | misc=wrap-saturates
choice: x | 44: the register keeps the lowest eight bits of the sum. | correct
feedback: x | Right. The true sum needs a ninth bit, the register has eight, and the ninth bit is dropped. What is left is the remainder of the sum divided by 256.
feedback: y | Stopping at the top is a real operation, called saturation, but code must ask for it by name. Plain addition on a register does not check whether the sum fits; it keeps the low eight bits and drops the rest.
feedback: z | The width is fixed when the register is built, or when the program declares the field. The ninth bit of the sum has nowhere to go, so it is lost.
```

## LAB

:::lab truth-table model=23-bits/sat-from-zero caption="What you're looking at: truth tables of clauses over p, q and r, computed in your browser; each verdict is re-checked in Lean by decide on Booleans."
The lab belongs to the second half of REASON, but you can try its first two formulas now. The symbols are the ones from chapter 05: `∨` is read "or", `∧` "and", `¬` "not", `→` "implies". Each row gives `p`, `q` and `r` a value, true or false. The first formula is four "or"s joined by "and" (the last "or" has one item, `¬r`): predict before you look, is any row true? The second drops `¬r`: find every true row and say what they share. Leave the last three formulas for later: REASON comes back to them once it has named the rule they check.
:::

## REASON

### Bits and place value

An answer of 1011 reads the digits as decimal, 13 reads them from the wrong end, and 3 or 4 counts digits instead of adding their values. Start with decimal. In 305, each position is worth ten times the one to its right: 3 ⋅ 100 + 0 ⋅ 10 + 5 ⋅ 1.

A **bit** is one binary digit, 0 or 1: one switch, off or on. In a **binary** numeral each position is worth *twice* the one to its right, so the values from the right are 1, 2, 4, 8, 16, and so on.

:::reveal a
`0b1011` is {{fact 23-bits/examples/BinaryByHand#bin eval}}: from the right, 1 one, 1 two, 0 fours and 1 eight. The same digits in the other order, `0b1101`, are {{fact 23-bits/examples/BinaryByHand#binReversed eval}}: order matters, as in decimal.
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
Long binary numerals are hard to read, so programmers write **hexadecimal**, base sixteen, with the prefix `0x`. Its digits are 0 to 9, then `a` to `f` (or `A` to `F`) for ten to fifteen. Each position is worth sixteen times the one to its right:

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

The true sum of 200 and 100 is {{fact 23-bits/examples/BinaryByHand#trueSum eval}}, which needs nine bits. When the true result does not fit the width, the operation **overflows**. A register adds column by column, as figure I162 does, and the carry out of the top bit has nowhere to go: it is dropped.

:::figure I162 caption="What you're looking at: a byte's eight bits with their values; 200 + 100 added in binary, the carry out of the top bit dropped, leaving 44; and one 32-bit value stored in big-endian and in little-endian order." misread="fixed-width numbers are small integers"

:::reveal b
"44: the register keeps the lowest eight bits of the sum." Dropping the ninth bit, worth 256, leaves the remainder of the true sum divided by 256:

```lean src=chapters/23-bits/demos/ByteArithmetic.lean
/-- info: 44 -/
#guard_msgs in
#eval (200 + 100) % 256
```

Lean computes this on `Nat`; {{lesson 23-01}} meets a type that drops the bit by itself.
:::

**Modulo**, written `%` and read "mod", gives the remainder after division: 300 divided by 256 is {{fact 23-bits/examples/BinaryByHand#quot300 eval}}, with {{fact 23-bits/examples/BinaryByHand#rem300 eval}} left over, so `300 % 256` is {{fact 23-bits/examples/BinaryByHand#rem300 eval}}. This is **wrap**: a fixed-width result is the true result modulo `2 ^ w`, its low w bits. Like a clock, it passes the top and starts again from zero.

Below zero it wraps to the top: on eight bits, `3 - 5` lands as far below 256 as 5 is above 3. `Nat` subtraction stops at zero (`3 - 5` gives {{fact 23-bits/examples/BinaryByHand#natSub eval}}), so add 256 first, which does not change a remainder modulo 256:

```lean src=chapters/23-bits/demos/ByteArithmetic.lean
/-- info: 254 -/
#guard_msgs in
#eval (3 + 256 - 5) % 256
```

Compare the recall card: `Nat` subtraction **truncates** at 0, and `Int` gives −2. A machine could also **saturate**, stopping at the largest value (the 255 of commit b), or stop with an **error**; code gets those only when it asks. Plain processor arithmetic wraps: a fixed-width number is an integer modulo `2 ^ w`. At 64 bits this is the chapter's hook: a price plus a fee wrapped to a small number, and the balance check approved it.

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

Byte order does not change the number, only where its bytes sit (figure I162, last panel). Reading them in the wrong order does. The bytes 187, 1 read little-endian are 187 + 1 ⋅ 256, {{fact 23-bits/examples/BinaryByHand#rightOrder eval}}; read big-endian, 187 ⋅ 256 + 1, {{fact 23-bits/examples/BinaryByHand#wrongOrder eval}}. A parser that reads a length field in the wrong order gets a wrong length; the exercises convert both ways.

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

Three variables give `2 ^ 3` rows, {{fact 23-bits/examples/BinaryByHand#rows3 eval}}; each extra variable doubles that. A claim about two 64-bit numbers becomes a formula about bits, by a translation called **bit-blasting** ({{lesson 23-03}}): one variable for each of the 128 input bits, and one for every wire inside the circuit, such as each carry. The wire variables add rows too, but for each choice of the 128 input bits at most one setting of the wires satisfies the circuit's clauses, so the choices that matter are the `2 ^ 128` input values, {{fact 23-bits/examples/BinaryByHand#rows128 eval}}. A **SAT solver** searches instead, and learns from each dead end. It often finishes quickly on formulas from real programs, though no known method is fast on every formula.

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

Figure I2301 contains no rows: a certificate never lists assignments. A **checker**, a program whose only job is to check certificates, confirms each step alone: both parents come earlier, and the new clause is what remains of them. The check needs no search and no trust in the solver.

:::paper
Suppose an assignment satisfies all four clauses. It makes `p ∨ q` and `¬p ∨ r` true, so it makes `q ∨ r` true. With `¬q ∨ r`, it makes `r` true. With `¬r`, it makes the empty clause true, which no assignment does. So no assignment satisfies the four clauses: they are unsatisfiable.
:::

Finding is hard; checking is cheap.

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

Open `chapters/23-bits/examples/BinaryByHand.lean` and put the cursor at the end of line {{fact 23-bits/examples/BinaryByHand#bin line}}, the `#eval 0b1011` line. The Infoview shows the value, the one commit a asked for. Work out each later line on paper before you move the cursor to it: six plus seven in binary, the hex place values, the wrapped sum and its remainder, port 443 read both ways, and the number of rows of a truth table over 128 bits. A few lines in between (the four bytes of `0x0A0B0C0D`, a PNG file's first bytes) belong to "More from the lesson" in `CONCEPTS.md`.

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
