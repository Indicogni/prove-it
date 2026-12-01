---
id: 02-00-ex2
tier: core
minutes: 8
lesson: 02-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Peano arithmetic

The file supplies `MyNat`, Peano's natural numbers from lesson 02-00 (`MyNat.zero` and `MyNat.succ`), with `MyNat.toNat` to read a value as an ordinary number, the values `two`, `three` and `four`, and `MyNat.add` exactly as the lesson wrote it. You write two functions. You write function bodies, not proofs.

1. GAP g1, `MyNat.pred n`: the number before `n`. Zero has none, so the result is an `Option MyNat`: `none` for `MyNat.zero`, and `some k` for `MyNat.succ k`. `none` and `some` are written without `Option.` in front: Lean makes those two names available everywhere, as lesson 02-00 shows with `first`. Write `match n with` and one row per constructor. No recursion is needed: the pattern `MyNat.succ k` already names the number before.
2. GAP g2, `MyNat.mul m n`: by recursion on `n`, one row per constructor. The equations are m ⋅ 0 = 0 and m ⋅ succ k = m ⋅ k + m; write the sum with the supplied `MyNat.add`, and call `MyNat.mul` only on `k`, the piece of `n`.
3. Write the constructors of `MyNat` with their type's name (`MyNat.zero`, `MyNat.succ k`), as the course does everywhere. Inside a definition named `MyNat.…`, such as these two, Lean would also find a bare `zero` and `succ` as `MyNat.zero` and `MyNat.succ`; outside such a definition a bare `zero` in a pattern is a new variable that fits every number, as lesson 02-00 shows. Writing the type's name means the same thing in both places. Delete the `-- GAP` marker at the end of each `sorry` line when you replace it, and leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks evaluate `MyNat.pred` on 0, 1 and 4 (they expect `none`, then `some` of 0 and of 3, read with `toNat`), and `MyNat.mul` on 3 ⋅ 4, 4 ⋅ 0 and 2 ⋅ 1, read with `toNat` (12, 0 and 2).

Repo path: `chapters/02-data-you-define/exercises/00-ex2-peano-arithmetic/PeanoArith.lean`

Done when: `./prove check 02-00-ex2` prints "goal met: pass".
