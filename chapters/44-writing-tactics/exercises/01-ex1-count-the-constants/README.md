---
id: 44-01-ex1
tier: warm-up
minutes: 5
lesson: 44-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Count the constants

`countAnds` in lesson 44-01 walks a tree and counts one kind of node. Write its sibling, `countConsts`: the number of `Expr.const` leaves in a tree built from the constructors of lesson 44-01. A constant that appears twice counts twice.

1. In `CountConsts.lean`, replace the `sorry` with `match e with` and one row per case: an `Expr.const` leaf counts 1; an `Expr.app` adds the counts of the function and the argument; an `Expr.forallE` and an `Expr.lam` add the counts of the binder type and the body; every other node counts 0.
2. Keep the header line as it is, ending in `:=`, and write the rows under `match e with`. Each recursive call must be on a piece of `e`, so that Lean accepts the recursion as structural and the kernel can run it.
3. Try it in your editor before you check. Below the definition, add the lines of `GoalAsData.lean` that print `countAnds` for `swapGoal`, with your function in its place, or evaluate it on a tree you build yourself, `#eval countConsts (mkApp2 (mkConst ``And) (mkConst ``True) (mkConst ``False))`. Read the Infoview, then delete those lines: they are outside the GAP, and `./prove check` refuses a file changed outside its GAPs.

The hidden checks run `countConsts` on trees you have not seen, among them a `∀` whose binder type is a constant and a `fun`.

File: `chapters/44-writing-tactics/exercises/01-ex1-count-the-constants/CountConsts.lean`

Done when: `./prove check 44-01-ex1` prints "goal met: pass".
