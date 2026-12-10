---
id: 11-03-st
tier: read-state
minutes: 6
lesson: 11-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The folded goal

A teammate defined "`n` is a multiple of `k`" for a billing module and asked `exact?` to prove that `n * k` is always a multiple of `k`. The search failed, and they concluded that the library has no such fact. Read their attempt: open `chapters/11-stuck/demos/SearchFolded.lean` in the editor and put the cursor on the `exact?` line. The Infoview shows the goal the search was given. The search's failure is pinned in the file, in the doc comment `/-- error: … -/` above `#guard_msgs in`: `#guard_msgs` (lesson 00-01) checks that the next command prints exactly that message, so the file builds and `./prove check` on it prints "goal met: pass". Here, a pass means "the search still fails in the way the comment records", not "the teammate's proof worked"; read the comment for what the teammate saw.

1. In `chapters/11-stuck/NOTES.md` (written by `./prove notes 11`), under 11-03, copy the goal the search was given, as the Infoview shows it. Then write which symbol of that goal no divisibility lemma mentions, and which of the lesson's two reasons for a failed search this is.
2. In `chapters/11-stuck/exercises/03-st-the-folded-goal/FoldedMultiple.lean`, prove `isMultiple_mul_left`: change the goal with `unfold` so the search can see it, find the lemma, and replace the search call by the line it printed. The check requires the `unfold` line, because the point is to see the goal the search needs; `exact?`, `apply?` and `rw?` are turned off in the check.

Where to read what the search printed: in the editor, the Infoview shows the `Try this:` line when the cursor is on the search call. `./prove check 11-03-st` also prints the `Try this:` line, above "goal not met", and the raw log it names on its last line (`.prove-out/11-03-st.log`) has it under "learner messages".

Done when: `./prove check 11-03-st` prints "goal met: pass".
