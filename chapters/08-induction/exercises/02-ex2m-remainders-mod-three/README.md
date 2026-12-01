---
id: 08-02-ex2m
tier: core
minutes: 8
lesson: 08-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Remainders on division by three

Every number leaves remainder 0, 1 or 2 when you divide it by 3. Written without `%`: every `n` is `3 * k`, `3 * k + 1` or `3 * k + 2` for some `k`.

1. Read the model in the file: the proof of `even_or_odd` from the lesson, complete. Its step takes the witness out of the hypothesis and picks the next one.
2. Prove `mod_three` in GAP `g1` by induction on `n` (the check asks for `induction`, and refuses `/` and `%`, which would skip it). The hypothesis now has three alternatives, so taking it apart gives three cases. In each, decide which `k` works for `m + 1`, and which of the three sides of the "or" holds.

The file is `chapters/08-induction/exercises/02-ex2m-remainders-mod-three/ModThree.lean`. The code variant of this item is `08-02-ex2`; do either.

Done when: `./prove check 08-02-ex2m` prints "goal met: pass".
