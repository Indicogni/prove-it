---
id: 06-05-ex2m
tier: core
minutes: 8
lesson: 06-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# As big as each

Three statements of the shape "for each …, there is …", and one swap. In each of the three the witness is chosen after the names before it, so it may be written in terms of them.

1. Prove `each_has_bigger_member`: in every list `xs`, each member `x` has a member `m` with `x ≤ m`. The supplied `intro xs x hx` gives you an arbitrary list, an arbitrary member, and `hx : x ∈ xs`. `∃ m ∈ xs, …` asks for three things: a number, a proof that it is in `xs`, and a proof of the inequality.
2. Prove `has_multiple_at_least`: every number `a` has a multiple `b` with `a ≤ b`. On `Nat`, `a ∣ b` is itself an `∃`: it means `b = a * c` for some `c`. If your witness is `a` itself, the divisibility half is `a ∣ a`, and the library fact `Nat.dvd_refl` (lesson 03-04) proves it. Building that half by hand as `⟨1, by rfl⟩` does not work: `rfl` computes `a * 1` only as far as `0 + a`, and with `a` unknown it cannot reduce that to `a` (lesson 06-04, after `divides_multiple`).
3. Prove `eventually_at_least`: for every bound `k` there is a threshold `N` such that every `n` with `N ≤ n` has `k ≤ n`. It has the shape of an ε-N definition, here the one for "the sequence `n` tends to infinity": the threshold is chosen after the bound, so it may be written in terms of `k`. After the supplied `intro k`, give the threshold and then a function that takes `n` and the proof of `N ≤ n`.
4. Prove `no_threshold_for_every_bound`: the same body with `∃ N` moved in front of `∀ k` is false. Open the box with `rintro` (lesson 06-03), then use the promise at one bound `k` and one number `n` that break it, as `one_for_all_fails` does in lesson 06-05. `Nat.lt_irrefl` (lesson 06-03) closes it: on `Nat`, `N < N` means `N + 1 ≤ N`.
5. In `chapters/06-quantifiers/NOTES.md` (run `./prove notes 06` if it is missing), under 06-05, answer: which multiples of `a` are below `a`? Why can the witness in step 2 not be one of them?

File: `chapters/06-quantifiers/exercises/05-ex2m-as-big-as-each/AsBigAsEach.lean`

Done when: `./prove check 06-05-ex2m` prints "goal met: pass".
