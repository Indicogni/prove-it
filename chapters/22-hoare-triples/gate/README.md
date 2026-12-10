---
id: 22-gate
tier: gate
minutes: 90
lesson: 22-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 22: the peak of a batch

## Requirement

A monitoring job reads a batch of request timings, in milliseconds, and reports the slowest one:
the peak latency. `peak` is that job, written in the chapter's tiny language. It copies the first
timing into `m`, then walks the rest of the batch with the index `i`; whenever a cell is above
`m`, that cell becomes the new `m`.

Two things are yours.

1. **The definition** (region `s1`). Write `IsMaxOf a m`: "`m` is the largest cell of `a`". The
   grader never reads it. The locked theorems test it on lists, and you prove each test. It must
   accept 410 for `batch`, 5 for `twice` and `n` for every list `[n]`. It must reject
   100 for `[3, 9, 4]` (above every cell, but not a cell), 3 and 4 for the same list (cells, but
   not the largest), 0 for the empty list (`readAt` returns 0 past the end, and an empty batch has
   no peak), and `n + 1` for `[n]`. If a test will not go through, your definition accepts a wrong
   answer or rejects a right one: change the definition, not the test.
2. **The contract** (region `g12`). Prove `peak_correct`: every run of `peak` that starts on a
   batch with at least one timing, and finishes, ends with `IsMaxOf` of the batch and `m`. The
   program has a loop, so the proof needs a loop invariant, and choosing it is the main step of
   the gate (lessons 22-03 and 22-04).

The triple is partial correctness: it speaks only about runs that finish. That `peak` stops is a
separate claim, which the gate does not ask for.

This is a stage III gate: the language, the program and the statements are supplied. You write
one definition and every proof; lemmas of your own go in `helpers`.

## Required interface

File `chapters/22-hoare-triples/gate/Peak.lean`, namespace `Peak`.

| Name | Type or statement | You |
|---|---|---|
| `readAt`, `Cmd`, `exec`, `Triple`, `wp`, `wp_sound`, `triple_of_wp`, `seq_rule`, `loop_rule` | the chapter's language, copied unchanged from `demos/TinyLang.lean` | read |
| `PeakState` | `structure PeakState where arr : List Nat; i : Nat; m : Nat` | read |
| `peak` | `Cmd PeakState`: set `m` to cell 0 and `i` to 1, then `while i < arr.length`, replace `m` by cell `i` when it is above `m`, and add 1 to `i` | read |
| `batch`, `twice` | `List Nat`: `[120, 340, 95, 410, 220]` and `[5, 5]` | read |
| `IsMaxOf` | `(a : List Nat) (m : Nat) : Prop` | write the body (`s1`) |
| `holds_ref` | `IsMaxOf batch 410` | prove (kill) |
| `holds_dup` | `IsMaxOf twice 5` | prove (kill) |
| `holds_family` | `∀ n, IsMaxOf [n] n` | prove (kill) |
| `kills_unattained` | `¬ IsMaxOf [3, 9, 4] 100` | prove (kill) |
| `kills_first` | `¬ IsMaxOf [3, 9, 4] 3` | prove (kill) |
| `kills_last` | `¬ IsMaxOf [3, 9, 4] 4` | prove (kill) |
| `kills_empty` | `¬ IsMaxOf [] 0` | prove (kill) |
| `kills_family` | `∀ n, ¬ IsMaxOf [n] (n + 1)` | prove (kill) |
| `kills_late` | `¬ IsMaxOf [3, 4, 9] 4` | prove (kill) |
| `upper_of` | `∀ a m, IsMaxOf a m → ∀ j, j < a.length → readAt a j ≤ m` | prove |
| `attained_of` | `∀ a m, IsMaxOf a m → ∃ j, j < a.length ∧ readAt a j = m` | prove |
| `peak_correct` | `Triple (fun s => 0 < s.arr.length) peak (fun s => IsMaxOf s.arr s.m)` | prove |

`¬` is read "not" (typed `\not`), `∀` "for all" (typed `\forall`), `∃` "there exists" (typed `\exists`), `≤` "is at most" (typed `\le`).

**Vocabulary.** The body of `IsMaxOf` may use `readAt`, `List.length`, numerals, `<`, `≤`, `=`
and the logic of chapters 03 to 06 (`∧`, `∨`, `¬`, `→`, `∀`, `∃`). It may not name `batch`,
`twice` or `peak`: say what "largest" means for every list, not which lists have which peak. Bound
each quantifier by the length (`∀ j, j < a.length → …`), so that `decide` can check your
definition on a concrete list after `unfold IsMaxOf`.

**Witness.** The hidden theorem `Peak.Hidden.peak_run_witness` applies `peak_correct` to one
finished run on `batch`: a state meets the precondition, and the run ends. You do not write it.

**Axioms:** the standard list (`propext`, `Quot.sound`, `Classical.choice`).

**Tactic policy.** What the course has introduced by lesson 22-04 on the software path, for
example `unfold`, `apply`, `intro`, `refine`, `obtain`, `split`, `next`, `by_cases`, `rw`,
`simp only`, `simpa`, `omega`, `decide` and `exact`, and the constants `Nat.le_refl`,
`Nat.le_trans`, `Nat.lt_irrefl`, `absurd` and `Classical.byContradiction`. Chapter 22 adds no
tactic. `decide +kernel` (lesson 23-05) and `native_decide` are refused. The library name
`decide_eq_true_eq` has no course entry yet: after `split` on a condition, turn the hypothesis
`decide (…) = true` back into the condition with `simpa using h` or `simp at h`.

## What the grader checks

`./prove check --gate 22` grades the file. A pass means your proofs were checked by the kernel
against the locked statements, and in detail:

- Every theorem is locked, and the language, `PeakState`, `peak`, `batch` and `twice` stay as
  supplied. Your regions are `s1`, `helpers` and the GAPs `g1` to `g12`, which run down the file
  in the order of the table: one per theorem from `holds_ref` to `attained_of`, then `peak_correct`
  in `g12`. A report that names a region names the row.
- No `sorry` remains, and every proof stays within the standard axioms.
- Vocabulary: the body of `IsMaxOf` uses only the names listed above.
- The kills: the three `holds_…` theorems make an always-false `IsMaxOf` fail, the six `kills_…`
  theorems make an always-true one fail, and `holds_family` makes a definition that lists the two
  batches fail. A definition with only one of the two halves of "largest" fails at least one
  kill. `upper_of` speaks about every list: a definition that compares the peak with only some
  cells (all but the last, all but the first, the first three) cannot prove it, even when every
  list in the kills happens to pass. `attained_of` does the same for the other half: a definition
  that checks "some cell equals it" on only some cells cannot prove it.
- Hidden checks run the supplied `peak` with a budget of 100 on batches of one timing, with the
  peak first, with the peak last and with the peak twice, and check `m` at the end (and `i` once);
  one more checks that too small a budget gives no final state. They pin the program you were
  given, not your definition: your definition is judged by the kills and by `peak_correct`.
- The tactic policy of lesson 22-04.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9
  are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files, because you can edit anything on your machine. Local runs
are not a sandbox: elaborating a Lean file runs code. The course plans a sandboxed rung,
`lake comparator`, through `./prove check --sandbox` and a CI job; both are still being brought
up, and until they land no sandboxed verdict is in force (lesson 12-05).

The paper item for this gate is `PAPER.md`; its rubric is "22-gate paper rubric" in
`chapters/22-hoare-triples/HINTS.md`. If the gate fails, read which check and which theorem the
report names; for most checks it also names a lesson to revisit. Retake on the twin
(`./prove check --gate 22 --twin`) after at least a day.

Done when: `./prove check --gate 22` prints "goal met: pass".
