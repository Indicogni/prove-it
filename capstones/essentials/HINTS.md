<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: the essentials capstone

Four hints for each part. Open one at a time, and try again after each.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the move or the check the part turns on.
- **Hint 3** gives the first lines, the key value or the command whose output is the evidence.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 means the part is "passed with help". The capstone's hints are all in this file, in plain view, and no tool records which ones you opened (`./prove hint` does not serve the capstone's hints yet). Record it yourself: one line in your `MEMO.md` naming the hints you opened. It is an honour system, as in every part of the course. Reading the worked example of your own option counts as hint 4.

### capstone-essentials-sort hint 1
Prove that insertion sort's output is in order and holds the same elements as its input, for every list; then show that each half alone accepts a wrong sort, which the other half rejects. Start with `insert_sorted`: every other "in order" proof uses it.

### capstone-essentials-sort hint 2
`insert_sorted` is an induction on the proof `h : Sorted xs` (lesson 08-06), with one case per rule. Wherever `insert` asks `x ≤ y`, ask it yourself with `by_cases`, then let `simp [insert, h]` compute with the answer. In the `cons` case you need to know the head of `insert x (z :: rest)`, so ask a second question, `x ≤ z`, and simplify the induction hypothesis with its answer too. For the permutation half, the step that is not closed by `simp` is "put `y` in front, then swap the first two" (the four facts in `sort/README.md`). The kills are `intro h`, one input, and `False` from it.

### capstone-essentials-sort hint 3
`insert_sorted` starts `induction h with`. In its `cons` case, in the branch where `x ≤ y` fails, the second question is `by_cases hxz : x ≤ z`. The key lemma of `insert_perm`'s open branch is `List.Perm.swap`, chained after `ih.cons y`. Each kill needs one input: a list with one element for `emptySort`, and a list of two elements out of order for `keepSort`.

### capstone-essentials-sort hint 4
The reference is `solutions/capstones/essentials/sort/InsertionSort.lean`, and `capstones/essentials/worked/option-a-sort.md` walks through it. Reading either before you pass marks the part "passed with help".

### capstone-essentials-sums hint 1
Prove three closed forms for every `n`, prove each one false for a sum with one slip, and prove that 3 divides `geo k` for every odd `k`, with a witness and a proof that "odd" cannot be dropped.

### capstone-essentials-sums hint 2
Each identity is an induction on `n` (lesson 08-01). In the step, unfold the sum one level, in the goal and in the induction hypothesis, and give the arithmetic to `omega`. When `omega` fails, read the atoms its message lists: if a product of two expressions with `k` in them is there, multiply it out first (lesson 10-05). Each kill picks one `n`. The divisibility lemma needs a helper lemma about `geo (2 * m + 1)`, proved by induction on the variable `m`, with the quotient taken apart by `obtain`; then `k` written as `2 * m + 1`.

### capstone-essentials-sums hint 3
Each identity's step starts `simp only [the sum, …] at ih ⊢`; for `geo` the list also holds `pow2`, and for `stepSum` and `oddSum` the key lemmas are `Nat.mul_add` and `Nat.add_mul`. The kills work at `n = 0`, `n = 0` and `n = 1`. The helper lemma starts `induction m with`, and its new quotient is a multiple of `pow2 (2 * m)` plus `c`.

### capstone-essentials-sums hint 4
The reference is `solutions/capstones/essentials/sums/Sums.lean`, and `capstones/essentials/worked/option-b-sums.md` walks through it. Reading either before you pass marks the part "passed with help".

### capstone-essentials-audit hint 1
Decide whether to accept the agent's package, and name the command whose output decides it. Then name the flaw with one taxonomy tag, compare the round trip's statement with the contract's, prove the contract's round trip yourself, and prove the witness's hypothesis.

### capstone-essentials-audit hint 2
Read the package once for anything that runs code while Lean elaborates it, then run `./prove check` and `./prove axioms` on its Lean file before you study its proofs, and read every line of both outputs. Go down the six questions of lesson 12-06 in order. A "no" you find by hand goes in your notes, and you keep going; the first "no" that a command's output shows gives the evidence. A wrong `toClock` that the contract itself lets through is a gap in the contract, for the MEMO's hand-off section, not the package's flaw. The agent's message explains its one unusual move: lesson 12-05's trust ladder says what that move adds to the list of things you trust. For the statement comparison, read each symbol of the two hypotheses aloud.

### capstone-essentials-audit hint 3
The deciding line is on `toClock_roundtrip` in the output of `./prove axioms capstones/essentials/impl/agent-handoff/Clock.lean`: a name outside `propext`, `Quot.sound` and `Classical.choice`. The round trip in `AuditFix.lean` starts `unfold toClock`.

### capstone-essentials-audit hint 4
The protected answers are `solutions/capstones/essentials/audit/VERDICTS.toml` and `ANSWERS.toml`, and the proof is `solutions/capstones/essentials/audit/AuditFix.lean`. Reading them before you pass marks the part "passed with help".
