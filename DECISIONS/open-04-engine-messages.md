<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-04 Grader messages that mislead in chapter 04

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine owner). Recorded 2026-11-30 by the chapter 04 fixer (round 1). Not blocking; chapter files work around each one. The chapter does not edit `tools/`.

## 1. The statement-lock message names the doc comment's line, not the theorem's

**Evidence.** On a scratch copy, with `chapters/04-the-proof-state/exercises/06-ex1-fix-the-names/FixTheNames.lean` laid out as before round 1 (the GAP region enclosing the theorem header) and the learner's statement changed to `canComment → signedIn → canShare`, `./prove --root .prove-out/fix04/scratch check 04-06-ex1` prints:

```text
  statement-lock: statement was changed: expected `∀ (signedIn canComment canShare : Prop), (canComment → signedIn → canShare) → signedIn → canComment → canShare`, found `…`. Only the proof is yours; restore the statement exactly as given (line 23, may_share)
```

Line 23 is the first line of the doc comment `/-- The share rule asks … -/`; `theorem may_share` is on line 26.

**What the chapter does now.** Every chapter 04 GAP opens after `:= by` or `:=`, so a learner cannot change a statement without also breaking the overlay; the lesson text names lines by content.

**Request.** Report the line of the declaration keyword (the `theorem` token), or both ("line 26, may_share; its doc comment starts on line 23").

## 2. "keeps one unused" printed when two are kept

**Evidence.** `./prove check 04-01-ex1 --reference`:

```text
goal met: pass, … every hypothesis used (except in `member_user`, `verified_user_again`, which keep one unused on purpose); …
```

Each of those theorems leaves two hypotheses unused (`hSigned` and `hVerified`, and `hSigned` and `hMember`). The same wording appears for gate 04 (`deploy_now` keeps `hotfixRule` and `hHotfix`).

**What the chapter does now.** The READMEs say how many hypotheses stay unused and why.

**Request.** Count them ("keep two unused", or "keep some unused"), or name them.

## 3. Unused-variable warnings bury the verdict

**Evidence.** A learner who follows the assistant of `04-ai1` (adds `hac : a ∣ c`, finishes with `exact Nat.dvd_trans hac hcd`) gets two unused-variable blocks of five lines each (the warning, a blank line, a `Hint:` line, a blank line, a `Note:` line) before the one line that matters, "goal not met: … got an error in your file (type mismatch, see above)". The same happens in every item whose `check.toml` turns off unused-hypothesis advice with a reason (`04-01-ex1`, `04-04-st`, `04-06-ex2`, `04-06-ex2m`, the gate): the warning still prints in full.

**What the chapter does now.** READMEs warn that the unused-variable warning is expected where it is.

**Request.** Fold the linter's `Hint:` and `Note:` lines into one line per warning, print warnings after the verdict line, or suppress the warning for the hypotheses that `hypotheses = { off = … }` names.

## 4. The `?m` normaliser merges two different holes (round 2)

Recorded 2026-11-30 by the chapter 04 fixer (round 2). Not blocking.

**Evidence.** `lake env lean chapters/04-the-proof-state/ai/1-explains-error/ChainOrder.lean` prints, raw:

```text
chapters/04-the-proof-state/ai/1-explains-error/ChainOrder.lean:14:26: error: Application type mismatch: The argument
  hab
has type
  a ∣ b
but is expected to have type
  ?m.18 ∣ d
in the application
  Nat.dvd_trans ?m.20 hab
```

`generated/out/04-the-proof-state/ai/1-explains-error/ChainOrder.txt` (what `./prove check 04-ai1` prints) shows both as `?m`: `?m ∣ d` and `Nat.dvd_trans ?m hab`. `?m.18` is the middle number; `?m.20` is the postponed first argument, the proof the learner wrote as `hbd`. After normalisation a novice reads one `?m` as both a number and a proof.

**What the chapter does now.** The 04-ai1 README (step 1), hint 2 and `ANSWER.md` say in words that the message holds two different holes and which is which, and point to the 04-05 fold on postponement (`demos/NestedByOrder.lean`).

**Request.** Keep distinct holes distinct after normalisation, numbered by first appearance in each message (`?m.1`, `?m.2`), so the stable output still shows that two holes differ.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1:** **Resolved.** A declaration's range starts at its name's line (`DeclarationRanges.selectionRange`), so findings name the `theorem` line, not the doc comment's (`tools/Worker/Decls.lean`).
- **§3:** **Resolved.** A linter warning prints on one line in the report; its `Hint:` and `Note:` paragraphs stay in the raw log (selftest row 235).
- **§4:** **Resolved.** The normaliser numbers metavariables by first appearance in each message: `?m.18 ∣ d … Nat.dvd_trans ?m.20 hab` prints `?m.1 ∣ d … Nat.dvd_trans ?m.2 hab` (`Common.Normalize`, `#guard`). Generated outputs were regenerated, and three CONCEPTS fences that quoted `?m` (03, 07, 09) were updated to the new text. Prose that names `?m` from an output (03-04 REASON, the 04-ai1 hint, 09-04, 01 CONCEPTS) should now say `?m.1` and `?m.2` (chapters).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
