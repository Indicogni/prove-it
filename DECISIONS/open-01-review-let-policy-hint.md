<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-01-review: the `let` policy message suggests `have` where it does not help

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open (not blocking). Owner: engine.

**Evidence.** On a scratch copy, the 01-review region written as `def refund (paid fee : Nat) : Int :=` with the body `let diff := paid - fee` then `diff` gives (`./prove --root <scratch> check 01-review`):

```
policy: `let diff := paid - fee` (`let-term`) is not available yet at lesson 01-06: it is introduced in 02-06; a term `have h : T := v; e` (introduced in 04-04) does the same job here (line 16, Refund.refund)
```

`have` is not available at 01-06 either, and in this file it does not do the same job: a difference named before the result type is known is computed in `Nat` (`demos/NatInsideInt.lean`, `refundNamed`), so the team's test `refund 30 50 == -20` still fails.

**What the chapter does now.** Nothing; the review's hints and answer steer to the result type, and `REVIEW-ANSWER.md` names the `let` trap.

**Request.** Suggest an alternative construct only when it is introduced at or before the item's lesson, or drop the "does the same job here" clause for `let-term`.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved.** The `let`/`have` alternative is suggested only when the `have` tactic is itself available at the item's lesson (`tools/Grade/Policy.lean`); at 01-06 the line ends after "introduced in 02-06".
