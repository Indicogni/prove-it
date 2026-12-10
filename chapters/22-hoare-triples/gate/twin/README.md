---
id: 22-gate-twin
tier: twin
minutes: 75
lesson: 22-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 22 twin: the first match in a log

## Requirement

A support tool looks up a request ID in a log and returns where it first appears. `findIdx` is that
lookup, in the chapter's tiny language: it sets `i` to 0, then steps forward while `i` is inside
the log and the cell at `i` is not the ID. When the ID is absent, `i` ends at the log's length.

Two things are yours.

1. **The definition** (region `s1`). Write `IsFirstMatch a key i`: "`i` is the first index whose
   cell is `key`, or the length of `a` when `key` is not in `a`". The grader never reads it; the
   locked theorems test it, and you prove each test. It must accept 1 for 3 in `requestLog`, 2
   for 3 in `quietLog`, and 0 for `n` in `[n]`. It must reject the second 3 of `requestLog`,
   "absent" for 3 in `[7, 3]`, index 0 of `[7, 3]` (its cell is 7), an index past the end, and
   "absent" for `n` in `[n]`. If a test will not go through, change the definition, not the test.
2. **The contract** (region `g12`). Prove `findIdx_correct`: every run of `findIdx` that finishes
   ends with `IsFirstMatch` of the log, the ID and `i`. The loop invariant is the main step
   (lessons 22-03 and 22-04).

The definition has two halves: the cell at `i` is the ID when `i` is inside the log (sound), and
no cell before `i` holds it, so "absent" comes only when the ID is absent (complete). Lesson 22-04
shows a search that meets the first half and misses the second.

The triple is partial correctness; that `findIdx` stops is a separate claim. This is a stage III
gate: the language, the program and the statements are supplied.

## Required interface

File `chapters/22-hoare-triples/gate/twin/FirstMatch.lean`, namespace `FirstMatch`.

| Name | Type or statement | You |
|---|---|---|
| `readAt`, `Cmd`, `exec`, `Triple`, `wp`, `wp_sound`, `triple_of_wp`, `seq_rule`, `loop_rule` | the chapter's language, copied unchanged from `demos/TinyLang.lean` | read |
| `FindState` | `structure FindState where arr : List Nat; key : Nat; i : Nat` | read |
| `findIdx` | `Cmd FindState`: set `i` to 0, then `while i < arr.length ∧ readAt arr i ≠ key`, add 1 to `i` | read |
| `requestLog`, `quietLog` | `List Nat`: `[7, 3, 9, 3]` and `[7, 9]` | read |
| `IsFirstMatch` | `(a : List Nat) (key i : Nat) : Prop` | write the body (`s1`) |
| `holds_ref` | `IsFirstMatch requestLog 3 1` | prove (kill) |
| `holds_absent` | `IsFirstMatch quietLog 3 2` | prove (kill) |
| `holds_family` | `∀ n, IsFirstMatch [n] n 0` | prove (kill) |
| `kills_later` | `¬ IsFirstMatch requestLog 3 3` | prove (kill) |
| `kills_sound_only` | `¬ IsFirstMatch [7, 3] 3 2` | prove (kill) |
| `kills_wrong_cell` | `¬ IsFirstMatch [7, 3] 3 0` | prove (kill) |
| `kills_past_end` | `¬ IsFirstMatch [7, 9] 3 5` | prove (kill) |
| `kills_family` | `∀ n, ¬ IsFirstMatch [n] n 1` | prove (kill) |
| `before_of` | `∀ a key i, IsFirstMatch a key i → ∀ j, j < i → readAt a j ≠ key` | prove |
| `found_of` | `∀ a key i, IsFirstMatch a key i → i < a.length → readAt a i = key` | prove |
| `bound_of` | `∀ a key i, IsFirstMatch a key i → i ≤ a.length` | prove |
| `findIdx_correct` | `Triple (fun _ => True) findIdx (fun s => IsFirstMatch s.arr s.key s.i)` | prove |

`≠` is read "is not equal to" (typed `\ne`); `¬` "not", `∀` "for all", `≤` "is at most".

**Vocabulary.** The body of `IsFirstMatch` may use `readAt`, `List.length`, numerals, `<`, `≤`,
`=`, `≠` and the logic of chapters 03 to 06. It may not name `requestLog`, `quietLog` or
`findIdx`. Bound each quantifier by a number (`∀ j, j < i → …`), so that `decide` can check your
definition on a concrete list after `unfold IsFirstMatch`.

**Witnesses.** The hidden theorems `FirstMatch.Hidden.findIdx_run_witness` and
`FirstMatch.Hidden.findIdx_absent_witness` apply `findIdx_correct` to one finished run that finds
the ID and one where it is absent. You do not write them.

**Axioms:** the standard list (`propext`, `Quot.sound`, `Classical.choice`).

**Tactic policy.** As in the primary gate: what the course has introduced by lesson 22-04 on the
software path, including `Classical.byContradiction`. `decide +kernel` and `native_decide` are
refused, and `decide_eq_true_eq` has no course entry yet (use `simpa using h` or `simp at h`).

## What the grader checks

`./prove check --gate 22 --twin` grades the file. A pass means your proofs were checked by the
kernel against the locked statements, and in detail:

- Every theorem is locked, and the language, `FindState`, `findIdx`, `requestLog` and `quietLog`
  stay as supplied. Your regions are `s1`, `helpers` and the GAPs `g1` to `g12`, which run down
  the file in the order of the table: one per theorem from `holds_ref` to `bound_of`, then
  `findIdx_correct` in `g12`. A report that names a region names the row.
- No `sorry` remains, and every proof stays within the standard axioms.
- Vocabulary: the body of `IsFirstMatch` uses only the names listed above.
- The kills: the `holds_…` theorems make an always-false definition fail, the `kills_…` theorems
  an always-true one, and `holds_family` a definition that lists the two logs. A definition with
  only one of the two halves fails at least one kill. `before_of` speaks about every log: a
  definition that looks for an earlier match in only the first few cells cannot prove it.
  `found_of` and `bound_of` do the same for the other two parts of "first match": the cell at
  the answer holds the ID, and the answer is never past the end of the log.
- Hidden checks run the supplied `findIdx` with a budget of 100 on logs where the ID comes first,
  comes twice, comes last, is absent, and on the empty log; one more checks that too small a
  budget gives no final state. They pin the program you were given, not your definition.
- The tactic policy of lesson 22-04, and the banned constructs of AUTHORING §7.9 in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files. Local runs are not a sandbox: elaborating a Lean file runs
code. The sandboxed rung, `lake comparator`, runs through `./prove check --sandbox` on a Linux host with unprivileged user namespaces, and otherwise in CI (lesson 12-05).

The paper item is `PAPER.md` in this folder; its rubric is "22-gate-twin paper rubric" in
`chapters/22-hoare-triples/HINTS.md`.

Done when: `./prove check --gate 22 --twin` prints "goal met: pass".
