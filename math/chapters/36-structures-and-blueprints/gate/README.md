---
id: 36-gate
tier: gate
minutes: 90
lesson: 36-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 36: laws on one side, and maps that respect structure

## Requirement

Part A. A type `G` has a multiplication that is associative, an element `1` with `1 * a = a`
for every `a`, and for every `a` an element `a⁻¹` with `a⁻¹ * a = 1`. That is `LeftGroup`: three
of the four laws of the chapter's `MyGroup`, with the right-hand ones missing. Prove that they
hold anyway: `a * a⁻¹ = 1` and `a * 1 = a`, for every `LeftGroup`. Lesson 36-01 proved the
first from the second; here the second is not there yet, so plan before you write. State and
prove every helper you need yourself.

Part B. A map `f` from a monoid `M` to a monoid `N` is a *monoid homomorphism* when it sends `1`
to `1` and the image of every product is the product of the images. Write this definition as
`IsMonoidHom f` (GAP `s1`). Nobody grades it by reading it. Below it, the file states theorems
whose answers you know: maps on `ℕ` that are homomorphisms, maps that are not, and one consequence
of the definition. A definition that says something else makes one of them false.

Then state and prove three facts about your definition, in `helpers`, under the names the table
fixes: the identity map of every monoid is a homomorphism; two homomorphisms, one after the other,
make a homomorphism; a homomorphism sends `a ^ n` to `(f a) ^ n` for every `n`. The locked
theorems at the end of the file must use them, on `ℕ`, on `ℤ` and from `ℤ` to `ℕ`, and the hidden
checks use them for every monoid, so each statement must hold for every monoid.

This is a stage IV gate: the file supplies the interface and the locked statements; you write
the definition, the three statements, every helper and every proof.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `StructuresGate.lean` | `StructuresGate` | `LeftGroup` | `class LeftGroup (G : Type) extends Mul G, One G, Inv G` with `mul_assoc`, `one_mul`, `inv_mul_cancel` | read |
| `StructuresGate.lean` | `StructuresGate` | `LeftGroup.mul_inv_cancel` | `{G : Type} [LeftGroup G] (a : G) : a * a⁻¹ = 1` | prove |
| `StructuresGate.lean` | `StructuresGate` | `LeftGroup.mul_one` | `{G : Type} [LeftGroup G] (a : G) : a * 1 = a` | prove |
| `StructuresGate.lean` | `StructuresGate` | `IsMonoidHom` | `{M N : Type} [Monoid M] [Monoid N] (f : M → N) : Prop` | write the body (`s1`) |
| `StructuresGate.lean` | `StructuresGate` | `holds_id`, `holds_square` | `IsMonoidHom (fun n : ℕ => n)`, `IsMonoidHom (fun n : ℕ => n ^ 2)` | prove (kill) |
| `StructuresGate.lean` | `StructuresGate` | `holds_family` | `(k : ℕ) : IsMonoidHom (fun n : ℕ => n ^ k)` | prove (kill) |
| `StructuresGate.lean` | `StructuresGate` | `kills_zero`, `kills_two`, `kills_succ` | `¬ IsMonoidHom (fun _ : ℕ => (0 : ℕ))`, `¬ IsMonoidHom (fun n : ℕ => if n = 2 then 3 else n)`, `¬ IsMonoidHom (fun n : ℕ => n + 1)` | prove (kill) |
| `StructuresGate.lean` | `StructuresGate` | `kills_family` | `(c : ℕ) (hc : c ≠ 1) : ¬ IsMonoidHom (fun _ : ℕ => c)` | prove (kill) |
| `StructuresGate.lean` | `StructuresGate` | `respects_mul` | `{M N : Type} [Monoid M] [Monoid N] {f : M → N} (hf : IsMonoidHom f) (a b : M) : f (a * b) = f a * f b` | prove (kill) |
| `StructuresGate.lean` | `StructuresGate` | `isMonoidHom_id` | the identity map `fun x : M => x` of every monoid `M` is a homomorphism; `M` and its instance implicit | you write this (`helpers`) |
| `StructuresGate.lean` | `StructuresGate` | `isMonoidHom_comp` | for monoids `A`, `B`, `C` and maps `f : A → B`, `g : B → C`: if `f` and `g` are homomorphisms, so is `fun x => g (f x)`; only `hf`, then `hg`, explicit | you write this (`helpers`) |
| `StructuresGate.lean` | `StructuresGate` | `map_pow_of_isMonoidHom` | a homomorphism `f : M → N` sends `a ^ n` to `f a ^ n`, for every `a : M` and every `n : ℕ`; explicit `hf`, then `a`, then `n` | you write this (`helpers`) |
| `StructuresGate.lean` | `StructuresGate` | `id_on_int` | `IsMonoidHom (fun z : ℤ => z)` | prove, using `isMonoidHom_id` |
| `StructuresGate.lean` | `StructuresGate` | `cube_then_square`, `natAbs_then_square` | `IsMonoidHom (fun n : ℕ => (n ^ 3) ^ 2)`, `IsMonoidHom (fun z : ℤ => z.natAbs ^ 2)` | prove, using `isMonoidHom_comp` |
| `StructuresGate.lean` | `StructuresGate` | `square_of_pow`, `natAbs_of_pow` | `(a n : ℕ) : (a ^ n) ^ 2 = (a ^ 2) ^ n`, `(a : ℤ) (n : ℕ) : (a ^ n).natAbs = a.natAbs ^ n` | prove, using `map_pow_of_isMonoidHom` |

Readings, as in the lessons: `a⁻¹` is "a inverse" (typed `\inv` or `\-1`); `a ^ n` is "a to the
power n"; `z.natAbs` is "the size of `z`", its distance from 0, as a natural number (for example,
`(-3).natAbs = 3`). `ℕ` and `ℤ` are monoids under multiplication, with `1` as their one.

Vocabulary: the body of `IsMonoidHom` may use the monoid operations (`*` and `1` of `M` and `N`),
`=` and the logic of chapters 03 to 06. Mathlib's `MonoidHom` (lesson 36-03) is not available in
this file, and the body may not name the maps of the file.

Imports: the file imports three modules, listed at its top, and no others: enough for monoids,
`ℕ` and `ℤ`. Under them, Mathlib's construction of a group from left-hand laws
(`Group.ofLeftAxioms`) and Mathlib's `MonoidHom` do not exist; the grader asserts that they are
absent. Mathlib's own lemmas about `Group` do not apply to a `LeftGroup` either: it is a class
of its own (lesson 36-02). Write its laws fully qualified, `LeftGroup.mul_assoc` and so on, and
never `open LeftGroup`: Mathlib has root lemmas with the same short names.

Tactic policy: what the course has introduced by lesson 36-05 on every math path, including
`calc`, `rw`, `obtain`, `induction`, `simp only`, `decide` and the search tactics (`exact?`,
`apply?`, `rw?`). Library lemmas about `ℕ`, `ℤ` and monoids are allowed (the gate's `check.toml`
sets `search = true`). The tactics `group` and `noncomm_ring` are not imported here, and they
could not help: they work only with Mathlib's `Group` and `Ring` (lesson 36-02).

## What the grader checks

`./prove check --gate 36` grades the file. A pass means your proofs were checked by the kernel
against the locked statement, and in detail:

- Every theorem in the table that you do not write is locked: it must exist with exactly the
  statement above. Your regions are `s1`, `helpers` and the GAPs inside the proofs.
- No `sorry` remains, and every proof uses only the standard axioms (`propext`,
  `Classical.choice`, `Quot.sound`). An `axiom` of your own is refused.
- Vocabulary: the body of `IsMonoidHom` uses only what is listed above.
- The kills: the eight theorems about `IsMonoidHom` must be proved. A definition that is always
  true fails `kills_zero`; one that is always false fails `holds_id`; one that leaves out a clause
  fails a kill.
- Each of the five theorems at the end must use the statement the table names, in your part of
  its proof.
- Hidden checks apply the two right-hand laws to a small `LeftGroup` the file does not name.
  They restate your three statements for every monoid, with the arguments in the table's order,
  and prove each by citing yours, so a statement that holds only for `ℕ` and `ℤ`, or only for
  commutative monoids, fails. They also apply `square_of_pow` and `natAbs_of_pow` to numbers the
  file does not name. Hidden witnesses apply `respects_mul` and `kills_family`, so their
  hypotheses can hold.
- The imports are the three listed, and the two names above are absent under them.
- The tactic policy of lesson 36-05. In a gate, `axiom`, `instance`, `set_option`,
  `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the vocabulary check, the
definition check, the absence of the forbidden names and the kernel replay are hard to fake. The
tactic policy, the "must use" check and the banned-construct check are honour-system level for a
learner who owns the files, because you can edit anything on your machine. Local runs are not a
sandbox: elaborating a Lean file runs code (a Lean file can contain commands such as `#eval`
that run while it is checked). The course plans a sandboxed rung, `lake comparator`,
through `./prove check --sandbox` and a CI job; both are still being brought up, and until they
land no sandboxed verdict is in force (lesson 12-05).

The paper item for this gate is `PAPER.md`; its rubric is "36-gate paper rubric" in
`math/chapters/36-structures-and-blueprints/HINTS.md`. If the gate fails, read which check and
which theorem the report names; for most checks it also names a lesson to revisit. Retake on the
twin (`./prove check --gate 36 --twin`) after at least a day.

Known course bug: the grader does not yet accept `⁻¹` or `^` in the lines you write, and Part A's proofs and the statement `map_pow_of_isMonoidHom` usually contain them. Until it is fixed, `./prove check --gate 36` cannot print the line below: your gate is passed when the only failures it prints are `policy:` lines about `⁻¹` or `^`.

Done when: `./prove check --gate 36` prints "goal met: pass".
