---
id: 23-01
title: Fixed width
minutes: 40
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: ["0x…", "^", UInt8, UInt64, BitVec, "x#w", UInt8.toNat, UInt64.toNat, BitVec.toNat, UInt8.size, UInt64.size, UInt64.toNat_add, UInt64.toNat_sub_of_le, UInt64.le_iff_toNat_le, UInt64.lt_iff_toNat_lt, UInt64.toNat_lt, UInt64.toNat_div, UInt8.toNat_add, UInt64.ofNat, UInt64.toNat_mul, UInt64.toNat_mod, UInt64.toNat_ofNat, UInt64.toNat_inj, UInt64.toNat.inj]
requires: []
lens: both
lab: proof-theater
lab_model: 23-bits/examples/ToNatBridge
figures: [I81, I2302]
recall: [21-03-a, 01-02-a, 07-05-a]
skills: [adversarial-inputs, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what a value of `Fin n` is and how its numerals wrap ({{lesson 21-03}}), why `Nat` subtraction and `Int` subtraction differ ({{lesson 01-02}}), and what {{tactic omega}} does with a term it does not understand ({{lesson 07-05}}). All three return today. The numbers in this lesson wrap like `Fin`, subtract differently from both `Nat` and `Int`, and look to `omega` like terms it cannot read.

## COMMIT

A *bit* is a 0 or a 1, and a *byte* is a row of eight bits. Eight bits can be set in `2 ^ 8` ways (`^` is read "to the power"), so a byte holds the numbers 0 to 255 and nothing larger. Lean's type for such a number is `UInt8`, read "U-int eight": an unsigned 8-bit integer, the `u8` of Rust or the `uint8_t` of C. A fixed-width number that a processor handles as one unit, such as a `UInt64`, is called a **word**.

Recall `decide` from {{lesson 10-02}}: on a closed claim, one with no unknowns, it computes the answer and either proves the claim or reports that it is false.

```commit
id: a
kind: choice
prompt: The goal is `(255 : UInt8) + 1 > 255`, and the proof is `decide`. What happens?
choice: x | `decide` proves it: one more than 255 is 256. | misc=M59
choice: z | Lean stops with an overflow error before `decide` runs. | misc=wrap-raises-error
choice: w | Lean rejects the sum because 256 does not fit in 8 bits. | misc=numeral-checked
choice: y | `decide` reports that the proposition is false. | correct
feedback: x | That is the answer for `Nat`, which has no largest number. A `UInt8` has room for 0 to 255 only, so the sum cannot be 256; the question is what it is instead.
feedback: y | Right. The sum is computed at type `UInt8`, where one more than 255 is 0, and 0 is not greater than 255. The lab shows the values.
feedback: z | Lean has no run-time overflow check on `UInt8` and no compile-time one either: the arithmetic is defined for every input, so there is nothing to stop. The result is some `UInt8` value; `decide` then judges the claim about it.
feedback: w | Lean accepts the sum and the numerals as written. Every operation on `UInt8` returns a `UInt8`, so the sum never has to "fit": the operation picks a value that does.
```

The second question uses `Nat` subtraction from {{lesson 01-02}}, where `(3 : Nat) - 5` stops at {{fact 23-bits/examples/WrapOrTruncate#nat eval}}.

```commit
id: b
kind: number
prompt: What does `#eval (3 : UInt8) - 5` print? (Compare `(3 : Nat) - 5` from {{lesson 01-02}}.)
answer: {{fact 23-bits/examples/WrapOrTruncate#u8 eval}}
band: exact | Right. Counting down from 3: 2, 1, 0, and then the count continues from the top of the range, 255 first.
band: close | Close. Count exactly: five down from 3, where the value below 0 is 255.
band: =0 | That is `Nat`'s rule: its subtraction stops at zero. `UInt8` does not stop at zero; it continues from the top of its range. | misc=wrap-is-truncate
band: =2 | That is 5 − 3: the subtraction taken the other way round. `3 - 5` asks for five steps down from 3, and below 0 a `UInt8` continues from 255. | misc=subtraction-reversed
band: =-2 | That is `Int`'s answer, the school answer. A `UInt8` is unsigned: it has no negative values, so the result must be one of 0 to 255. | misc=wrap-is-truncate
band: low | Too low. `UInt8` subtraction neither stops at zero, as `Nat` does, nor goes negative, as `Int` does; below 0 it continues from 255. | misc=wrap-is-truncate
band: high | Too high for a `UInt8`, whose largest value is 255. You may have used a wider width: `UInt64` wraps at the top of a far larger range. | misc=M59
band: other | Recount from 3: 2, 1, 0, and the value after 0 is 255, the top of the range. Two more values down from 0 is two below `2 ^ 8`.
```

## LAB

Both commits are settled by Lean itself: `decide` and `#eval` compute the values when Lean reads the file.

:::reveal a
`decide` reports that the proposition is false. At type `UInt8`, `255 + 1` is 0, and 0 is not greater than 255. The message prints the numbers without their type, so it reads as if Lean got `Nat` arithmetic wrong; the type is in the statement, not in the message.
:::

:::expected 23-bits/demos/WrapRefutes

The demo `UInt8Clock.lean` shows the values behind it. Above each `#guard_msgs` line is the output Lean printed, locked in:

```lean src=chapters/23-bits/demos/UInt8Clock.lean
/-- info: 0 -/
#guard_msgs in
#eval (255 : UInt8) + 1

/-- info: 44 -/
#guard_msgs in
#eval (200 : UInt8) + 100

/-- info: 44 -/
#guard_msgs in
#eval (300 : UInt8)
```

Each line runs silently. Even the numeral 300, which no `UInt8` can hold, is accepted, and it lands where the sum 200 + 100 does.

:::misconception M59 src=chapters/23-bits/demos/WhatUInt64Is.lean
A `UInt8` or a `UInt64` is not a `Nat` with a size label: in Lean's logic a `UInt64` is a number below `2 ^ 64` together with a proof of that bound, wrapped twice (REASON prints the definitions). Its operations are defined modulo `2 ^ 64` so that the machine instructions a compiled program runs are meant to agree with them, and that agreement is part of what you trust in the compiler ({{lesson 23-05}}).
:::

:::reveal b
`(3 : UInt8) - 5` prints {{fact 23-bits/examples/WrapOrTruncate#u8 eval}}. Counting down past 0 continues at 255, the top of the range, and the next value down is one less. `Nat` gives {{fact 23-bits/examples/WrapOrTruncate#nat eval}} and `Int` gives {{fact 23-bits/examples/WrapOrTruncate#int eval}}: three types, three answers for the same text `3 - 5`.
:::

If wrapping is the rule, how do you prove anything about a sum of two `UInt64` amounts? The lab steps through one proof. It uses `x.toNat`, read "x as a natural number": the number a word holds, as a `Nat`. The proof rewrites with a library fact named `UInt64.toNat_add`, about `.toNat` of a sum.

:::lab proof-theater model=23-bits/examples/ToNatBridge caption="What you're looking at: toNat_add_of_lt proved one tactic at a time, with Lean's own goals after each step. Step with Next and Previous, or the arrow keys."
Before you press Next, write down what you expect the goal to be after the rewrite. Given commit a, what must a true fact about `.toNat` of a sum contain? Then step once and compare. Which hypothesis does `omega` need for the last step?
:::

## REASON

### Three subtractions

If you answered 0 in commit b, you used the rule of `Nat`. Here is the same subtraction at four types, from `examples/WrapOrTruncate.lean`:

| Type | `3 - 5` evaluates to | What happens below zero |
|---|---|---|
| `Nat` | {{fact 23-bits/examples/WrapOrTruncate#nat eval}} | stops at zero: truncates |
| `Int` | {{fact 23-bits/examples/WrapOrTruncate#int eval}} | goes negative |
| `UInt8` | {{fact 23-bits/examples/WrapOrTruncate#u8 eval}} | wraps to the top of its range |
| `UInt64` | {{fact 23-bits/examples/WrapOrTruncate#u64 eval}} | wraps to the top of its range |

Three words name what you see. A type's *width* is the number of bits it stores; `UInt8` and `UInt64` are *fixed-width*: their width never changes, whatever value they hold. *Truncate* is the `Nat` rule from {{lesson 01-02}}: subtraction that would go below zero stops at zero. *Wrap* is the fixed-width rule: the result is the true result modulo `2 ^ w`, for width `w`. In bits, keep the low `w` bits and drop the rest.

:::familiar code
*Overflow* is the event: the true result does not fit the width. Wrapping is what `UInt8` and `UInt64` do about it, silently and every time. Unsigned arithmetic in C does the same. A result that overflows is not a crash; it is a different number that the code goes on using, and that is how bugs like the chapter's payment check happen.
:::

:::familiar math
Modulo means "the remainder after division". `-2` modulo 256 is 254, because `-2 = -1 · 256 + 254` and the remainder must lie between 0 and 255.
:::

Checkpoint CP3-S will ask you, for a line of code, "wrap or truncate?". The type decides.

### What a `UInt64` is

`UInt64`, read "U-int sixty-four", is an unsigned 64-bit integer: Rust's `u64`, C's `uint64_t`. Ask Lean what it is:

```lean src=chapters/23-bits/demos/WhatUInt64Is.lean
/--
info: structure UInt64 : Type
number of parameters: 0
fields:
  UInt64.toBitVec : BitVec 64
constructor:
  UInt64.ofBitVec (toBitVec : BitVec 64) : UInt64
-/
#guard_msgs in
#print UInt64

/--
info: structure BitVec (w : Nat) : Type
number of parameters: 1
fields:
  BitVec.toFin : Fin (2 ^ w)
constructor:
  BitVec.ofFin {w : Nat} (toFin : Fin (2 ^ w)) : BitVec w
-/
#guard_msgs in
#print BitVec
```

A `UInt64` has one field, a `BitVec 64`. `BitVec w`, read "bit vector of width `w`", has one field, a `Fin (2 ^ w)`: a natural number below `2 ^ w` with its proof, the type of {{lesson 21-03}}. So under two wrappers, a `UInt64` is a number below `2 ^ 64`. Arithmetic on `BitVec w` wraps modulo `2 ^ w`, as arithmetic on `Fin n` wraps modulo `n`.

A bit-vector numeral names its width. `5#8` is read "five as an 8-bit vector"; the `#` is typed as is. Lean prints bit vectors in hexadecimal, base sixteen, with their width. If hex is new to you: `0xFF`, read "hex F F", is a hexadecimal numeral, digits 0 to 9 and then A to F for ten to fifteen, so `0xFF` is 15 ⋅ 16 + 15; one hex digit is four bits, and two are a byte. You can write long numerals with underscores for reading, as in `0xFFFF_FFFF_FFFF_FFFF`, the largest `UInt64`; Lean ignores them.

```lean src=chapters/23-bits/demos/WhatUInt64Is.lean
/-- info: 0x05#8 -/
#guard_msgs in
#eval 5#8

/-- info: 0x00#8 -/
#guard_msgs in
#eval 255#8 + 1#8

/-- info: 255 -/
#guard_msgs in
#eval (255#8).toNat
```

`.toNat` reads the number back as a `Nat`, and each type has its own. Each word type also names its count of values, `size` (`demos/FixedWidthCards.lean`):

```lean src=chapters/23-bits/demos/FixedWidthCards.lean
/-- info: UInt64.toNat (n : UInt64) : Nat -/
#guard_msgs in
#check UInt64.toNat

/-- info: UInt8.toNat (n : UInt8) : Nat -/
#guard_msgs in
#check UInt8.toNat

/-- info: BitVec.toNat {w : Nat} (x : BitVec w) : Nat -/
#guard_msgs in
#check BitVec.toNat

/-- info: UInt64.size : Nat -/
#guard_msgs in
#check UInt64.size

/-- info: 18446744073709551616 -/
#guard_msgs in
#eval UInt64.size

/-- info: UInt8.size : Nat -/
#guard_msgs in
#check UInt8.size
```

`UInt64.size` is `2 ^ 64`, one more than the largest `UInt64`; `UInt8.size` is `2 ^ 8`.

:::figure I81 caption="What you're looking at: 200 + 100 at two types. On the UInt8 clock the sum passes 255, comes back through 0 and lands on 44; on the Nat line it keeps going to 300." misread="fixed-width arithmetic is ℕ arithmetic"

:::two-handed math name="the integers modulo 256"
`UInt8` arithmetic is clock arithmetic: a clock with 256 hours, 0 to 255, where adding moves the hand forward and passing 255 starts again at 0. Mathematicians write this clock ℤ/256ℤ, read "the integers modulo 256": the integers, with two of them counted as the same whenever they differ by a multiple of 256. Each hour is then a whole class of integers, and its **representative** is the one member between 0 and 255. `UInt8.toNat` returns that representative, and the library says what it does to a sum:

```lean src=chapters/23-bits/demos/FixedWidthCards.lean
/-- info: UInt8.toNat_add (a b : UInt8) : (a + b).toNat = (a.toNat + b.toNat) % 2 ^ 8 -/
#guard_msgs in
#check UInt8.toNat_add
```

Add the representatives in ℕ, then reduce modulo `2 ^ 8`. `UInt64` is the same clock with `2 ^ 64` hours.
:::

:::two-handed code name="a sequence number that wraps"
A network protocol numbers its packets with a counter of fixed width. When the counter reaches the top, the next packet gets number 0 and counting goes on; TCP's 32-bit sequence numbers wrap this way. An 8-bit counter at 255 moves on to `(255 : UInt8) + 1`, which `UInt8Clock.lean` shows is 0. Code that compares two sequence numbers must expect the wrap, because the newer packet can carry the smaller number.
:::

### Crossing to `Nat`: `.toNat` and its lemmas

Arithmetic modulo `2 ^ 64` is a poor place for `omega`, which knows `Nat` and `Int`. The way through is to state the claim about the `.toNat` of each word and move every operation across with a library lemma, one `#check` card each (`demos/ToNatCards.lean`):

```lean src=chapters/23-bits/demos/ToNatCards.lean
/-- info: UInt64.toNat_add (a b : UInt64) : (a + b).toNat = (a.toNat + b.toNat) % 2 ^ 64 -/
#guard_msgs in
#check UInt64.toNat_add

/-- info: UInt64.toNat_sub_of_le (a b : UInt64) : b ≤ a → (a - b).toNat = a.toNat - b.toNat -/
#guard_msgs in
#check UInt64.toNat_sub_of_le

/-- info: UInt64.le_iff_toNat_le {a b : UInt64} : a ≤ b ↔ a.toNat ≤ b.toNat -/
#guard_msgs in
#check UInt64.le_iff_toNat_le

/-- info: UInt64.toNat_lt (n : UInt64) : n.toNat < 2 ^ 64 -/
#guard_msgs in
#check UInt64.toNat_lt

/-- info: UInt64.toNat_div (a b : UInt64) : (a / b).toNat = a.toNat / b.toNat -/
#guard_msgs in
#check UInt64.toNat_div
```

Read them one at a time. **Addition** crosses with `% 2 ^ 64`: the wrap, written as arithmetic. **Subtraction** crosses only with a hypothesis, `b ≤ a`; then it is plain `Nat` subtraction. **Comparison** crosses with no condition, in both directions, since `↔` is read "if and only if"; its companion for `<` is in `demos/FixedWidthCards.lean`:

```lean src=chapters/23-bits/demos/FixedWidthCards.lean
/-- info: UInt64.lt_iff_toNat_lt {a b : UInt64} : a < b ↔ a.toNat < b.toNat -/
#guard_msgs in
#check UInt64.lt_iff_toNat_lt
```

**Every value** is below `2 ^ 64`; `omega` does not use that bound unless you hand it `UInt64.toNat_lt`. **Division** crosses with nothing extra.

Why does addition need a correction but comparison none? Addition and multiplication are clock operations: they are defined modulo `2 ^ 64`. Comparison and division are not: they read the number a word holds, between 0 and `2 ^ 64 - 1`, and act on that number. The two kinds do not mix the way they do in `Nat`. In `Nat`, adding the same number to both sides keeps `≤` true. On words, `0 ≤ 0xFFFF_FFFF_FFFF_FFFF` is {{fact 23-bits/examples/RingAndOrder#zeroLeMax eval}}, but add 1 to both sides and the comparison is {{fact 23-bits/examples/RingAndOrder#shiftedLe eval}}, because the right side wraps to {{fact 23-bits/examples/RingAndOrder#maxPlusOne eval}} (`examples/RingAndOrder.lean`). That is the chapter's hook in one line: `cost + fee ≤ bal` compares a sum that may have wrapped.

:::from-math
The ring operations live in ℤ/2⁶⁴ℤ, while `≤`, `/` and `%` act on the representatives in [0, 2⁶⁴). The order on representatives is not compatible with the ring structure: on representatives, 0 ≤ 2⁶⁴ − 1, yet the representative of 0 + 1 is 1 and that of (2⁶⁴ − 1) + 1 is 0, and 1 > 0. So a statement that mixes sums with comparisons has no meaning in ℤ/2⁶⁴ℤ alone; the `.toNat` lemmas say exactly how it translates to ℕ. <!-- lint-allow: number reason=names of rings and a counterexample in mathematics, backed by examples/RingAndOrder.lean in the trunk paragraph -->
:::

:::fold Write something before opening: why does subtraction need `b ≤ a`, but division needs no hypothesis?
When `b ≤ a`, the true difference is between 0 and `a`, so it fits and nothing wraps. When `b > a`, the `UInt64` result wraps to `2 ^ 64 - (b - a)`, which is near `2 ^ 64` when the gap is small, while `Nat` subtraction truncates to 0: the two sides differ, so no lemma can equate them without the hypothesis. A quotient is never larger than the number divided, so it always fits, and the two divisions agree for every input, even a zero divisor: `(7 : UInt64) / 0` is {{fact 23-bits/examples/RingAndOrder#divZeroWord eval}} and `(7 : Nat) / 0` is {{fact 23-bits/examples/RingAndOrder#divZeroNat eval}}. In both types, Lean defines division by zero as 0.
:::

:::figure I2302 caption="What you're looking at: two routes from two words to one natural number. Adding the words, then reading the sum, agrees with adding the numbers only after % 2 ^ 64; the dashed edge marks the gap, with one instance." misread="`.toNat` of a sum is the sum of the `.toNat`s"

The dashed shortcut fails at the top of the range. The largest `UInt64` plus 2, read back, is {{fact 23-bits/examples/ToNatBridge#wrapped eval}}; the two numbers added in `Nat` give {{fact 23-bits/examples/ToNatBridge#unwrapped eval}} (`examples/ToNatBridge.lean`). The shortcut holds exactly when the sum stays below `2 ^ 64`, and that is the theorem the lab stepped through:

```lean src=chapters/23-bits/examples/ToNatBridge.lean
theorem toNat_add_of_lt (a b : UInt64) (h : a.toNat + b.toNat < 2 ^ 64) :
    (a + b).toNat = a.toNat + b.toNat := by
  rw [UInt64.toNat_add] -- @at s1
  omega -- @at s2
```

The rewrite replaces `(a + b).toNat` by the right side of `UInt64.toNat_add`:

:::state 23-bits/examples/ToNatBridge@s1 both

Every term in the new goal is a `Nat`. `omega` reads `a.toNat` and `b.toNat` as atoms, unknown numbers ({{lesson 07-05}}). It handles `%` by a numeral, and `2 ^ 64` is a numeral to it. With `h`, the sum is below the modulus, so the remainder is the sum itself, and the goal closes.

### `omega` cannot read a `UInt64` comparison

Now the move the other way: a hypothesis about words, a goal about numbers. `demos/OmegaBlindToUInt.lean` asks `omega` to prove `a.toNat ≤ b.toNat` from `h : a ≤ b`, where `a` and `b` are `UInt64` words. The goal is linear arithmetic on natural numbers, `omega`'s territory ({{lesson 10-02}}). It fails:

:::read-the-error 23-bits/demos/OmegaBlindToUInt
- Lean underlines `omega` on line {{fact 23-bits/demos/OmegaBlindToUInt first_error_line}}, the only tactic of the proof: the proof failed, not the statement.
- "a possible counterexample may satisfy the constraints": `omega` collected every fact it could read and found values that satisfy all of them while breaking the goal. After `where` it names its atoms: `c` is `↑a.toNat` and `d` is `↑b.toNat`, cast to `Int` (`↑`, read "cast", {{lesson 21-03}}).
- The constraint `c - d ≥ 1` says `a.toNat > b.toNat`: a counterexample to the goal. Nothing in the list comes from `h`. That is the real cause: `h : a ≤ b` compares two `UInt64` words, a kind of fact `omega` does not read, so it dropped `h` without a word.
- The fix moves `h` to `Nat` first: `rw [UInt64.le_iff_toNat_le] at h` turns it into `a.toNat ≤ b.toNat`, which `omega` reads. That is this lesson's Warm-up.
:::

:::lean src=chapters/23-bits/demos/OmegaBlindToUInt.lean
`omega` reads facts about `Nat` and `Int`, including `x.toNat` as an atom; it ignores a hypothesis that compares `UInt64` words. Cross every hypothesis to `Nat` with the `.toNat` lemmas before you call it.
:::

:::fold Write something before opening: `UInt64.le_iff_toNat_le` has no hypothesis. Could `exact h` close the goal `a.toNat ≤ b.toNat` directly?
It can. On `UInt64`, `a ≤ b` is defined to mean `a.toNat ≤ b.toNat`, so `exact h` compiles: Lean unfolds the definition to compare the two (`demos/ExactH.lean`, which depends on {{fact 23-bits/demos/ExactH axioms}}). `omega` still drops `h`, because it reads a hypothesis by its written form, not after unfolding definitions. The Warm-up asks for the named lemma anyway: `rw [UInt64.le_iff_toNat_le] at h` puts the crossing in the proof where a reader sees it, and the same move works for the facts where unfolding does not help, such as a sum.
:::

The same holds for every word fact: `omega` cannot see a `UInt64` sum, a difference or a comparison until a lemma has turned it into a statement about `.toNat`. So a proof by the `.toNat` route has one shape: cross every fact to `Nat` first, then call `omega`. {{lesson 23-04}} uses this route to prove a repaired payments check.

:::paper
Let x and y be natural numbers with x + y < 2^64. Divide x + y by 2^64: x + y = 0 · 2^64 + (x + y), and 0 ≤ x + y < 2^64. The quotient and the remainder of a division are unique, so the remainder of x + y modulo 2^64 is x + y itself. Applied to x = a.toNat and y = b.toNat, the wrapped sum, read back, equals the true sum.
:::

:::not-proved
`toNat_add_of_lt` is about Lean's `UInt64`. It says nothing about a sum in code written in another language, unless that language's arithmetic is also modulo `2 ^ 64` on unsigned words, and nothing about a signed type, whose top bit counts as a large negative value, so that a wrapped sum of two large positives reads as negative. Its hypothesis is the caller's to establish: in the chapter's payment check, nobody established it, and the sum wrapped. Axioms of the worked file: {{fact 23-bits/examples/ToNatBridge axioms}}.
:::

:::from-code
The same wrap goes by many names. C defines unsigned arithmetic modulo `2 ^ N`, while signed overflow in C is undefined. Rust's `u64` addition panics on overflow in a debug build and wraps in a release build, unless you choose `wrapping_add`, `checked_add` or `saturating_add`. Java's `long` wraps. Lean's `UInt64` behaves like Rust's `wrapping_add` in every build: there is no checked mode to turn on.
:::

:::from-math
`UInt64` with `+` and `*` is the ring ℤ/2⁶⁴ℤ, and `.toNat` picks the representative in [0, 2⁶⁴). That map is not additive into ℕ; `UInt64.toNat_add` is the exact correction. Because 8 divides 2⁶⁴, the reduction ℤ/2⁶⁴ℤ → ℤ/8ℤ is a ring map, so residues modulo 8 survive the wrap: that is the math Core exercise. Modulo 9 they do not. `0x8000_0000_0000_0000` is `2 ^ 63` ({{fact 23-bits/examples/RingAndOrder#twoPow63 eval}}), and the word sum `2 ^ 63 + 2 ^ 63` is {{fact 23-bits/examples/RingAndOrder#halfPlusHalf eval}}, while the true sum `2 ^ 64` leaves {{fact 23-bits/examples/RingAndOrder#trueMod9 eval}} modulo 9. {{lesson 23-02}} meets the same effect for cubes.
:::

## IN YOUR EDITOR

Open `chapters/23-bits/examples/ToNatBridge.lean` and put the cursor at the end of the `rw [UInt64.toNat_add]` line, line {{fact 23-bits/examples/ToNatBridge#s1 line}}. The Infoview shows:

:::state 23-bits/examples/ToNatBridge@s1 after

Move the cursor one line up and compare: the `% 2 ^ 64` is not there yet. Hover over the `+` inside `(a + b).toNat` in that earlier goal: it is addition of `UInt64` words. After the rewrite, every `+` adds natural numbers. Then check this lesson's exercises from the repository root:

```sh
./prove check 23-01
```

To check the worked file on its own, run `./prove check chapters/23-bits/examples/ToNatBridge.lean`. You should see:

:::expected 23-bits/examples/ToNatBridge

## PRACTICE

**Warm-up** (`23-01-ex1`): the comparison `omega` could not read in REASON. Move it to `Nat` with the bridge lemma and close the goal.

**Core, code** (`23-01-ex2`): a wallet withdraws an amount from a balance. Prove that the new balance plus the withdrawal is the old balance when the withdrawal fits, and find a balance and a withdrawal for which it fails when it does not.

**Core, math** (`23-01-ex2m`): prove that the remainder modulo 8 of a `UInt64` sum is the remainder of the true sum.

Do either Core variant; both count.

**Read the proof state** (`23-01-st`, off the clock): a log writer's bounds check, moved to `Nat` in two rewrites. Read which rewrite does what to the hypothesis, then finish the proof.

:::exercises

## EXPLAIN IT

Open `chapters/23-bits/NOTES.md` (run `./prove notes 23` first if it does not exist yet) and answer the three prompts under 23-01, about the Core exercise you did (`23-01-ex2` or `23-01-ex2m`).

Compare your answers with "23-01 check your explanation" in `chapters/23-bits/HINTS.md`.

## CARDS

```card
id: 23-01-a
q: Why does `(a + b).toNat` need `% 2 ^ 64` for `UInt64` words `a` and `b`?
a: `UInt64` addition wraps: it keeps the true sum modulo `2 ^ 64`. `UInt64.toNat_add` says `(a + b).toNat = (a.toNat + b.toNat) % 2 ^ 64`; it equals `a.toNat + b.toNat` only when that sum stays below `2 ^ 64`.
```

```card
id: 23-01-b
q: `omega` fails on the goal `a.toNat ≤ b.toNat` with `h : a ≤ b` about `UInt64` words. What is the fix?
a: Rewrite `h` first, `rw [UInt64.le_iff_toNat_le] at h`. `omega` reads `.toNat` atoms, but it ignores a comparison of `UInt64` words.
```
