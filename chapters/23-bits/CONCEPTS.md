<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 23 · Bits, overflow and `bv_decide`

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the counterexamples as Lean prints them, and the exercises. Each section gives the idea from first principles, the same idea seen by a programmer and by a mathematician, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

A `UInt64` holds a natural number below `2 ^ 64` (Lean defines it as a structure around `BitVec 64`, itself a structure around `Fin (2 ^ 64)`), and its arithmetic keeps only the remainder modulo `2 ^ 64`: it wraps. `Nat` subtraction truncates at zero instead, and `Int` goes below zero. A claim about fixed-width code can be checked at four levels, and each level covers something different and trusts something different.

| You ask | Tool | What it covers | What checks the answer |
|---|---|---|---|
| What does this input give? | `#eval`, `#guard` | the inputs you tried | Lean runs the code; nothing is proved, it is a test |
| Is it true for every input of a small width? | `decide`, `decide +kernel` | every input of that width (a few bits) | the kernel |
| Is it true for every input of a fixed width, such as 64 bits? | `bv_decide` | every input of the width in the statement | the kernel, plus a compiled run of a certificate checker that is proved sound in Lean, which the proof's axiom list records |
| Is it true as a statement about numbers? | `.toNat` lemmas, then `omega` or `grind` | every input, through the statement about `Nat` | the kernel |

Every row that proves something also rests on the axioms its `#print axioms` list shows; 23-05 compares those lists.

`native_decide` is not on the card on purpose: it trusts compiled code for the whole decision and is never allowed in graded work (23-05).

## 23-00 · Bits, bytes and SAT from zero

**The idea.** A bit is one binary digit, 0 or 1. A numeral is a number written in a program's text. In a binary numeral (prefix `0b`) each position is worth twice the one to its right, so `0b1011` is 8 + 2 + 1; the most significant digit is the leftmost, worth the most, and the low bits are the rightmost. Hexadecimal, prefix `0x`, has sixteen digits, 0 to 9 and `a` to `f`; one hex digit is four bits, two are one byte. A word is a fixed-width number a processor handles as one unit.

A byte is eight bits, so it holds 0 to 255; a place of width w holds `2 ^ w` values. When a true result does not fit, it overflows, and fixed-width arithmetic wraps: it keeps the remainder modulo `2 ^ w`, its low w bits, because the carry out of the top bit has nowhere to go. That is a third behaviour beside `Nat`'s truncation at 0 and `Int`'s negatives.

![Figure I162: a byte's place values, 200 + 100 wrapping to 44, and one 32-bit value in both byte orders.](figures/I162-bits-bytes-wrap-and-byte-order.svg)

A number wider than a byte is stored as several bytes. Big-endian (network order) puts the most significant byte first; little-endian (x86 memory, many file formats) puts the least significant first. The order changes where the bytes sit, not the number.

A SAT problem asks whether a formula of yes-or-no variables has a satisfying assignment. In CNF the formula is an "and" of clauses, each an "or" of variables or their negations. Rows double with every variable, so a SAT solver searches instead of listing them. To show a claim holds for every input, a tool asks whether its negation is satisfiable: an assignment is a counterexample, and "unsatisfiable" means the claim holds. A "no" can come with a certificate: clauses derived from earlier ones, in the simplest system two at a time by resolution (from `x ∨ A` and `¬x ∨ B`, derive `A ∨ B`), ending in the empty clause. Each step is checked on its own, with no search and no trust in the solver.

![Figure I2301: four clauses resolved step by step to the empty clause.](figures/I2301-certificate-resolution-to-the-empty-clause.svg)

**For programmers.** Byte order is a contract between writer and reader, which is why Rust has `u32::from_be_bytes` beside `from_le_bytes` and C has `htonl`.

**For mathematicians.** A byte string is a base-256 expansion, and byte order is the order its digits are written in. Resolution is sound, so deriving the empty clause refutes the formula.

**A worked example.** A file header holds a 16-bit length as the bytes 44, 1. Little-endian, that is 44 + 1 ⋅ 256 = 300. A reader that assumes big-endian computes 44 ⋅ 256 + 1 = 11265 and reads far past the end of the record. No arithmetic went wrong: the reader used the wrong convention.

**Mistakes people make.**

- Reading `0b1011` as one thousand and eleven, or reading binary digits from the left.
- Expecting a full byte to stop at 255 (saturation) or to grow to fit the sum.
- Reading "unsatisfiable" as "a bug was found". Asked about the negation of a claim, it means no counterexample exists.
- Thinking a certificate lists every assignment. It is a chain of derived clauses; no step names a row.

**Where to read more.** Henry S. Warren, Jr., *Hacker's Delight* (2nd edition, 2012), chapter 2, on arithmetic with bits. Cruz-Filipe, Heule, Hunt, Kaufmann and Schneider-Kamp, "Efficient Certified RAT Verification" (CADE 2017), on the certificates SAT solvers write and verified checkers for them.

**More from the lesson.** *Four bytes.* `0x0A0B0C0D` shows its bytes in its hex digits, `0A`, `0B`, `0C`, `0D`. To get each byte as a number, divide away the bytes below it and keep the remainder modulo 256: `x / (256 * 256 * 256) % 256`, then `x / (256 * 256) % 256`, `x / 256 % 256` and `x % 256`, in big-endian order; little-endian is the same four bytes reversed. `examples/BinaryByHand.lean` (anchors `word`, `twoByteValues`, `threeByteValues`, `fourBytes`) evaluates each step. *A hex dump* shows a file's bytes as pairs of hex digits. The first line of any PNG image, as `hexdump -C` prints it:

```text
00000000  89 50 4e 47 0d 0a 1a 0a  00 00 00 0d 49 48 44 52  |.PNG........IHDR|
```

Read it in three columns: the **offset** (how many bytes from the start of the file this line begins, in hex), sixteen bytes, and between bars the same bytes as text, where a byte that codes a printable character shows as that character and any other byte as a dot. The codes come from **ASCII**, a standard table that numbers the English letters, digits and punctuation below 128; `'P'.toNat` is the code Lean stores for P (anchor `charP`), and Lean reads the first four pairs, `[0x89, 0x50, 0x4E, 0x47]`, as the list at anchor `pngMagic`: the last three spell P, N and G. An image reader checks these bytes first. *For mathematicians:* resolution is refutation-complete, so every unsatisfiable CNF formula has a resolution certificate ending in the empty clause; checking a certificate is proof checking in a system with one rule, the job Lean's kernel does for richer proofs.

## 23-01 · Fixed width

**The idea.** A type's width is the number of bits it stores. `UInt8` and `UInt64` are fixed-width: a `UInt8` holds 0 to `2 ^ 8 - 1`, a `UInt64` holds 0 to `2 ^ 64 - 1`, and nothing else. When the true result of `+`, `-` or `*` does not fit, it overflows, and these types wrap: they keep the true result modulo `2 ^ w`, with no error and no warning. `Nat` subtraction truncates at 0 instead, and `Int` goes negative, so the text `3 - 5` gives three answers at three types (`examples/WrapOrTruncate.lean`).

In Lean's logic a `UInt64` is a structure around `BitVec 64`, a bit vector of width 64, which is a structure around `Fin (2 ^ 64)`: a natural number below `2 ^ 64` with its proof. Bit-vector numerals name their width (`5#8`), and `x.toNat` reads any of these back as a `Nat`.

`omega` knows `Nat` and `Int`, not words. A proof about words therefore crosses to `Nat` first, one library lemma per operation (`demos/ToNatCards.lean`): `UInt64.toNat_add` adds `% 2 ^ 64`, `UInt64.toNat_sub_of_le` needs `b ≤ a`, `UInt64.le_iff_toNat_le` moves a comparison with no condition, `UInt64.toNat_lt` bounds every value. After every fact has crossed, `omega` finishes. This is the `.toNat` route; lesson 23-04 proves a repaired payment check by it.

![Figure I81: 200 + 100 on the UInt8 clock lands on 44; on the Nat line it is 300.](figures/I81-uint8-clock-beside-the-nat-line.svg)

![Figure I2302: the two routes agree only after % 2 ^ 64.](figures/I2302-the-tonat-square.svg)

**For programmers.** Lean's `UInt64` `+` behaves like Rust's `wrapping_add`, in every build. The `.toNat` lemmas translate a fact from your code's type to the type your solver reads.

**For mathematicians.** `UInt64` with `+` and `*` is the ring ℤ/2⁶⁴ℤ, and `.toNat` picks the representative in [0, 2⁶⁴). That map is injective but not additive: `(a + b).toNat = (a.toNat + b.toNat) % 2 ^ 64`. The order on words compares representatives, so it is not compatible with addition: with `a = 0` and `b` the largest word, `a ≤ b` holds and `a + 1 ≤ b + 1` fails.

**A worked example.** A rate limiter keeps a request count `n : UInt64` and adds a batch `k`. To claim the new count, read back, is `n.toNat + k.toNat`, you need the true sum below `2 ^ 64`: rewrite with `UInt64.toNat_add`, and `omega` removes the `% 2 ^ 64` using that bound (`toNat_add_of_lt` in `examples/ToNatBridge.lean`). Without the bound the claim is false at the top of the range: the largest `UInt64` plus 2 reads back as a tiny number, not the sum.

**Mistakes people make.**

- Treating `UInt8` as `Nat`, and expecting `decide` to prove `(255 : UInt8) + 1 > 255`. It reports the claim false, and the message prints the numbers without their type (`demos/WrapRefutes.lean`):

```text
error: Tactic `decide` proved that the proposition
  255 + 1 > 255
is false
```

- Reading `(a + b).toNat` as `a.toNat + b.toNat`. They agree only while the sum stays below `2 ^ 64`.
- Calling `omega` with a hypothesis `h : a ≤ b` about words. It drops `h` and reports a counterexample in which `a.toNat` exceeds `b.toNat` (`demos/OmegaBlindToUInt.lean`):

```text
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  d ≥ 0
  c ≥ 0
  c - d ≥ 1
where
 c := ↑a.toNat
 d := ↑b.toNat
```

  The fix is `rw [UInt64.le_iff_toNat_le] at h` first.

**Where to read more.** The Lean reference manual on [fixed-precision integers](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Fixed-Precision-Integers/) and [finite natural numbers](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Finite-Natural-Numbers/). Henry S. Warren, Jr., *Hacker's Delight* (2nd edition, 2012), chapter 2, on masks and other bit tricks.

## 23-02 · Find the overflow

**The idea.** A claim about fixed-width code can fail only at inputs nobody typed into a test. Three tools look for such inputs, and each reaches a different distance. `#eval` and `#guard` run the code on the inputs you choose: fast, any width, one input at a time. `decide` evaluates a closed claim over every input of a small width, such as `BitVec 4`, and answers `true` or `false` without naming the input that failed; each extra bit doubles the values of one number, and on a true claim about two bytes it already runs out of heartbeats (`demos/MidSafeDecideEight.lean`). `bv_decide` handles the real width, 64 bits: it negates the claim, turns it into a formula about individual bits (bit-blasting), and asks a SAT solver for an assignment that satisfies it. An assignment is a counterexample, and `bv_decide` prints it; "unsatisfiable" means no counterexample exists, and the claim is proved (how Lean checks that is lesson 23-03).

A counterexample is a message until you pin it as a theorem: `∃` the inputs, the check passes, the property fails, proved by naming the inputs and letting `decide` evaluate the closed claim. Any numeral works; hexadecimal shows the bits. A power such as `2 ^ 64 - 1` at type `UInt64` sends `decide` into the recursion limit (`demos/DecideOnPow.lean`).

**For programmers.** `#eval` is a unit test, `decide` at 4 bits is exhaustive testing of a tiny model, and `bv_decide` is a property check with no sampling. A counterexample it finds is a failing test you did not have to imagine; pin it as a regression test.

**For mathematicians.** A counterexample to `∀ x, P x` is a proof of `∃ x, ¬ P x`. At a fixed width every such claim is about a finite set, so it is decidable; what stops `decide` is cost, not logic.

![Figure I82: two words with top bits 1 added bit by bit; the carry is dropped and the halved sum lands below lo.](figures/I82-a-bv-decide-counterexample-laid-out.svg)

**A worked example.** The payments check `canAfford bal cost fee := cost + fee ≤ bal` approves a price of `2 ^ 64 - 1` with a fee of 2 for a balance of 100. Pinned: `∃ bal cost fee : UInt64, canAfford bal cost fee = true ∧ bal < cost`, proved by `⟨100, 0xFFFF_FFFF_FFFF_FFFF, 2, by decide⟩` (`examples/PinTheCounterexample.lean`). When someone repairs the check, the theorem stops building, which tells you to replace it with a proof of the repaired claim (lesson 23-04).

**Mistakes people make.**

- Expecting `decide` to say which input fails. On the 4-bit midpoint claim it prints only the verdict (`demos/MidNaiveDecideFour.lean`):

```text
error: Tactic `decide` proved that the proposition
  ∀ (lo hi : BitVec 4), lo ≤ hi → lo ≤ midNaive4 lo hi ∧ midNaive4 lo hi ≤ hi
is false
```

- Running `bv_decide` on a goal that still mentions your own function. It treats the function's value as an unknown, and its message says "potentially spurious" and lists the expression it abstracted (`demos/ForgotToUnfold.lean`). Unfold the definition and run it again.
- Writing a counterexample's value as a power in a `decide` proof (`demos/DecideOnPow.lean`):

```text
error: maximum recursion depth has been reached
```

- Reading the solver's assignment as the only bad input. It is one satisfying assignment, not the chapter's opening example, the triple (100, `0xFFFF_FFFF_FFFF_FFFF`, 2) (`demos/CanAffordCounterexample.lean`).

**Where to read more.** Joshua Bloch, "Extra, Extra – Read All About It: Nearly All Binary Searches and Mergesorts are Broken" (Google Research blog, 2006). The [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/), version 4.36.0, on `bv_decide`.

## 23-03 · How `bv_decide` is trusted

**The idea.** The bitwise operations `&&&`, `|||` and `^^^` combine two words bit by bit, with no carries: a mask keeps chosen bits, and flags pack yes-or-no facts one bit each, set with `|||` and tested with `&&&` (`examples/BitOps.lean`).

`bv_decide` proves a claim about fixed-width words without trying inputs. It **bit-blasts**: each input bit becomes one Boolean variable, each internal wire (a carry, a gate output) another, and each operation becomes the circuit a processor uses for it (a chain of full adders for `+`, a shift for `/ 2`, a comparator for `≤`). It takes the claim's negation, "some input breaks it", as a SAT problem and asks a SAT solver, CaDiCaL, which ships with Lean's toolchain. A satisfying assignment is a counterexample. "Unsatisfiable" means the claim holds for every input; the solver must back that answer with an LRAT **certificate**, a list of derived clauses ending in the empty clause. The solver is not trusted. A **checker**, the Lean function `verifyBVExpr`, redoes the bit-blasting and replays the certificate, and a library theorem proves that its `true` answer means no assignment works; the tactic connects that statement about data back to your claim by reflection. The checker runs as compiled code, and the proof records that run as one **native axiom**, made for that proof: the footprint is the standard three plus that axiom. When `bv_decide`'s preprocessing (rewriting, and computing with the numerals in the goal) closes the goal on its own, no solver runs and the footprint is the standard three.

**For programmers.** Treat the solver as an external service you do not trust: its answer comes with a receipt, and a small verified checker of your own accepts or rejects the receipt. The compiled run of that checker is the part you still trust, as with `native_decide`, but on one fixed, proved function.

**For mathematicians.** An LRAT certificate is a refutation in a proof system with very few rules: resolution-style steps, which preserve every satisfying assignment, and RAT steps, which preserve satisfiability. Checking it is routine, finding it is search. A counterexample certifies an existential claim; a refutation certifies a universal one, the coNP side.

![Figure I2304: a byte, a mask and the bits it keeps; permission flags set with or and tested with and.](figures/I2304-a-word-as-a-row-of-bits.svg)

![Figure I36: a claim bit-blasted to SAT; the solver outside the proof, the checker proved, its one compiled run (hatched) listed as an axiom.](figures/I36-bit-blasting-to-sat-with-a-checked-certificate.svg)

**A worked example** (`demos/BvDecideNoSat.lean`): a claim `bv_decide` closes by preprocessing alone, so its footprint is the standard three.

```lean
theorem add_swap (x y : UInt64) : x + y = y + x := by
  bv_decide

/-- info: 'BvDecideNoSat.add_swap' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms add_swap
```

**Mistakes people make.**

- Calling `bv_decide` on a goal that mentions your own definitions: the counterexample is "potentially spurious" (lesson 23-02; `unfold` first).
- Expecting `decide` to do the same job by trying every input; on pairs of bytes it already runs out of budget (`demos/MidSafeDecideEight.lean`):

```text
(deterministic) timeout at `whnf`, maximum number of heartbeats (<n>) has been reached
```

- Reading "`bv_decide` proved it" as "only the standard axioms". Read the footprint with `./prove axioms` (`demos/BvDecideFootprint.lean`).
- Reading the certificate as a list of the assignments tried. It names no assignment; it is a chain of derived clauses.

**Where to read more.** The Lean reference manual on [tactics](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/) (the `bv_decide` entry) and on [axioms](https://lean-lang.org/doc/reference/4.36.0/Axioms/); Cruz-Filipe, Heule, Hunt, Kaufmann and Schneider-Kamp, "Efficient Certified RAT Verification" (CADE 2017), on LRAT.

**More from the lesson.** *Three jobs for the bitwise operations* (`examples/BitOps.lean`, one anchor each). A **mask** keeps some bits and clears the rest: `x &&& 0x0F` keeps the low four bits, so `0xA7 &&& 0x0F` keeps the `7` (anchor `lowNibble`). **Flags**: `|||` sets one (anchor `grant`), `&&&` tests one (anchor `hasWrite`), and `^^^` flips one (anchor `toggle`). **Indices**: a **ring buffer** is a fixed array of slots that a program fills in a circle, writing entry `i` into slot `i % n` and overwriting the oldest entries when it comes round again, as a log of recent events does. When `n` is a power of two, `i &&& (n - 1)` picks the same slot faster: for 1024 slots, compare anchors `slotMask` and `slotMod`. Why it works: 1024 is `2 ^ 10`, and 1023 is ten 1 bits, so the mask keeps the low ten bits of `i` and clears every bit worth 1024 or more. The bits it clears add up to a multiple of 1024, so what is left is the remainder of `i` divided by 1024; the trick works for a power of two only. Checksums and hash functions mix bits with `^^^`.

## 23-04 · Safe midpoint, safe compare

**The idea.** A fixed-width repair avoids computing any value that can wrap, and its proof compares it with a statement about natural numbers. The payments check `cost + fee ≤ bal` wraps; the repair `cost ≤ bal && fee ≤ bal - cost` never adds. Its subtraction is honest only behind its guard: when `cost ≤ bal` fails, the `&&` is `false` whatever `bal - cost` is. The midpoint `(lo + hi) / 2` wraps; `lo + (hi - lo) / 2` does not, provided `lo ≤ hi`, a guard that lives in the statement and that the caller keeps.

The proof of `safeCanAfford_iff` (`examples/SafeCanAfford.lean`) has the shape of every proof by the `.toNat` route: split on the guard; use the guard to read the difference as a true difference (`UInt64.toNat_sub_of_le`); move every comparison to `Nat` (`UInt64.le_iff_toNat_le`, with `Bool.and_eq_true` and `decide_eq_true_eq` for the `Bool` check); finish with `omega`. A bare `grind` after `unfold` proves the same statement with the standard axioms (`demos/BareGrind.lean`), without showing where the guard is used; `bv_decide` adds a native axiom when its SAT solver runs. Gate 23 asks for the number route, by name.

**For programmers.** Compare before you subtract, and never form a sum you have not bounded. Rust's `checked_add` returns `None` instead of a wrapped value, and `demos/CheckedAdd.lean` proves that repair equal to `safeCanAfford` on every input.

**For mathematicians.** Each proof pushes the claim along `.toNat` into ℕ, where `omega` decides linear arithmetic. The push is exact only where the word operation agrees with the ℕ one; the guard is the hypothesis that puts you there.

![Figure I135: (lo + hi) / 2 wraps; lo + (hi - lo) / 2 stays between lo and hi.](figures/I135-midpoint-overflows-or-not.svg)

![Figure I2303: two routes to a 64-bit fact, and what each trusts.](figures/I2303-two-routes-to-a-64-bit-fact.svg)

**A worked example.** The average of two 64-bit timestamps in either order: `(a &&& b) + ((a ^^^ b) >>> 1)`, where `x >>> 1` shifts right, halving and rounding down. At each bit position, a_i + b_i = 2 ⋅ (a_i AND b_i) + (a_i XOR b_i), the half adder's equation; weighting by `2 ^ i` and summing gives a + b = 2 ⋅ (a AND b) + (a XOR b). So the floor half is the shared bits plus half the differing bits, and no part needs a bit beyond 64.

**Mistakes people make.**

- Leaving out the guard's use. Without `UInt64.toNat_sub_of_le`, `omega` reads `(bal - cost).toNat` as an unknown and reports values in which the fee fits in it while the price plus the fee does not fit in the balance (`demos/ForgotSubLemma.lean`):

```text
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  d ≥ 0
  c ≥ 0
  c - d ≥ 0
  b ≥ 0
  a ≥ 0
  a - b ≥ 0
  a - b - d ≤ -1
where
 a := ↑bal.toNat
 b := ↑cost.toNat
 c := ↑(bal - cost).toNat
 d := ↑fee.toNat
```

- Guarding one operand: `cost ≤ bal && cost + fee ≤ bal` still wraps on a huge fee (`demos/GuardOneOperand.lean`). Subtracting unguarded: `fee ≤ bal - cost` wraps (`demos/SubtractUnguarded.lean`).
- Halving first: `lo / 2 + hi / 2` loses two remainders: for `lo = hi = 1` it gives 0, below `lo` (`demos/HalveFirst.lean`).
- Reading a `bv_decide` proof about words as a fact about all natural numbers (`demos/OddSquare.lean`, `demos/OddSquareNat.lean`).

**Where to read more.** Henry S. Warren, Jr., *Hacker's Delight* (2nd edition, 2012), section 2-5, on averaging without overflow. For shipped code: CBMC and Kani check C and Rust at the bit level.

## 23-05 · What each decider trusts

**The idea.** A decider settles a claim by computing, and the computation has to run somewhere. Ask two questions of every such proof: who ran the computation, and what does the proof ask you to believe about that run? The proof's footprint, its axiom list, answers the second.

- `decide` evaluates the claim's `Decidable` instance in the elaborator, then the kernel evaluates it again; the elaborator has a recursion limit and a heartbeat limit.
- `decide +kernel` skips the elaborator's evaluation; the kernel evaluates once. The footprint is the same as `decide`'s: only the library lemmas the instance uses.
- `native_decide` compiles the instance, runs it, and records "it returned `true`" as an axiom made for that one proof. It trusts the compiler, the runtime, and every definition replaced at run time by `@[implemented_by]` or `@[extern]`, for your whole decision procedure. Graded work refuses it.
- `bv_decide` records the same kind of axiom, made by the same function in Lean's source, when its SAT solver runs. What it runs is one fixed checker, `verifyBVExpr`, which a library theorem proves sound, on the solver's certificate. The solver is not trusted.

The rule: use the least trust that reaches the goal. `decide` first; `decide +kernel` when `decide` stops on a limit; for claims with variables or at 64 bits, the `.toNat` route or `grind` (standard axioms) or `bv_decide` (one recorded checker run); `native_decide` never in graded work.

**For programmers.** Four places to run one check: the trusted interpreter (the kernel); the same behind a front end (`decide`); a compiled binary (`native_decide`); an outside service whose receipt a proved, compiled checker reads (`bv_decide`).

**For mathematicians.** `decide` is proof by reflection: the `Decidable` instance carries its own correctness, and evaluating it to `true` is the proof. `native_decide` replaces that evaluation with a compiled run the kernel never sees.

![Figure I83b: decide and decide +kernel, the same decision evaluated by different programs.](figures/I83b-trust-footprints-decide-and-kernel.svg)

![Figure I83: native_decide and bv_decide, each with one compiled run recorded as an axiom.](figures/I83-trust-footprints-of-four-deciders.svg)

**A worked example.** The approval in the chapter's opening example, as a closed claim: `canAfford 100 (2 ^ 64 - 1) 2 = true`. It is true, because the price plus the fee wraps to 1. Plain `decide` stops on it (first mistake below). Write the price as the hex numeral `0xFFFF_FFFF_FFFF_FFFF` and plain `decide` closes the same claim (`demos/DecideOnHex.lean`); keep the power and write `decide +kernel`, and the kernel closes it (`demos/DecideKernelOnPow.lean`). Both demos pin `#print axioms`: neither proof depends on any axiom. Same claim, same trust; only the program that evaluated it changed.

**Mistakes people make.**

- Reading a limit as a "no". `decide` on the opening example's claim, `canAfford 100 (2 ^ 64 - 1) 2 = true`, stops on a true claim (`demos/DecideOnPow.lean`):

```text
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
```

  Nothing is false here: `UInt64` computes a power one multiplication per unit of the exponent, and the elaborator's evaluation nests too deep (`demos/PowDepth.lean`).
- Reading `decide +kernel` as `native_decide` under another name. On the 4-bit midpoint its axiom list equals `decide`'s (`demos/MidFourDecide.lean`, `demos/MidFourKernel.lean`); `native_decide`'s list has one more name (`demos/MidFourNative.lean`).
- Reading two equal footprints as two equal proofs. `decide` and `decide +kernel` give the same list; the list cannot tell you which ran (`demos/FourFootprints.lean`).

**Where to read more.** The `decide` docstring on the course's pin (hover `decide` in your editor), which describes `+kernel` and `+native`; the Lean reference manual's [tactic reference](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/); Cruz-Filipe, Heule, Hunt, Kaufmann and Schneider-Kamp, "Efficient Certified RAT Verification" (CADE 2017), on the certificates `bv_decide`'s checker reads.

## Gate 23: what the grader checks

`./prove check --gate 23` (and `--twin`) grades the file. A pass means your proofs were checked by the kernel against the locked statements, and in detail:

- Both theorems are locked, and the shipped check (`canTransfer`, or `bump` in the twin) stays as supplied. Your regions are `s1`, `helpers` and the GAPs.
- No `sorry` remains, and every proof stays within the standard axioms, helpers included. A `bv_decide` proof that reaches the SAT solver carries a native axiom and is refused; use `bv_decide` in the editor to find inputs.
- Vocabulary: the body of your definition uses only the names the README lists.
- Hidden checks run your definition on exact fits, inputs one unit short, inputs with a zero part, each argument at the top of the range, and inputs where an unguarded sum or difference wraps; one more applies your iff theorem at a concrete input.
- The tactic policy of lesson 23-05, and `names_used`: the gate's proof must name `UInt64.toNat_sub_of_le`, the twin's `UInt64.toNat_add`. A bare `grind` after `unfold` proves either statement and skips the step the gate grades, and `names_used` alone cannot stop it (an unused `have` that names the lemma satisfies it), so the gate and the twin refuse `grind`.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files, because you can edit anything on your machine. Local runs are not a sandbox: elaborating a Lean file runs code. The course plans a sandboxed rung, `lake comparator`, through `./prove check --sandbox` and a CI job; until they land, no sandboxed verdict is in force (lesson 12-05).

If the gate fails, the report names a check and a theorem, and for most checks a lesson to revisit.
