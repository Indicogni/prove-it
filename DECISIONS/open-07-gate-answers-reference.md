<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-07 `--reference` on an item with an answers file

Status: resolved 2026-12-01 by the chapter 07 fixer (restore table applied, "Chapter 07 fixer resolution", below). Before: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine owner). Recorded 2026-12-01 by the chapter 07 gate builder; workaround applied chapter-wide by the chapter 07 integrator the same day. Not blocking.

## Evidence

Gate 07 and its twin each carry one predict question in `ANSWERS.toml` (CURRICULUM.md, chapter 07: "a 'predict the goal after this `rw`' item graded against the generated state"). The protected files, `solutions/chapters/07-equality/gate/ANSWERS.toml` and `solutions/chapters/07-equality/gate/twin/ANSWERS.toml`, give a list of accepted answers and a `lesson`, the shape `tools/Prove/Audit.lean` documents.

1. `./prove check 07-gate --reference` grades the `.lean` file and then the answers file. In reference mode `Prove.checkItem` (`tools/Prove/Check.lean`, the `hasAnswers` branch) passes the protected file as the learner's file. `gradeAnswers` reads the learner's `answer` with `strOf?`, so a list reads as empty, and the run prints "starter state: no answer yet; write one for after_rw". Because the `.lean` result is not a starter, `checkItem` then sets that result to not met.
2. With a single string instead of a list, the same run fails with "`after_rw.lesson` is not a field of an answer; keep `answer` only", because the protected `lesson` key is read as a learner field.
3. The planted item shows the same: `./prove --root tools/selftest/course check 05-06-ex3 --reference` prints "goal not met: expected pass, got 3 failed checks" (two "is not a field of an answer", one "`split_step` has no answer yet").

Learner grading is right: on a scratch copy, the correct goal text gives "goal met: every answer matches the protected answers (1 question)", and a wrong one gives "`after_rw`: `…` is not the answer; look at the proof state again" with "revisit 07-02".

## What the chapter does now

Chapter integrator, 2026-12-01: every protected `ANSWERS.toml` of chapter 07 now holds one string per question and no `lesson`, as 07-01-st, 07-02-st and 07-04-st already did (`DECISIONS/open-07-01-answers-reference.md`, `open-07-02-construct-count-and-answers.md` §2, `open-07-04-answers-reference.md`), so the reference run of every chapter 07 answers item prints "goal met: every answer matches the protected answers". The gate READMEs ask for Lean's spacing and no longer promise a lesson to revisit for the answers file. A learner walk on a scratch copy: the gate answer with doubled spaces meets the goal; `a.eval * b.eval + a.eval * c.eval` gives "`after_rw`: `…` is not the answer; look at the proof state again". Each answer is copied from `generated/states/07-equality/demos/SwapBeforeSpread.json` (anchor `p1`) and `generated/states/07-equality/demos/LengthOnce.json` (anchor `q1`).

### Restore when the request lands

| Protected file under `solutions/chapters/07-equality/` | Now | Then |
|---|---|---|
| `gate/ANSWERS.toml` `[after_rw]` | `"(b.eval + c.eval) * a.eval = a.eval * b.eval + a.eval * c.eval"` | that string, `"⊢ …"` of it, the three no-space variants `"(b.eval+c.eval)*a.eval = a.eval*b.eval + a.eval*c.eval"`, `"(b.eval+c.eval)*a.eval=a.eval*b.eval+a.eval*c.eval"`, `"(b.eval + c.eval)*a.eval = a.eval*b.eval + a.eval*c.eval"`, and `"(Expr.eval b + Expr.eval c) * Expr.eval a = Expr.eval a * Expr.eval b + Expr.eval a * Expr.eval c"`; `lesson = "07-02"` |
| `gate/twin/ANSWERS.toml` `[after_rw]` | `"xs.length + ys.length = (ys ++ xs).length"` | that string, `"⊢ …"` of it, `"xs.length+ys.length = (ys++xs).length"`, `"xs.length+ys.length=(ys++xs).length"`, `"xs.length + ys.length = (ys++xs).length"`, `"List.length xs + List.length ys = List.length (ys ++ xs)"`; `lesson = "07-02"` |
| `exercises/05-st-the-link-that-fails/ANSWERS.toml` (keys `failing_link`, `pattern` since round 1) | `"n * k + k"`, `"?n"` | `["n * k + k", "n*k + k", "n * k+k", "n*k+k", "_ = n * k + k", "_ = n*k + k", "_ = n*k+k"]`, `["?n", "n"]`; `lesson = "07-05"` on both |
| `exercises/03-st-the-slot-left-behind/ANSWERS.toml` | `"rw [← h] at s"`, `"old"` | `["rw [← h] at s", "rw [←h] at s", "rw [<- h] at s", "rw [<-h] at s", "rw[← h] at s", "rw[<- h] at s", "rw [ ← h ] at s", "rw [ <- h ] at s", "rw [← h] at s -- @at t1", "t1"]`, `["old", "Old", "the old one", "the old slot", "s✝"]`; `lesson = "07-03"` on both |
| `exercises/05-ex3-multiply-out-two-sums/ANSWERS.toml` (round 2) | `"c"`, `"(a + b) * c + (a + b) * d"` | `["c", "C"]`, `["(a + b) * c + (a + b) * d", "(a+b)*c + (a+b)*d", "(a+b)*c+(a+b)*d"]`; `lesson = "07-05"` on both |

Then restore the gate README bullet "A wrong answer names the question and a lesson to revisit, never the answer." in `gate/README.md` and `gate/twin/README.md`.

## Request

In reference mode, grade the protected answers file as the protected side only: check that it parses, that every table has a non-empty `answer` (a string or a list), and report it as met. Optionally, check that the first accepted answer of a goal question equals the `target` of a named anchor in `generated/states/` (for example `source = "07-equality/demos/SwapBeforeSpread#p1"` in the protected table), so a regenerated state that changes the goal fails CI instead of a learner.

## Round-1 additions (2026-12-01, chapter 07 fixer)

**Evidence.** `normAnswer` in `tools/Prove/Audit.lean` only collapses runs of whitespace. So for 07-03-st, a learner who copies the demo line `rw [← h] at s -- @at t1` (the README used to say "copy it as written") is told the answer is wrong; `rw [<- h] at s`, which Lean accepts as the same tactic, is refused; and for 07-01-st, `0 + Expr.eval e`, the same term as `0 + e.eval`, is refused with "is not the answer".

**What the chapter does now.** The 07-03-st README asks for the tactic "without the trailing comment that starts with `--`", with the arrow written `←`; the 07-01-st README already asks for Lean's printed form (`e.eval`).

**Request (engine owner).** In the answer comparison: strip a trailing `--` comment; map `<-` to `←`; and when an answer differs from an accepted one only in spelling that Lean would print differently (`Expr.eval e` against `e.eval`), say "the same term; write it as Lean prints it" instead of "is not the answer". The restore table above lists the spellings to accept once lists are graded.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved** with the canonical open-12-06-requests §1: under `--reference` (and `check --all`) the learner's `ANSWERS.toml`/`VERDICTS.toml` is written from the protected file (each first answer; each verdict with an evidence command of its first accepted subcommand on its target) and graded against it, so lists and `lesson` keys are no longer read as the learner's (selftest rows 220, 221). Checking a goal answer against a named generated state is not done (it is the author's comparison, `dev gen` lints answers only as text).
- **Round 1:** **Resolved.** Answers are compared after dropping a trailing ` -- comment`, reading `<-` as `←` and `->` as `→`, and dropping spaces next to an operator or bracket (`Prove.normAnswer`, `#guard`s; selftest row 224). An answer that differs from an accepted one only in brackets or case reads "check the form the task asks for (brackets, case)" (row 225).

## Chapter 07 fixer resolution (2026-12-01)

**Resolved.** All five rows of the restore table are applied: each protected `ANSWERS.toml` under `solutions/chapters/07-equality/` (`gate/`, `gate/twin/`, `exercises/05-st-the-link-that-fails/`, `exercises/03-st-the-slot-left-behind/`, `exercises/05-ex3-multiply-out-two-sums/`) holds the listed answers and `lesson` keys, with the first entry the canonical one. The same workaround is dropped from 07-02-st (`["Nat.mul_one", "mul_one"]`, `lesson = "07-02"`) and 07-04-st (`["c", "C"]`, `lesson = "07-04"`). Both gate READMEs again say "A wrong answer names the question and a lesson to revisit, never the answer." The spelling instructions that only served the one-string comparison are gone: the gate READMEs no longer ask for "one space on each side of every operator", 07-03-st no longer asks to drop the trailing comment or to write `←` rather than `<-`, 04-st and 05-ex3 no longer ask for lower case, and the 05-ex3 learner file no longer asks for spaces.

Verdicts: `./prove check --gate 07 --reference` and `--gate 07 --twin --reference` print "goal met: every answer matches the protected answers (1 question)" for the answers files. Learner walks on a scratch copy: `(Expr.eval b + Expr.eval c) * Expr.eval a = Expr.eval a * Expr.eval b + Expr.eval a * Expr.eval c` meets the gate goal; `a.eval * b.eval + a.eval * c.eval` gives "is not the answer; look at the proof state again" and "revisit 07-02"; for 07-03-st, `rw [<- h] at s -- @at t1` is accepted, and `new` gives "revisit 07-03".
