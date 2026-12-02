---
id: 35-00-ex1
tier: warm-up
minutes: 5
lesson: 35-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read the tables

Three of the lesson's sequences, with indices starting at 0:

- the reciprocal sequence: the term with index `n` is `1/(n + 1)`;
- the running mean after one slow request: the first reading is 1000 ms and every later one is 120 ms, so the term with index `n`, the mean of the first `n + 1` readings, is `(1000 + 120n)/(n + 1)`. The lesson rewrote it: the mean minus 120 is `880/(n + 1)`;
- the alternating sequence: 1 at even indices, −1 at odd ones.

The lesson's LAB shows their first terms. Answer three questions in `ANSWERS.toml`, next to this README. Write each answer between the quotes, in the form the question asks for.

1. `recip_index_4`: the term with index 4 of the reciprocal sequence, as a fraction such as `1/7`.
2. `spike_within_10`: the smallest index `N` such that every term of the running mean from index `N` on is within 10 ms of 120 ms. The mean is always above 120 ms, so "within 10 ms" means "the mean minus 120 is below 10". Write the number.
3. `alt_within_half_of_1`: is there an index from which every term of the alternating sequence is within 1/2 of 1? Write `yes` or `no`, in lower case.

The file is `math/chapters/35-limits/exercises/00-ex1-read-the-tables/ANSWERS.toml`. There is no Lean to write.

Done when: `./prove check 35-00-ex1` prints "goal met".
