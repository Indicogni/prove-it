<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 20-03-ex2 · maintainer notes

- g1: `simp [bump]` (the lead spike; `Std.HashMap.getD_insert_self` is a simp lemma). `grind [bump]` also closes it, and so does the two-step worked proof of `examples/ClientCounts.lean`.
- g2: `simp [bump, Std.HashMap.getD_insert, h]`. After `simp only [bump, Std.HashMap.getD_insert]` the goal is the `if (c == d) = true then … else …` of the lemma's right side; `simp [h]` decides it (`beq_iff_eq` needs `LawfulBEq`, which `deriving DecidableEq` gives). `Std.HashMap.getD_insert` is not a simp lemma, so `simp [bump, h]` leaves the `insert` in the goal (unsolved) and warns that `h` is unused.
- g3: `decide` (DecidableEq on `ClientId`).
- Wrong answers walked (AUDIT-LOG/20.md, 20-03): `simp [bump, h]` for g2 (unsolved); the solution with `ClientId` changed to `deriving BEq, Hashable` (outside the GAPs, so the overlay rule refuses it; on a scratch copy of the file the two `simp` calls are unsolved, as in `demos/HashMapDerivedBEq.lean`).
