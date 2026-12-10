---
id: 07-05-ex2m
tier: core
minutes: 11
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The next square

Prove `(n + 1)² = n² + 2n + 1` for every natural number `n`, written `(n + 1) * (n + 1) = n * n + 2 * n + 1`. It is the reason consecutive squares differ by consecutive odd numbers: 1, 4, 9, 16 differ by 3, 5, 7.

The `calc` chain's four links are written for you; each GAP is one link's reason.

1. `g1`: spread the product over the left factor `n + 1`.
2. `g2`: spread both products over the right factor. One `rw` can take two rules, in order.
3. `g3`: remove every `* 1` and every `1 *`. The library has one equation for each side.
4. `g4`: what is left is linear in the atom `n * n`; close it with the arithmetic tactic of this lesson.

Read the goal Lean shows at each GAP before you write: it is that link alone. The check asks for a rewrite in `next_square`.

The second theorem, `add_le_add_int`, is about integers: from `a ≤ b` and `c ≤ d`, the sums satisfy `a + c ≤ b + d`. A `calc` chain may use `≤` as well as `=`: its two `≤` links give one `≤`, as on paper. This is the shape of most inequality proofs in Mathlib, which lesson 31-05 returns to.

5. `g5`: the link `a + c ≤ b + c` raises only the first term. It is not `hab` itself (`hab` says `a ≤ b`), so `exact hab` does not fit; but the link is linear and `hab` is in the context, so the arithmetic tactic of this lesson closes it. Lesson 07-05, "Chains of inequalities", shows a link of this kind.
6. `g6`: the link `b + c ≤ b + d` raises the second term; it is linear again, with `hcd` in the context.

A code variant of the same skill is `07-05-ex2`; do either.

The file is `chapters/07-equality/exercises/05-ex2m-the-next-square/NextSquare.lean`. Edit only the GAP regions.

Done when: `./prove check 07-05-ex2m` prints "goal met: pass".
