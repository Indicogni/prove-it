---
id: 03-gate
tier: gate
minutes: 40
lesson: 03-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 03: six claims about numbers

## Before you open the file

Here are six claims in plain words. Four are true and two are false.

1. Twenty is even.
2. If a natural number `n` is even, then `n + 6` is even.
3. If `a` divides `b`, `b` divides `c` and `c` divides `d`, then `a` divides `c`, and `a` divides `d`.
4. If `a` divides `b`, `b` divides `c`, `c` divides `d` and `d` divides `e`, then `a` divides `e`.
5. Two to the tenth power is one thousand.
6. Thirteen divides one thousand.

Run `./prove notes 03` once (it writes `chapters/03-statements-are-types/NOTES.md` and never
overwrites your answers; `NOTES.md` is yours, so keep it out of commits to a public fork). Add a heading `## 03-gate` at its end. Under it, write which two claims
are false and, for each, one sentence on why. Do this before you open `ParityClaims.lean`: the file states the false claims in a
form that gives the answer away. Then compare with "03-gate paper rubric" in
`chapters/03-statements-are-types/HINTS.md`. The grader does not read this prediction.

## Requirement

Prove the four true claims, and show that the two false claims are false.

"Even" is the statement `IsEven n` from lesson 03-01, defined in the file. "Divides" is `∣`, read
"divides" and typed `\mid`; it is not the keyboard bar `|`. On natural numbers, `a ∣ b` means that
`b = a * c` for some natural number `c` (lesson 03-04).

A false claim has no proof, so the file cannot state it as a theorem. Each false claim is built
from `=` and `∣` on fixed numbers, for which the library ships decision procedures: programs that
compute `true` or `false`, together with a proof that the answer is right (lesson 03-01). The file states
each false claim in its Bool form, `decide (claim) = false`: running the claim's decision procedure
gives `false`. Proving that equation is how this gate shows a claim is false. Chapter 05 shows how
to state "this claim is false" as a statement of its own, with `¬` (lesson 05-03).

This is a stage I gate: the statements and the names are supplied. You write the six proof
bodies, each in its own GAP region.

## Required interface

| File | Namespace | Name | Statement | Axioms |
|---|---|---|---|---|
| `ParityClaims.lean` | `ParityClaims` | `IsEven` | `Nat → Prop` (supplied definition, unchanged) | |
| `ParityClaims.lean` | `ParityClaims` | `even_twenty` | `IsEven 20` | standard |
| `ParityClaims.lean` | `ParityClaims` | `even_add_six` | `(n : Nat) : IsEven n → IsEven (n + 6)` | standard |
| `ParityClaims.lean` | `ParityClaims` | `dvd_both` | `(a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) : a ∣ c ∧ a ∣ d` | standard |
| `ParityClaims.lean` | `ParityClaims` | `dvd_four_links` | `(a b c d e : Nat) : a ∣ b → b ∣ c → c ∣ d → d ∣ e → a ∣ e` | standard |
| `ParityClaims.lean` | `ParityClaims` | `pow_ten_false` | `decide (2 ^ 10 = 1000) = false` | standard |
| `ParityClaims.lean` | `ParityClaims` | `thirteen_false` | `decide (13 ∣ 1000) = false` | standard |

Axioms: "standard" allows `propext`, `Quot.sound` and `Classical.choice`. It refuses `sorryAx`
and any axiom you declare yourself.

Witnesses: the hidden theorems `even_add_six_witness`, `dvd_both_witness` and
`dvd_four_links_witness` apply each theorem with hypotheses to concrete numbers where every
hypothesis holds (for example the links `2 ∣ 4`, `4 ∣ 8`, `8 ∣ 16` and `16 ∣ 32`). You do not write them.

Tactic policy: what chapter 03 has taught, at lesson 03-04: the tactics `exact`, `trivial`, `rfl` and
`decide`; the terms `fun h => …`, a proof applied to its arguments, the pair `⟨_, _⟩` and `by …`
inside a term; and the library facts `Nat.dvd_refl` and `Nat.dvd_trans`. Where a goal
needs `rfl` or `trivial`, write the tactic, `by rfl` or `by trivial`, in your GAP: not the term
`rfl` or `trivial`, and not `exact rfl` or `exact trivial`, which use the same terms. Tactics from later
chapters, such as `intro`, `apply`, `constructor` or `assumption`, are refused, and so is
`native_decide`.

## What the grader checks

`./prove check --gate 03` grades the file. A pass means the proofs were checked by the kernel
against the locked statement, and in detail:

- Each statement is locked: the six theorems must exist with exactly the statements above, and
  `IsEven` must stay as supplied. Only the proof bodies inside the GAP regions are yours. Each GAP
  region starts on the line below the one that ends in `:=`. Leave that line as it is and write
  the proof in the region; for a tactic proof, start the region with `by` (as in `by decide`),
  rather than adding `by` to the end of the `:=` line.
- No `sorry` remains, and every proof stays within the standard axiom list.
- The tactic policy of lesson 03-04: a tactic, construct or library fact the course has not
  introduced by then is refused in your regions.
- Hidden checks use your theorems at concrete numbers, for example `even_add_six` twice, starting
  from your `even_twenty`.
- The witnesses show the hypotheses can hold, so no claim is true only because its hypotheses
  can never be met.
- In a gate, these constructs are refused in your regions: `axiom`, `macro`, `macro_rules`,
  `syntax`, `notation`, `infix`, `elab`, `elab_rules`, `set_option` (except `pp.*` display
  options), `attribute`, `instance`, `local instance`, `@[implemented_by]`, `@[extern]`,
  `@[csimp]`, `native_decide`, `decide +native`, `unsafe`, `opaque`, `partial`, `initialize`,
  `builtin_initialize`, `run_cmd`, `run_tac`, `#eval` with `IO`, `debug.*` options,
  `maxHeartbeats 0`, and extra `import` lines. `private` is refused everywhere.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files, because you can edit anything on your machine. Local runs
are not a sandbox: elaborating a Lean file runs code. The sandboxed verdict needs a Linux host
with unprivileged user namespaces; otherwise it comes from CI.

The paper item for this gate is `PAPER.md`; its rubric is "03-gate paper rubric" in
`chapters/03-statements-are-types/HINTS.md`. If the gate fails, read which check and which theorem
the report names; for most checks it also names a lesson to revisit. Retake on the twin
(`./prove check --gate 03 --twin`) after at least a day.

Done when: `./prove check --gate 03` prints "goal met: pass".
