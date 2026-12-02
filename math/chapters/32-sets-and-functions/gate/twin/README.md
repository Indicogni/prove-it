---
id: 32-gate-twin
tier: twin
minutes: 60
lesson: 32-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 32 twin: the same laws, for relations

## Requirement

A map sends each input to exactly one output. A relation `r : α → β → Prop` is looser: `r a b`,
read "`r` relates `a` to `b`", is a proposition, and an input may have no output or many. The file
defines, without Mathlib's relation library, `OneToOne r` (each output comes from at most one
input), the composite `relComp r s`, the image `relImage r s` and the preimage `relPreimage r t`.

Part A. Prove the gate's five laws for relations. Two change on the way. For a map,
`f '' (s ∩ f ⁻¹' t)` equals `f '' s ∩ t`; for a relation, one input in `s` may reach an output in
`t` and another outside `t`, and that second output breaks the equation, so law 3 states only `⊆`.
Law 5 becomes "every output goes back through `g` to an input that `r` sends to it". Laws 1, 4
and 5 are held to the constructive axiom list.

Part B. Two integers are *a multiple of 4 apart* when their difference is 4 times some integer:
1 and 9 are, and so are -3 and 1; 4 and 7 are not. Write this definition as `FourApart` (GAP
`s1`), then prove the theorems below it, which test it on pairs and families whose answer you
know. Together, `equiv`, `holds_family`, `kills_family` and `kills_family2` pin the relation
down: it relates `n` to `n + 4`, never to `n + 1` or `n + 2`, and so, through `n + 4`, never to
`n + 3`. It may
not list the pairs they name. The prose is about the difference: not the sum, not
the quotient by 4, and not the difference 4 alone. As in the gate (stage III), you write the body
of `FourApart` and every proof.

## Required interface

| File | Namespace | Name | Statement or type | You | Axioms |
|---|---|---|---|---|---|
| `RelationLaws.lean` | `RelationLaws` | `OneToOne`, `relComp`, `relImage`, `relPreimage` | supplied definitions | read | |
| `RelationLaws.lean` | `RelationLaws` | `FourApart` | `(a b : Int) : Prop` | write the body (`s1`) | |
| `RelationLaws.lean` | `RelationLaws` | `comp_oneToOne` | `(r : α → β → Prop) (s : β → γ → Prop) (hr : OneToOne r) (hs : OneToOne s) : OneToOne (relComp r s)` | prove | constructive |
| `RelationLaws.lean` | `RelationLaws` | `relImage_union` | `(r : α → β → Prop) (s t : Set α) : relImage r (s ∪ t) = relImage r s ∪ relImage r t` | prove | standard |
| `RelationLaws.lean` | `RelationLaws` | `relImage_inter_sub` | `(r : α → β → Prop) (s : Set α) (t : Set β) : relImage r s ∩ t ⊆ relImage r (s ∩ relPreimage r t)` | prove | standard |
| `RelationLaws.lean` | `RelationLaws` | `cantor_rel` | `(r : α → α → Prop) : ¬ ∀ p : α → Prop, ∃ a, ∀ x, r a x ↔ p x` | prove | constructive |
| `RelationLaws.lean` | `RelationLaws` | `back_of_onto` | `(r : α → β → Prop) (g : β → α → Prop) (h : ∀ a b, r a b → g b a) (hr : ∀ b, ∃ a, r a b) : ∀ b, ∃ a, g b a ∧ r a b` | prove | constructive |
| `RelationLaws.lean` | `RelationLaws` | `holds_ref`, `holds_neg` | `FourApart 1 9`, `FourApart (-3) 1` | prove (kill) | standard |
| `RelationLaws.lean` | `RelationLaws` | `kills_m1`, `kills_m2`, `kills_m3` | `¬ FourApart 4 7`, `¬ FourApart 1 3`, `¬ FourApart 2 4` | prove (kill) | standard |
| `RelationLaws.lean` | `RelationLaws` | `holds_family` | `(n : ℤ) : FourApart n (n + 4)` | prove (kill) | standard |
| `RelationLaws.lean` | `RelationLaws` | `kills_family` | `(n : ℤ) : ¬ FourApart n (n + 2)` | prove (kill) | standard |
| `RelationLaws.lean` | `RelationLaws` | `kills_family2` | `(n : ℤ) : ¬ FourApart n (n + 1)` | prove (kill) | standard |
| `RelationLaws.lean` | `RelationLaws` | `equiv` | `Equivalence FourApart` | prove (kill) | standard |

The laws also take `{α β γ : Type*}`; the file states them. `Int` and `ℤ` are the same type; the
file writes `Int` in the header of `FourApart`, and Lean prints `ℤ`.

Vocabulary: the body of `FourApart` may use the integers, numerals, `=`, `≠`, the arithmetic and
order symbols (`+`, `-`, `*`, `/`, `%`, `∣`, `<`, `≤`) and the logic of chapters 03 to 06 (`∧`,
`∨`, `¬`, `∃`). A proof about an `∃` gives its witness first (`⟨k, _⟩`, lesson 06-04) and takes a
hypothesis `∃` apart with `rintro ⟨k, hk⟩`; `omega` then handles the linear arithmetic.

Axioms: as in the table. "standard" also allows `Classical.choice`. `native_decide` is refused.

Tactic policy: the same as the gate's: what the course has introduced by lesson 32-05 on every
math path, without `aesop`, `tauto`, `simp`, `simp_all`, `norm_num` and the search tactics
(`exact?`, `apply?`, `rw?`, `hint`). You may add lemmas of your own in `helpers`.

## What the grader checks

`./prove check --gate 32 --twin` grades the file, with the same checks as the gate: the locked
statements, no `sorry`, each law's axiom list, the vocabulary of `FourApart`, the nine theorems
about it (a definition that is always true, always false or a list of the pairs makes one of them
false), the tactic policy of lesson 32-05, and the constructs a gate refuses. Hidden checks apply
your laws to concrete relations on `ℕ` ("is followed by", "divides", equality) and test
`FourApart` on more pairs, such as 0 and 0, 9 and 1, -3 and 9, and 5 and 3. Hidden witnesses
apply law 1 to two one-to-one relations on `ℕ`, law 5 to "is followed by" on `ℤ`, and `FourApart`
to 7 and 11.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files, because you can edit anything on your machine. Local runs
are not a sandbox: elaborating a Lean file runs code. The course plans a sandboxed rung,
`lake comparator`, through `./prove check --sandbox` and a CI job; both are still being brought up,
and until they land no sandboxed verdict is in force (lesson 12-05).

The paper item for this twin is `PAPER.md`; its rubric is "32-gate-twin paper rubric" in
`math/chapters/32-sets-and-functions/HINTS.md`.

Done when: `./prove check --gate 32 --twin` prints "goal met: pass".
