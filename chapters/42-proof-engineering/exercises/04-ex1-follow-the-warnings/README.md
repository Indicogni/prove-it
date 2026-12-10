---
id: 42-04-ex1
tier: warm-up
minutes: 5
lesson: 42-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Follow the warnings

Version 2 of the quota library renamed two lemmas and kept the old names as deprecated aliases. Version 3 deleted the aliases. Your file holds two client facts, and `./prove check` runs it against both versions: the proofs must pass against version 2 and against version 3.

Your teammate wrote proofs like these against version 1, with the old names. `chapters/42-proof-engineering/demos/RenameOnV2.lean` is their client file run against version 2: open it, or read the warning above each of its two client theorems. Those warnings are your migration guide.

1. Read the two warnings in `demos/RenameOnV2.lean`. Write down each old name and the name the warning asks for.
2. In `charge_three`, merge the three charges with the lemma that merges two charges, then regroup the sum (`Nat.add_assoc`, lesson 07-02).
3. In `charged_remaining_le`, use the library's bound on what remains, applied to the charged quota. One `exact` is enough: `(q.charge n).limit` computes to `q.limit`.
4. Run the check. If you used an old name anywhere, version 3 reports it as an unknown identifier.

The file is `chapters/42-proof-engineering/exercises/04-ex1-follow-the-warnings/FollowTheWarnings.lean`. It writes `import QuotaLib`; `./prove check` supplies each version of that module in turn. Your editor does not have it, so check this item in the terminal.

**Working without the Infoview.** Your editor cannot load the library: it exists only in the grader's workspace, so the Infoview shows no goals here. The grader does not print version 2's deprecation warnings when version 3 fails, so read them in `demos/RenameOnV2.lean`. Put `trace_state` on its own line in a proof and run the check: it prints the goal at that line as an "information" message. Read Lean's message before the line that names a version: a mistake such as a typo fails against every version, and the check still names the first. The grader prints only the failing version's messages, never a passing version's warnings.

Done when: `./prove check 42-04-ex1` prints "goal met: pass".
