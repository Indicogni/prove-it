---
id: 07-05-ex2m
tier: core
minutes: 8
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

Read the goal Lean shows at each GAP before you write: it is that link alone. The check asks for a rewrite in the proof. A code variant of the same skill is `07-05-ex2`; do either.

The file is `chapters/07-equality/exercises/05-ex2m-the-next-square/NextSquare.lean`. Edit only the GAP regions.

Done when: `./prove check 07-05-ex2m` prints "goal met: pass".
