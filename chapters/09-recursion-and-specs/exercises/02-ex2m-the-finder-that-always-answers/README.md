---
id: 09-02-ex2m
tier: core
minutes: 8
lesson: 09-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The finder that always answers

A divisor finder takes `n` and may return a divisor `d` of `n` with `1 < d < n`. The file defines its two promises, `IsSoundFinder` (whatever it returns is right) and `IsCompleteFinder` (whenever such a divisor exists, it returns something), and supplies the lesson's worked pair as a model: `neverFinds`, which returns `none`, is sound and not complete.

The changed function is `alwaysOne`, which returns `some 1` for every `n`.

1. `alwaysOne_complete`: `alwaysOne` keeps the completeness promise. Introduce the number, the divisor fact and the equation `alwaysOne n = none`. Can that equation have been built?
2. `alwaysOne_unsound`: `alwaysOne` breaks the soundness promise. Assume the promise as `h`, apply it to one number and to the answer `alwaysOne` gives there, and read what `h` then claims about `1`. `obtain` takes a conjunction apart.

`alwaysOne` and `neverFinds` mirror each other: each keeps one promise and breaks the other.

The file is `chapters/09-recursion-and-specs/exercises/02-ex2m-the-finder-that-always-answers/AlwaysOne.lean`. A code variant of the same skill is `09-02-ex2`; do either.

Done when: `./prove check 09-02-ex2m` prints "goal met: pass".
