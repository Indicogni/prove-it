<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 41 · Under the hood: universes, axioms, the kernel and trust

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the step-by-step proof states and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## 41-00 · Equivalence relations and quotients from zero

**The idea.** A relation on a type `α` is a function `α → α → Prop`. It is an equivalence relation when it is reflexive, symmetric and transitive; in Lean, `Equivalence r` is a structure with the three fields `refl`, `symm` and `trans`. The class of `a` is the collection of elements related to `a`. Classes that share an element are equal, so the classes split the type into blocks with no overlap. A `Setoid` packs a relation with its proof of being an equivalence (`#print Setoid` shows the fields `r` and `iseqv`). `Quotient s` is a new type with one value per class; `Quotient.mk s a` is the value for the class of `a`. It is not a subset of `α`: no element stands for its class. Three names connect elements and classes: `Quotient.sound` turns `a ≈ b` ("a is related to b", typed `\approx`) into `Quotient.mk s a = Quotient.mk s b`, `Quotient.exact` goes back, and `Quotient.lift f h` turns a function `f` on elements into a function on classes, given `h : ∀ a b, a ≈ b → f a = f b`. A function with such an `h` is well defined: it gives one answer per class. `Quotient.lift₂` does the same for functions of two arguments, with one obligation covering two related pairs. To prove a statement about every class, `induction x using Quotient.ind with | _ a => …` reduces it to the class of an arbitrary element `a`: every class is the class of one of its members.

**For programmers.** The lift obligation is the `equals`/`hashCode` contract: equal keys must hash alike. Lean refuses the lift until the obligation is proved, instead of trusting a convention. A class has no printer, so `#eval` on a class fails; a lifted function, such as the remainder of a class, runs.

**For mathematicians.** This is A/∼ and ℤ/nℤ. Lean's `Quotient` is a type former, `Quotient.mk` the quotient map, `Quotient.lift` the universal property of the quotient, and `Quot.sound` the axiom that related elements have equal classes. On the math paths, chapter 32 does the same with Mathlib's `⟦a⟧`.

**Worked example** (`examples/BucketProofs.lean`): two timestamps of the same minute have the same bucket. `apply Quotient.sound` asks only that they be related, and `show` restates the relation as an equation that `rfl` computes.

```lean
theorem bucket_61_119 : Quotient.mk minuteSetoid 61 = Quotient.mk minuteSetoid 119 := by
  apply Quotient.sound -- @at b1 -- @safe
  show 61 / 60 = 119 / 60 -- @at b2 -- @safe
  rfl -- @at b3 -- @safe
```

**The real mistakes.** Printing a class. `#eval` needs a printer for the type, and quotient types have none (`demos/ClassNoPrinter.lean`):

```text
could not synthesize a `Repr` or `ToString` instance for type
  Quotient (modSetoid 5)
```

Lifting a function that is not well defined. Parity is not a function of the class modulo 5 (2 and 7), so the obligation is false and `omega` reports possible counterexamples (`demos/LiftNeedsProof.lean`):

```text
omega could not prove the goal:
a possible counterexample may satisfy the constraints
```

Asking for equal numbers instead of related ones: `suffices h : (2 : Nat) = 7` turns a true equation of classes into a false goal (`demos/SufficesTooStrong.lean`).

**Read more.** *Theorem Proving in Lean 4*, "Axioms and Computation", the section on quotients.

## 41-01 · Universes

**The idea.** Every expression Lean accepts has a type, and types are expressions, so types have types. `3 : Nat`, `Nat : Type`, `Type : Type 1`, `Type 1 : Type 2`, with no top floor (`demos/TypeOfTypes.lean`). These floors are the **universes**. Lean names them `Sort u`, read "sort u": `Prop` is `Sort 0`, `Type` is `Sort 1`, and `Type u` is `Sort (u + 1)` (`demos/WhereArrowsLand.lean`). `Prop` is the bottom floor: its values are statements, and the values of a statement are its proofs; `Prop` itself lives in `Type`. No floor is a value of itself: `def allTypes : Type := Type` is refused with a type mismatch (`demos/TypeInType.lean`), because a type of all types lets Girard's paradox prove `False`. A function type or `∀` has a type too, by two rules. **Stays:** a `∀` whose body is a proposition is a proposition, whatever it ranges over; this is the impredicativity of `Prop`, and it is why `∀ p : Prop, p → p` can be applied to its own statement with no axioms (`demos/SelfApply.lean`). **Climbs:** any other function type lives on the higher of the floor where the bound type lives and the floor of its body, so `(α : Type) → α → α` lives in `Type 1` and cannot take itself as an argument (`demos/SelfApplyType.lean`). The floors are not cumulative: `Nat` is not a value of `Type 1` (`demos/NotCumulative.lean`). `universe u` names a level, and a definition over `Sort u` is **universe polymorphic**: Lean prints it with `.{u}`, as in `twice.{u}`, and a pair lives at `max u v` of its parts' levels (`demos/UniversePoly.lean`).

**For programmers.** `Sort u` is a type parameter that ranges over more than data: over propositions, so one definition serves values and proofs, and over every floor of types, so a structure that stores a type (it lives in `Type 1`) is still accepted. A definition written over `{α : Type}` refuses both (`demos/TwiceOnBox.lean`).

**For mathematicians.** The tower plays the part of classes, or of Grothendieck universes, in set theory: big collections are fine as long as no collection contains itself. Unlike the cumulative hierarchy, Lean's floors do not contain the lower ones. Impredicativity is the familiar freedom to quantify over all propositions, such as in the definition of Leibniz equality, `∀ P : Nat → Prop, P a → P b`, which is still a proposition.

**Worked example (not an exercise).** Where does `(β : Type 1) → β → β` live? It ranges over the values of `Type 1`, a floor that lives in `Type 2`, and its body `β → β` is not a proposition, so it climbs to `Type 2`. Where does `∀ β : Type 1, ∀ b : β, b = b` live? Its body is an equation, a proposition, so it stays in `Prop`. `demos/WhereArrowsLand.lean` pins both answers.

**Real mistakes.**

- Expecting `Type : Type`. Lean's answer to `def allTypes : Type := Type`:

  ```text
  of sort `Type 2` but is expected to have type
  ```

  The value `Type` lives in `Type 1`, one floor too high for `Type`.
- Restricting a helper to `{α : Type}` and then using it on a structure that stores a type, or on a proof. The message gives the floor of the argument's type after "of sort", and the floor the binder allows after "is expected to have type … of sort"; write the binder over `Sort u`.

**Read more.** The universes section and the chapter "Axioms and Computation" of [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/); Antonius Hurkens, "A simplification of Girard's paradox", Typed Lambda Calculi and Applications (TLCA 1995), Lecture Notes in Computer Science 902.

## 41-02 · What `inductive` generates

**The idea.** The kernel's language is small: for each inductive type it knows the constructors and one function to take a value apart, the **recursor**. `inductive Tree` with `leaf` and `node` generates `Tree.rec` (`demos/TreeRecursor.lean`). Its arguments: the **motive**, for each tree the type of the answer you want (`Tree → Sort u`, so data or a proposition); one **minor premise** per constructor, the answer for `leaf` and a function that turns the two subtrees and the answers for them into the answer for `node l r`; and the **major premise**, the tree to take apart. `#print Tree.rec` shows two **computation rules**, written `==>`: on a leaf it returns the leaf premise; on `node l r` it applies the node premise to `l`, `r` and the recursor on each subtree. That is all the kernel knows about recursion. Pattern matching is translated into it: `#print size` shows `fun x => Tree.brecOn x size._f`, where `Tree.brecOn` builds, with `Tree.rec`, a table of answers for every tree inside (`Tree.below`), and `size._f` reads the answers it needs from it. The equations become lemmas (`size.eq_2`). The recursor at a motive in `Prop` is induction: `zero_add_rec` applies `Nat.rec` to a base case and a step (`demos/InductionIsRec.lean`), and the `induction` tactic writes such a term (`demos/InductionWritesRec.lean`: `ihl` and `ihr` are the arguments of the node premise). A separate part of Lean, the **code generator**, compiles each `def` into a program by its own route; it has no code for recursors, so a `def` written with `Tree.rec` is refused unless marked `noncomputable`, which keeps it for proofs (`rfl` still computes it) with no program.

**For programmers.** A recursor is a fold; `brecOn` is a fold that keeps every intermediate result. `rfl` and `#eval` run on different machines: the kernel computes the recursor term, the compiled program comes from the `match`.

**For mathematicians.** The recursor is primitive recursion and the induction scheme at once; the motive is the predicate. Strong induction is a theorem derived from it by strengthening the motive.

**Worked example (not an exercise).** `demos/RecursorNoncomputable.lean` counts leaves with the recursor and lets the kernel compute it:

```lean
/-- The number of leaves, as one application of the recursor. -/
noncomputable def leavesRec (t : Tree) : Nat :=
  Tree.rec 1 (fun _ _ a b => a + b) t
```

`leavesRec (Tree.node Tree.leaf Tree.leaf) = 2` holds by `rfl`, with no axioms.

**Real mistakes.**

- Writing a `def` with the recursor and no `noncomputable` (`demos/RecursorNoCode.lean`):

  ```text
  error: code generator does not support recursor `RecursorNoCode.Tree.rec` yet
  ```

  The term is fine; there is no program for it.
- Expecting a program to read which side a proof of `p ∨ q` took (`demos/OrNoData.lean`):

  ```text
  recursor `Or.casesOn` can only eliminate into `Prop`
  ```

  The motive of `Or.rec` returns only propositions; lesson 41-04 explains why.

**Read more.** [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/), chapters "Inductive Types" and "Induction and Recursion".

## 41-03 · The three axioms

**The idea.** An axiom is a name and a statement with no proof; the kernel trusts it. Lean's mathematics rests on three. `propext` says that propositions which imply each other are equal. `Quot.sound` says that in a quotient, related elements have equal classes; the other quotient constants (`Quot`, `Quot.mk`, `Quot.lift`, `Quot.ind`) are built into the kernel as primitives with a computation rule, and are not axioms. `Classical.choice` turns a proof that a type has an element into an element. `#print axioms` (or `./prove axioms`) follows a theorem's proof through every lemma and definition and lists the axioms it reaches: the theorem's footprint. A footprint within `propext` and `Quot.sound` is constructive; one with `Classical.choice` is classical; `sorryAx`, an axiom the file declares, and `native_decide`'s per-proof axiom are the warning signs. Two familiar principles are theorems, not axioms. Function extensionality is proved from quotients, and its footprint is `Quot.sound`. Excluded middle is proved from all three, by Diaconescu's argument: choice picks an element for "is `True`, or `p`" and one for "is `False`, or `p`"; if `p` holds, the two predicates are equal (function extensionality, then `propext`), so the picks agree; a case split on what choice promised then gives `p` or `¬p`. A definition can have a footprint too: on this toolchain, a definition by well-founded recursion lists `propext` and `Quot.sound`.

**For programmers.** The two extensionality axioms are what make refactoring sound inside proofs: once two implementations are proved equal as functions, `rw` swaps one for the other inside any statement. Choice is a function with a type and no body, so a `def` that uses it has no code and must be marked `noncomputable`.

**For mathematicians.** These are the counterparts of what set theory with choice gives you: extensional sets and functions, quotient sets, and choice functions. Mathlib's real numbers use choice, so even `(2 : ℝ) + 2 = 4` by `norm_num` lists all three (`math/chapters/41-under-the-hood/demos/RealFootprint.lean`).

**Worked example** (`demos/SwapAnywhere.lean`): two implementations that agree at every input can be swapped inside a property `P` the proof knows nothing about.

```lean
theorem refactor (P : (Nat → Nat) → Prop) (h : P (fun n => 2 * n)) : P (fun n => n + n) := by
  have e : (fun n : Nat => 2 * n) = (fun n => n + n) := by
    funext n
    omega
  rw [← e]
  exact h
```

**The real mistakes.** Using choice in a program. The definition type-checks, and the compiler refuses it (`demos/ChoiceNoCode.lean`):

```text
`Classical.choice` not supported by code generator; consider marking definition as `noncomputable`
```

Trusting a finished-looking theorem built on a `sorry` helper. Only the helper gets a warning; the main theorem's footprint carries the hole (`demos/SorryIsAnAxiom.lean`, `./prove axioms`):

```text
theorem SorryIsAnAxiom.main: axioms: sorryAx (uses sorry)
```

Reading "agree at every input" as enough to rewrite: without `funext`, `rw` has no equation to use.

**Read more.** *Theorem Proving in Lean 4*, "Axioms and Computation"; Radu Diaconescu, "Axiom of choice and complementation", Proceedings of the American Mathematical Society 51 (1975).

## 41-04 · Proof irrelevance, `Decidable`, transparency, computability

**The idea.** Lean's type checker treats any two proofs of the same proposition as the same term: *definitional proof irrelevance*. A proof says that a claim holds, never which way it was shown, so `rfl` proves `h₁ = h₂` for any `h₁ h₂ : p`, with no axiom. Two consequences. Values of a subtype `{n : Nat // n ≠ 0}` are equal when their numbers are. And data may not depend on which proof you hold: `Or.rec` and `Exists.rec` return only propositions, while `And.rec` and `False.rec`, whose proofs leave nothing to choose, may return data (large elimination). `Decidable p`, on this toolchain, is a structure holding a `Bool` and a proof that the `Bool` says whether `p` holds; `decide` finds one by instance search and computes its `Bool` by reduction. Reduction unfolds definitions, and each definition has a transparency level, a setting for tactics and the elaborator: reducible, default (an ordinary `def`) or irreducible. `exact`, `rfl` and `decide` unfold up to default; `simp only` matches up to reducible definitions and `with_reducible rfl` compares at that level; `rw` finds its pattern only as written (up to instances), then tries `rfl` at the reducible level; `unfold f` opens `f` at any level. The kernel ignores the setting and unfolds any definition that has a body: not an axiom, an `opaque` constant or a `partial def` (`demos/PartialKernel.lean`). A definition by well-founded recursion is irreducible, so the elaborator's `rfl` and `decide` fail on it even for closed inputs; its equation lemmas open it one step at a time.

**For programmers.** `@[irreducible]` is an opaque type behind a module boundary, for tactics and the elaborator: callers work through the lemmas you publish. It is an instruction to them, not to the kernel and not to the compiler.

**For mathematicians.** Proof irrelevance is why a subtype behaves like a subset: an element is a pair of a value and a proof, the proof never tells two elements apart, so there is one element per member. Transparency is "by definition" made explicit: some tactics take that step on their own, others need it written.

**Worked example** (`examples/TransparencyMoves.lean`): the sealed helper opens only by name.

```lean
theorem doubleI_four (n : Nat) (h : n + n = 4) : doubleI n = 4 := by
  unfold doubleI -- @at i1
  exact h -- @at i2
```

**The real mistakes.** Rewriting through a definition. `rw [h]` with `h : n + n = 4` on `double n = 4` (`demos/RwNoUnfold.lean`):

```text
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  n + n
in the target expression
  double n = 4
```

Deciding a statement with no procedure. `decide` on "some `k` with `123 = 3 * k`" (`demos/DecideNeedsInstance.lean`):

```text
error: failed to synthesize
  Decidable (∃ k, 123 = 3 * k)
```

Reading a failed `rfl` as "different". `rfl` on `gcdSub 12 18 = 6` fails while `#guard` passes (`demos/GcdSubStuck.lean`): the definition is irreducible, and the fact is true.

**Read more.** *Theorem Proving in Lean 4*, "Axioms and Computation" (https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/); the Lean reference manual on subsingleton elimination (https://lean-lang.org/doc/reference/4.36.0/The-Type-System/Inductive-Types/#subsingleton-elimination).

## 41-05 · The trust ladder in full

**The idea.** Tactics, automation and assistants build proof terms; the kernel checks each term against its statement, from the axioms the term names. "Checked by the kernel" means exactly that: this term proves this statement, from these definitions and these axioms. The trust ladder adds checks around that claim, each answering one question. A green build: no errors. Warnings: a `sorry` where it is written. Axioms: the **footprint**, the axioms a theorem rests on, sorted into none, constructive (`propext`, `Quot.sound`), classical (`Classical.choice`), sorry, declared (an axiom the file declares) and compiler (`native_decide`'s per-proof axiom). The statement lock and the definition-body check compare your statements and definitions with the agreed challenge. Kernel replay hands every constant your file declares to the kernel again, in a clean process where none of your file's code runs. `lake comparator` judges a solution against a challenge and `lake check` a whole project; both build and export inside a `bwrap` sandbox, and with `--paranoid` both run external kernels bundled with Lean, independent programs that implement the same rules. `./prove check --sandbox` runs comparator on an item; it needs a Linux host where `bwrap` can run (unprivileged user namespaces, or a setuid-root `bwrap`), so it does not run inside the dev container or Codespaces (`./prove doctor` says), and otherwise the sandboxed verdict comes from CI.

**For programmers.** A local `./prove check` runs your file's code with your permissions; it is a careful grader, not a sandbox. A theorem about a definition does not cover the program when `@[implemented_by]`, `@[extern]` or `Float` replaces the code; a proof that the fast code equals the model, or a `@[csimp]` theorem, closes that gap.

**For mathematicians.** A classical footprint is normal in Mathlib: its real numbers and their order are built classically, so `(2 : ℝ) + 2 = 4` reaches `Classical.choice` while the same fact over ℕ does not. The warning signs are the other names: `sorryAx`, a declared axiom, a native axiom.

**Worked example** (`examples/WhatTheKernelSees.lean`): two tactic steps, and the term they leave for the kernel.

```lean
theorem swap_bounds (n : Nat) (h : n ≤ 10 ∧ 0 < n) : 0 < n ∧ n ≤ 10 := by
  obtain ⟨hle, hpos⟩ := h -- @at k1
  exact ⟨hpos, hle⟩ -- @at k2
```

`#print swap_bounds` shows a term with no tactic in it, a case split on the conjunction and a pair, and that term is what the kernel checks.

**The real mistakes.** Reading an empty footprint as "checked". `demos/SkipKernelBuilds.lean` adds a theorem of `False` with the kernel check switched off and proves `1 = 2` from it; checked on its own the file passes with no axiom. With the check on, the kernel speaks for itself (`demos/KernelRejects.lean`):

```text
error: (kernel) declaration type mismatch, 'KernelRejects.unchecked' has type
  True
but it is expected to have type
  False
```

Reading a theorem about the model as a fact about the program. In `demos/ModelVersusCompiled.lean` the kernel proves `countBelow 10 = 4`, and `#eval countBelow 10` prints `3`, because `@[implemented_by]` swapped in a fast version that is off by one.

**Read more.** `lake help check` and `lake help comparator` on the course's toolchain; *Theorem Proving in Lean 4*, "Axioms and Computation" (https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/); Mario Carneiro, *The Type Theory of Lean* (MSc thesis, Carnegie Mellon University, 2019), and *Lean4Lean*, arXiv:2403.14064 (2024), on the kernel's rules and an independent implementation of them.
