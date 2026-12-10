---
id: 42-04-ex3
tier: stretch
minutes: 15
lesson: 42-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Not a drop-in

A deprecation warning names the replacement, and most of the time renaming is the whole migration. Here it is not. Version 2 of this quota library replaced two lemmas and kept the old names as deprecated aliases; version 3 deleted the aliases. `./prove check` runs your file against both versions, so your proofs must use the replacements. Above each GAP region, a comment shows the proof that passed against version 1.

What both versions share: the definitions `remaining`, `charge` and `Within` (`q.Within` says `q.used ≤ q.limit`), and the characterizing lemma `remaining_eq : q.remaining = q.limit - q.used`.

1. Open `chapters/42-proof-engineering/demos/ReorderedOnV2.lean`: version 2 of the library, and your teammate's version-1 proofs run against it. Read the warning pinned above each proof. Write down the replacement each one names, and what its note says beside the name.
2. Prove `charge_fits_exactly` and `charge_stays_within` with the replacements: `charge_fits_exactly` must use the lemma that replaced `remaining_charge`, and `charge_stays_within` the one that replaced `within_charge`. The check refuses a proof that rebuilds either fact another way.
3. Run the check. If you replaced only the names, read Lean's message before the version line: it says which argument Lean got and what it expected there.

The file is `chapters/42-proof-engineering/exercises/04-ex3-not-a-drop-in/NotADropIn.lean`. It writes `import QuotaLib`; `./prove check` supplies each version in turn, so check this item in the terminal. This is the chapter's Stretch, off the clock.

**Working without the Infoview.** Your editor cannot load the library: it exists only in the grader's workspace, so the Infoview shows no goals here. Read the library's statements in `demos/ReorderedOnV2.lean`, which holds version 2. Put `trace_state` on its own line in a proof and run the check: it prints the goal at that line as an "information" message. Read Lean's message before the line that names a version: a mistake such as a typo fails against every version, and the check still names the first. The grader prints only the failing version's messages, never a passing version's warnings.

Done when: `./prove check 42-04-ex3` prints "goal met: pass".
