---
id: 42-04-st
tier: read-state
minutes: 6
lesson: 42-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The name that left

A teammate's client file was written against version 1 of the quota library. `chapters/42-proof-engineering/demos/RenameOnV2.lean` runs it against version 2, where it builds with warnings; `chapters/42-proof-engineering/demos/RenameOnV3.lean` runs the same file against version 3, which deleted the deprecated aliases, and it fails. Read both before you change anything: in your editor, or with `./prove goals <file> --anchors` from the repository root.

1. In `ANSWERS.toml` beside this README, answer the three questions about `remaining_reset_charges`: the step where version 3 stops, the lemma version 2's warning names, and the amount in the goal after that step against version 2.
2. In `TheNameThatLeft.lean`, a copy of version 3 with the teammate's claim, write the teammate's proof with the name the warning asks for. The check asks your proof to use that lemma.

`./prove check 42-04-st` grades both files; a wrong answer names its question, never the answer.

Done when: `./prove check 42-04-st` prints "goal met: pass".
