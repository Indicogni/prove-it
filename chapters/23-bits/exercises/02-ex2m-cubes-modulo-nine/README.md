---
id: 23-02-ex2m
tier: core
minutes: 8
lesson: 23-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Cubes modulo nine

For every natural number `n`, the cube `n * n * n` leaves remainder 0, 1 or 8 when divided by 9. (Write `n` as `3k`, `3k + 1` or `3k + 2` and expand.) For a `UInt64` word, each multiplication keeps only the remainder modulo `2 ^ 64`. Does the fact survive? Find a word `x` whose wrapped cube leaves another remainder, and pin it as the theorem `cube_mod_nine_fails`.

1. Search first, in a file of your own: run `./prove my-proofs init` once and create `my-proofs/CubeSearch.lean` with `import Std.Tactic.BVDecide` on its first line. State the classical fact for words: `theorem cube_word (x : UInt64) : x * x * x % 9 = 0 ∨ x * x * x % 9 = 1 ∨ x * x * x % 9 = 8`, and try `bv_decide`. Read the `x` it reports.
2. In GAP g1 of `CubesModNine.lean`, replace `sorry` with `⟨x-value, by decide⟩`. Any numeral works, decimal or hexadecimal (hex shows the bits); a power such as `2 ^ 64 - 1` makes `decide` stop (lesson 23-05).
3. Delete the `-- GAP` marker. Then delete `my-proofs/CubeSearch.lean`, or rename it to `my-proofs/CubeSearch.lean.off` to keep it: `cube_word` is false for words, so the file ends in an error by design, and a file that does not build breaks every later `./prove my-proofs export` (the export copies every `.lean` file in `my-proofs/`, and `lake build` builds them all). A name ending in `.lean.off` is left out.
4. On paper, in `chapters/23-bits/NOTES.md` under 23-02: why does the remainder modulo 8 of an odd square survive the wrap (`demos/OddSquare.lean`), while the remainder modulo 9 of a cube does not? Compare 8 and 9 with `2 ^ 64`.

A code variant of the same skill is `23-02-ex2`; do either.

Repo path: `chapters/23-bits/exercises/02-ex2m-cubes-modulo-nine/CubesModNine.lean`

Done when: `./prove check 23-02-ex2m` prints "goal met: pass".
