---
id: 23-03-ex2
tier: core
minutes: 10
lesson: 23-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Set a flag, then test it

A file service keeps the permissions of each file in one byte, one bit per permission, as Unix does: read `0b001`, write `0b010`, execute `0b100`. `setFlag perms flag` grants the permissions whose bits are set in `flag`, with bitwise or (`|||`). `hasFlag perms flag` checks them: bitwise and (`&&&`) keeps only the bits of `flag`, and the result must equal `flag`. Every caller relies on two properties, and you prove both for all 256 permission bytes. Then you read what your proofs trust, beside a 64-bit version that the course supplies.

1. Predict first: how many cases does each statement cover, and is that few enough for a tool that tries them one by one?
2. GAP `g1`: prove `hasFlag_setFlag_write`. After granting write, the write check says yes.
3. GAP `g2`: prove `setFlag_write_keeps_exec`. Granting write leaves the execute check as it was.
4. Delete both `-- GAP` markers. Leave the lines that start with `-- >>>` and `-- <<<` as they are. `bv_decide` is turned off here.
5. A 64-bit permission word has `2 ^ 64` values, too many to try. `chapters/23-bits/examples/WideFlags.lean` proves the grant-then-check property for 64-bit words, `hasFlag_setFlag`, with `bv_decide`. Run `./prove axioms` on your file and on that one, and read each theorem's line as lesson 23-03's LAB does. Then answer two questions in `ANSWERS.toml`, in this folder.
6. `compiled_code`: of `hasFlag_setFlag_write` and `hasFlag_setFlag`, which proof trusts a run of compiled code? Write the theorem's name.
7. `whose_run`: the extra axiom records that one program, run as compiled code, returned `true`. Name that program: the Lean function, as lesson 23-03 names it.

File: `chapters/23-bits/exercises/03-ex2-set-a-flag-then-test-it/PermissionFlags.lean`, and `ANSWERS.toml` beside it.

Done when: `./prove check 23-03-ex2` prints "goal met: pass".
