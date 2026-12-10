---
id: 43-gate
tier: gate
minutes: 50
lesson: 43-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 43: a range notation and two tactics

## Requirement

A scheduling team checks many facts of one shape: an integer lies in a half-open range, from `lo` (included) to `hi` (excluded), or it does not. `InRange lo hi x` means `lo ≤ x ∧ x < hi`. Make such facts pleasant to state and cheap to prove.

The file supplies the definition and six locked statements. The notation, the two tactics and the proofs are yours: in this chapter the part you write from a blank page is the vocabulary, not the statements.

The course's hidden checks are appended to a copy of your file. They play the teammates who will use your vocabulary: written with your notation, proved by your tactics alone, on goals you have not seen. They use numerals the file never mentions, ranges whose ends are variables, two memberships joined by `∧`, a membership under `¬`, a non-membership whose facts come from another membership, and a rule a teammate adds to `out_of_range` after yours. Any tactic can be extended this way, whether you declare it with `macro` or with `syntax`, and the teammate's newer rule is tried first (lesson 43-03); that check shows your tactic still works alongside it. The locked statements write `InRange` by name; the statement lock compares them, outside your file, with the course's text.

Macros run while Lean reads a file, so the code you write here runs each time your file is checked.

## Required interface

Your file: `chapters/43-macros/gate/InRange.lean`, namespace `InRange`.

| Part | What it is |
|---|---|
| region `s1`: a notation | `x ∈ᵢ [lo, hi)`, read "x is in the range from lo to hi", for `InRange lo hi x`; `∈ᵢ` is typed `\in\_i`. `x + 1 ∈ᵢ [1, n + 1)` is about `x + 1`; `¬ x ∈ᵢ [lo, hi)` denies a membership; each side of `∧` can be a membership. Choose the level |
| region `s2`: the tactic `in_range` | declared with `macro`; proves `InRange lo hi x` whenever both bounds follow by linear arithmetic from the inequalities and equations in context, with numerals or variables |
| region `s3`: the tactic `out_of_range` | proves `¬ InRange lo hi x` from linear facts, including facts inside a hypothesis `InRange lo' hi' x` |

| Theorem (locked) | Statement |
|---|---|
| `five_in` | `InRange 2 9 5` |
| `self_in` | `(n : Int) : InRange n (n + 1) n` |
| `shift_in` | `(x n : Int) (h : InRange 0 n x) : InRange 1 (n + 1) (x + 1)` |
| `ten_out` | `¬ InRange 0 10 10` |
| `lo_le_of_in` | `(lo hi x : Int) (h : InRange lo hi x) : lo ≤ x` |
| `not_in_next` | `(x : Int) (h : InRange 0 5 x) : ¬ InRange 5 10 x` |

Witnesses: hidden theorems apply `shift_in`, `lo_le_of_in` and `not_in_next` where their hypotheses hold. Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`).

Tactic policy: what the course has introduced by lesson 43-05 on both Mastery paths, and the tactics your file declares; tactics inside your quotations are judged too. `split` and `simpa` are on every Mastery path; `native_decide` is refused everywhere. In your regions `notation`, `infix`, `macro`, `syntax` and `macro_rules` are allowed, because they are the skill. Refused: `axiom`, `elab`, `elab_rules`, `instance`, `attribute`, `set_option`, `opaque`, `unsafe`, `partial`, `@[implemented_by]`, `@[extern]`, `@[csimp]`, `run_cmd`, `run_tac`, `initialize`, `private` and extra `import` lines.

## What the grader checks

`./prove check --gate 43` grades the file with the hidden checks appended:

- The definition, the statements and every line outside the GAP regions are unchanged.
- The statement lock reads each stored statement without your notation, macros or rules, so a rule that changes a locked statement is reported even when it prints the same.
- No `sorry`, including one reached through your tactics; standard axioms only.
- The hidden checks elaborate with no error and no `sorry`, and each still states what the course wrote.
- The witnesses apply your theorems; the tactic policy and the refused constructs above.

How far a local pass can be trusted is lesson 43-05's subject, and lesson 41-05's trust ladder in full. The paper item is `PAPER.md`; its rubric is "43-gate paper rubric" in `chapters/43-macros/HINTS.md`. If the gate fails, the report names the check, the theorem and usually a lesson to revisit. Retake on the twin (`./prove check --gate 43 --twin`) after at least a day.

Done when: `./prove check --gate 43` prints "goal met: pass".
