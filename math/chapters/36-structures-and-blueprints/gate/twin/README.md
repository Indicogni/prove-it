---
id: 36-gate-twin
tier: twin
minutes: 90
lesson: 36-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 36 twin: laws on the other side, and ring homomorphisms

## Requirement

Part A. A type `G` has a multiplication that is associative, an element `1` with `a * 1 = a`
for every `a`, and for every `a` an element `a⁻¹` with `a * a⁻¹ = 1`. That is `RightGroup`: the
mirror image of the gate's `LeftGroup`, with the left-hand laws missing. Prove that they hold
anyway: `a⁻¹ * a = 1` and `1 * a = a`, for every `RightGroup`. State and prove every helper you
need yourself.

Part B. A map `f` from a ring `R` to a ring `S` is a *ring homomorphism* when it sends `1` to
`1`, the image of every sum is the sum of the images, and the image of every product is the
product of the images. Write this definition as `IsRingHom f` (GAP `s1`). Nobody grades it by
reading it. Below it, the file states theorems whose answers you know: maps that are ring
homomorphisms, maps that are not, and one consequence of the definition. A definition that says
something else makes one of them false.

Then state and prove three facts about your definition, in `helpers`, under the names the table
fixes: the identity map of every ring is a homomorphism; two homomorphisms, one after the other,
make a homomorphism; a homomorphism sends `-a` to `-(f a)` for every `a`. The requirement does
not say that `f` sends `0` to `0`: that is yours to prove first. The locked theorems at the end of
the file must use your three facts, in `ℤ`, in `ℤ × ℤ` and in any ring, and the hidden checks use
them for every ring, so each statement must hold for every ring.

This is a stage IV gate: the file supplies the interface and the locked statements; you write
the definition, the three statements, every helper and every proof.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `RightGroup` | `class RightGroup (G : Type) extends Mul G, One G, Inv G` with `mul_assoc`, `mul_one`, `mul_inv_cancel` | read |
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `RightGroup.inv_mul_cancel` | `{G : Type} [RightGroup G] (a : G) : a⁻¹ * a = 1` | prove |
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `RightGroup.one_mul` | `{G : Type} [RightGroup G] (a : G) : 1 * a = a` | prove |
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `IsRingHom` | `{R S : Type} [Ring R] [Ring S] (f : R → S) : Prop` | write the body (`s1`) |
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `holds_id`, `holds_diag` | `IsRingHom (fun z : ℤ => z)`, `IsRingHom (fun z : ℤ => (z, z))` | prove (kill) |
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `holds_family` | `(R : Type) [Ring R] : IsRingHom (fun z : ℤ => (z : R))` | prove (kill) |
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `kills_double`, `kills_square`, `kills_zero` | `¬ IsRingHom (fun z : ℤ => 2 * z)`, `¬ IsRingHom (fun z : ℤ => z ^ 2)`, `¬ IsRingHom (fun _ : ℤ => (0 : ℤ))` | prove (kill) |
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `kills_shear` | `¬ IsRingHom (fun p : ℤ × ℤ => (2 * p.1 - p.2, p.2))` | prove (kill) |
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `kills_family` | `(c : ℤ) (hc : c ≠ 1) : ¬ IsRingHom (fun z : ℤ => c * z)` | prove (kill) |
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `respects_add` | `{R S : Type} [Ring R] [Ring S] {f : R → S} (hf : IsRingHom f) (a b : R) : f (a + b) = f a + f b` | prove (kill) |
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `isRingHom_id` | the identity map `fun x : R => x` of every ring `R` is a homomorphism; `R` and its instance implicit | you write this (`helpers`) |
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `isRingHom_comp` | for rings `A`, `B`, `C` and maps `f : A → B`, `g : B → C`: if `f` and `g` are homomorphisms, so is `fun x => g (f x)`; only `hf`, then `hg`, explicit | you write this (`helpers`) |
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `map_neg_of_isRingHom` | a homomorphism `f : R → S` sends `-a` to `-f a`, for every `a : R`; explicit `hf`, then `a` | you write this (`helpers`) |
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `id_on_prod` | `IsRingHom (fun p : ℤ × ℤ => p)` | prove, using `isRingHom_id` |
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `fst_of_diag`, `cast_of_fst` | `IsRingHom (fun z : ℤ => (z, z).1)`, `(R : Type) [Ring R] : IsRingHom (fun p : ℤ × ℤ => ((p.1 : ℤ) : R))` | prove, using `isRingHom_comp` |
| `StructuresGateTwin.lean` | `StructuresGateTwin` | `cast_of_neg`, `diag_of_neg` | `(R : Type) [Ring R] (a : ℤ) : ((-a : ℤ) : R) = -((a : ℤ) : R)`, `(a : ℤ) : ((-a, -a) : ℤ × ℤ) = -((a, a) : ℤ × ℤ)` | prove, using `map_neg_of_isRingHom` |

Readings: `a⁻¹` is "a inverse" (typed `\inv` or `\-1`); `(z, z)` is the pair of `z` and `z`,
an element of `ℤ × ℤ` ("Z times Z", typed `\times`), where sums and products are taken
coordinate by coordinate; `p.1` and `p.2` are the first and second coordinates of `p`; `(z : R)`
is "`z` read in `R`", the cast of lesson 31-01. A ring here is Mathlib's `Ring`: a sum with `0`
and negatives, a product with `1`, and the distributive laws.

Write a pair in your own lines as `Prod.mk a b`: the notation `(a, b)` is not on every math path
by lesson 36-05, and the grader refuses it in your regions, although the supplied statements use
it. The two mean the same.

Vocabulary: the body of `IsRingHom` may use the ring operations (`+`, `*`, `1` of `R` and `S`),
`=` and the logic of chapters 03 to 06. Mathlib's `RingHom` exists under this file's imports, and
the body may not use it, nor name the maps of the file.

Imports: the file imports four modules, listed at its top, and no others. Under them, Mathlib's
constructions of a group from one-sided laws (`Group.ofLeftAxioms`, `Group.ofRightAxioms`) do not
exist; the grader asserts that they are absent. Write the laws of `RightGroup` fully qualified,
and never `open RightGroup`.

Tactic policy: what the course has introduced by lesson 36-05 on every math path, including
`calc`, `rw`, `obtain`, `refine`, `simp only`, `decide`, `omega` and the search tactics. Library
lemmas about rings and casts are allowed (`search = true`).

## What the grader checks

`./prove check --gate 36 --twin` grades the file. A pass means your proofs were checked by the
kernel against the locked statement, and in detail:

- Every theorem in the table that you do not write is locked. Your regions are `s1`, `helpers`
  and the GAPs inside the proofs.
- No `sorry` remains, and every proof uses only the standard axioms (`propext`,
  `Classical.choice`, `Quot.sound`). An `axiom` of your own is refused.
- Vocabulary: the body of `IsRingHom` uses only what is listed above.
- The kills: the nine theorems about `IsRingHom` must be proved. A definition that is always true
  fails `kills_double`; one that is always false fails `holds_id`; one that leaves out any of its
  three clauses fails a kill.
- Each of the five theorems at the end must use the statement the table names, in your part of
  its proof.
- Hidden checks apply the two left-hand laws to a small `RightGroup` the file does not name.
  They restate your three statements for every ring, with the arguments in the table's order, and
  prove each by citing yours, so a statement that holds only for `ℤ` and `ℤ × ℤ`, or only for
  commutative rings, fails. They also apply `diag_of_neg` and `cast_of_neg` to values the file
  does not name. Hidden witnesses apply `respects_add` and `kills_family`, so their hypotheses
  can hold.
- The imports are the four listed, and the two names above are absent under them.
- The tactic policy of lesson 36-05. In a gate, `axiom`, `instance`, `set_option`,
  `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the vocabulary check, the
definition check, the absence of the forbidden names and the kernel replay are hard to fake. The
tactic policy, the "must use" check and the banned-construct check are honour-system level for a
learner who owns the files. Local runs are not a sandbox: elaborating a Lean file runs code (a
Lean file can contain commands such as `#eval` that run while it is checked). The course plans a
sandboxed rung, `lake comparator`, through `./prove check --sandbox` and a CI job; both are
still being brought up, and until they land no sandboxed verdict is in force (lesson 12-05).

The paper item for the twin is `PAPER.md` in this folder; its rubric is "36-gate-twin paper
rubric" in `math/chapters/36-structures-and-blueprints/HINTS.md`.

Known course bug: the grader does not yet accept `⁻¹` in the lines you write, and Part A's proofs usually contain it. Until it is fixed, `./prove check --gate 36 --twin` cannot print the line below: your gate is passed when the only failures it prints are `policy:` lines about `⁻¹`.

Done when: `./prove check --gate 36 --twin` prints "goal met: pass".
