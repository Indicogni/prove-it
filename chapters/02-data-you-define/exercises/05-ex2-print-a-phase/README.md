---
id: 02-05-ex2
tier: core
minutes: 8
lesson: 02-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Print a phase

`Phase` lists the four situations a login session can be in: `signedOut`, `active`, `expired` and `revoked`. It has no `deriving` clause, so it has no printer of its own. Give it one: an instance of the class `ToString Phase`, which turns each phase into the words a person would write in a log line. You write the body of one instance and no proof.

1. Open the file. `Phase` is supplied, with its four constructors in that order.
2. The class `ToString Phase` is a structure with one field, `toString`, a function from `Phase` to `String`. The file writes the instance with `where` and the start of that field, `toString p :=`; the GAP is its body. Take the phase `p` apart with `match`, one row per constructor, as in lesson 02-03.
3. The four texts are `"signed out"` (with a space), `"active"`, `"expired"` and `"revoked"`. Write each constructor with its type's name, `Phase.active`, not `.active`.
4. Delete the `-- GAP` marker at the end of the last line you wrote. Leave the lines that start with `-- >>>` and `-- <<<` as they are.
5. To try your answer, add a line such as `#eval toString Phase.signedOut` in the playground or in a scratch copy of the file, and read Lean's answer beside it. Delete every line you added outside the GAPs before you run `./prove check`: it refuses edits outside them.

What the hidden checks evaluate, with `==` on strings: `toString` of each of the four phases must be its text above, and `toString [Phase.active, Phase.revoked]`, a list of two phases, must be `"[active, revoked]"`. Lean builds the list's printer from yours, so that last check passes once the four phases print correctly.

Repo path: `chapters/02-data-you-define/exercises/05-ex2-print-a-phase/PhasePrinter.lean`

Done when: `./prove check 02-05-ex2` prints "goal met: pass".
