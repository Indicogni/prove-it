<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 2, classify: answers

Every claim below about what Lean does is a declaration or a check in `ClassifyEvidence.lean`, next to this file, which builds on the course's Lean version, except two that are about the course's checks rather than about Lean: question 5 (run `./prove axioms` on `checkpoints/CP2-after-12/spec/twin/audit/pr1/TotalDvd.lean`, which declares an axiom and builds with no warning, and read what it lists) and question 10 (swap two hypotheses of any locked theorem and run the item's check). Each answer names the lesson to revisit if you missed it.

**1. (d), a missing lemma.** The `#eval` runs found no counterexample, so (a) and (b) are unlikely, and the claim is in fact true: dividing rounds down, so `a / b` full crates hold at most `a` readings. `omega` reads division only by a fixed number. Here the divisor `b` is a variable, so `a / b` is an unknown number to it, and so is its product with `b`; nothing ties either one to `a`. Its "counterexample" is about those unknowns, not about any real `a` and `b`. Next: a fact about the term it cannot read, a library lemma about `a / b * b` (search for it: `Nat.div_mul_le_self`). Lessons 11-01 (telling (c) from (d)), 10-02 (what `omega` reads), 11-03 (find the lemma).

**2. No.** From `t ≤ 17`, `t` is less than 24, so `t % 24` is `t` itself, and `t` would have to be 20, which breaks `t ≤ 17`. The hypotheses clash, and a theorem with them is about nobody: it holds whatever it concludes. `omega` derives `False` from the three. Lesson 12-02 (vacuity and witnesses).

**3. `omega`.** The statement is linear in its variables: sums and multiplication by the fixed number 2. `decide` cannot help: the `∀` ranges over every natural number, so there is no finite computation for it to run, and Lean finds no way to decide it. Lesson 10-02 (deciders and their territory).

**4. No, it survives.** For every list, `([] : List Nat).length` is 0, which is at most `xs.length`. The statement only bounds the size of the result, its shape half. It says nothing about which elements must be there, its content half. A spec that a do-nothing function meets has no content half. Lessons 12-01 (shape and content), 12-04 (mutants and kills).

**5. Axioms.** The build is green and there is no warning: a declared `axiom` produces neither. `./prove axioms` (or `#print axioms` on the theorem) lists `slot_bound` beside the standard three, and that is the first rung where it shows. Lesson 12-05 (the trust ladder).

**6. (b), a false statement.** The two `#guard`s are a counterexample: for `[1, 2]`, the reversed list starts with 2 and the list starts with 1. No proof exists. Fix the statement (for example, the first element of the reverse is the last element of the list), not the proof. Lessons 11-01, 11-02 (find the counterexample first).

**7. Yes: `n = 0`.** On `Nat`, `10 / 0` is 0, a junk value, and `0 ≤ 5`. So both hypotheses hold at `n = 0`, and only there: for `n` from 1 to 5, `10 / n` is at least 2. A statement with these hypotheses is about the single input where the division has no meaning on paper. Lessons 12-03 (junk values), 12-02 (witnesses).

**8. Neither.** `omega` fails: `n * n` is a product of two variables, which it treats as an unknown number. `decide` fails before it starts: the `∀` ranges over every natural number, and Lean finds no decision procedure for it, so it reports that it cannot find one. Instead: an induction on `n` (in the step, rewrite `(k + 1) * (k + 1)` into a sum, then `omega` reads it), or a library lemma found by search (`Nat.le_mul_self`). Lessons 10-02, 11-03 (find the lemma), 08-01.

**9. Yes, at `n = 10`.** The second clause says `n ≤ 10 → f n = n`; at `n = 10` the wrong version returns 9, not 10. The real cap, `min n 10`, meets both clauses. Lesson 12-04 (mutants and kills).

**10. The statement lock.** It compares your statement with the protected one piece for piece, after Lean has read both, not by meaning. With the hypotheses swapped, the two statements are built in a different order, so the lock refuses the edit (the names of the hypotheses would not matter; their order does). That is by design: deciding whether two statements mean the same thing is a proof in general, and a lock that accepted "the same meaning" could be talked into accepting a weaker one. Lesson 12-05 (the upper rungs).
