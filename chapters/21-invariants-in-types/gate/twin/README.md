---
id: 21-gate-twin
tier: gate
minutes: 45
lesson: 21-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 21 twin: a percentage type

## Requirement

A shop's checkout applies discounts. A discount is a whole number of percent from 0 to 100, and
`Percent.lean` puts that bound in the type: a value of `Percent` is a number together with a
proof that it is at most 100. Four named discounts are supplied (`nothing`, `cashierMax`, `steep`,
`everything`), and `nothing` is the default.

1. Write the smart constructor `ofNat?` (region `s1`) for a discount an administrator types in:
   a number up to 100 becomes a discount, anything larger is refused with `none`.
2. Write `clamp` (`s2`) for a coupon form: a number above 100 counts as 100.
3. Write `complement` (`s3`): the share of the price the customer still pays.
4. Write `NeedsApproval` (`s4`): the shop's rule that a discount above 70 percent needs a
   manager's approval. Nobody grades it by reading it: the grader proves facts about it, and a
   wrong definition makes one of them false.
5. Prove the theorems.

No theorem says that a discount stays at or below 100 after `clamp` or `complement`
beyond the one-line `clamp_val_le`: every value of `Percent` carries that proof already. The
theorems and hidden checks cover what the type leaves open: which numbers come out.

This is a stage III gate: the file supplies the type of each definition and every statement; you
write the definitions and the proposition `NeedsApproval`.

## Required interface

| File | Namespace | Name | Type or statement | You |
|---|---|---|---|---|
| `Percent.lean` | `Percent` | `Percent` | `structure Percent where val : Nat; le100 : val ≤ 100` | read |
| `Percent.lean` | `Percent` | `nothing`, `cashierMax`, `steep`, `everything` | `Percent`: 0, 70, 71 and 100 percent | read |
| `Percent.lean` | `Percent` | `Percent.ofNat?` | `(n : Nat) : Option Percent` | write the body (`s1`) |
| `Percent.lean` | `Percent` | `Percent.clamp` | `(n : Nat) : Percent` | write the body (`s2`) |
| `Percent.lean` | `Percent` | `Percent.complement` | `(p : Percent) : Percent` | write the body (`s3`) |
| `Percent.lean` | `Percent` | `NeedsApproval` | `(p : Percent) : Prop` | write the body (`s4`) |
| `Percent.lean` | `Percent` | `clamp_val_le` | `(n : Nat) : (Percent.clamp n).val ≤ 100` | prove |
| `Percent.lean` | `Percent` | `ofNat?_none` | `(n : Nat) (h : 100 < n) : Percent.ofNat? n = none` | prove |
| `Percent.lean` | `Percent` | `ofNat?_val` | `(n : Nat) (p : Percent) (h : Percent.ofNat? n = some p) : p.val = n` | prove |
| `Percent.lean` | `Percent` | `ofNat?_some` | `(n : Nat) (h : n ≤ 100) : ∃ p, Percent.ofNat? n = some p` | prove |
| `Percent.lean` | `Percent` | `clamp_of_le` | `(n : Nat) (h : n ≤ 100) : (Percent.clamp n).val = n` | prove |
| `Percent.lean` | `Percent` | `complement_complement` | `(p : Percent) : p.complement.complement = p` | prove |
| `Percent.lean` | `Percent` | `kills_clamp`, `kills_complement`, `kills_ofNat` | 150 clamps to 100; 30 percent off leaves 70 to pay; 101 is refused | prove (kills) |
| `Percent.lean` | `Percent` | `holds_ref`, `holds_ref2` | `NeedsApproval everything`, `NeedsApproval steep` | prove (kills) |
| `Percent.lean` | `Percent` | `kills_m1`, `kills_m2` | `¬ NeedsApproval cashierMax`, `¬ NeedsApproval nothing` | prove (kills) |
| `Percent.lean` | `Percent` | `approval_of_gt` | `(p : Percent) (h : 70 < p.val) : NeedsApproval p` | prove |
| `Percent.lean` | `Percent` | `no_approval_of_le` | `(p : Percent) (h : p.val ≤ 70) : ¬ NeedsApproval p` | prove |
| `Percent.lean` | `Percent` | `complement_of_approval` | `(p : Percent) (h : NeedsApproval p) : p.complement.val < 30` | prove |

Vocabulary: the four bodies may use `Percent` with its constructor and fields, `Option`, `Nat`,
`if`, numerals, `+`, `-`, `<`, `≤`, `=` and the logic of chapters 03 to 06. They may not name the
four supplied discounts (write `⟨100, …⟩`, not `everything`): those are the objects the kills are
about, and `NeedsApproval` must say what the rule is for every discount, not list examples.

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`). `native_decide` is
refused.

Tactic policy: what the course has introduced by lesson 21-05 on the software path, for example
`unfold`, `split`, `simp`, `simp at`, `subst`, `rcases`, `omega`, `decide`, `contradiction` and
`exact`. Two discounts with the same number are equal: take them apart with `rcases` and let
`simp` compare the fields. You may add lemmas in `helpers`. `grind` and `simp_all` are allowed
here, although some exercises of the chapter refused them to isolate one move: in a gate, choosing
when general automation is the right tool is part of what is measured.

## What the grader checks

`./prove check --gate 21 --twin` grades the file. A pass means your proofs were checked by the
kernel against the locked statements, and in detail:

- Every theorem is locked, and `Percent` and the four named discounts stay as supplied. Your
  regions are `s1` to `s4`, `helpers` and the GAPs.
- No `sorry` remains, in a proof or in a proof field, and every proof stays within the standard
  axioms.
- Vocabulary: the four bodies use only the names listed above.
- The kills pin a value of each function and the boundary of the approval rule; with
  `approval_of_gt` and `no_approval_of_le` they make a `NeedsApproval` that is always true,
  always false or a list of examples fail.
- Hidden checks run your functions at 0, 1, 7, 100, 101 and 1000 percent. Hidden witnesses apply your theorems to concrete discounts, so their hypotheses
  can hold.
- The tactic policy of lesson 21-05.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9
  are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files, because you can edit anything on your machine. Local runs
are not a sandbox: elaborating a Lean file runs code. The course plans a sandboxed rung,
`lake comparator`, through `./prove check --sandbox` and a CI job; both are still being brought up,
and until they land no sandboxed verdict is in force (lesson 12-05).

The paper item for this twin is `PAPER.md`; its rubric is "21-gate-twin paper rubric" in
`chapters/21-invariants-in-types/HINTS.md`. If it fails, read which check and which theorem the
report names; for most checks it also names a lesson to revisit.

Done when: `./prove check --gate 21 --twin` prints "goal met: pass".
