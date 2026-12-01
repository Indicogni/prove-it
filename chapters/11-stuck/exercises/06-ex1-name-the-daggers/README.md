---
id: 11-06-ex1
tier: warm-up
minutes: 5
lesson: 11-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Name the daggers

A counter starts at 1 and adds 3 at each step: 1, 4, 7, … Every value leaves remainder 1 when divided by 3, so the file claims `steps3 n % 3 = 1` (`%` is read "mod"). The proof opens with `induction n`, without `with`, and the base case is done. In the step, Lean has made a variable and an induction hypothesis and given them names you cannot type.

A teammate's version of this kind of proof wrote `have h := ih` right away, and Lean answered "Unknown identifier `ih`": see `chapters/11-stuck/demos/DaggerUnknown.lean`, the read-the-error block of lesson 11-06.

1. Put your cursor after the `trace_state` line in your editor and read the state in the Infoview. Without an editor, run `./prove goals chapters/11-stuck/exercises/06-ex1-name-the-daggers/NameTheDaggers.lean:26` from the repository root: it prints the state before and after that line. Which names carry a dagger `✝`?
2. In the GAP, write `rename_i` followed by two names of your choice, for the variable and the hypothesis, in the order the state lists them. The check asks for `rename_i`: naming is what this item practises. (`induction n` is supplied outside the GAP, so `with` is not an option here.)
3. Finish the step. `rw [steps3]` turns `steps3 (k + 1)` into `steps3 k + 3`, if you named the variable `k`. Then use the supplied `add_three_mod`: it takes a number and a proof that the number leaves remainder 1, so the line names your induction hypothesis, `exact add_three_mod (steps3 k) ih`. That is why the names matter: a line can pass a hypothesis on only by its name. `omega` would read the hypothesis without a name, so it is turned off in this item.

File: `chapters/11-stuck/exercises/06-ex1-name-the-daggers/NameTheDaggers.lean`

Done when: `./prove check 11-06-ex1` prints "goal met: pass".
