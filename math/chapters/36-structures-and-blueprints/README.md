---
chapter: 36
title: Algebraic structures and formalizing a result
part: ""
branch: math
package: math
skills: [abstraction, search, acceptance]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 36 · Algebraic structures and formalizing a result

A group, written by hand. The first line gives it a multiplication, a one and an inverse; the lines under it are the laws they obey:

```lean
class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1
```

From the laws alone, with no particular group in sight, an element that acts like the identity on the left is the identity:

```lean
theorem one_unique {G : Type} [MyGroup G] (e : G) (h : ∀ a : G, e * a = a) : e = 1 := by
  calc e = e * 1 := (MyGroup.mul_one e).symm
    _ = 1 := h 1
```

Mathlib's `Group` describes the same objects, yet its definition looks nothing like this one. Why? What does an `instance` give you that proved laws do not? And when a paper proof is too long to formalize in one sitting, how do you plan it so that you, a teammate or an AI assistant can fill it in piece by piece, and still trust the result?

## Before you start

**Assumed knowledge:** the chapters of the Mathematics branch before this one, in particular Mathlib's names and search, `ZMod n` and Fermat's little theorem, and `Finset`. From the spine: structures and classes ({{lesson 02-05}}), reading a proof state, `rw` and `calc`. On paper: groups, subgroups, homomorphisms and cosets. If these are new to you, lesson 36-00 teaches them from zero with the symmetries of a square.

**Setup:** the math package, as in lesson 30-01 (`cd math && lake exe cache get`, once).

**Time:** about {{time 36 code}} on the Code lens, {{time 36 math}} on the Math lens and {{time 36 both}} on Both, generated from the lessons' estimates. Lesson 36-00 counts on the Code lens and on Both.

## Who finds this chapter hard, and why

- **Software engineers:** a class is not an object-oriented class; `extends` builds a bigger record that contains the smaller one, and instances are found by search.
- **Mathematicians:** Mathlib's `Group` is one node of a hierarchy, not the textbook definition, and `Nat.card` and `Fintype.card` do not mix silently.
- **Students:** proving from the laws alone, with no example to compute with. The laws are your only moves, and they are enough.
- **Curious self-learners:** a blueprint turns a page of mathematics into a graph of small statements; writing them is the hard part.
- **Main misconception:** reading `extends` as object-oriented inheritance (M68).

## Lessons

| ID | Lesson | What it covers |
|---|---|---|
| 36-00 | Groups on paper, from zero (first time) | the square's eight symmetries as moves; the Cayley table; the three group laws and why each is there; a table with an identity that is not a group; subgroups; maps that respect products; cosets and Lagrange's theorem, on paper |
| 36-01 | Structures with axioms | `class MyGroup`, whose fields are operations and proofs of their laws; an instance that leaves out a law is refused; the quarter turns as an instance; proving from the laws alone, with `rw` and `calc` |
| 36-02 | Instances and Mathlib's hierarchy | Mathlib's `Group`, read field by field; `extends` puts the parent inside, it does not copy it; what one `instance` buys from the library; instance search, traced; the `group` and `noncomm_ring` tactics and the commutativity they cannot see |
| 36-03 | Maps that respect structure | homomorphisms `G →* H` as a function plus two proofs; a map Lean refuses because one field is false; the kernel as a subgroup of the source; injective exactly when the kernel is trivial; additive maps and `abel` |
| 36-04 | Subgroups and Lagrange as a tool | a subgroup as a set plus three proofs; cosets cut a group into equal blocks; Lagrange's theorem used to rule sizes out; `Nat.card` and `Fintype.card`; Fermat's little theorem from the group of units |
| 36-05 | Formalizing a paper result | a paper proof as a graph of statements (a blueprint); statements first, each with `sorry`; proved, `sorry` and blocked nodes with `./prove deps`; spec-first work with an assistant checked by `./prove ai-check`; milestone 7 of your own theorem |

Each lesson has a Warm-up, a Core and a read-the-proof-state item; in 36-00 they are answer files and paper proofs, with no Lean to write. 36-01 adds a Stretch, and `36-mx` mixes this chapter with earlier ones. Also here: the review (`36-review`), two AI items (`36-ai1`, `36-ai2`) and Gate 36 with its twin.

## Run it

```sh
./prove check 36-01
./prove check --gate 36
```

## Skills

`abstraction`, `search` and `acceptance`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/36-structures-and-blueprints/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 36` writes your `NOTES.md`.
- Solutions: `math/solutions/chapters/36-structures-and-blueprints/`.
- Further reading: the chapters "Structures", "Hierarchies" and "Groups and Rings" of [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/) by Jeremy Avigad and Patrick Massot; Patrick Massot's [leanblueprint](https://github.com/PatrickMassot/leanblueprint), the tool behind the blueprints of large formalization projects.
