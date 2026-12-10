---
id: 42-02-ex1
tier: warm-up
minutes: 5
lesson: 42-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read past the clash

The quota library at the top of `ReadPastTheClash.lean` tags two kinds of lemma `@[simp]`. `charge_def` and `reset_def` spell `charge` and `reset` out as structures; `remaining_charge` and `remaining_reset` say what `remaining` does after a charge or a reset. You cannot change the library: it is outside the GAP regions. Three client theorems are locked: three charges in a row, a charge right after a reset, and a charge that never leaves more than was there.

1. Try a bare `simp` on `remaining_three_charges` and read what it leaves. Which lemma got there first?
2. Prove each theorem so that the library's push lemmas, `remaining_charge` and `remaining_reset`, do the work. The grader checks that each proof uses them; unfolding `remaining` and `charge` yourself also proves the facts, but skips the skill.

The file is `chapters/42-proof-engineering/exercises/02-ex1-read-past-the-clash/ReadPastTheClash.lean`.

Done when: `./prove check 42-02-ex1` prints "goal met: pass".
