---
id: 03-gate-twin
tier: twin
minutes: 40
lesson: 03-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 03 twin: six claims about lists

## Before you open the file

Here are six claims in plain words. Four are true and two are false.

1. The command line `--host db --port 5432 --user app` has its flags and values in pairs.
2. If a list of strings comes in pairs, it still does after you put three more flag-and-value
   pairs in front of it.
3. If the batch size divides the page size, the page size divides the number of records, and the
   number of records divides the daily quota, then the batch size divides the number of records,
   and it divides the quota.
4. If `a` divides `b`, `b` divides `c`, `c` divides `d` and `d` divides the number of records,
   then `a` divides the number of records.
5. Reversing the list `[3, 1, 2]` gives `[2, 3, 1]`.
6. The first three items of `[1, 2] ++ [3, 4]` (the two lists joined) are `[1, 2]`.

Run `./prove notes 03` once (it writes `chapters/03-statements-are-types/NOTES.md` and never
overwrites your answers; `NOTES.md` is yours, so keep it out of commits to a public fork). Add a heading `## 03-gate-twin` at its end. Under it, write which two claims
are false and, for each, one sentence on why. Do this before you open `ListClaims.lean`: the file states the false claims in a
form that gives the answer away. Then compare with "03-gate-twin paper rubric" in
`chapters/03-statements-are-types/HINTS.md`. The grader does not read this prediction.

## Requirement

Prove the four true claims, and show that the two false claims are false.

"Comes in pairs" is the statement `Paired xs`, defined in the file: the empty list is paired, a
list of one item is not, and a list of two or more items is paired when the list after its first
two items is. It is built like `IsEven` from lesson 03-01, with lists in place of numbers.
"Divides" is `∣`, read "divides" and typed `\mid`; it is not the keyboard bar `|`. On natural
numbers, `a ∣ b` means that `b = a * c` for some natural number `c` (lesson 03-04). The number of
records is `records.length`, the length of the list `records`.

A false claim has no proof, so the file cannot state it as a theorem. Each false claim is an
equation between fixed lists of numbers, for which the library ships a decision procedure: a
program that computes `true` or `false`, together with a proof that the answer is right (lesson
03-01). The file states
each false claim in its Bool form, `decide (claim) = false`: running the claim's decision procedure
gives `false`. Proving that equation is how this gate shows a claim is false. Chapter 05 shows how
to state "this claim is false" as a statement of its own, with `¬` (lesson 05-03).

This is a stage I gate: the definition, the statements and the names are supplied. You write the
six proof bodies, each in its own GAP region.

## Required interface

| File | Namespace | Name | Statement | Axioms |
|---|---|---|---|---|
| `ListClaims.lean` | `ListClaims` | `Paired` | `List String → Prop` (supplied definition, unchanged) | |
| `ListClaims.lean` | `ListClaims` | `flags_paired` | `Paired ["--host", "db", "--port", "5432", "--user", "app"]` | standard |
| `ListClaims.lean` | `ListClaims` | `paired_add_three` | `(k1 v1 k2 v2 k3 v3 : String) (rest : List String) : Paired rest → Paired (k1 :: v1 :: k2 :: v2 :: k3 :: v3 :: rest)` | standard |
| `ListClaims.lean` | `ListClaims` | `batch_both` | `(batch page quota : Nat) (records : List Nat) (hb : batch ∣ page) (hp : page ∣ records.length) (hq : records.length ∣ quota) : batch ∣ records.length ∧ batch ∣ quota` | standard |
| `ListClaims.lean` | `ListClaims` | `batch_four_links` | `(a b c d : Nat) (records : List Nat) : a ∣ b → b ∣ c → c ∣ d → d ∣ records.length → a ∣ records.length` | standard |
| `ListClaims.lean` | `ListClaims` | `reverse_false` | `decide ([3, 1, 2].reverse = [2, 3, 1]) = false` | standard |
| `ListClaims.lean` | `ListClaims` | `take_false` | `decide (([1, 2] ++ [3, 4]).take 3 = [1, 2]) = false` | standard |

Axioms: "standard" allows `propext`, `Quot.sound` and `Classical.choice`. It refuses `sorryAx`
and any axiom you declare yourself.

Witnesses: the hidden theorems `paired_add_three_witness`, `batch_both_witness` and
`batch_four_links_witness` apply each theorem with hypotheses to concrete lists and numbers where
every hypothesis holds (for example the links `2 ∣ 4`, `4 ∣ 8`, `8 ∣ 16` and a list of 16
records). You do not write them.

Tactic policy: what chapter 03 has taught, at lesson 03-04, as in the primary gate: the tactics
`exact`, `trivial`, `rfl` and `decide`; the terms `fun h => …`, a proof applied to its arguments,
the pair `⟨_, _⟩` and `by …` inside a term; and the library facts `Nat.dvd_refl` and
`Nat.dvd_trans`. Where a goal needs `rfl` or `trivial`, write the tactic, `by rfl` or
`by trivial`, in your GAP: not the term `rfl` or `trivial`, and not `exact rfl` or `exact trivial`,
which use the same terms. Tactics from later chapters, such as `intro`, `apply`, `constructor` or
`assumption`, are refused, and so is `native_decide`.

## What the grader checks

`./prove check --gate 03 --twin` grades the file. A pass means the proofs were checked by the kernel
against the locked statement, and in detail:

- Each statement is locked: the six theorems must exist with exactly the statements above, and
  `Paired` must stay as supplied. Only the proof bodies inside the GAP regions are yours. Each GAP
  region starts on the line below the one that ends in `:=`. Leave that line as it is and write
  the proof in the region; for a tactic proof, start the region with `by` (as in `by decide`),
  rather than adding `by` to the end of the `:=` line.
- No `sorry` remains, and every proof stays within the standard axiom list.
- The tactic policy of lesson 03-04: a tactic, construct or library fact the course has not
  introduced by then is refused in your regions.
- Hidden checks use your theorems at concrete lists, for example `paired_add_three` on top of
  your `flags_paired`.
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

The paper item is `PAPER.md` in this folder; its rubric is "03-gate-twin paper rubric" in
`chapters/03-statements-are-types/HINTS.md`.

Done when: `./prove check --gate 03 --twin` prints "goal met: pass".
