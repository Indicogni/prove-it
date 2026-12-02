---
id: 32-gate
tier: gate
minutes: 60
lesson: 32-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 32: five laws about maps, and one relation from prose

## Requirement

Part A. Prove five laws about maps between arbitrary types. Composing two one-to-one maps gives a
one-to-one map. The image of a union is the union of the images. Cutting `s` down to the points
that `f` sends into `t` and then taking the image gives the image of `s` cut down to `t`. No map
from `α` to the Boolean tests on `α` (the functions `α → Bool`) reaches every test: Cantor's
diagonal, with `Bool` where lesson 32-03 had `Set α`. If `g` undoes `f` and `f` is onto, then `f`
also undoes `g`.

Laws 1, 4 and 5 are about maps only, and each can be proved by taking hypotheses apart and
building the goal, with no classical step: the grader holds them to the constructive list
(`propext` and `Quot.sound`). Laws 2 and 3 are equations of sets, proved with `ext` (lesson
32-01), and held to the standard list.

Part B. Two integers are *equal up to sign* when one is the other or its negative. Write this
definition as `UpToSign` (GAP `s1`). Nobody grades it by reading it: below it, the file states
theorems whose answers you know (3 and -3 are equal up to sign, 3 and 4 are not, every `n` and
`-n` are, no `n` and `n + 1` are, the relation is an equivalence relation, and integers equal up
to sign have equal squares), and you prove them about your definition. Three of them pin the
relation down: `equiv` and `holds_family` say it relates every `n` to `n` and to `-n`, and `sound`
says it relates nothing else, because two integers with equal squares are equal or opposite. So a
definition that relates any other pair, or misses one of these, makes a theorem false. It may not
list the pairs the theorems name.

Stage III: the file supplies the statements and the type of `UpToSign`; you write its body and
every proof. The file writes `Int` in the header of `UpToSign`; Lean prints it `ℤ`, the same type.

## Required interface

| File | Namespace | Name | Statement or type | You | Axioms |
|---|---|---|---|---|---|
| `SetsAndFunctions.lean` | `SetsAndFunctions` | `UpToSign` | `(a b : Int) : Prop` | write the body (`s1`) | |
| `SetsAndFunctions.lean` | `SetsAndFunctions` | `comp_injective` | `(f : α → β) (g : β → γ) (hf : Function.Injective f) (hg : Function.Injective g) : Function.Injective (g ∘ f)` | prove | constructive |
| `SetsAndFunctions.lean` | `SetsAndFunctions` | `image_union` | `(f : α → β) (s t : Set α) : f '' (s ∪ t) = f '' s ∪ f '' t` | prove | standard |
| `SetsAndFunctions.lean` | `SetsAndFunctions` | `image_inter_preimage` | `(f : α → β) (s : Set α) (t : Set β) : f '' (s ∩ f ⁻¹' t) = f '' s ∩ t` | prove | standard |
| `SetsAndFunctions.lean` | `SetsAndFunctions` | `cantor_bool` | `(f : α → α → Bool) : ¬ Function.Surjective f` | prove | constructive |
| `SetsAndFunctions.lean` | `SetsAndFunctions` | `rightInverse_of_leftInverse` | `(f : α → β) (g : β → α) (h : ∀ x, g (f x) = x) (hf : Function.Surjective f) : ∀ y, f (g y) = y` | prove | constructive |
| `SetsAndFunctions.lean` | `SetsAndFunctions` | `holds_ref`, `holds_same` | `UpToSign 3 (-3)`, `UpToSign 4 4` | prove (kill) | standard |
| `SetsAndFunctions.lean` | `SetsAndFunctions` | `kills_m1`, `kills_m2`, `kills_m3` | `¬ UpToSign 3 4`, `¬ UpToSign 3 5`, `¬ UpToSign 2 (-6)` | prove (kill) | standard |
| `SetsAndFunctions.lean` | `SetsAndFunctions` | `holds_family` | `(n : ℤ) : UpToSign n (-n)` | prove (kill) | standard |
| `SetsAndFunctions.lean` | `SetsAndFunctions` | `kills_family` | `(n : ℤ) : ¬ UpToSign n (n + 1)` | prove (kill) | standard |
| `SetsAndFunctions.lean` | `SetsAndFunctions` | `equiv` | `Equivalence UpToSign` | prove (kill) | standard |
| `SetsAndFunctions.lean` | `SetsAndFunctions` | `sound` | `(a b : Int) (h : UpToSign a b) : a * a = b * b` | prove (kill) | standard |

The laws also take `{α β γ : Type*}`; the file states them. Readings: `f '' s` is "the image of `s`
under `f`", `f ⁻¹' t` is "the preimage of `t` under `f`", `g ∘ f` is "`g` composed with `f`"
(lesson 32-03).

Vocabulary: the body of `UpToSign` may use the integers, numerals, `=`, `≠`, the arithmetic and
order symbols (`+`, `-`, `*`, `/`, `%`, `∣`, `<`, `≤`) and the logic of chapters 03 to 06 (`∧`,
`∨`, `¬`, `∃`). The absolute value `|a|` is refused
here: no lemma about it has been introduced, so the theorems could not be proved from it.

Axioms: as in the table. "constructive" allows `propext` and `Quot.sound`; "standard" also allows
`Classical.choice`. `native_decide` is refused.

Tactic policy: what the course has introduced by lesson 32-05 on every math path, for example
`intro`, `rintro`, `obtain`, `exact`, `constructor`, `ext`, `rw`, `unfold`, `revert`, `cases`,
`decide`, `omega` and `ring`, without `aesop`, `tauto`, `simp`, `simp_all`, `norm_num` and the
search tactics (`exact?`, `apply?`, `rw?`, `hint`). Library lemmas that already state a law, such
as Mathlib's own image-of-a-union lemma, are refused: the course has not introduced them. You may
add lemmas of your own in `helpers`.

## What the grader checks

`./prove check --gate 32` grades the file. A pass means your proofs were checked by the kernel
against the locked statements, and in detail:

- Every theorem is locked: it must exist with exactly the statement above. Your regions are `s1`,
  `helpers` and the GAPs inside the proofs.
- No `sorry` remains, and each proof stays within its axiom list in the table. A proof of a
  constructive law by `by_contra` builds, and still fails here, with the theorem and the axiom
  named.
- Vocabulary: the body of `UpToSign` uses only the names listed above.
- The kills: the nine theorems about `UpToSign` must be proved. A definition that is always true
  fails `kills_m1`; one that is always false fails `holds_ref`; one that lists the pairs of the
  kills fails `holds_family`; one that relates two integers with different squares fails `sound`.
- Hidden checks apply your laws to concrete maps (doubling on `ℕ`, squaring on `ℤ`) and test your
  relation on more pairs, such as 0 and 0, -5 and 5, 2 and -3, and 0 and 8. Hidden witnesses apply law 1
  to two one-to-one maps on `ℕ`, law 5 to adding one on `ℤ` (undone by subtracting one), and
  `UpToSign` to 7 and -7, so the hypotheses can hold and the relation holds somewhere.
- The tactic policy of lesson 32-05.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are
  refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files, because you can edit anything on your machine. Local runs
are not a sandbox: elaborating a Lean file runs code. The course plans a sandboxed rung,
`lake comparator`, through `./prove check --sandbox` and a CI job; both are still being brought up,
and until they land no sandboxed verdict is in force (lesson 12-05).

The paper item for this gate is `PAPER.md`; its rubric is "32-gate paper rubric" in
`math/chapters/32-sets-and-functions/HINTS.md`. If the gate fails, read which check and which
theorem the report names; for most checks it also names a lesson to revisit. Retake on the twin
(`./prove check --gate 32 --twin`) after at least a day.

Done when: `./prove check --gate 32` prints "goal met: pass".
