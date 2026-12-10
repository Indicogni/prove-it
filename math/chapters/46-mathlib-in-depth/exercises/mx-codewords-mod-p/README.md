---
id: 46-mx
tier: mixed
minutes: 20
lesson: 46-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Three letters modulo p

Fix a prime `p`. A word is three letters, each a residue modulo `p`, and a word is accepted when its three letters add up to `0` modulo `p`. The map `sum3 p` sends a word to that sum; it is supplied, with its proof that it respects sums and scalar multiples. How many words are accepted?

Count by hand for `p = 2` and `p = 3` first, and write both counts in your `NOTES.md`. The count `p ^ 2` holds for every modulus, prime or not: pick the first two letters freely, and the third is forced. This file proves it by dimension, and dimension needs a field, which is why the statements carry `[Fact p.Prime]`.

Prove `finrank_ker_sum3` in GAP `g1` (the accepted words form a space of dimension 2 over `ZMod p`) and `card_ker_sum3` in GAP `g2` (there are `p ^ 2` of them). Lemmas of your own go in the `helpers` region.

The check applies both statements at small primes, so they must hold as stated.

The file is `math/chapters/46-mathlib-in-depth/exercises/mx-codewords-mod-p/CodewordsModP.lean`.

Done when: `./prove check 46-mx` prints "goal met: pass".
