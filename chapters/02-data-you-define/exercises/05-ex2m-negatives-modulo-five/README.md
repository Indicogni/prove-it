---
id: 02-05-ex2m
tier: core
minutes: 8
lesson: 02-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Negatives modulo five

`Mod5` stores a remainder after division by 5 in its field `val`. The file supplies what the lesson built: what a numeral means at type `Mod5`, and `+`. Your task is the next step of arithmetic modulo 5: the negative of a remainder, and subtraction. You write the bodies of two instances and no proof.

1. Open the file. `Mod5` derives `Repr` and `BEq`, so Lean can print remainders and compare them with `==`. `n % 5` (read "n mod 5") is the remainder of `n` after division by 5.
2. GAP g1, the field `neg a` of `instance : Neg Mod5`: the negative of `a` is the remainder `r` with `a + r` equal to 0 modulo 5. For `a` with value 2 that is 3. Write it as one `Mod5`, `⟨…⟩`, from `a.val`. Then check your formula on `a` with value 0 by hand: its negative must be stored as 0, the only remainder the instances produce, and not as 5.
3. GAP g2, the field `sub a b` of `instance : Sub Mod5`: `a - b` is `a` plus the negative of `b`. Use the file's `+` and the `-` you wrote in g1. Subtracting the `val` fields directly does not work: natural-number subtraction stops at 0, so `1 - 3` would come out as 0.
4. Delete the `-- GAP` marker in each region. Leave the lines that start with `-- >>>` and `-- <<<` as they are.

What the hidden checks evaluate, with `==`: `-2` must be the remainder 3, `-0` must be 0, `4 + -4` must be 0, and `1 - 3`, `4 - 4` and `0 - 1` must be 3, 0 and 4, all at type `Mod5`.

Repo path: `chapters/02-data-you-define/exercises/05-ex2m-negatives-modulo-five/Mod5Neg.lean`

Done when: `./prove check 02-05-ex2m` prints "goal met: pass".
