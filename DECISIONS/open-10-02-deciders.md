<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-10-02 Lesson 10-02 (deciders): constant links, lesson links and deviations from the brief

Status: resolved 2026-12-01 by the chapter 10 fixer (round 3, below): §1 and the open rows of §4 are applied; no open request. Not blocking: every item passes today, and the lesson builds with no 10-02 error. Recorded 2026-12-01 by the 10-02 lesson builder. The lesson does not edit `chapter.json`, `figures/figures.json`, the README or the lead's demos. Site requests resolved 2026-12-01 by the site owner (5; a note under each).

## 1. `{{name}}` for the 10-02 constants

**Evidence.** `node site/build.mjs` on the first draft of `chapters/10-automation/lessons/02-deciders-decide-decidable-omega.md`:

```text
error    chapters/10-automation/lessons/02-deciders-decide-decidable-omega.md:144  unknown constant in {{name DecidableEq}}
error    chapters/10-automation/lessons/02-deciders-decide-decidable-omega.md:152  unknown constant in {{name DecidablePred}}
error    chapters/10-automation/lessons/02-deciders-decide-decidable-omega.md:152  unknown constant in {{name Nat.decEq}}
```

The three constants are proposals in `chapter.json` (10-02 `constructs`), waiting on rows in `generated/schedule.constructs.json` (`DECISIONS/open-10-integrator-requests.md` §1).

**What the lesson does now.** It writes them as code spans in REASON ("`DecidableEq` says …", "`DecidablePred` says …", "`Nat.decEq` is …"), each next to its pinned `#check` card from `demos/DeciderCards.lean`.

**Request.** When the rows land, replace the three code spans in the "`decide`, opened" section with `{{name DecidableEq}}`, `{{name DecidablePred}}` and `{{name Nat.decEq}}` (restore table, §4).

## 2. `{{lesson}}` links to lessons that did not build yet

**Evidence.** The build refused `{{lesson 10-01}}` ("unknown lesson") while 10-01 did not build; 07-05 does not exist yet.

**What the lesson does now.** RECALL writes "lesson 07-05" and "lesson 10-01" as plain text.

**Request.** Turn both into `{{lesson …}}` once those lessons build (§4).

## 3. Deviations from the brief, and why

| Brief | Built | Reason |
|---|---|---|
| Core math `exercises/02-ex2m-is-221-prime`, GAP `not_prime_221` | `exercises/02-ex2m-is-187-prime`, GAP `not_prime_187` (divisor 11); `prime_101` instead of `prime_13` | The lesson's math example ("is 91 prime?", `examples/NotPrime.lean`) proves `¬ Prime 221` by naming 13, as the brief asks; an exercise on 221 would be answered on the page. 187 also stops `decide` at the recursion limit (learner walk below). |
| Core code GAPs `codes_at_least_429` / `code_of_mem` (`429 ≤ s.code`) | `codes_below_600` / `code_below_600` (`s.code < 600`) | Gate 10 locks `retryable_ge : ∀ c ∈ retryable, 429 ≤ c` (`gate/ToolTerritory.lean`); the exercise avoids the same fact on another type. |
| Warm-up `(h : n % 4 = 1) : n % 2 = 1` | `mod_five_of_mod_ten (h : n % 10 = 7) : n % 5 = 2` | Gate 10 locks `odd_of_mod_four (h : n % 4 = 3) : n % 2 = 1`. |
| Warm-up `7 ∣ 91`, `shouldRetry ⟨503⟩ = true` | `9 ∣ 117`, `shouldRetry ⟨404⟩ = false` | `7 ∣ 91` is in the lab (`examples/Territory.lean`) and `shouldRetry_503` is the worked proof of the code Core item. |
| Lab `(x : Nat) (h : x * 3 = 12) : x = 4`, `(n % 4 = 3) → n % 2 = 1` | `solve_linear (h : 5 * x + 2 = 17) : x = 3`, `mod_three_of_mod_six (h : n % 6 = 5) : n % 3 = 2`, `¬ Prime 57` | `./prove dev facts --only 10` flagged `Territory.solve_times_three` as a leak of the gate's `ToolTerritory.solve_times_three`; the remainder goal avoids the gate's `odd_of_mod_four`. |
| Example `RetryList` proves `∀ s ∈ retryable, 429 ≤ s.code` | proves `too_many_or_server : ∀ s ∈ retryable, s.code = 429 ∨ 500 ≤ s.code` | Same gate statement as above. |
| `:::from-math` with a Mathlib live link | words only: "Mathlib's `norm_num` (lesson 31-03) settles prime claims such as the ones `decide` stops on here" | `DECISIONS/open-10-integrator-requests.md` §4: the live file does not pass yet. |

Gate leak check after the changes: `./prove dev facts --only 10` prints no `problem:` line for `Territory`, `RetryList` or `NotPrime`.

## 4. Restore table

| When | File | Change |
|---|---|---|
| 10-02 constant rows land | `lessons/02-deciders-decide-decidable-omega.md`, "`decide`, opened" | code spans → `{{name DecidableEq}}`, `{{name DecidablePred}}`, `{{name Nat.decEq}}` |
| 10-01 and 07-05 build | same file, RECALL | "lesson 10-01" → `{{lesson 10-01}}`, "lesson 07-05" → `{{lesson 07-05}}` |
| `math/chapters/10-automation/live/PrimeByNormNum.lean` passes | same file, `:::from-math` | add `{{live 10-automation/live/PrimeByNormNum}}` after the `norm_num` sentence |

## 5. A build warning the lesson keeps

`:::misconception M3 is not tested by a commit in this lesson`. M3 is a revisit at 10-02 (its first placement is 03-01); the brief asks for a callout, card or practice line, and the callout sits in REASON after the `if` section. Commit b's distractor `if p` on a `Prop` is tagged M48, its first placement, which the brief requires. No change requested unless the integrator wants revisit callouts exempted from the warning.

**Chapter applied (integrator, 2026-12-01).** §4 row "10-01 and 07-05 build": 10-01 builds now. RECALL links `{{lesson 03-01}}`, `{{lesson 08-04}}` and `{{lesson 10-01}}`. The 07-05 card was replaced: `recall` listed `07-05-b`, which is about `calc` chains, while the prose promised a card on `omega`. 10-01 already recalls `07-05-a`, so `recall` is now `[03-01-a, 08-04-b, 10-01-a]`. Card 08-04-b says what an `omega` report does and does not tell you, which is what this lesson's read-the-error teaches. The other rows (constants, the live file) are still open.

**Site owner, 2026-12-01: resolved.** A callout at a revisit (an earlier placement of the tag, or a placement noted "revisit") no longer warns "not tested by a commit".

## Chapter fixer round 3 (2026-12-01): resolved

- **§1 and §4 row 1: resolved.** The 10-02 rows landed; "`decide`, opened" now writes `{{name DecidableEq}}`, `{{name DecidablePred}}` and `{{name Nat.decEq}}` (each renders as a reference link).
- **§4 row 3: resolved.** `math/chapters/10-automation/live/PrimeByNormNum.lean` exists in the math package (theorems `not_prime_221` and `prime_173`, each `by norm_num` on Mathlib's `Nat.Prime`); `cd math && lake env lean chapters/10-automation/live/PrimeByNormNum.lean` exits 0 with no message, and `#print axioms` on a scratch copy shows `propext` (221) and `propext, Classical.choice, Quot.sound` (173). The `:::from-math` fold ends with `{{live 10-automation/live/PrimeByNormNum}}` after the `norm_num` sentence.
- **`omega` wording** (`open-11-integrator-requests.md` §5): REASON's "`omega`, opened" now says `omega` usually proves a true claim built from what it reads, not always, citing `chapters/11-stuck/demos/RemainderSplit.lean`; the `OmegaTerritory.lean` docstring ("What `omega` usually proves") and CONCEPTS 10-02 say the same. REASON stays at 1,600 words (lint count) after trimming four sentences.
