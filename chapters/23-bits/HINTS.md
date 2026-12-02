<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 23 · Bits, overflow and `bv_decide`

Four hints for every exercise, the review, the AI item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the level the claim lives at (bits, or natural numbers through `.toNat`) and the tool that works there: `#eval` for one input, `decide` for a small width, `bv_decide` for a fixed width, the `.toNat` lemmas with `omega` for a statement about numbers.
- **Hint 3** gives the first line or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 23-00 · Bits, bytes and SAT from zero

### 23-00-ex1 hint 1
Write `bytesBE x` as a list of four numbers, each from 0 to 255: the bytes of `x`, most significant first. You write a function body, not a proof. The hidden checks evaluate it on many numbers across the 32-bit range, and compare each list with the bytes you work out on paper. If one fails, the message quotes the check and says that it is false for your answer; it may print a hex numeral in decimal.

### 23-00-ex1 hint 2
A byte is a digit in base 256, so use the decimal tricks with 256 in place of 10: `% 256` keeps the lowest byte, as `% 10` keeps the last decimal digit, and `/ 256` drops the lowest byte, as `/ 10` drops the last digit. Divide first to bring the byte you want down to the lowest place, then keep only that byte.

### 23-00-ex1 hint 3
The last entry of the list, the least significant byte, is `x % 256`; the entry before it is `x / 256 % 256`. Every entry needs its own `% 256`, or it keeps all the bytes above it too.

### 23-00-ex1 hint 4
The full solution is `solutions/chapters/23-bits/exercises/00-ex1-bytes-in-network-order/BytesBE.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 23-00-ex2 hint 1
Write `fromBytesLE bytes`, the number whose bytes, least significant first, are the list `bytes`. The empty list stands for 0. You write a function body, not a proof. The hidden checks evaluate it on lists of several lengths, and compare each value with the number you get on paper. If one fails, the message quotes the check and says that it is false for your answer; it may print a hex numeral in decimal.

### 23-00-ex2 hint 2
Look at the list from the front. The first byte is worth 1. The rest of the list is itself a little-endian field, a shorter one, and every byte in it is worth 256 times what it would be worth on its own. So the value is the first byte plus 256 times the value of the rest: a function that calls itself on the rest of the list, as the recursive functions of chapter 02 do. Write it as a `match` on `bytes` with one row for the empty list and one for a first byte followed by the rest.

### 23-00-ex2 hint 3
The body starts with `match bytes with`, and its first row is `| [] => 0`. The second row is `| b :: rest => …`, where `b` is the first byte and `rest` the remaining list; its value uses `b`, the number 256 and `fromBytesLE rest`.

### 23-00-ex2 hint 4
The full solution is `solutions/chapters/23-bits/exercises/00-ex2-decode-little-endian/FromBytesLE.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 23-00 check your explanation
**A good answer, about `fromBytesLE`:**

- *What this code computes, in my own words:* "`fromBytesLE bytes` reads a little-endian field: the first byte is worth 1, the second 256, the third 256 ⋅ 256, and so on. It takes the first byte and adds 256 times the value of the rest of the list, and an empty list is 0. So `[187, 1]` is 187 + 256 ⋅ 1, port 443."
- *On which inputs it might surprise me:* "A list with a 'byte' of 256 or more: the function adds it without complaint, and two different lists, `[0, 1]` and `[256]`, give the same number. Bytes given in network order: `[1, 187]` decodes to a different number, because the function cannot know the order the writer used. Trailing zero bytes: `[187, 1, 0, 0]` is also 443."
- *What a test of it can and cannot tell me:* "Each hidden check settles one list, exactly. Four checks cannot show that `fromBytesLE` undoes `bytesBE` reversed for every number, or that it rejects bad input, which it does not: those are claims about every list, and they need a proof (chapter 24 proves round trips of this kind)."

**A weak answer:** "It converts bytes to a number recursively. Nothing surprising. The checks pass, so it is correct."

**Why it is weak:** it does not say which byte is worth 1, which is the whole difference between the two byte orders; it misses the inputs a real parser meets, values above 255 and the wrong byte order; and "the checks pass, so it is correct" claims every input from four.

## 23-01 · Fixed width

### 23-01-ex1 hint 1
You know `h : a ≤ b` about two `UInt64` words and must show `a.toNat ≤ b.toNat` about two natural numbers. The two say the same thing at two levels; the proof moves `h` from the word level to the number level.

### 23-01-ex1 hint 2
This is the `.toNat` route: cross the fact to `Nat` with a library lemma, then use it. `omega` cannot read `h` as it stands (the read-the-error block of lesson 23-01). One of the cards in `demos/ToNatCards.lean` states `a ≤ b` and `a.toNat ≤ b.toNat` as equivalent.

### 23-01-ex1 hint 3
The first line is `rw [UInt64.le_iff_toNat_le] at h`. After it, `h` is the goal. The term `exact (UInt64.le_iff_toNat_le).1 h` passes too. The dotted form `UInt64.le_iff_toNat_le.mp h` and a bare `exact h` are refused: the grader looks for the lemma's name written in your proof.

### 23-01-ex1 hint 4
The full solution is `solutions/chapters/23-bits/exercises/01-ex1-move-the-comparison-to-nat/ToNatLe.lean`.

### 23-01-ex2 hint 1
`sub_add_toNat`: when the withdrawal fits in the balance, taking it out and adding it back, as natural numbers, gives the old balance. `sub_add_needs_le`: name one balance and one withdrawal for which the same claim is false.

### 23-01-ex2 hint 2
Both halves live at the number level. Cross `(a - b).toNat` to `Nat` with the subtraction card of `demos/ToNatCards.lean`, which needs `h`. Then `omega` must know that `b.toNat ≤ a.toNat`, and it reads that only as a statement about natural numbers. For the second half, try a withdrawal larger than the balance with `#eval`, then give the pair and let `decide` check it.

### 23-01-ex2 hint 3
`sub_add_toNat` starts `rw [UInt64.toNat_sub_of_le a b h]`, then `rw [UInt64.le_iff_toNat_le] at h`, then `omega`. `sub_add_needs_le` is `exact ⟨balance, withdrawal, by decide⟩` with two numerals where the withdrawal is the larger.

### 23-01-ex2 hint 4
The full solution is `solutions/chapters/23-bits/exercises/01-ex2-a-difference-that-does-not-wrap/SubBack.lean`.

### 23-01-ex2m hint 1
The remainder modulo 8 of the wrapped sum, read as a natural number, equals the remainder modulo 8 of the true sum.

### 23-01-ex2m hint 2
`omega` sees `(a + b).toNat` as one unknown number, unrelated to `a.toNat` and `b.toNat`. Rewrite it into an expression about natural numbers first, with the addition card of `demos/ToNatCards.lean`. `omega` handles `%` by a numeral, and `2 ^ 64` counts as a numeral.

### 23-01-ex2m hint 3
`rw [UInt64.toNat_add]`, then `omega`.

### 23-01-ex2m hint 4
The full solution is `solutions/chapters/23-bits/exercises/01-ex2m-residues-survive-the-wrap/ResidueMod8.lean`.

### 23-01-st hint 1
Each answer is text you read in a proof state: put the cursor at the end of each `rw` line and compare `h` before and after it. For the GAP: the goal is the same as `h`, except for one piece.

### 23-01-st hint 2
In `(off + len).toNat`, the `+` sits inside `.toNat`, so it adds the words before they are read as numbers. In `off.toNat + len.toNat`, the `+` adds two natural numbers. The second rewrite uses `UInt64.toNat_add`, whose card in `demos/ToNatCards.lean` shows what it adds.

### 23-01-st hint 3
The first answer is one symbol. The second starts with `%`. The GAP is one tactic: with the bound on the true sum, the remainder is the sum itself, which is linear arithmetic.

### 23-01-st hint 4
The full solution is `solutions/chapters/23-bits/exercises/01-st-where-h-becomes-a-nat-fact/WriteFits.lean`, and the protected answers are in `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 23-01 check your explanation
**A good answer, for 23-01-ex2 (a difference that does not wrap):**

- *What I proved, and why the statement says what I meant:* "Taking a withdrawal out of a `UInt64` balance and adding it back, read as natural numbers, gives the old balance, provided the withdrawal is at most the balance. The statement reads every amount with `.toNat`, so it is about the amounts the words hold, not about the words' wrapping arithmetic; and I showed with the pair 3 and 5 that the claim fails without the condition."
- *Which hypothesis or definition, if changed, breaks it:* "Without `h : b ≤ a` the subtraction wraps to `2 ^ 64 - (b - a)`, which is near `2 ^ 64` when the gap is small, and the sum is no longer the old balance. If `h` stayed a comparison of words, `omega` could not use it."
- *What this proof does not establish:* "Nothing about two withdrawals at the same moment, about where the balance is stored, or about code in another language whose subtraction may behave differently; and the caller still has to check `b ≤ a` before subtracting."

**A good answer, for 23-01-ex2m (residues survive the wrap):** "The `UInt64` sum and the true sum leave the same remainder modulo 8, for every pair of words. It needs 8 to divide `2 ^ 64`: modulo 9 the claim is false. It says nothing about other moduli or about the sum's high bits."

**A weak answer:** "I used `toNat_sub_of_le` and `omega`, and it passed."

**Why it is weak:** it names lemmas, not claims; it does not say what the hypothesis rules out, or why the statement is about `.toNat` and not about the words.

## 23-02 · Find the overflow

### 23-02-ex1 hint 1
Show that some pair of 64-bit offsets with `lo ≤ hi` has a midpoint below `lo`. You do not search for the pair: `bv_decide` already printed it, in the comment above the theorem in `demos/MidNaiveBvDecide.lean`.

### 23-02-ex1 hint 2
The goal starts with `∃`, so the proof names the values first and then proves the claim about them, as a witness does (lesson 05-05). Once the values are in, the claim has no variables left, and `decide` evaluates it. Any numeral works, and hex shows the bits; a power such as `2 ^ 64 - 1` sends `decide` into the recursion limit.

### 23-02-ex1 hint 3
The answer has the shape `⟨lo-value, hi-value, by decide⟩`. Both values are the largest `UInt64`, `0xFFFF_FFFF_FFFF_FFFF`.

### 23-02-ex1 hint 4
The full solution is `solutions/chapters/23-bits/exercises/02-ex1-pin-the-midpoint-counterexample/MidNaiveBreaks.lean`.

### 23-02-ex2 hint 1
Find byte counts `used`, `req` and `quota` for which the check says yes, although the request alone is larger than the quota. Then write those three numbers into the theorem.

### 23-02-ex2 hint 2
The check adds `used + req` at type `UInt64`, so a large enough sum wraps to a small number. `bv_decide` finds such a triple for you: in your own file `my-proofs/QuotaSearch.lean`, state "if the check says yes, then `req ≤ quota`", unfold `withinQuota` at the hypothesis, and run `bv_decide`. Its assignment is your triple.

### 23-02-ex2 hint 3
The answer has the shape `⟨used-value, req-value, quota-value, by decide⟩`. Any triple whose sum reaches `2 ^ 64` and wraps to at most the quota, with `req` larger than the quota, works; write `2 ^ 63` as `0x8000_0000_0000_0000`.

### 23-02-ex2 hint 4
The full solution is `solutions/chapters/23-bits/exercises/02-ex2-find-the-quota-bug/QuotaBug.lean`.

### 23-02-ex2m hint 1
Find one `UInt64` word `x` whose cube, computed with wrapping multiplication, leaves a remainder other than 0, 1 and 8 on division by 9. Then write that word into the theorem.

### 23-02-ex2m hint 2
In your own file `my-proofs/CubeSearch.lean`, state that every word's cube leaves 0, 1 or 8, as three cases joined by `∨`, and run `bv_decide`. It reports one `x`. Check on paper why the wrap changes the remainder: the cube loses a multiple of `2 ^ 64`, and 9 does not divide `2 ^ 64`.

### 23-02-ex2m hint 3
The answer has the shape `⟨x-value, by decide⟩`. A word that is `-1` modulo `2 ^ 64` has a wrapped cube equal to itself; write it as `0xFFFF_FFFF_FFFF_FFFF`.

### 23-02-ex2m hint 4
The full solution is `solutions/chapters/23-bits/exercises/02-ex2m-cubes-modulo-nine/CubesModNine.lean`.

### 23-02-st hint 1
Two answers are text you read in the messages of `demos/ThreeAttempts.lean`; each message is the comment above its theorem. The proof checks one pair against the real definition of `midSafe`.

### 23-02-st hint 2
Read the first line of each message: `bv_decide` says either that it found a counterexample or that it found a potentially spurious one. A spurious one lists the expressions it could not see inside. Compare the tactic lines of the attempts: one of them is missing a step that the others have.

### 23-02-st hint 3
The first answer is the name of the attempt without `unfold`. The second answer is the expression listed under "abstracted". The proof is one tactic: the statement is closed, so `decide` evaluates it.

### 23-02-st hint 4
The full solution is `solutions/chapters/23-bits/exercises/02-st-spurious-or-real/SpuriousPair.lean`, and the protected answers are in `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 23-02 check your explanation
**A good answer, for 23-02-ex2 (the quota bug):**

- *What I proved, and why the statement says what I meant:* "The quota check admits an upload larger than the whole quota: with `used` and `req` both `2 ^ 63` and a quota of 0, the sum wraps to 0 and the check says yes. The statement says exactly that the check accepts a request the quota cannot hold, which is the property I expected the check to have, negated."
- *Which hypothesis or definition, if changed, breaks it:* "If `withinQuota` compared `req ≤ quota` and then `used ≤ quota - req`, no triple would pass, and `decide` would refuse mine. Writing the numbers as powers instead of hex breaks the proof, not the claim."
- *What this proof does not establish:* "That a tenant can reach a used count near `2 ^ 63` or send such a request; that depends on the rest of the service. It is about Lean's `withinQuota`, not the deployed code."

**A good answer, for 23-02-ex2m (cubes modulo nine):** "Some 64-bit word's wrapped cube is not 0, 1 or 8 modulo 9, so the classical fact about natural numbers does not carry over to `UInt64`. It depends on 9 not dividing `2 ^ 64`; the analogous claim modulo 8 for odd squares holds. It says nothing about natural numbers, where the classical fact is true."

**A weak answer:** "`bv_decide` found a counterexample, so the function is wrong."

**Why it is weak:** it reports a message, not the theorem; it does not say which property fails, for which input, or that the finding is about the Lean model.

## 23-03 · How `bv_decide` is trusted

### 23-03-ex1 hint 1
Write the carry out of one column of binary addition: 1 when the column's three bits, `a`, `b` and the carry in `c`, add up to 2 or 3, because that total does not fit in one bit. Then check the adder's equation on every row.

### 23-03-ex1 hint 2
List the rows where the carry is 1: they are the rows with at least two inputs true. "At least two of three" means some pair of the three inputs is all true: there are three pairs to try. The proof is a closed claim over eight rows: the tactic that evaluates closed decidable claims settles it.

### 23-03-ex1 hint 3
The body is `(a && b) || (b && c) || (a && c)`, and the proof is `decide`. The half adder's carry, `a && b`, is wrong here: it ignores the carry in.

### 23-03-ex1 hint 4
The full solution is `solutions/chapters/23-bits/exercises/03-ex1-carry-of-a-full-adder/FullAdder.lean`.

### 23-03-ex2 hint 1
Show two facts about every permission byte: after granting write, the write check says yes; and granting write does not change the answer of the execute check. Then compare two footprints: your byte proofs' and the 64-bit proof's in `examples/WideFlags.lean`.

### 23-03-ex2 hint 2
Each statement is about one `UInt8` and nothing else: 256 cases, no free variable once the `∀` is read as "for each of the 256 bytes". That is a closed claim over a small finite type, so the tactic that evaluates closed decidable claims reaches it, through the definitions, without unfolding them first.

### 23-03-ex2 hint 3
Each GAP is `decide`. For the questions: the line of `hasFlag_setFlag` in `./prove axioms chapters/23-bits/examples/WideFlags.lean` has a fourth name, containing `_native.bv_decide`, and your lines do not. Lesson 23-03's section "Who runs the checker" says which function's compiled run that name records; `demos/CertificateChecker.lean` shows its type.

### 23-03-ex2 hint 4
The full solution is `solutions/chapters/23-bits/exercises/03-ex2-set-a-flag-then-test-it/PermissionFlags.lean`.

### 23-03-st hint 1
Each answer is the name of one of the three theorems in `examples/ThreeFlagProofs.lean`. Read each theorem's axiom list with `./prove axioms` on that file.

### 23-03-st hint 2
A proof that ran the SAT solver carries an axiom whose name starts with the theorem's own name. A `bv_decide` proof without it never reached the solver: its preprocessing closed the goal. `Classical.choice` comes from the library lemmas a proof uses, not from the decider itself; `flag4_kept`'s `decide` proof, on 4-bit words, uses none that bring it in.

### 23-03-st hint 3
Compare the three lists name by name: only one has a fourth name; one of the others lacks `Classical.choice`.

### 23-03-st hint 4
The protected answers are `solutions/chapters/23-bits/exercises/03-st-which-proof-ran-the-solver/ANSWERS.toml`, and the model answer is `EXPLAIN.md` beside it.

### 23-03 check your explanation
**A good answer, for 23-03-ex2 (set a flag, then test it):**

- *What I proved, and why the statement says what I meant:* "For every one of the 256 permission bytes, granting write and then checking write gives `true`, and granting write leaves the execute check as it was. Each statement quantifies over the byte with no hypothesis, so it covers every permission byte the service can store."
- *Which hypothesis or definition, if changed, breaks it:* "If `setFlag` used xor (`^^^`) instead of or, granting write to a byte that already has it would remove it, and the first theorem would fail at such a byte. If `WRITE` and `EXEC` shared a bit, the second would fail. There is no hypothesis to drop: the definitions carry the whole claim."
- *What this proof does not establish:* "It covers Lean's `UInt8` model of one permission byte, checked case by case by `decide` with the standard axioms. It says nothing about a 64-bit permission word: that version needs `bv_decide`, whose footprint adds one compiled run of the certificate checker. It says nothing about the service's code in another language, or about who may grant which flag."

**A weak answer:** "`decide` checked all the cases, so it is proved."

**Why it is weak:** it is true but does not say which cases (the 256 bytes, not a 64-bit word), what the proof trusts, or what it leaves out (the real service, other widths).


## 23-04 · Safe midpoint, safe compare

### 23-04-ex1 hint 1
`h` says `lo ≤ hi`, and the goal says the safe midpoint lies between `lo` and `hi`. `g1` asks for a small fact: the word 2, read as a natural number, is 2. `g2` finishes the proof once every comparison is about natural numbers.

### 23-04-ex1 hint 2
This is the number level: the `.toNat` lemmas, then `omega`. Both sides of `h2` compute to the same number, so the first tactic of 01-05 closes `g1`. In `g2`, the goal holds `(lo + (hi - lo) / 2).toNat` twice. Rewrite it from the outside in: `.toNat` of a sum (it brings `% 2 ^ 64`), of a division, of a difference (the supplied `hsub`), then the divisor with `h2`. `omega` removes the `%` with `hhi`.

### 23-04-ex1 hint 3
`g1` is `rfl`. `g2` starts `rw [UInt64.toNat_add, UInt64.toNat_div, hsub, h2]` and ends with `omega`.

### 23-04-ex1 hint 4
The full solution is `solutions/chapters/23-bits/exercises/04-ex1-the-safe-midpoint-in-range/MidSafeRange.lean`.

### 23-04-ex2 hint 1
`inBounds_admits_overread` asks for one concrete index that the shipped check accepts although it is at or past the end of the buffer. The helper `sub_toNat_of_lt` reads a difference of words as a difference of numbers when the subtrahend is strictly smaller. `safeIndex_iff` asks you to show that the repaired check says yes exactly when the record start plus the field position, as natural numbers, is below the buffer size.

### 23-04-ex2 hint 2
For the first GAP, make `off + k` wrap: a small record start and a field position near the top of the range. `#eval inBounds …` in your editor tells you whether a triple works, and `decide` then checks each half of the conjunction. The helper's statement mirrors `UInt64.toNat_sub_of_le` with `b < a` as its hypothesis; prove it by turning `b < a` into `b ≤ a` through `.toNat` and handing that to the library fact. For the last GAP, take the four moves of the lesson's `safeCanAfford_iff` with `<` in place of `≤`: unfold, split on the guard `off < cap`, move every word fact to `Nat` (in the first case with your helper, which needs the guard), and finish with `omega`.

### 23-04-ex2 hint 3
The first GAP is one line that starts `exact ⟨1, 0xFFFF_FFFF_FFFF_FFFF, 100,`. The helper is `theorem sub_toNat_of_lt (a b : UInt64) (h : b < a) : (a - b).toNat = a.toNat - b.toNat`. The last GAP starts `unfold safeIndex` and then `by_cases h : off < cap`; its first case starts `have hsub := sub_toNat_of_lt cap off h`, and its rewrites use `UInt64.lt_iff_toNat_lt`.

### 23-04-ex2 hint 4
The full solution is `solutions/chapters/23-bits/exercises/04-ex2-bounds-check-for-a-parser/BoundsCheck.lean`.

### 23-04-ex2m hint 1
On paper: for a ≤ b, a + ⌊(b − a) / 2⌋ = ⌊(a + b) / 2⌋. The left side is what `midSafe` computes; the goal says that, read as a natural number, it is the right side.

### 23-04-ex2m hint 2
The number level again, and the same lemmas as the Warm-up. Collect the facts first: the difference `hi - lo` read as a number (the subtraction fact, which needs `h`), the bound every word satisfies (`UInt64.toNat_lt hi`), and the value of the word 2 as a number. Then move `h` to `Nat` with the comparison fact, `unfold midSafe`, rewrite `.toNat` of the sum, the division and the difference, and finish with `omega`. `omega` needs the bound to remove the `% 2 ^ 64`, and it does the arithmetic of floors itself.

### 23-04-ex2m hint 3
Start with `have hsub := UInt64.toNat_sub_of_le hi lo h` and `have hhi := UInt64.toNat_lt hi`. Before `omega`, the divisor `(2 : UInt64).toNat` must become 2: prove that with `decide` (or `rfl`) in a `have` and rewrite with it.

### 23-04-ex2m hint 4
The full solution is `solutions/chapters/23-bits/exercises/04-ex2m-floor-of-the-average/FloorAverage.lean`.

### 23-04-st hint 1
Read `h` after each line of the first case. It starts as a comparison of two `UInt64` words; one line turns it into a comparison of two natural numbers. A different line uses `h` without changing it.

### 23-04-st hint 2
A line that writes `h` as an argument of a lemma uses the guard as evidence. A line that ends `at h` rewrites the guard. In the second case, look for `.toNat` applied to something that is not a single variable.

### 23-04-st hint 3
The guard is used where `UInt64.toNat_sub_of_le` gets `h`. The unknown term contains a subtraction. For the proof: `rw [safeCanAfford_iff] at hok ⊢`, then move `hle` to `Nat`, then `omega`.

### 23-04-st hint 4
The full solution is `solutions/chapters/23-bits/exercises/04-st-where-the-guard-is-used/GuardSteps.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 23-04 check your explanation
**A good answer, for 23-04-ex2 (the bounds check, as code):**

- *What I proved, and why the statement says what I meant:* "The shipped check `off + k < cap` accepts the index at record start 1 and field position `0xFFFF_FFFF_FFFF_FFFF` in a 100-byte buffer, because the sum wraps to 0. The repaired check says yes exactly when `off.toNat + k.toNat < cap.toNat`: the index, as a number, is inside the buffer. That statement is about natural numbers, so no wrap can hide in it. My helper says that `cap - off` is the true difference when `off < cap`."
- *Which hypothesis or definition, if changed, breaks it:* "Dropping `off < cap` from `safeIndex` breaks the iff: `cap - off` wraps for a record start past the buffer, and almost every field position passes. My helper needs its hypothesis for the same reason."
- *What this proof does not establish:* "That the parser calls `safeIndex` before every read, that the buffer keeps its size between the check and the read, or that a parser in another language computes the same thing. Its axioms are the standard three."

**A good answer, for 23-04-ex2m (the floor of the average):**

- *What I proved:* "For 64-bit words with `lo ≤ hi`, `lo + (hi - lo) / 2`, read as a natural number, is ⌊(lo + hi) / 2⌋: the safe midpoint computes the floor average without forming the sum."
- *What breaks it:* "Without `lo ≤ hi`, `hi - lo` wraps and the result is not the average; `demos/MidSafeNeedsOrder.lean` shows a pair with `lo` above `hi`."
- *What it does not establish:* "That a search keeps `lo ≤ hi`, or anything about `lo > hi`. It is proved by the `.toNat` route, so it rests on the standard axioms only, unlike a `bv_decide` proof of the range claim."

**A weak answer:** "I moved everything to Nat and omega proved it, so the code has no overflow."

**Why it is weak:** it names tactics instead of the statement, says nothing about the guard the proof needs, and claims more than the theorem: it is about this Lean function, not about every place the code runs.

## 23-05 · What each decider trusts

### 23-05-ex1 hint 1
`big_price_passes` says the shipped check returns `true` for balance 0, price `2 ^ 63` and fee `2 ^ 63`. The claim has no variables, so a decider can settle it by computing. The question is which program does the computing.

### 23-05-ex1 hint 2
Plain `decide` evaluates the claim in the elaborator before the kernel sees it, and evaluating a power at type `UInt64` there runs past the recursion limit. The configuration option from lesson 23-05 hands the evaluation to the kernel instead, with the same trust.

### 23-05-ex1 hint 3
The answer is one line: `decide` followed by the kernel option, as in `demos/DecideKernelOnPow.lean`.

### 23-05-ex1 hint 4
The full solution is `solutions/chapters/23-bits/exercises/05-ex1-hand-it-to-the-kernel/KernelDecide.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 23-05-ex2 hint 1
Three claims, three shapes. `naive_ok_low_half` is about every pair of 4-bit offsets, a finite set with no free variable. `last_index_last_slot` is one closed fact, written with a power. `sector_aligned` is about every natural number `off`, which stays a variable in the goal.

### 23-05-ex2 hint 2
Mind where each claim is computed, and climb the lesson's list in order. A closed claim over small finite data goes to `decide`. A closed claim on which `decide` stops at a limit goes to `decide` with the kernel option. A claim with a free variable is outside the `decide` family altogether: remainders by fixed numbers are linear arithmetic, the territory of the procedure from lesson 10-02.

### 23-05-ex2 hint 3
`g1` is `decide`; `g2` is `decide +kernel`; `g3` is `omega`.

### 23-05-ex2 hint 4
The full solution is `solutions/chapters/23-bits/exercises/05-ex2-pick-the-decider/PickDecider.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 23-05-ex3 hint 1
The statement you write is about every pair of bytes `a` and `b`, with no hypothesis between them: the bit trick, read with `.toNat`, equals `(a.toNat + b.toNat) / 2`. Copy the shape of `midSafe8_needs_order`'s statement for the `.toNat` parts. For the second part, the safe midpoint goes wrong exactly when `hi - lo` wraps.

### 23-05-ex3 hint 2
`theorem avgBits8_toNat : ∀ a b : UInt8, …` is a closed claim over a finite type, `2 ^ 16` pairs, with no free variable. Plain `decide` evaluates in the elaborator first and runs out of heartbeats on pairs of bytes, as `demos/MidSafeDecideEight.lean` did in lesson 23-02; the lesson's ladder has a next rung with the same footprint. For `midSafe8_needs_order`, take `lo` one or two above `hi` and compute `midSafe8 lo hi` with `#eval`.

### 23-05-ex3 hint 3
The proof of `avgBits8_toNat` is `decide +kernel`, as in `demos/MidSafeKernelEight.lean`; it takes about half a minute. For `midSafe8_needs_order`, `exact ⟨2, 0, by decide⟩` works: `midSafe8 2 0` is far above the floor average of 2 and 0.

### 23-05-ex3 hint 4
The full solution is `solutions/chapters/23-bits/exercises/05-ex3-average-without-overflow/AvgBytes.lean`, with the paper argument in `EXPLAIN.md` beside it.

### 23-05-st hint 1
Run `./prove axioms chapters/23-bits/demos/FourFootprints.lean` and line the four lists up. Look first at the names that are not `propext`, `Quot.sound` or `Classical.choice`.

### 23-05-st hint 2
A per-proof axiom's name says which tactic made it: the theorem's name, then `_native`, then the tactic. A SAT solver runs only behind `bv_decide`; compiled code for a whole decision procedure is `native_decide`. The two lists with no extra name are the two tactics that compute inside Lean's own checking.

### 23-05-st hint 3
`solver` is `r` and `compiled` is `p`. For the last question, compare the lists of `q` and `s` word for word, then ask whether `+kernel` changes what a proof trusts.

### 23-05-st hint 4
The protected answers are `solutions/chapters/23-bits/exercises/05-st-name-the-decider/ANSWERS.toml`, and the reasoning is `EXPLAIN.md` in the same folder.

### 23-05 check your explanation
**A good answer, for 23-05-ex2 (pick the decider):**

- *What I proved, and why the statement says what I meant:* "Three facts. While both 4-bit offsets stay below 8, the naive midpoint equals the safe one, for every such pair. The largest 64-bit index lands in slot 1023 of a 1024-slot ring. Every page-aligned offset is sector-aligned. The first is a finite claim, the second a single closed fact, the third a claim about every natural number, which is why each needed a different decider."
- *Which hypothesis or definition, if changed, breaks it:* "Without `hi < 8`, the first claim is false: the sum `lo + hi` wraps at 16, and `decide` would say so. Writing the index as `0xFFFF_FFFF_FFFF_FFFF` would let plain `decide` close the second; with `2 ^ 64 - 1` it needs the kernel option. Without `h`, the third claim is false: offset 100 is not a multiple of 512."
- *What this proof does not establish:* "The 4-bit fact says nothing about 64-bit offsets, and nothing here says the deployed index or ring buffer runs these definitions. On trust: the elaborator and then the kernel computed the first proof, the kernel alone the second, and `omega` built a proof the kernel checked; `./prove axioms` shows only `propext` and `Quot.sound`, so nothing compiled is trusted."

**A weak answer:** "I used decide, decide +kernel and omega, and they all worked, so the code is correct."

**Why it is weak:** it lists tactics instead of claims, it does not say why each claim needed its tactic, and "the code is correct" claims far more than three small facts about Lean definitions.

## Mixed item

### 23-mx hint 1
Two claims about the checksum byte. First: for every payload, the byte read as a number is the sum of all the bytes, as natural numbers, modulo 256. Second: for every two bytes, the payload with them in one order and the payload with them swapped end with the same byte, so a receiver that compares checksums cannot tell them apart.

### 23-mx hint 2
`checksum_toNat` is about every list, so it is an induction on the payload (chapter 08). In the step, one byte comes off each side, and the left side holds the `.toNat` of an 8-bit sum; lesson 23-01 has the lemma that rewrites it as the sum of the `.toNat`s modulo 256. What is left is arithmetic with a fixed modulus, which `omega` handles. `checksum_order_blind` is about every pair of bytes: unfold the two checksums of two-byte lists, and what is left is an equation between sums of bytes in two orders.

### 23-mx hint 3
`induction bs with`, with a `nil` case and a `cons b bs ih` case. In the `cons` case, `simp only` with `checksum`, `natSum`, `UInt8.toNat_add` and `ih`, then `omega`. For the order, `intro a b`, then `simp only [checksum]`, then `grind`, which knows that addition of bytes does not care about order. (`decide +kernel` checks all `2 ^ 16` pairs too, more slowly.)

### 23-mx hint 4
The full solution is `solutions/chapters/23-bits/exercises/mx-an-8-bit-checksum/Checksum8.lean`, with an explanation in `EXPLAIN.md` beside it.

## Review

### 23-review hint 1
The search loop needs one thing from its midpoint helper: for every pair of offsets with `lo ≤ hi`, the midpoint lies between them. Read each hypothesis of `spec` as a sentence about the pair, and ask which pairs it leaves out.

### 23-review hint 2
The second hypothesis, `p.1.toNat + p.2.toNat < 2 ^ 64`, says that `lo + hi` does not wrap at 64 bits (lesson 23-01). The textbook midpoint `(lo + hi) / 2` is wrong exactly when it does (lesson 23-02), so a statement with that hypothesis cannot tell the two midpoints apart. Remove it. The proof stays on the `.toNat` route; without the hypothesis, `omega` needs another upper bound on the offsets.

### 23-review hint 3
The fixed statement is `∀ p : UInt64 × UInt64, p.1 ≤ p.2 → p.1 ≤ mid p.1 p.2 ∧ mid p.1 p.2 ≤ p.2`. In the proof, introduce only `p` and the order hypothesis, and add `have hhi := UInt64.toNat_lt p.2` before the rewrites: every word is below `2 ^ 64`.

### 23-review hint 4
The fix and a model review comment are in `solutions/chapters/23-bits/review/REVIEW-ANSWER.md`; the fixed file is `MidpointSpec.lean` beside it.

## AI item

### 23-ai1 hint 1
The message makes two claims: the round trip holds for every nibble, and the proof uses only the standard axioms. Judge them separately. The first is about the table; the second is about the proof's footprint, its axiom list.

### 23-ai1 hint 2
`./prove axioms` prints each theorem's axioms (lesson 12-05). The standard three are `propext`, `Quot.sound` and `Classical.choice`. A name with `_native` in it is a native axiom: it records that compiled code returned `true` (lessons 12-05 and 23-05). For your copy, the statement has sixteen cases, few enough for a decider whose answer the kernel checks.

### 23-ai1 hint 3
The evidence command is `./prove axioms chapters/23-bits/ai/1-native-decide/output/HexDigits.lean.txt` (`./prove ai-check` on the same file is accepted too). The proof of `hexValue_hexDigit_checked` is one tactic: `decide`, or `decide +kernel`.

### 23-ai1 hint 4
The answer, with the evidence and what the copy still does not establish, is `solutions/chapters/23-bits/ai/1-native-decide/ANSWER.md`; the solved file and the protected verdict are beside it.

## Gate 23 and its twin

### 23-gate hint 1
Three tasks. Find a balance, amount, fee and reserve where `canTransfer` says yes although the three parts add up, as natural numbers, to more than the balance. Write `safeTransfer`, which compares each part with what is left of the balance, so that it never needs the sum. Prove that `safeTransfer` says yes exactly when the sum, computed in `Nat`, fits in the balance.

### 23-gate hint 2
`canTransfer_wraps`: pick words whose true sum is `2 ^ 64` or more, so the 64-bit sum wraps to a small number, and an account that holds less than the true sum. Prove the `∃` with concrete numerals (hex shows the bits) and `decide`, not with a power such as `2 ^ 63` written at type `UInt64` (lesson 23-05). `bv_decide` in the editor can find such inputs for you. `safeTransfer`: subtract a part from the balance only after a comparison has shown that it fits (lesson 23-04). `safeTransfer_iff`: the `.toNat` route of lesson 23-04. Turn the `Bool` into comparisons, split on each guard, read each difference as a true difference, move every comparison to `Nat`, and finish with `omega`.

### 23-gate hint 3
The check starts `amount ≤ bal && fee ≤ bal - amount && …`. The proof starts `unfold safeTransfer`, then `simp only [Bool.and_eq_true, decide_eq_true_eq]`, then `by_cases h1 : amount ≤ bal`. The key lemmas are `UInt64.toNat_sub_of_le` (a difference behind its guard is a true difference) and `UInt64.le_iff_toNat_le`. For the counterexample, an empty account and two halves of `2 ^ 64` work.

### 23-gate hint 4
The reference solution is `solutions/chapters/23-bits/gate/FeeTransfer.lean`. Before you open it, run `./prove check --gate 23` and read which theorem and which check the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

### 23-gate-twin hint 1
Three tasks. Find a count and an increment where the shipped `bump` makes the counter, read as a number, go down. Write `satAdd`, which returns the largest `UInt64` when the true sum does not fit, and the sum otherwise. Prove that `satAdd a b`, read as a number, is the true sum capped at `2 ^ 64 - 1`.

### 23-gate-twin hint 2
`bump_wraps`: the counter goes down when the sum wraps; take a count at the top of the range. Prove it with concrete hex numerals and `decide`. `satAdd`: compute the 64-bit sum once and compare it with an operand; when the true sum does not fit, the wrapped sum is smaller than either operand. `satAdd_toNat`: `unfold satAdd`, then `split` on the `if`, and in each branch move the condition to `Nat` with `UInt64.lt_iff_toNat_lt` and `UInt64.toNat_add`. `omega` needs to know that each word is below `2 ^ 64` (`UInt64.toNat_lt`), and the value of the largest word as a number.

### 23-gate-twin hint 3
The definition is an `if` whose condition is `a + b < a` (testing `a + b < b` works too). In the proof, `have ha := UInt64.toNat_lt a` and the same for `b` before the `split`; in each branch, `rename_i h` names the condition. In the overflow branch, `have hmax : (0xFFFF_FFFF_FFFF_FFFF : UInt64).toNat = 2 ^ 64 - 1 := rfl`.

### 23-gate-twin hint 4
The reference solution is `solutions/chapters/23-bits/gate/twin/SatCounter.lean`. Opening this hint marks the twin "passed with help".

### 23-gate paper rubric
**A complete answer contains these four parts.** If one is missing, reread lesson 23-04 (the guard before the subtraction) and lesson 01-02 (subtraction in `Nat`), then rewrite that part.

1. From the sum to the three comparisons. If `a + f + r ≤ b`, then `a ≤ b`, because `f` and `r` are at least 0. So `b − a` does not stop at 0, and `a + (b − a) = b`. Then `a + f + r ≤ a + (b − a)` gives `f + r ≤ b − a`, so `f ≤ b − a`. So `b − a − f` does not stop at 0 either, and `f + r ≤ b − a` gives `r ≤ b − a − f`.
2. From the three comparisons to the sum. `a ≤ b` gives `b = a + (b − a)`; `f ≤ b − a` gives `b − a = f + (b − a − f)`. Together `b = a + f + (b − a − f)`, and `r ≤ b − a − f` gives `a + f + r ≤ b`. Each step names the comparison that keeps its subtraction from stopping at 0.
3. Why the fix never wraps. `bal - amount` holds the true difference whenever `amount ≤ bal`; when that comparison fails, the `&&` returns `false` whatever the later comparisons say, so a wrapped value decides nothing. `bal - amount - fee` holds the true difference whenever both earlier comparisons hold. Without the middle comparison, `bal = 100`, `amount = 50`, `fee = 60` gives `50 − 60`, which wraps to `2 ^ 64 − 10`; almost every reserve is below that, so the check approves a transfer whose fee alone is more than what is left.
4. What the theorem does not say. Two of: the balance can change between the check and the debit (another transfer, a concurrent request), so the check must run where the debit does, under the same lock; the inputs are trusted (the fee is computed correctly, `bal` is the current balance, `amount` is what the user asked for); the debit itself is not modelled; amounts in different currencies or units are not compared.

**A weak answer:** "If the total fits, each part fits, and the other way round. The subtractions cannot wrap because we check first. The proof shows the wallet is safe."

**Why it is weak:** "each part fits" skips what each part must fit into (what is left after the earlier parts), which is the whole content of the law; "we check first" does not say which comparison protects which subtraction, or why a wrapped value that is computed anyway does no harm; and "the wallet is safe" claims far more than one function's arithmetic.

### 23-gate-twin paper rubric
**A complete answer contains these three parts.** If one is missing, reread lessons 23-01 (wrap as the remainder modulo `2 ^ 64`) and 23-04, then rewrite that part.

1. The test. If the true sum fits (`a + b < 2 ^ 64`), then `w = a + b`, which is at least `a` because `b` is at least 0, so `w < a` fails. If it does not fit, then `a + b < 2 ^ 65`, so the remainder is `w = a + b − 2 ^ 64`, and `b < 2 ^ 64` gives `w < a`. So `w < a` holds exactly when the sum does not fit. The bound `b < 2 ^ 64` is used in the second case, and also to say that subtracting `2 ^ 64` once is enough.
2. The neighbouring tests. `a + b < b` is exact, by the same argument with `a` and `b` swapped. `a + b ≤ a` is wrong at `b = 0`: nothing wraps, `w = a`, and the test reports a wrap. `a + b < a + 1` is wrong at `a = 2 ^ 64 − 1`, `b = 1`: the sum wraps to 0, `a + 1` also wraps to 0, and `0 < 0` fails, so the test reports no wrap; for any other `a` it is the `≤` test and fails at `b = 0`.
3. The cap. A capped count never reads below the true count until the cap, so a client over its limit stays over it; a wrapped count can read as a small number and unblock a flood. What the cap loses: how far past `2 ^ 64 − 1` the true count went (all larger counts read the same), so the counter cannot be used for exact totals, such as billing per request.

**A weak answer:** "If the sum overflows, it becomes smaller, so `a + b < a` detects overflow. Using `≤` would also work. Saturation is safer."

**Why it is weak:** "becomes smaller" is true but unproved: the answer never says by how much the sum drops or why that puts it below `a`, which is where `b < 2 ^ 64` is needed; "`≤` would also work" is false at `b = 0`, the case the hidden checks test; and "safer" does not say what the limiter gains or what the cap gives up.
