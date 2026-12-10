<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 1, classify: answers

Every claim here about what Lean accepts or refuses is checked in `ClassifyEvidence.lean` in this
folder (`./prove check solutions/checkpoints/CP1-after-07/classify/ClassifyEvidence.lean`). The
tag after each answer names the misconception a wrong answer most often comes from, and the
lesson to reread.

**1.** (a) `Bool`, (b) `Prop`, (c) `Type`. `decide` runs the decision procedure for `3 ∣ 12` and
returns `true` or `false`, a `Bool`. `3 ∣ 12` itself is a statement, which may or may not have a
proof. `Nat → Bool` is a type of data: its values are functions. Reread 03-01 (M3).

**2.** B. The goal is a `¬`, and `¬ P` is `P → False` (05-03), so the move that fits is the one
for an arrow: assume `P`. Here `P` is an `∃` of an `∧`, so `rintro ⟨k, h5, h6⟩` assumes it, opens
the box and splits the pair in one step (06-03); `intro h` followed by `obtain` is the same move
in two steps. After it, `count k` is both 5 and 6, and `unfold count` with `omega` finishes.
A and D fail: the goal is not an `∃` or an `∨`. C runs but throws the `¬` away: the goal becomes
`False` and the box you needed to assume is gone, so nothing is left to prove `False` from.
Reread 05-03 (M24).

**3.** (a), (c), (d) and (e). `*` and `+` on `Nat` compute by recursion on their second argument,
so `n * 0` and `n + 1` compute with `n` unknown; `++` computes by recursion on its first list, so
`[] ++ xs` computes. (e) computes too: `{ r with wait := 5 }` is a new `Retry` whose `attempt` is
copied from `r` (02-01, or 02-00 on the fast lane), so reading that field back gives `r.attempt`, with `r` unknown.
(b) needs a proof (07-01): `0 * n` cannot compute until `n` is known. Reread 07-01 (M32, M33),
and 02-01 (02-00 on the fast lane) for (e) (M57).

**4.** B. "Possibly a different one for each request" means the server may depend on the request:
the request comes first, then its server. A says one server serves every request, a stronger claim. C says every server serves
every request. D says some server serves some request. Reread 06-05 (M18).

**5.** B. After `constructor` there are two goals, and a tactic works on the first one only
(04-02). The first goal is `Covers 5 (s 0)`; `h1` proves `Covers 5 (s 1)`; Lean reports the
mismatch at `exact h1`. Lean does not search the goals for one that fits. Reread 04-02 (M25).

**6.** (a) `Bool`, (b) `Prop`, (c) `Type`, (d) `Prop`. `==` computes a `Bool`; `=` states an
equation, a `Prop`, even when both sides are numbers that compute, and `∀` and `¬` build
statements from statements. Reread 03-01 (M4).

**7.** B. `rw` finds the first sum that matches `n + m`, fixes `n` and `m` from it, replaces every
copy of that one sum, and then tries `rfl` (07-02). Whichever sum it fixes, both sides end up
the same, and the closing `rfl` finishes the goal. A is what a rewrite of "every sum" would do,
which `rw` does not do. D: there is no binder here, only a function applied to a sum, and `rw`
reaches inside it; the binder fence of 07-04 is about `fun x => …`. `omega` cannot close this
goal: to it, `s (a + b)` and `s (b + a)` are two unrelated unknowns. Reread 07-02 (M34).

**8.** Open the box: `obtain ⟨k, hk⟩ := h` (06-03). Then `hk : backoff k = 21` is about a fixed
`k`, and after `unfold backoff at hk` it says `3 * k + 2 = 21`, so `3 * k = 19`, which no natural
number satisfies: `omega` derives `False` from it. The goal has a proof because the hypothesis
is impossible. With 20 in place of 21 it would not: `backoff 6 = 20`. `exists` and `apply h` do
not apply: the goal is not an `∃`, and `h` is not a function. Reread 06-03 (M16).

**9.** B. If one `m` works for every `n`, then for each `n` that same `m` works: P gives Q, whatever
`R` is. The converse fails for some `R`: take `R m n` to be `m = n`. Q holds (answer `n` with
`m = n`) and P is false (no single `m` equals every `n`). For other relations both hold, for
example `R m n` saying `m ∣ n` (P with `m = 1`, Q with `m = n`). Reread 06-05 (M18).

**10.** For `3 * k + 2 = 2 + 3 * k`: `rw [Nat.add_comm]` and `omega` close it, `rfl` does not. The
two sides are equal for every `k`, but only by a law of addition, and with `k` unknown neither
side computes to the other (07-01). `rw [Nat.add_comm]` turns the left sum round and its closing
`rfl` finishes; `omega` handles sums and multiplication by a written number (07-05). For
`backoff 4 = 14`, only `rfl` does: with no unknown, both sides compute to 14 (`decide` works
too). `rw [Nat.add_comm]` finds no sum in `backoff 4 = 14`, because `rw` reads the goal as
written and does not unfold `backoff`. `omega` does not unfold it either: to `omega`,
`backoff 4` is one more unknown number, so it needs `unfold backoff` first. Reread 07-01 and
07-05 (M32, M34).
