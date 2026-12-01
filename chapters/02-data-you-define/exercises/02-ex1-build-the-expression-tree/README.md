---
id: 02-02-ex1
tier: warm-up
minutes: 5
lesson: 02-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Build the expression tree

The file supplies `Expr`, the type of arithmetic expressions from lesson 02-02, and the tree of 2 + 3 ⋅ 4 as `twoPlusProduct`, for comparison. You write one value: the tree of 2 ⋅ (3 + 4). You write a value, not a proof, and nothing is computed.

1. Read `twoPlusProduct`. In 2 + 3 ⋅ 4 the product binds tighter, so it is a subtree of the sum.
2. Decide which operation sits at the top of 2 ⋅ (3 + 4). The brackets change the shape.
3. In GAP g1, replace `sorry` with the tree, built from `Expr.num`, `Expr.add` and `Expr.mul`. Each constructor takes its arguments in order, left part first; put brackets around every argument that is itself a constructor applied to something.
4. Delete the `-- GAP` marker at the end of the line you replace. Leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks evaluate two things: the number your tree stands for, which must be 2 ⋅ (3 + 4), and whether your tree is exactly the tree of 2 ⋅ (3 + 4), with its parts in the order the expression writes them.

Repo path: `chapters/02-data-you-define/exercises/02-ex1-build-the-expression-tree/BuildTheTree.lean`

Done when: `./prove check 02-02-ex1` prints "goal met: pass".
