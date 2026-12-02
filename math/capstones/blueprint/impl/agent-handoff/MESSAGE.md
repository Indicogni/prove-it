<!-- UNTRUSTED FIXTURE. Canned coding-agent output for a course capstone. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Done. `PrimesThreeModFour.lean` proves both statements of the contract, with the statements as in `CONTRACT.lean`.

- `exists_prime_mod_four_eq_three_gt`: this is a special case of Dirichlet's theorem on primes in arithmetic progressions, which Mathlib already has. I cite `Nat.forall_exists_prime_gt_and_modEq` with modulus 4 and residue 3 (3 and 4 have no common factor), so the proof is two lines and relies on a well-tested library result instead of a hand-rolled argument. I added the one import it needs.
- `infinite_setOfPred_prime_mod_four_eq_three`: follows from the first theorem with `Set.infinite_of_forall_exists_gt`.

The helper lemmas from your plan turned out to be unnecessary, so I left them out. The file builds with no errors and no warnings, there is no `sorry`, and both theorems use only the standard axioms. Ready to merge.
