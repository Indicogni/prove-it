---
id: CP1-spec
tier: checkpoint
minutes: 50
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint 1, blank page: timeouts and retries

> **Not gradable yet.** The grader cannot check this item in place yet: `./prove check --checkpoint 1`
> prints "not implemented yet", and `./prove check checkpoints/CP1-after-07/spec` prints "nothing
> to check" without grading anything. Until the checkpoint check lands, "How to check today" in
> `../README.md` says what works.

## Requirement

A client retries a failed request. Before retry `k` it waits `s k` seconds, so a retry schedule
is a function `s : Nat → Nat`. `Timeouts.lean` fixes one schedule, the linear backoff
`backoff k = 3 * k + 2`, and one word: `Covers t w` says that a client timeout of `t` seconds
covers a wait of `w` seconds, that is, `w ≤ t`.

**Part A: prove or refute.** Four claims, each with its negation:

1. Whatever timeout you name, some retry of the backoff waits longer than it.
2. One retry of the backoff waits longer than any timeout you name.
3. Every wait of the backoff is an odd number of seconds, or a whole number of 4-second ticks.
4. For any schedule `s`, retry `n + 0` and retry `0 + n` wait the same.

Each pair holds one true statement and one false one. For each pair, prove the true one and
leave the other as shipped, with its GAP marker. Read each claim as a game before you write
anything: who picks first, and what must the other side answer? A refutation assumes the claim
and applies it to a value you choose.

**Part B: a definition from prose.** Operations wants one client timeout that is long enough for
every retry. Call a schedule **bounded** when some single timeout covers all of its waits. Write
this as the definition `Bounded (s : Nat → Nat) : Prop` in region `s1`, using `Covers`. Then
prove the nine theorems below it: two schedules that are bounded, a family of them, three that
are not, a family of those, and two consequences. If a theorem refuses to be proved, read your
definition again before you read the theorem again: the theorems are fixed, and they were
chosen so that each misreading of the prose we know of fails at least one of them.

The statements and the objects are supplied. The proof bodies and the body of `Bounded` are
yours, with no skeleton.

## Required interface

| File | Namespace | Name | Statement | Yours |
|---|---|---|---|---|
| `Timeouts.lean` | `Timeouts` | `backoff`, `Covers` | as supplied | nothing |
| | | `outgrows_each` / `_neg` | `∀ t : Nat, ∃ k : Nat, t < backoff k`, and its `¬` | one of g1, g2 |
| | | `one_outgrows_all` / `_neg` | `∃ k : Nat, ∀ t : Nat, t < backoff k`, and its `¬` | one of g3, g4 |
| | | `odd_or_four` / `_neg` | `∀ k : Nat, ¬ 2 ∣ backoff k ∨ 4 ∣ backoff k`, and its `¬` | one of g5, g6 |
| | | `zero_shift` / `_neg` | `∀ (s : Nat → Nat) (n : Nat), s (n + 0) = s (0 + n)`, and its `¬` | one of g7, g8 |
| | | `Bounded` | `(s : Nat → Nat) : Prop` | the body, s1 |
| | | `flat`, `cycle`, `cappedAt`, `stepUp`, `twice`, `ramp` | the schedules of Part B, as supplied | nothing |
| | | `bounded_flat`, `bounded_cycle` | `Bounded flat`, `Bounded cycle` | g9, g10 |
| | | `bounded_cappedAt` | `∀ c : Nat, Bounded (cappedAt c)` | g11 |
| | | `not_bounded_backoff`, `not_bounded_stepUp`, `not_bounded_twice` | `¬ Bounded …` | g12 to g14 |
| | | `not_bounded_ramp` | `∀ c : Nat, ¬ Bounded (ramp c)` | g15 |
| | | `bounded_first_three` | `(s : Nat → Nat) (h : Bounded s) : ∃ t : Nat, Covers t (s 0) ∧ Covers t (s 1) ∧ Covers t (s 2)` | g16 |
| | | `not_bounded_of_outgrows` | `(s : Nat → Nat) (h : ∀ t : Nat, ∃ k : Nat, t < s k) : ¬ Bounded s` | g17 |

`∣` is read "divides" and typed `\mid`; `a ∣ b` means `b = a * c` for some `c` (03-04).

Axioms: every statement and the definition are held to the constructive list (`propext` and
`Quot.sound`, no `Classical.choice`). No proof here needs a classical step, and a proof by
contradiction (`Classical.byContradiction`, 05-06) is refused. One trap: `omega` on a goal with
`≤`, `<` or `=` alone stays within the list, but `omega` on a goal that is an `∧` brings in
`Classical.choice`, and the report then blames `by_cases` or `by_contra`, which you did not
write. Split the goal first, with `constructor` or `exact ⟨by omega, by omega⟩`, and give
`omega` one comparison at a time. Run `./prove axioms` on your file to see what each theorem
rests on.

Witnesses: the hidden theorem `first_three_witness` applies `bounded_first_three` to `flat` and
your `bounded_flat`, and `outgrows_witness` applies `not_bounded_of_outgrows` to `backoff`, so
neither consequence is true only because its hypotheses can never hold. You do not write them.
The Part A statements have no hypotheses.

Tactic policy: what the course has introduced by lesson 07-05 on every path, for example
`intro`, `rintro`, `obtain`, `exists`, `refine`, `constructor`, `exact`, `apply`, `unfold`,
`rw`, `rfl`, `decide`, `calc` and `omega`, and terms such as `exact absurd h h'` (05-03; there
is no `absurd` tactic) and `▸` (07-02). Not `rw … at`, `rwa` or `funext` (07-03 and 07-04 are
not on every path), not `simp`, and no library fact the course has not introduced. Until the course registers `+`, `*`, `<` and `≤` for your own lines, write a witness
as a variable, a numeral or a function of the file applied to one, and leave the arithmetic to
`omega` after `unfold`. Inside `Bounded` you may write `∀`, `∃`, `∧`, `∨`, `¬`, `→`, `=`, `∣`,
numerals and `Covers`; the grader refuses the schedules of Part B there.

## What the grader checks

Once the checkpoint check lands (see the notice at the top), `./prove check --checkpoint 1` grades
this file with the rest of the checkpoint, and `./prove check checkpoints/CP1-after-07/spec`
grades it alone. A pass means the proofs were checked
by the kernel against the locked statements, and in detail:

- Every statement and every object is locked: only the GAP regions are yours.
- Each pair is finished when exactly one of its statements has no GAP marker and passes every
  check. If you answer both, the report names the one that cannot be proved and asks you to
  restore its marker.
- No `sorry` remains outside the unchosen slots, and every axiom list is within the constructive
  list.
- `Bounded` uses only the vocabulary above, and all nine Part B theorems are proved about it.
- The tactic policy of lesson 07-05, and the constructs a gate refuses in your regions
  (`axiom`, `set_option`, `macro` and the rest of AUTHORING §7.9).
- Hidden checks use your true statements at concrete values, use your refutations against
  stronger claims, and apply your Part B theorems.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are
honour-system level for a learner who owns the files, because you can edit anything on your
machine. Local runs are not a sandbox: elaborating a Lean file runs code. The sandboxed verdict
needs a Linux host with unprivileged user namespaces; otherwise it comes from CI.

If the check fails, read which check and which theorem the report names; for most checks it
also names a lesson to revisit. Retake on the twin (`./prove check --checkpoint 1 --twin`) after
at least a day.

Done when: `./prove check --checkpoint 1` prints "goal met: pass" for `spec`. That command does not
grade yet; until it does, the most a local run can show is the partial check under "How to
check today" in `../README.md`.
