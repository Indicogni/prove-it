---
id: 45-01-ex2m
tier: core
minutes: 8
lesson: 45-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The library had it

Two natural numbers are **coprime** when their only common divisor is 1; Lean writes `Nat.Coprime a b`. A classical fact: if coprime `a` and `b` both divide `n`, then `a * b` divides `n` (`∣` is read "divides" and typed `\mid`). An assistant proved it by hand. It wrote `n` as `a * k`, used coprimality to show that `b` divides `k`, wrote `k` as `b * j`, and finished with `omega`. Its file is `audit/HandProof.lean` (provenance: curated, written by the course to show one realistic mistake). In `LibraryHadIt.lean` the statement is locked, with a witness under it, and the proof is yours.

1. Run the assistant's file as it is:

   ```sh
   ./prove check chapters/45-proofs-in-an-ai-world/exercises/01-ex2m-the-library-had-it/audit/HandProof.lean
   ```

   Which line fails, and what does the message list under "where"? Lesson 10-02 says how `omega` treats a product of two variables. Is the assistant's mathematics wrong, or only its last tactic?
2. Before you repair six lines by hand, run the baseline of lesson 45-01: in the GAP of `LibraryHadIt.lean`, put `exact?` and read what it prints.
3. Write the proof the search found, without the search tactic, delete the `-- GAP` comment at the end of the `sorry` line (keep the `>>>` and `<<<` lines), and run `./prove check 45-01-ex2m`.

The search tactics (`exact?`, `apply?`, `rw?`, `simp?`, `show_term`, `try?`) are refused in the answer: keep the name you found. A repair of the assistant's last line by hand also passes; compare its length with the library's line, and note in `NOTES.md` which one you would rather maintain. The supplied witness applies your theorem at `a := 2`, `b := 3`, `n := 6` and must keep passing.

On the math path you may also try Mathlib's `hint` on the same statement in `math/my-proofs/` (a file that starts with `import Mathlib`); this item itself runs in the core package, where the result already lives.

Repo path: `chapters/45-proofs-in-an-ai-world/exercises/01-ex2m-the-library-had-it/LibraryHadIt.lean`

Done when: `./prove check 45-01-ex2m` prints "goal met: pass".
