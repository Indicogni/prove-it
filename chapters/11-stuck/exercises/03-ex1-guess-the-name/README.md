---
id: 11-03-ex1
tier: warm-up
minutes: 5
lesson: 11-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Guess the name

Three facts the library already proves: the length of two joined lists, the length of a reversed list, and a divisor of two numbers dividing their sum. Each closes with one line, `exact` and the right name. The work is finding the name without a search tactic.

1. Read the first statement, `(xs ++ ys).length = xs.length + ys.length`, from the outside in, as lesson 11-03 does: the length of an append. Write your guess for the name. It starts with `List.`, because the fact is about lists.
2. Check the guess with `#check List.your_guess` in a scratch file of your own (the recipe is "A scratch file of your own" in IN YOUR EDITOR of lesson 11-01), or above the theorem while you work, deleted afterwards. If Lean prints "Unknown constant", reorder the words and try again. If it prints a statement, compare it with the goal.
3. Close the goal with `exact` and the name. The fact's list arguments are in curly braces, so Lean fills them in from the goal.
4. Do the same for `xs.reverse.length = xs.length`.
5. The third fact, `a ∣ b + c` from `hb : a ∣ b` and `hc : a ∣ c`, is about natural numbers, so its name starts with `Nat.`. Read `∣` as "divides" (typed `\mid`) and `+` as `add`. This fact takes the two hypotheses as arguments: `exact Nat.<name> hb hc`.

`exact?`, `apply?`, `rw?` and `simp` are turned off for this item: `simp` closes the two length goals without saying which fact it used, and the point here is to name it.

The file is `chapters/11-stuck/exercises/03-ex1-guess-the-name/GuessTheName.lean`.

Done when: `./prove check 11-03-ex1` prints "goal met: pass".
