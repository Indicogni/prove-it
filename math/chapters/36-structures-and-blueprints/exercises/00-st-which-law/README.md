---
id: 36-00-st
tier: read-state
minutes: 6
lesson: 36-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which law?

In every group you can cancel on the left: if `g * a = g * b`, then `a = b`. Here is a paper proof, written as one chain of equalities. Read `g⁻¹` as "g inverse" and `1` as the identity.

```text
a = 1 * a
  = (g⁻¹ * g) * a
  = g⁻¹ * (g * a)
  = g⁻¹ * (g * b)
  = (g⁻¹ * g) * b
  = 1 * b
  = b
```

Each `=` is one move, justified by one of: the **identity** law (`1 * x = x`), the **inverse** law (`x⁻¹ * x = 1`), **associativity** (`(x * y) * z = x * (y * z)`), or the **hypothesis** `g * a = g * b`. Read each `=` from the line above it to its own line.

For four of the moves, write the one word that justifies it in `ANSWERS.toml`, next to this README, between the quotes: `identity`, `inverse`, `associativity` or `hypothesis`.

1. `second_equals`: the move from `1 * a` to `(g⁻¹ * g) * a`.
2. `third_equals`: the move from `(g⁻¹ * g) * a` to `g⁻¹ * (g * a)`.
3. `fourth_equals`: the move from `g⁻¹ * (g * a)` to `g⁻¹ * (g * b)`.
4. `seventh_equals`: the move from `1 * b` to `b`.

The file is `math/chapters/36-structures-and-blueprints/exercises/00-st-which-law/ANSWERS.toml`. There is no Lean to write; lesson 36-01 writes this proof in Lean.

Done when: `./prove check 36-00-st` prints "goal met: every answer matches the protected answers".
