---
id: 08-01-ex2m
tier: core
minutes: 8
lesson: 08-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Successor on the left

Addition on `Nat` is defined by two equations, both about the number on the right: `m + 0 = m` and `m + (k + 1) = (m + k) + 1`. So a successor on the right moves outside by computation. `succ_add'` says the same for a successor on the left: `(m + 1) + n = (m + n) + 1`. It is the lemma Peano needs on the way to `m + n = n + m`, and it does not compute, because `n` on the right is unknown.

1. Read the worked proof `zero_add'` at the top of the file. It is complete, and it is the model.
2. Prove `succ_add'` in the GAP by induction on `n`, with the alternatives named after the constructors of `Nat`. `m` stays fixed.
3. In the step case, read the goal and `ih`. The goal has `k + 1` on the right of two sums; use `show` to write the goal as the definition of `+` computes it, so that the left side of `ih` appears in it. The rule: `a + (k + 1)` computes to `(a + k) + 1`, whatever `a` is. On the left, `(m + 1) + (k + 1)` becomes `(m + 1 + k) + 1`; work out the right side the same way. Then use `ih`.
4. Delete the `-- GAP` marker.

The step uses only the definition of `+`. `omega` would prove the theorem in one line, because it is linear arithmetic, so this exercise turns `omega` off and asks for `induction`. It also turns off {{name Nat.add_comm}} and {{name Nat.add_assoc}} from {{lesson 07-02}}: with them, the step could reach `rfl` without `ih`.

File: `chapters/08-induction/exercises/01-ex2m-successor-on-the-left/SuccAdd.lean`

Done when: `./prove check 08-01-ex2m` prints "goal met: pass".
