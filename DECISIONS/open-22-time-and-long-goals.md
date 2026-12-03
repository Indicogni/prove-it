<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-22 Gate time, lesson time from the pilot, and the goal-length warning under `#decl`

Status: open. Not blocking. Recorded 2026-12-02 by the chapter 22 fixer, from two accepted findings of the branch review ("Gate 22 is a difficulty spike", engineer-software-branch; "goals longer than 12 lines", site-qa-branches).

## 1. Gate minutes (done; the pilot confirms them)

The reference learner regions (non-comment lines inside `GAP` regions of the protected solutions) measured on 2026-12-02:

| Gate | Reference lines | Minutes before | Minutes now |
|---|---|---|---|
| Gate 20 (`ConfigCheck.lean`) | 47 | 45 | 45 |
| Gate 22 (`Peak.lean`) | 99 | 45 | 90 |
| Gate 22 twin (`FirstMatch.lean`) | 75 | 45 | 75 |
| Gate 26 (`ConfigCommit.lean`) | 61 | 45 | 75 |
| Gate 26 twin (`TokenRing.lean`) | 61 | 45 | 75 |

The review offered two fixes: raise the minutes to 75-90, or split each gate (Gate 22's `IsMaxOf` tests and the init obligation as a Warm-up; one conjunct of Gate 26's `Inv` supplied). The minutes were raised and the gates kept whole: a split changes what each gate grades (Gate 26's inductive strengthening is the skill it certifies), and the grading files, mutants and vacuity witnesses would all need a new review. If the pilot's median time for Gate 22 or Gate 26 is still above the stated minutes, the split is the next step.

**Request (pilot).** Time Gate 22, Gate 26 and their twins in the first pilot and record the median beside the stated minutes.

## 2. Lesson minutes over 4,800 words (pilot)

The lessons of the software branch whose source is over 4,800 words (`wc -w` on the Markdown, 2026-12-02, after this round's bridge in 22-03): 21-03, 22-02, 22-03, 23-04, 25-01, 25-02, 26-01, 26-02, 26-03. Their stated minutes come from the build's reading-time floor (§3.4), which counts on-clock words only, not folds, code or the time spent in the lab.

**Request (pilot).** Time these lessons in the first pilot and re-stamp `minutes:` from the measured medians.

## 3. The goal-length warning reads every declaration of a theater file (site)

**Evidence.** `site/build.mjs` (`renderLab`, the `proof-theater` branch) warns on every step of every declaration in the states file, `t.st.decls`, even when `model=<key>#<decl>` opens the lab on one declaration. On 2026-12-02 the build reports 76 such warnings in branch lessons. Per declaration (from `generated/states/`):

| Lesson | Opens on | Long goals in that declaration | Long goals elsewhere in the file |
|---|---|---|---|
| 22-02 | `ChargeCapped.charge_capped` | 0 | 4 (`wp_sound`, copied from `TinyLang`) |
| 22-03 | `RetryInvariant.retry_exact` | 0 | 24 (`loop_rule` and `wp_sound`, copied) |
| 22-04 | `BsearchComplete.bsearch_complete` | 29 | 10 (`bsearch_sound`) |
| 26-02 | `LeaseChecker.replay_reach` (now `#replay_reach`) | 9 | 0 |

The chapter's files are standalone (no file imports another), so each file that uses the rules carries a byte-for-byte copy of `TinyLang`'s blocks and their long goals.

**Request (site).** When the lab names a declaration, warn only on that declaration's steps. That leaves the warnings that point at a reader's view: 22-04's `bsearch_complete` (a theorem with eleven hypotheses before `fun_induction` adds the case's own, so its goals cannot fit in 12 lines without changing the lesson's proof) and 26-02's `replay_reach`. Both lessons' captions now name the case to choose in the case menu, and "Show all hypotheses" is off by default in `site/assets/labs/proof-theater.js`.
