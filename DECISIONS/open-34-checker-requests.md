<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-34 Checker requests from fixer round 2 (chapter 34)

Status: engine side triaged 2026-12-08, engine requests resolved 2026-12-08 (Mastery pre-flight) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open, not blocking. Recorded 2026-12-02 by the chapter 34 fixer (round 2). Each section has the evidence, what the chapter does now, and the request. Owner: engine.

## 1. `names_used` and `tactics_require` count text that does not contribute to the proof

Evidence. A reviewer of round 2 passed 34-02-ex1 with a proof whose `Finset.sum_range_succ` sat in a dead line, `have _h := Finset.sum_range_succ (fun i => 2 ^ i) n`, while `rw [Nat.geomSum_eq (le_refl 2)]` and `omega` closed the goal: `names_used` was satisfied by the occurrence. The same holds for `tactics_require` (AUTHORING §5: "each listed tactic must occur in the learner's part of that theorem"): a `fin_cases` line whose goals are then ignored would satisfy 34-05-ex1's requirement.

What the chapter does now. 34-02-ex1 forbids the bypass by absence instead: its `imports` are `Init` and `Mathlib.Algebra.BigOperators.Group.Finset.Basic`, and `forbid_constants` lists `Nat.geomSum_eq` and `Nat.geomSum_lt`. On a scratch copy (`.prove-out/scratch/fix34r2/course`, deleted after) the dead-`have` bypass now fails: "goal not met: expected pass, got an error in your file (unknown constant, see above)". The `check.toml` comments of 34-02-ex1 and 34-05-ex1 now say the checks read occurrence, not contribution.

Request. Make `names_used` and `tactics_require` look only at constants and tactics that contribute to the final proof term (for example, constants reachable from the kernel-checked value, and tactic steps whose goals lead to it), or document the occurrence semantics in AUTHORING §5 so item authors design around it.

## 2. A search tactic left in a Core item passes

Evidence. 34-04-ex2 keeps `exact?` on, because finding `Finset.sum_le_sum` is the skill. On the scratch copy, the bound proved as `rw [← G.sum_degrees_eq_twice_card_edges]`, `rw [← smul_eq_mul, ← Finset.card_univ, ← Finset.sum_const]`, `exact?` passes: "goal met: pass, checked by the kernel against the locked statement (… tactics within the 34-04 policy)", with the information message "Try this: [apply] exact Finset.sum_le_sum fun i a => h i". The learner never has to read the name it found.

What the chapter does now. The 34-04-ex2 README and hint 2 say to replace every `exact?` by the line it prints before the item is done.

Request. In Core, Stretch and gate items, report a search tactic (`exact?`, `apply?`, `rw?`, `hint`) that is still in the learner's part as a failed check (or at least a warning) with the message "replace `exact?` by the line it printed", so a pass means the learner pasted and read the lemma.

## Engine owner resolution (branch fixes, 2026-12-02)

- §2: resolved (open-33-requests.md §7).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 `names_used` half **resolved 2026-12-08** (the elaborated proof after dead-binding removal, rows 291, 292): a dead `have _h := Finset.sum_range_succ …` no longer satisfies it. The `tactics_require` half: **deferred, later**, documented instead: a required tactic counts when it runs on a goal of the theorem (regression red team), not when its goals lead to the final term. Reason: tracing which tactic steps contribute needs the info-tree goal graph, and the forbid-by-absence workaround holds. §2 done.
