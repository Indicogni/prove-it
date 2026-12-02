<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 32 · Sets, functions and classical logic

A recap of each lesson in plain words, for coming back to. It is not the lesson: each section names the idea, works one example that is not an exercise, shows the real mistakes with Lean's real messages, and points to primary sources. Where it helps, a section adds a note for readers who come from programming and one for readers who come from mathematics.

## 32-01 · A set is a predicate

**The idea.** On the course's Mathlib pin, `Set α` is a structure with one field, `Mem : α → Prop`: a predicate on `α` in a one-field box (`#print Set` in `demos/SetIsABox.lean`). Set-builder notation `{x | p x}`, "the set of x such that p x", puts the predicate `fun x => p x` in the box with `Set.ofPred`; membership `x ∈ s` takes it out again, and `Set.mem_ofPred_eq` says that `x ∈ {y | p y}` is `p x`. Nothing in the box lists elements. The moves:

| Statement | To prove it | To use it |
|---|---|---|
| `x ∈ {y \| p y}` | prove `p x`; `change p x` or `rw [Set.mem_ofPred_eq]` shows it | it is a proof of `p x`: `have hp : p x := h` |
| `x ∉ s` | `intro h`, then reach `False` from `h : x ∈ s` | apply it to a proof of `x ∈ s` to get `False` |
| `s ⊆ t` | `intro x hx` (SAFE) | `h hx : x ∈ t` |
| `s = t` | `ext x`, then `x ∈ s ↔ x ∈ t` (SAFE) | rewrite with it |

`exact` and `have` unfold a membership when they compare types, so `⟨5, rfl⟩` proves `10 ∈ {n : ℕ | Even n}` directly. Tactics that read arithmetic, such as `omega`, do not: restate the goal with `change` and name the hypothesis with `have` first. Equality of sets needs extensionality: `Set.ext` turns "same members" into "same set", and `demos/SetIsABox.lean` pins the axioms it rests on.

**Worked example** (not an exercise). Every number with remainder 0 on division by 4 has remainder 0 on division by 2. On paper: if `n = 4k`, then `n = 2(2k)`. In Lean the inclusion opens with `intro`, and the two memberships are restated as arithmetic before `omega` runs (`examples/MultiplesOfFour.lean`):

```lean
/-- The same inclusion, written with remainders. -/
theorem rem_four_sub_rem_two : {n : ℕ | n % 4 = 0} ⊆ {n | n % 2 = 0} := by
  intro n hn -- @at r1
  have h : n % 4 = 0 := hn -- @at r2
  change n % 2 = 0 -- @at r3
  omega -- @at r4
```

**The real mistakes.**

1. Treating a type as a set. "For every n ∈ ℕ" written as `∀ n ∈ ℕ, n + 0 = n` does not elaborate (`demos/ForAllInNat.lean`):

```text
error: failed to synthesize instance of type class
  Membership ?m.1 Type
```

`ℕ` is a type, and nothing reads `∈` with a type on its right. Write `∀ n : ℕ, n + 0 = n`.

2. Treating a set as the function inside it. Lean keeps the box: a set is not accepted where `ℕ → Prop` is expected, nor the reverse (`demos/SetNotAFunction.lean`):

```lean
/--
error: Type mismatch
  {n | Even n}
has type
  Set ℕ
but is expected to have type
  ℕ → Prop
-/
#guard_msgs in
example : ℕ → Prop := {n : ℕ | Even n}
```

3. Reusing a name inside the braces. A teammate meant `below n` to be the numbers under `n`, and wrote `{n | n < n}`: the braces bind a new `n`, every `n` after the bar is that one, and no number is less than itself, so the set is empty. Lean accepts the definition and only warns that the outer variable is never used (`demos/CapturedName.lean`):

```lean
/--
warning: Variable name `n` is not explicitly referenced.

Hint: The binding can be removed (if unused) or named `_` (if used implicitly). Alternatively, prefix the name with `_` to silence this warning:
  [apply] _n

Note: This linter can be disabled with `set_option linter.unusedVariables false`
-/
#guard_msgs in
def below (n : ℕ) : Set ℕ := {n | n < n}
```

The same file shows the other capture: when `ext n` introduces a name already taken by a parameter `n`, the parameter shows as `n✝` in the goal, and the braces mention `n✝`, not the new `n` (lesson 06-02).

**The version smell.** Older Mathlib defined `Set α` as `α → Prop` itself and used `setOf` and `Set.mem_setOf_eq`. Code written for it uses names that the course's pin has renamed. Lean still accepts a deprecated name, with a warning that names the replacement; a removed name is an error (`demos/OldSetNames.lean`):

```lean
/--
warning: `Set.mem_setOf_eq` has been deprecated: Use `Set.mem_ofPred_eq` instead

Hint: Replace the deprecated name:
  S̵e̵t̵.̵m̵e̵m̵_̵s̵e̵t̵O̵f̵_̵e̵q̵S̲e̲t̲.̲m̲e̲m̲_̲o̲f̲P̲r̲e̲d̲_̲e̲q̲
---
info: @Set.mem_setOf_eq : ∀ {α : Type u_1} {x : α} {p : α → Prop}, (x ∈ {y | p y}) = p x
-/
#guard_msgs in
#check @Set.mem_setOf_eq
```

```lean
/-- error: Unknown constant `Set.not_mem_empty` -/
#guard_msgs in
#check @Set.not_mem_empty

/-- info: @Set.notMem_empty : ∀ {α : Type u_1} (x : α), ¬x ∈ ∅ -/
#guard_msgs in
#check @Set.notMem_empty
```

Read a deprecation warning in two parts: the first line names the replacement; the hint shows the edit, old name struck through and new name underlined. When an assistant's proof or a web answer uses `setOf` or `Set.mem_setOf_eq`, it was written for an older Mathlib, and other names in it may have moved too.

**For programmers.** A `Set α` is closer to a membership test in a wrapper type than to a hash set: it answers "is `x` in?", but nothing inside it can be iterated; the test is a `Prop`, which need not be computable. The box works like a newtype around the test, which is why mistake 2 fails.

**For mathematicians.** Every set lives inside a fixed type `α`; there is no universe of all sets, and `x ∈ ℕ` does not elaborate (mistake 1) rather than being false. So the set of all sets that are not members of themselves cannot even be written. Extensionality is a theorem, `Set.ext`, not an axiom.

**Read more.** The Mathlib documentation of `Mathlib.Data.Set.Defs` (https://leanprover-community.github.io/mathlib4_docs/Mathlib/Data/Set/Defs.html); Mathematics in Lean, chapter "Sets and Functions", section "Sets" (https://leanprover-community.github.io/mathematics_in_lean/C04_Sets_and_Functions.html). Where they differ from the course's pin, `#print Set` on the pin decides.

## 32-02 · Set algebra by element chasing

**The idea.** Every operation on sets is a connective on membership. Mathlib defines each one as a set-builder whose predicate is a connective (`demos/SetOperations.lean`):

| Lean | Read | `x ∈ …` is | Lemma |
|---|---|---|---|
| `s ∩ t` | s intersection t | `x ∈ s ∧ x ∈ t` | `Set.mem_inter_iff` |
| `s ∪ t` | s union t | `x ∈ s ∨ x ∈ t` | `Set.mem_union` |
| `sᶜ` | the complement of s | `¬x ∈ s` | `Set.mem_compl_iff` |
| `s \ t` | s minus t | `x ∈ s ∧ ¬x ∈ t` | `Set.mem_sdiff` |
| `Set.univ` | every element | `True` | `Set.mem_univ` |
| `∅` | the empty set | `False` | `Set.notMem_empty` |

An inclusion `s ⊆ t` is an arrow on membership, for every `x`; an equation `s = t` is an "iff", for every `x`, after `ext x`. So a law of set algebra is a law of logic about one element, and you prove it by an **element chase**: take an arbitrary `x`, take its membership apart with a `rintro` pattern (`⟨_, _⟩` for `∩` and `\`, `(_ | _)` for `∪`), and build the other membership with `⟨_, _⟩`, `Or.inl`, `Or.inr` or `fun h => …`. Lean prints `x ∉ s` as `¬x ∈ s`, and `x ∈ sᶜ` is the same statement by definition.

**Worked example** (not an exercise). The complement of a union is the intersection of the complements: `(s ∪ t)ᶜ = sᶜ ∩ tᶜ`. On paper: let `x` be any element. If `x` is not in `s ∪ t`, then it is not in `s` (or it would be in the union) and not in `t`, so it is in `sᶜ ∩ tᶜ`. Conversely, if it is in neither `s` nor `t`, then a proof that it is in `s ∪ t` splits into two cases, each contradicting one of the two. In Lean the chase is `ext x`, `constructor`, and in the first direction `fun h => ⟨fun hs => h (Or.inl hs), fun ht => h (Or.inr ht)⟩` (`demos/RecapExamples.lean`, `compl_union_eq`). The chase takes no classical step; its axioms are the two that `ext` brings, pinned in the same file:

```lean
/-- info: 'RecapExamples.compl_union_eq' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms compl_union_eq
```

**Two first tries.** `tauto` decides propositional logic and treats each membership as an atom, a statement with nothing inside to take apart. `aesop` searches, unfolding and splitting until the goal closes. The same goal always gives the same result, so they are worth a first try; neither tells you why a law holds. Checking a term (`exact ⟨h.2, h.1⟩`) and taking a hypothesis apart (`rintro ⟨hs, ht⟩`) see through membership; `tauto`, `omega`, `linarith` and `rw` do not, so restate with `change` or `simp only [...]` before them.

**The real mistake.** Running `tauto` right after `ext`. The goal it receives still holds memberships of set operations, and it fails (`demos/TautoAfterExt.lean`):

```text
error: Tactic `tauto` failed

User : Type u_1
owners editors suspended : Set User
u : User
⊢ u ∈ (owners ∪ editors) \ suspended ↔ u ∈ owners \ suspended ∪ editors \ suspended
```

The fix is one line between the two: `simp only [Set.mem_sdiff, Set.mem_union]`, which turns each membership into connectives.

**A second mistake.** Taking a Venn diagram as the proof. A diagram draws one arrangement of the sets (figure I100); the chase covers all of them, because it never says what the sets are.

**For programmers.** Read each operation as a Boolean operator on the membership test: `∩` is `&&`, `∪` is `||`, `ᶜ` is `!` and `\` is `a && !b`. An element chase proves that two such conditions agree on every input, the way you might argue that two `filter` predicates are equivalent, but for all inputs instead of a few test cases.

**For mathematicians.** The chase is the textbook "let `x` be in the left side" proof with every step written out. One difference: `s \ (t ∩ u) ⊆ (s \ t) ∪ (s \ u)`, read on one point, is the de Morgan law `¬(p ∧ q) → ¬p ∨ ¬q`, which has no proof without a classical principle (lesson 05-06), though the lesson's Truth Table lab shows it true in every row. `demos/DiffInterSub.lean` proves it with `by_cases` and pins its axiom list:

```lean
/-- info: 'DiffInterSub.diff_inter_sub' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms diff_inter_sub
```

**Read more.** Mathematics in Lean, chapter "Sets and Functions", section "Sets" (https://leanprover-community.github.io/mathematics_in_lean/C04_Sets_and_Functions.html); the Mathlib documentation of `Mathlib.Data.Set.Basic` (https://leanprover-community.github.io/mathlib4_docs/Mathlib/Data/Set/Basic.html).

## 32-03 · Functions

**The idea.** A function `f : α → β` moves points, and with them sets. Each word for this is a short definition (`demos/FunctionWords.lean`, `demos/FunctionCards.lean`):

| Lean | Read | Means |
|---|---|---|
| `f '' s` | the image of s under f | `{y \| ∃ x, x ∈ s ∧ f x = y}`: outputs of inputs from `s` |
| `f ⁻¹' t` | the preimage of t under f | `{x \| f x ∈ t}`: inputs whose output lands in `t` |
| `Set.range f` | the range of f | the image of every input |
| `Function.Injective f` | f is injective | equal outputs force equal inputs |
| `Function.Surjective f` | f is surjective | every output is `f a` for some `a` |
| `g ∘ f` | g composed with f | apply `f`, then `g` |
| `Function.LeftInverse g f` | g is a left inverse of f | `g (f x) = x` for every `x` |
| `Function.RightInverse g f` | g is a right inverse of f | `f (g y) = y` for every `y` |

The cards, as Lean prints them (`demos/FunctionWords.lean`, `demos/FunctionCards.lean`):


```lean
/-- info: Set.mem_image_of_mem f ha : f a ∈ f '' s -/
#guard_msgs in
#check Set.mem_image_of_mem f ha
```

```lean
/-- info: Set.mem_range : b ∈ Set.range f ↔ ∃ y, f y = b -/
#guard_msgs in
#check (Set.mem_range : b ∈ Set.range f ↔ ∃ y, f y = b)
```

```lean
/-- info: Set.mem_preimage : a ∈ f ⁻¹' u ↔ f a ∈ u -/
#guard_msgs in
#check (Set.mem_preimage : a ∈ f ⁻¹' u ↔ f a ∈ u)
```

```lean
/--
info: def Function.Bijective.{u₁, u₂} : {α : Sort u₁} → {β : Sort u₂} → (α → β) → Prop :=
fun {α} {β} f => Function.Injective f ∧ Function.Surjective f
-/
#guard_msgs in
#print Function.Bijective
```

```lean
/-- Composition applies the right-hand function first. -/
theorem comp_is (g : β → γ) (f : α → β) (a : α) : (g ∘ f) a = g (f a) := rfl
```

```lean
/-- info: Function.comp_apply : (g ∘ f) a = g (f a) -/
#guard_msgs in
#check (Function.comp_apply : (g ∘ f) a = g (f a))
```

```lean
/-- `g` is a left inverse of `f` when `g` undoes `f` at every point. -/
theorem leftInverse_is (g : β → α) (f : α → β) :
    Function.LeftInverse g f ↔ ∀ x, g (f x) = x :=
  ⟨fun h => h, fun h => h⟩
```

```lean
/-- `g` is a right inverse of `f` when `f` undoes `g` at every point. -/
theorem rightInverse_is (f : α → β) (g : β → α) :
    Function.RightInverse g f ↔ ∀ y, f (g y) = y :=
  ⟨fun h => h, fun h => h⟩
```

Membership in an image is an `∃`: open it with `rintro y ⟨x, hx, rfl⟩`, where the `rfl` replaces `y` by `f x` everywhere. Membership in a preimage is the membership of the value, by definition: `a ∈ f ⁻¹' t` and `f a ∈ t` are one statement, so `fun h => h` converts between them and no inverse function is needed. A law about preimages alone often holds by definition for that reason; a law that mixes images and preimages needs a chase. On a subset, Mathlib's words are `Set.InjOn`, `Set.SurjOn` and `Set.MapsTo`. A preimage may hold many points (squaring sends both 2 and -2 to 4) or none (no natural number doubles to 3).

**Cantor's theorem.** No `f : α → Set α` is surjective. The set it misses is the diagonal set `D = {x | x ∉ f x}`: if `f a = D`, then `a ∈ D` exactly when `a ∉ D`. The proof assumes surjectivity and derives `False`; refuting "`p` if and only if not `p`" needs no case split, so no classical step (`demos/IffNotSelf.lean` shows what a `by_cases` split would cost). It is the half of "`α` is smaller than its power set" that says no map is onto.

**Worked example** (not an exercise). Composition keeps surjectivity. Take `c`; `g` hits it, so some `b` has `g b = c`; `f` hits `b`, so some `a` has `f a = b`; then `(g ∘ f) a = c`. In Lean, `intro c`, then `obtain ⟨b, rfl⟩ := hg c` and `obtain ⟨a, rfl⟩ := hf b`, and `exact ⟨a, rfl⟩` (`examples/Composition.lean`, `surj_comp`). The same file reads a right inverse as a surjectivity proof: if `f (g b) = b` for every `b`, then `g b` is an input that `f` sends to `b`, so `fun b => ⟨g b, h b⟩` proves `Function.Surjective f`.

**When a fact almost fits.** `convert e` closes the goal with `e` and leaves each place where the two differ as a new goal. Without `using`, it descends as deep as it can, and the goals it leaves can be false; `using 1` stops at the first layer, and `congr! 1` strips one equal layer off both sides of an equation.

**The real mistake.** `convert` without `using`, followed by a proof of the difference you expected. In `demos/ConvertTooDeep.lean`, `convert` matched `x * 2` against `2 * x` part by part and left `x = 2` and `2 = x`, so the next line met the wrong goal:

```text
error: Type mismatch
  Nat.mul_comm x 2
has type
  x * 2 = 2 * x
but is expected to have type
  x = 2
```

The fix is `using 1`, which leaves `x * 2 = 2 * x`.

**A second mistake.** Assuming `Function.Injective Account.id`: it is false, since two records can share an id and differ in age (`examples/IdLookup.lean`).

**For programmers.** `f '' s` is mapping `f` over `s`, and `f ⁻¹' t` is filtering the inputs by "the output lands in `t`". Injective means `f` loses no information, as a primary key does: equal outputs identify the input.

**For mathematicians.** Image and preimage are the usual ones; membership in an image is an `∃`, so using it means naming a point it comes from. Lean's Cantor is the diagonal argument with no excluded middle: "`a ∈ D` if and only if `a ∉ D`" refutes itself.

**Read more.** Mathematics in Lean, chapter "Sets and Functions", section "Functions" (https://leanprover-community.github.io/mathematics_in_lean/C04_Sets_and_Functions.html); the Mathlib documentation of `Mathlib.Data.Set.Image` (https://leanprover-community.github.io/mathlib4_docs/Mathlib/Data/Set/Image.html); G. Cantor, "Über eine elementare Frage der Mannigfaltigkeitslehre", Jahresbericht der Deutschen Mathematiker-Vereinigung 1 (1891).

## 32-04 · Choice and `noncomputable`

**The idea.** A proof of `∃ a, f a = b` is a sealed pair. Inside a proof you may open it, one `b` at a time. A function `g : β → α` needs a value for every `b` at once, and outside proofs. `Classical.choose h` gives such a value from a proof `h : ∃ x, p x`, and `Classical.choose_spec h` proves that the value satisfies `p`. Nothing computes the value: it comes from the axiom `Classical.choice`, which takes a proof that a type is nonempty to an element of it. So:

- In a **theorem**, choosing is free apart from one entry in `#print axioms`. The `choose` tactic turns `hf : ∀ b, ∃ a, f a = b` into a function `g` and a proof `hg : ∀ b, f (g b) = b`; that is how every surjection gets a right inverse.
- In a **definition**, choosing removes the code. Lean compiles every `def`, so a definition that calls `Classical.choose` must be marked `noncomputable`. You can prove theorems about it; you cannot `#eval` it.

Mathematics usually needs only that `g` exists. A program needs an algorithm for `g`, and `#print axioms` tells you which you have: `Classical.choice` in the list means some step chose without a recipe.

**Negations.** `push Not` moves each `¬` inward: through `∀` and `∃` (each flips), through `∧` (to an arrow), `∨` (to "neither") and `→` (to "and not"), and onto the order, where `¬a < b` becomes `b ≤ a`. `contrapose! h` swaps the goal with the hypothesis `h`, negates both and pushes the negations in.

**Worked example** (not an exercise). A real number `x` with `x ≤ ε` for every positive `ε` is at most `0`. Going forward you would need one `ε` that proves `x ≤ 0`, and there is none. `contrapose! h` turns it around: assuming `0 < x`, find a positive `ε` below `x`. `ε = x / 2` works, and `linarith` checks both facts (`examples/EpsSqueeze.lean`). On paper: if `x` were positive, `x / 2` would be a positive `ε` with `x > ε`, against the hypothesis.

**The real mistakes.**

1. Writing a lookup over a store with `def` and `Classical.choose`. Lean refuses it (`demos/NeedsNoncomputable.lean`):

```text
failed to compile definition, consider marking it as 'noncomputable' because it depends on 'Classical.choose', which is 'noncomputable'
```

The proof of surjectivity is fine; the definition only lacks code. Mark it `noncomputable` and keep the proofs about it.

2. Picking a witness that touches the bound. After `contrapose!`, the goal `∃ ε > 0, x + ε < y` with `x < y` is true, but `use y - x` leaves `x + (y - x) < y`, which says `y < y` and is false (`demos/SqueezeAttempt.lean`, anchor `w2`). `use` is a CHOICE; a strict inequality needs room, such as `(y - x) / 2`.

3. Reaching for `contrapose!` when the goal is already a negation. It works, but it is a classical move. For `n ∉ Set.range f`, `rintro ⟨a, ha⟩` and a clash prove the same thing with no axiom (`demos/ContraposeCost.lean`).

**For programmers.** A proof that every id has a record in the store is not a lookup function, and a function that makes up a record with the right id (`makeAccount`) is not one either: it never looks in the store. `Classical.choose` gives a value with no code behind it, which is why a `def` that uses it must say `noncomputable`. To run a lookup, write the search yourself and prove that it has the same property.

**For mathematicians.** In ZF, "every surjection has a right inverse" is equivalent to the axiom of choice. In Lean it is a short proof from `Classical.choice`, and `#print axioms` shows, theorem by theorem, which results used it.

**Read more.** "Axioms and Computation" in Theorem Proving in Lean 4, sections on choice (https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/); Mathematics in Lean, chapter "Sets and Functions", section "Functions" (https://leanprover-community.github.io/mathematics_in_lean/C04_Sets_and_Functions.html); Thomas Jech, *The Axiom of Choice* (North-Holland), for the equivalent forms of choice in set theory.

## 32-05 · `Finset` versus `Set`, relations and quotients

**What a program can ask a set.** A `Set ℕ` holds a test, not a list. A program can ask it one thing, "is this element in?", and only when Lean has an algorithm for the test: `#eval (2 : ℕ) ∈ ({1, 2, 3} : Set ℕ)` prints `true`. Printing the set fails (no printer for `Set ℕ`), and counting it with `Set.ncard` fails because `Set.ncard` is `noncomputable`, the mark from lesson 32-04. Mathlib's `Finset` stores its elements, so it can be counted and checked by `decide` (`demos/FinsetPreview.lean`); chapter 34 introduces it. The textbook "finite set" is one idea that Mathlib splits into several types joined by bridge lemmas (M56).

**Equivalence relations.** A relation `r : α → α → Prop` is an equivalence when it is reflexive, symmetric and transitive; `Equivalence r` is the structure with those three fields. "Same output of a function" is always one: same minute (`a / 60`), same remainder (`a % n`). "Within one second" is not: 0 and 1 are within one, 1 and 2 are within one, 0 and 2 are not, so transitivity fails.

**Setoids and quotients.** A `Setoid α` packages a relation with its proof of being an equivalence. `Quotient s` is a new type whose values are whole classes; no element is picked to stand for its class. Four names do the work:

- `Quotient.mk s a`, printed `⟦a⟧` for the course's setoids, is the class of `a`;
- `Quotient.sound : a ≈ b → ⟦a⟧ = ⟦b⟧` turns "related" into "same class", and `Quotient.exact` goes back;
- `Quotient.lift f h` defines a function on classes from an `f` that gives equal answers on related elements (`h`);
- `Quotient.ind` proves a fact for every class from a proof for the class of every element.

**Worked example (not an exercise).** In the numbers modulo 3, built as `Quotient (modSetoid 3)` like the lesson's modulo 5, the class of 1 equals the class of 4: `apply Quotient.sound` leaves `1 ≈ 4`, `change 1 % 3 = 4 % 3` restates it as an equation of numbers, and `decide` evaluates both sides (`demos/RecapExamples.lean`, `one_eq_four`). Its axiom list, pinned in the same file, is the quotient axiom alone:

```lean
/-- info: 'RecapExamples.one_eq_four' depends on axioms: [Quot.sound] -/
#guard_msgs in
#print axioms one_eq_four
```

**The mistakes.**

- Asking `decide` to finish right after `apply Quotient.sound`. The goal is in the setoid's notation, and `decide` looks up an algorithm by the form it sees:

  ```text
  failed to synthesize
    Decidable (2 ≈ 7)
  ```

  Restate the goal as the equation first, with `change 2 % 5 = 7 % 5` (lesson 07-01).
- Expecting `Quotient.sound` to ask for `a = b`. It asks for `a ≈ b`: the classes of two different elements can be equal, which is the point of a quotient.

**The axioms, step by step.** `demos/AxiomDoors.lean` pins one library result per kind of step: proving two sets equal (`Set.ext`), Cantor's theorem, inverting a surjection by choice, and an equation of classes. `Quot.sound` appears first inside `Set.ext`; an equation of classes rests on it alone. `#print axioms` lists what one proof reaches, so read it per proof: a lemma like `Nat.even_iff` brings all three into any proof that cites it.

**For programmers.** A quotient groups by a key and forgets the key: the classes of `kerSetoid f` are the buckets of a group-by on `f`. `Quotient.lift` defines a function on buckets only when it gives the same answer for every element of a bucket, and Lean asks for a proof of that.

**For mathematicians.** `Quotient s` plays the part of the set of equivalence classes, but it is a primitive type former, not a set of subsets; the axiom `Quot.sound` makes the classes of related elements equal. `⟦a⟧` and the set `{x | x ≈ a}` live in different types, and two classes are equal exactly when the two sets are (`demos/ClassAsSet.lean`). `Quotient.lift` is the universal property, and it computes; `Quotient.ind` says that `Quotient.mk` is onto.

**Read more.** "Axioms and Computation" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/), its section on quotients; [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), its chapter on sets and functions; the Mathlib documentation of `Setoid.ker`.
