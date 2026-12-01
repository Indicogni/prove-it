<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 1 paper rubric

**A complete answer contains these parts.** If one is missing, reread the lesson named in
brackets, then rewrite that part. The claims are checked in `PaperEvidence.lean` in this folder.

## Proof 1

1. **The arbitrary n first.** "Let n be a natural number with n > 0", arbitrary: the proof does
   not choose it. [06-01]
2. **The witness, in terms of n.** "Take m = 2n" (or any other multiple larger than n, such as
   n + n or 3n), chosen after n, so it may depend on n. A fixed m, chosen before n, cannot work.
   [06-04, 06-05]
3. **Both properties, each with its reason.** n divides 2n, because 2n = n · 2 (the c of the
   definition is 2). And n < 2n, because 2n = n + n and n > 0. [03-04, 06-04]
4. **Where n > 0 is used:** in n < 2n, and only there. [04-03]
5. **Why the hypothesis is needed.** At n = 0 the claim fails: the only multiple of 0 is 0 (0 · c
   is 0 for every c), and 0 < 0 is false (`zero_has_none`). [05-05]

**A model answer.** *Let n be a natural number with n > 0. Take m = 2n. Then m = n · 2, so n
divides m. And m = n + n, which is greater than n because n > 0. So m is a multiple of n larger
than n. Without the hypothesis the claim fails at n = 0, whose only multiple is 0.*

## Proof 2

6. **One line per link, each with a reason.** s(a + 6) = s((a + 3) + 3), because a + 6 and
   (a + 3) + 3 are the same number (6 = 3 + 3, and addition can be regrouped); = s(a + 3), by the
   hypothesis applied at n = a + 3; = s(a), by the hypothesis applied at n = a. [07-05]
7. **The first use is at a + 3, not at a,** because the hypothesis rewrites s(n + 3) into s(n),
   and the term in front of it is s((a + 3) + 3), whose n is a + 3. [06-01, 07-02]
8. **The `rfl` link** is a fact about numbers a reader can check: a + 6 = (a + 3) + 3. "By rfl" or
   "by computation" is not a reason on paper. [07-01]

## Part 3

9. Proof 1 asked for the order of choices and for each property's reason, both of which Lean
   checks; proof 2 asked for the arithmetic fact behind the `rfl` link and for the value at which
   each use of the hypothesis is made, which the Lean term states only as `h (a + 3)` and `h a`.
   Any two sentences that name those things are complete. [03-04, M84: being able to do it in
   Lean is not the same as being able to write it on paper, in either direction]

**A weak answer:** "Take m = 2. Then n divides 2 and n < 2." / "s(a + 6) = s(a) by the repeat
rule."

**Why it is weak:** m = 2 is chosen before n and does not depend on it, so it fails for n = 3:
3 does not divide 2. And one application of the rule moves only three retries: the calculation needs
two applications, at two different values.
