<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-07 The registry rows of `rwa` and `rw` describe older Lean behaviour

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (tactic registry owner). Recorded 2026-12-01 by the chapter 07 round-2 fixer. Not blocking: the chapter's prose and cards no longer depend on these rows.

## Evidence

1. `generated/tactics.core.json`, row `rwa`: meaning "rewrites, then closes the goal with assumption", fails "fails when assumption fails afterwards". On the pin (v4.36.0) `rwa [rules] at h` closes the goal with `h` itself, compared up to computation (`isDefEq` at default transparency), and never searches the other hypotheses: `Lean/Elab/Tactic/Rwa.lean`, `closeUsingFVar`. Only the form without `at` runs `assumption`. Pinned in `chapters/07-equality/demos/RwaUsesItsHypothesis.lean`:

   ```
   example (a b : Nat) (h : a = b) (h1 : a + 1 = 5) (h2 : b = 7) : b = 7 := by
     rwa [h] at h1
   ```

   fails with "Type mismatch: The rewritten hypothesis h1 has type b + 1 = 5 but is expected to have type b = 7", although `h2` is the goal. The docstring in `Init/Tactics.lean` says the same: "`rwa [rules] at h` instead rewrites the type of `h` and tries to close the main goal using `h`". The multi-location form `rwa [rules] at h₁ h₂` is deprecated on the pin ("use `rw [rules] at ... <;> assumption` instead").
2. Rows `rw` and `rw-at`: fails "did not find instance of the pattern". On the pin the message is "Tactic `rewrite` failed: Did not find an occurrence of the pattern" (`chapters/07-equality/demos/RwSeesSyntax.lean`, `BinderFence.lean`, `CalcEveryLink.lean`).

## What the chapter does now

Lesson 07-03 ("rwa: rewrite, then look"), card 07-03-b, `CONCEPTS.md`, `HINTS.md` (07-03-ex1 hint 2) and the 07-03-ex1 README state the pinned behaviour and quote the demo. The chapter does not quote either registry row.

## Request

- `rwa`: meaning "rewrites; with `at h`, closes the goal with the rewritten `h` (up to computation), without it, with `assumption`"; fails "`at h`: \"Type mismatch: The rewritten hypothesis …\" when the rewritten `h` is not the goal".
- `rw`, `rw-at`: fails "\"Did not find an occurrence of the pattern\"".

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved.** `tools/registry/tactics.core.json`: `rwa` meaning "rewrites; with `at h`, closes the goal with the rewritten `h` (up to computation), without `at`, with `assumption`", fails "with `at h`: \"Type mismatch: The rewritten hypothesis …\" when the rewritten `h` is not the goal"; `rw` and `rw-at` fail "\"Did not find an occurrence of the pattern\"". `generated/tactics.core.json` regenerated.
