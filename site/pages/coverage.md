<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Coverage and where next

The course teaches the skills that carry over to any area: stating what you mean, reading a proof state, finding a name in a library, and saying what a proof does not establish. It does not try to cover every area of mathematics or every way to verify software. For each area it leaves out, the table names where the primary sources are. They are cited, never copied, and each is maintained by its own authors.

| Area | Where the course stops | Where to go next |
|---|---|---|
| Linear algebra | Chapter 46 enters it as an example of reading an unfamiliar Mathlib area: the kernel of a linear map, and rank–nullity used as a tool. | [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/) (Avigad and Massot), its chapter on linear algebra; Mathlib's [overview](https://leanprover-community.github.io/mathlib-overview.html) of what it covers |
| Calculus: derivatives and integrals | Chapter 35 stops at limits of sequences, with your own definition beside Mathlib's `Filter.Tendsto`. | [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), its chapters on differential calculus and on integration and measure theory |
| Measure theory and probability | Not covered. | [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), its chapter on integration and measure theory; the measure theory and probability parts of Mathlib's [overview](https://leanprover-community.github.io/mathlib-overview.html) |
| Topology beyond limits of sequences | Chapter 35 uses filters only through `Filter.Tendsto` and `∀ᶠ`. | [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), its chapter on topology |
| Undergraduate mathematics in general | Chapters 30 to 36: numbers and casts, sets and functions, elementary number theory, finite combinatorics, limits of sequences, algebraic structures. | Mathlib's list of [the undergraduate curriculum it formalizes](https://leanprover-community.github.io/undergrad.html) |
| Programming in Lean at length | Chapters 01, 02 and 09, and the software branch: enough to write and run verified functions. | [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/) (Christiansen) |
| The language itself, in full | The constructs the course schedules, a few at a time. | [The Lean Language Reference](https://lean-lang.org/doc/reference/latest/); [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/) |
| Metaprogramming beyond chapters 43 and 44 | Macros, syntax categories, a first tactic, proof by reflection, and testing tactics. | [Metaprogramming in Lean 4](https://leanprover-community.github.io/lean4-metaprogramming-book/), a community book |
| Program verification frameworks | Hoare triples written by hand (chapter 22), refinement (25), state machines and inductive invariants (26). Separation logic, and verifying code written in other languages, are not covered. | [Dafny](https://dafny.org/); [Verus](https://github.com/verus-lang/verus), for Rust; [Iris](https://iris-project.org/), separation logic in Rocq |

When you are stuck in any of these areas, [the Lean Zulip](https://leanprover.zulipchat.com/) is where Lean and Mathlib users ask. Bring a minimal working example, as {{lesson 11-06}} shows.
