<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-08 An AI item revealed by the statement lock needs a GAP region around a theorem header

Status: resolved 2026-12-01 by the owner (DECISIONS/0006 #8). Not blocking. Recorded 2026-12-01 by the chapter 08 lead.

## Evidence

`chapters/08-induction/chapter.json` plans `08-ai1` with `revealed_by: statement-lock`: an assistant "proves" `requests n = 2 * n + 1` for every `n`, but its theorem carries a hidden bound `(h : n < 100)` and its helper is proved by `decide` over `n < 100`. Two shapes were tried on a scratch copy (`./prove --root <scratch> check 08-ai1`):

1. The assistant's theorem shipped in a `-- @shipped` region: the starter run itself fails its frame ("starter state not as expected: you changed the statement of `requests_formula`"), so the item cannot start in a starter state.
2. A proof region `g1` whose body starts at the theorem header (`theorem requests_formula (n : Nat) : requests n = 2 * n + 1 := by` then `sorry -- GAP`): the starter is in its starter state, `reconstructChallenge` keeps the solution's header, and when the learner pastes the assistant's two theorems over the region the check prints

```text
statement-lock: statement was changed: expected `∀ (n : Nat), RetryCount.requests n = 2 * n + 1`, found `∀ (n : Nat), n < 100 → RetryCount.requests n = 2 * n + 1` (it mentions `LT.lt`, `instLTNat`, which the given statement does not use). Only the proof is yours; restore the statement exactly as given (line 17, requests_formula)
```

Shape 2 works with the engine as it is, but AUTHORING §7.6 says "Proof gaps enclose proof bodies only (after `:= by` or `:=`), so the overlay rule doubles as a textual statement lock."

## What the chapter does now

`08-ai1` uses shape 2 (the AI-item builder confirms it with `./prove dev gen --check` and `--reference`). The statement lock (check 7) is the real lock, so nothing is weakened: a learner who changes the header inside the region fails check 7 exactly as shown.

## Request

Rule whether a proof region may start at the declaration header in AI and review items (shape 2), or name the intended way to make a "statement-lock" reveal (`./prove ai-check --against`, which lands before 26-05, would be the other route).

## Fixer round 1

The item now states a list-length contract, `theorem attempts_length (n : Nat) : length (attempts n) = 2 * n + 1`, and the assistant's theorem adds `(h : n < 100)` as before. Shape 2 is unchanged. On a scratch copy with the §1 rows, pasting the assistant's theorems prints `statement-lock: statement was changed: expected \`∀ (n : Nat), RetryCount.length (RetryCount.attempts n) = 2 * n + 1\`, found \`∀ (n : Nat), n < 100 → RetryCount.length (RetryCount.attempts n) = 2 * n + 1\` …`. The region still starts at the header, pending the ruling asked for above.

## Owner ruling (2026-12-01)

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #8).** Accepted as a narrow exception to §7.6 (amended): in an AI item revealed by `statement-lock`, or a review whose flaw is a changed statement, a proof region may start at the header of one locked theorem, with the header the same in starter and solution and no other declaration in the region. Check 7 is the lock on that header. `08-ai1` keeps shape 2; notes that say "pending the ruling" can go.

## Engine owner, owner rulings 0006 (2026-12-01)

**Owner ruling 0006 #8 (optional lint), engine answer (2026-12-01).** Not built this round. A `dev gen` lint that allows a proof region to start at a theorem header only in an AI item revealed by `statement-lock` or a review would fail items that already open regions at headers (chapter 05's gate, the selftest course); they must move first. Estimate: about 10 lines in `Prove.lintItems`, with a `revealed_by` read from the item README.
