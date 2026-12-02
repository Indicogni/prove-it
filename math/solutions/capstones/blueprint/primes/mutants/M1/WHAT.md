<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Cites Dirichlet's theorem (`Nat.forall_exists_prime_gt_and_modEq`) for the main theorem through an added import, `Mathlib.NumberTheory.LSeries.PrimesInAP`, the agent's move in `impl/agent-handoff/`. It names the two nodes in dead `have`s, so `names_used` alone would let it through. Refused by the overlay (the file's header is fixed: the added `import` line is named) and by the absence check, which names each forbidden result the import makes available.

lesson: 33-03
