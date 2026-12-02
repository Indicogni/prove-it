---
id: 02-03-ex3
tier: stretch
minutes: 15
lesson: 02-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Evaluate an expression

This item is off the clock. Lesson 02-02 stored arithmetic as trees: the type `Expr` has one constructor for a number, one for a sum and one for a product (`demos/ExprTree.lean`). A constructor computes nothing. `Expr.add a b` records two parts and stops there; the tree means nothing until a function says what each kind of node means. Here you write that function, `Expr.eval`, and a second one, `Expr.size`, which counts the nodes.

Look first at how the file stores `2 + 3 * 4`:

```lean
def twoPlusThreeTimesFour : Expr :=
  Expr.add (Expr.num 2) (Expr.mul (Expr.num 3) (Expr.num 4))
```

The outer node is the sum. Its right part is the whole product, a subtree. That shape is the usual rule that multiplication binds tighter than addition: `2 + 3 * 4` means 2 + (3 ⋅ 4). The tree records the grouping in its shape, so it needs no brackets and no rule about which operator goes first. In `(2 + 3) * 4` the brackets put the sum inside the product, and the file's second sample has that other shape. Lesson 02-02's demo prints the first tree as Lean shows it.

1. Read the three sample trees in the file. Draw each one on paper, with a node for each constructor and a line down to each part.
2. Fill GAP `g1`, the body of `Expr.eval`. Write `match e with` and one row per constructor, as in lesson 02-03. In the sum and product rows, `a` and `b` are smaller expressions. Evaluate them with `a.eval` and `b.eval` (structural recursion: each call gets a smaller piece), then combine the two numbers.
3. Before you check, work out by hand the value of each sample. To try your answer, add a line such as `#eval twoPlusThreeTimesFour.eval` in the playground or in a scratch copy of the file, and read Lean's answer beside it. Delete every line you added outside the GAPs before you run `./prove check`: it refuses edits outside them.
4. Fill GAP `g2`, the body of `Expr.size`: the number of constructors in the tree. Every `num`, `add` and `mul` node counts once.
5. Delete both `-- GAP` markers and run the check.

The hidden checks evaluate `eval` on the three sample trees, on a lone number, on a deeper tree that only the checks build and on a product with zero inside it, and `size` on the lone number, the first and third samples and the deeper tree. They compare each result with the number that ordinary arithmetic, or counting the nodes on paper, gives.

An extended expression type, with fields, comparisons and `Int`, comes back in the `stack-vm` capstone, where a compiler to a stack machine is proved to compute what its `eval` computes.

File: `chapters/02-data-you-define/exercises/03-ex3-evaluate-an-expression/EvalExpr.lean`

Done when: `./prove check 02-03-ex3` prints "goal met: pass".
