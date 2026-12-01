---
id: 06-05-ex2m
tier: core
minutes: 8
lesson: 06-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# As big as each

Two statements of the shape "for each …, there is …". In each one the witness is chosen after the names before it, so it may be written in terms of them.

1. Prove `each_has_bigger_member`: in every list `xs`, each member `x` has a member `m` with `x ≤ m`. The supplied `intro xs x hx` gives you an arbitrary list, an arbitrary member, and `hx : x ∈ xs`. `∃ m ∈ xs, …` asks for three things: a number, a proof that it is in `xs`, and a proof of the inequality.
2. Prove `has_multiple_at_least`: every number `a` has a multiple `b` with `a ≤ b`. On `Nat`, `a ∣ b` is itself an `∃`: it means `b = a * c` for some `c`. If your witness is `a` itself, the divisibility half is `a ∣ a`, and the library fact `Nat.dvd_refl` (lesson 03-04) proves it. Building that half by hand as `⟨1, by rfl⟩` does not work: `rfl` computes `a * 1` only as far as `0 + a`, and with `a` unknown it cannot reduce that to `a` (lesson 06-04, after `divides_multiple`).
3. In `chapters/06-quantifiers/NOTES.md` (run `./prove notes 06` if it is missing), under 06-05, answer: which multiples of `a` are below `a`? Why can the witness in step 2 not be one of them?

File: `chapters/06-quantifiers/exercises/05-ex2m-as-big-as-each/AsBigAsEach.lean`

Done when: `./prove check 06-05-ex2m` prints "goal met: pass".
