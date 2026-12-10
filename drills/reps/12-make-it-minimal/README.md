---
id: rep-12
tier: rep
minutes: 10
lesson: 11-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-12: make it minimal

**The skill.** When a proof fails and you cannot see why, shrink it: copy the failing step into a new file, then remove everything it does not need until the failure is all that is left (lesson 11-06 on the core paths; the recipe is also in `chapters/11-stuck/CONCEPTS.md`, under 11-03, section "More from the lesson: asking for help with a minimal working example"). The result is a minimal working example: a file with no imports beyond what it needs, that a stranger can run on live.lean-lang.org and see the same message. Writing it often shows you the cause; if not, it is what you post on the Lean Zulip. On paper, it is the smallest example a referee asks for: the case that still shows the problem, with nothing else around it.

**The task.** A teammate's file, `drills/reps/12-make-it-minimal/teammate/Garage.lean`, keeps a car park's counter, with several definitions and lemmas, and ends in a proof that fails. Run it first:

```sh
./prove check drills/reps/12-make-it-minimal/teammate/Garage.lean
```

1. In your editor, put the cursor right before `omega` in `enter_fits`, the failing proof, and read the goal with its hypotheses.
2. `GarageMwe.lean` already holds `Garage`, copied for you, and the first line of `free`. In region `s1`, finish `free` as the teammate's file defines it, and add one `example` whose hypotheses and goal are the ones you read, proved by `omega`. Keep the names `g`, `n` and `h`.
3. Leave out everything else: the other definitions, the lemmas, the imports.

The check passes when your file fails with `omega`'s message, and the message still names `free g` among the facts `omega` could not use. A file that `omega` proves, or that fails with another error, does not reproduce the failure. Whether it is minimal is yours to judge: could a stranger delete one more line and see the same message?

File: `drills/reps/12-make-it-minimal/GarageMwe.lean`

Done when: `./prove check rep-12` prints "goal met: error omega-failed free g".
