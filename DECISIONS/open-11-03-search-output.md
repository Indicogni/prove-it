<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11-03 `./prove check` does not echo the search tactics' `Try this:` lines

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine owner). Not blocking for §16.2; it blocks the CLI and browser learner's core task in lesson 11-03 until it lands, and the chapter works around it in text. Recorded 2026-12-01 by the chapter 11 fixer, round 1.

## Evidence

On a scratch copy, `chapters/11-stuck/exercises/03-st-the-folded-goal/FoldedMultiple.lean` with `unfold isMultiple` and then `exact?`:

```text
11-03-st  FoldedMultiple.lean  (theorem isMultiple_mul_left)
elaborated: no errors
goal not met: expected pass, got 1 failed check
  policy: `exact?` is not allowed in this exercise (line 20, FoldedMultiple.isMultiple_mul_left)
hints: https://indicogni.com/learn/prove-it/x/11-03-st
raw log: .prove-out/11-03-st.log
```

The `Try this:` line appears only in the raw log, under "learner messages" (`line 20:2: information: Try this:` then `[apply] exact Nat.dvd_mul_left k n`). Lesson 11-03 asks the learner to run `exact?`, `apply?` and `rw?` and paste what they print; a learner without the editor's Infoview (CLI only, or the browser) cannot see it.

## What the chapter does now

The READMEs of `11-03-ex2`, `11-03-ex2m` and `11-03-st`, and IN YOUR EDITOR and PRACTICE of lesson 11-03, say where to read the line: in the Infoview, or in the raw log named on the last line of the report, under "learner messages".

## Request

Echo every `information: Try this:` message from the learner's file in the report (for example as `advice: exact? suggested: exact Nat.dvd_mul_left k n (line 20)`), also when the search tactic itself is denied by the item's policy. Selftest: a learner file with `exact?` in an item that denies it prints the suggestion and the policy line.

## Round 2: `trace_state` output does not reach the report or the raw log

Fixer round 2, 2026-12-01. `./prove check 11-06-ex1` on the starter prints only the `sorry` warning and the starter-state line, and the "== learner messages" section of `.prove-out/11-06-ex1.log` holds only `line 23:8: warning: declaration uses \`sorry\``. The file's supplied `trace_state` (line 26, outside the GAP) puts the dagger state into Lean's messages, which the Infoview shows, but the check drops it. `./prove goals chapters/11-stuck/exercises/06-ex1-name-the-daggers/NameTheDaggers.lean:26` prints the state, dagger names included.

What the chapter does now: lesson 11-06's `trace_state` fold says the state goes into Lean's messages (the Infoview, `#guard_msgs`, a question you write); it no longer says `./prove check` prints it. The 06-ex1 README sends the learner to the Infoview or to `./prove goals …:26`.

Request: let `information` and `trace` messages from a learner file reach the check output and the raw log's "learner messages", whether the line that prints them is in a GAP or supplied around it (`trace_state` is supplied in 11-06-ex1). Selftest: an item whose supplied `trace_state` sits next to a GAP prints the state in the report.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1:** **Resolved** with open-10-engine-requests §5.7.
- **Round 2:** **Resolved for the learner's own lines.** `trace_state` and other information messages in a GAP reach the check output and the raw log's "learner messages". Messages from supplied lines next to a GAP stay out, as open-00-requests §29 requires (a supplied `#eval` may print the answer).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
