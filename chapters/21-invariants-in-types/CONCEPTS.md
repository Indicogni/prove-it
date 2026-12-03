<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 21 · Invariants in types

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the step-by-step proof states and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## 21-01 · Bounds are propositions

**The idea.** `i < xs.size` is a statement, so it is a type, and a proof of it is a value. The plain read `xs[i]` ("xs at i") takes three things: the array, the index, and a proof that the index is in range. Because the proof is checked when Lean checks the file, before the program exists, the compiled read has no check and no failure path. You usually write two of the three; Lean's index check tries to build the proof with `omega` on what is in scope, the simplifier with its standard lemmas, and `trivial`. When none of them works, you write it in place: `xs[i]'h`, "xs at i, by h". The proof comes from one of four places: a hypothesis of the function (`thirdOf`, 09-06), the index check on what is in scope (`secondOf` with `3 ≤ fields.size` reads index 1 by arithmetic; `lastPushed` reads `(ids.push id)[ids.size]` through the simp lemma about `push`), an `if` that names its proof, or a lemma passed in place (`Nat.mod_lt n h` in round robin).

A plain `if c then a else b` decides `c` while the program runs and keeps nothing; the branches learn no fact. `if h : c then a else b`, a **dependent `if`**, read "if c, calling its proof h, then a, else b", makes the same decision and hands the `then` branch `h : c` and the `else` branch `h : ¬c`. It still needs `Decidable c` (M48). In a proof, `split` takes it apart and adds the hypothesis under an inaccessible name `h✝`, which `next h =>` or `rename_i h` renames. The `?` reader of 09-06 is a dependent `if`: `fields[i]?` is, by definition, `if h : i < fields.size then some fields[i] else none` (`demos/IndexSources.lean`, proved by `rfl`).

![Figure I73: the three readers of an array. The plain read takes an index and a proof that it is in range, and needs no check while the program runs; the `?` and `!` readers take no proof, so they check while it runs.](figures/I73-bounds-as-propositions.svg)

**For programmers.** Rust's `slice.get(i)` is `?`, `slice[i]` is `!`, and `get_unchecked` skips the check on your word, inside `unsafe`. Lean's `xs[i]` skips the check on a proof instead.

**For mathematicians.** An indexed term aᵢ is defined only for i < n; Lean writes that side condition as an argument. The dependent `if` is proof by cases that keeps the case hypothesis.

**Worked example** (`demos/IndexSources.lean`): the hypothesis need not be the bound itself.

```lean
/-- The second field of a line that has at least three. -/
def secondOf (fields : Array String) (h : 3 ≤ fields.size) : String := fields[1]
```

**The real mistakes.** A plain `if` before the read: the error lands on the read, and the context holds no fact about the size (`demos/PlainIfForgets.lean`).

```text
fields : Array String
⊢ 2 < fields.size
```

A name on the `if`, but the bound needs a lemma Lean does not look for: in `pickStuck` the context holds `h : 0 < backends.size` and the goal is `n % backends.size < backends.size`, which `Nat.mod_lt n h` proves (`demos/RoundRobin.lean`). And a dependent `if` on a statement Lean cannot decide (`demos/DecideTheCheck.lean`):

```lean
/--
error: failed to synthesize instance of type class
  Decidable (∃ i, fields[i]? = some "ERROR")

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
def hasErrorAnywhere (fields : Array String) : Bool :=
  if h : ∃ i : Nat, fields[i]? = some "ERROR" then true else false
```

**Read more.** The Lean reference manual on [arrays](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Arrays/) and on [`if` and dependent `if`](https://lean-lang.org/doc/reference/4.36.0/Terms/Conditionals/).

## 21-02 · Subtypes

**The idea.** In 21-01 a proof of a bound lived and ended inside one branch of an `if`. A **subtype** stores the proof with the value. `{n : Nat // n < 65536}`, read "the `n` of type `Nat` such that `n < 65536`" (`//` is two slashes), is a structure with two fields: `.val`, the number, and `.property`, a proof that the number is below 65536. A value is a pair `⟨n, h⟩`. Every function that receives it reads the bound from `.property`, with no check while the program runs and no hypothesis from its caller: `Nat.mod_lt key shards.property` proves that a key lands on an existing shard when the count is `{n : Nat // 0 < n}`.

A **smart constructor** is the function that checks the invariant and is the intended way in, such as `Port.parse?`: an `if h :` on the bound, returning `some ⟨n, h⟩` or `none`. Lean does not hide `⟨n, h⟩`, but nobody can build a port without a proof: for a literal it is checked when Lean checks the file, for a number from outside the `if` makes it while the program runs.

Two subtype values with the same `.val` are equal, because Lean treats any two proofs of the same statement as equal. The tactic `ext` turns `p = q` into `p.val = q.val`. The tactic `subst h`, for `h : a = e` with `a` a local variable, replaces `a` by `e` in the goal and every hypothesis, then removes `a` and `h`; after `simp at hp` turns `some ⟨n, h⟩ = some p` into `⟨n, h⟩ = p`, it removes `p`.

![Figure I33: a set only marks some values of a type, and they keep that type; a subtype is a new type whose values are pairs of a value and a proof.](figures/I33-types-sets-subtypes.svg)

**For programmers.** "Parse, don't validate": a validator returns `Bool` and forgets; a parser returns a narrower type that remembers. Here the narrower type holds a proof Lean checks, not a promise in a comment.

**For mathematicians.** A subset {x ∈ ℕ | x < 65536} has natural numbers as elements; a subtype is a new type of dependent pairs, and `.val` is the inclusion into ℕ. It is injective because proofs carry no information.

**Worked example** (`demos/PortParse.lean`): a literal port is built with its proof, and printing shows only the number.

```lean
/-- The well-known HTTPS port, built with its proof. -/
def https : Port := ⟨443, by decide⟩

/-- info: 443 -/
#guard_msgs in
#eval https
```

**The real mistakes.** `rw [h]` with `h : p.val = q.val` on the goal `p = q` (`demos/RwNotExt.lean`); write `ext` first:

```text
Tactic `rewrite` failed: Did not find an occurrence of the pattern
  p.val
in the target expression
  p = q
```

An alias written with `def` hides the subtype from `ext` (`demos/DefHidesSubtype.lean`); write `abbrev`:

```lean
/--
error: No applicable extensionality theorem found for type
  PortD

Note: Extensionality theorems can be registered by marking them with the `[ext]` attribute
-/
#guard_msgs in
theorem eq_of_val_d (p q : PortD) (h : p.val = q.val) : p = q := by
  ext
  exact h
```

And a case that `.property` refutes. After `split` on `Port.parse? p.val`, the context of the case `isFalse` holds `¬p.val < 65536`, while the proof of `p.val < 65536` sits inside the value `p`, not in the context, so `contradiction` finds no clash (`demos/PropertyNotHypothesis.lean`); name the hypothesis and use `absurd` with `p.property` (exercise 21-02-st):

```text
Tactic `contradiction` failed
```

**Read more.** The Lean reference manual on [subtypes](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Subtypes/); Alexis King, [Parse, don't validate](https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/) (2019).

## 21-03 · `Fin` and indices

**The idea.** `Fin n`, read "fin n", is the type of the natural numbers below `n`. A value of it is a pair: the number (`Fin.val`) and a proof that it is below `n` (`Fin.isLt`), the shape of a subtype, built into the library because indices are everywhere. A function that returns `Fin n` carries its bound in its result type: `shardOf n hn key : Fin n` needs no separate theorem saying the shard exists. Lean prints the number inside `i` as `↑i`, read "cast", even where you wrote `i.val`. Numerals and `+`, `-` at type `Fin n` wrap modulo `n`: `(7 : Fin 5)` is {{fact 21-invariants-in-types/demos/FinArithmetic#seven eval}} and `(0 : Fin 5) - 1` is {{fact 21-invariants-in-types/demos/FinArithmetic#belowZero eval}} (`demos/FinArithmetic.lean`). The wrap is silent: `(70 : Fin 64)` is {{fact 21-invariants-in-types/demos/FinArithmetic#seventy eval}}, in range but not the value anyone meant, while `⟨70, by decide⟩` is refused. The number is an ordinary `Nat`, so a `Fin` value is not a machine word: `(2 ^ 70 : Fin (2 ^ 80))` holds a number no 64-bit word can. Two `Fin` values are equal when their numbers are: `Fin.ext`, `Fin.val_inj`, or the tactic `ext`. Between `Nat` and `Int`, try `omega` first (it reads casts in linear facts); `exact_mod_cast h` uses a fact that differs from the goal only by casts, even under a `∀`; `norm_cast` closes a goal that is true once its casts are normalized; `push_cast` moves casts inward and leaves the goal. Each tactic rewrites with the library's `norm_cast` lemmas, such as `Int.natCast_add` (`demos/CastLemmas.lean`). Core has the lemma that equal `Fin` numbers make equal `Fin` values, `Fin.val_inj`, but does not register it as a `norm_cast` lemma, so `exact_mod_cast` never tries it; `Fin.ext` (or `Fin.val_inj.mp`) does the job. The arrow itself is a coercion: a function Lean inserts when it checks the file, chosen by an instance of the class `Coe` (its relatives `CoeFun` and `CoeSort` are in the lesson's `:::deeper` fold).

![Figure I75: a value of `Fin n` is a natural number together with a proof that it is below `n`; its arithmetic wraps around `n`; it is not a machine word.](figures/I75-fin-is-a-nat-plus-a-proof.svg)

**For programmers.** `Fin n` is an index type that cannot be out of range, checked by a proof rather than by a range check while the program runs. Its arithmetic wraps at `n`, not at a power of two.

**For mathematicians.** `Fin n` is {0, …, n − 1} with the arithmetic of ℤ/nℤ on its usual representatives and the order of ℕ, which do not fit together (`a < a + 1` fails at the top element), and `/` is division of the representatives in ℕ. `↑` is the inclusion into ℕ that paper leaves unwritten.

**Worked example** (`examples/RingSlots.lean`): a ring-buffer cursor. `hCap` is the proof that slot 0 exists.

```lean
def nextSlot (cap : Nat) (hCap : 0 < cap) (cur : Fin cap) : Fin cap :=
  if h : cur.val + 1 < cap then ⟨cur.val + 1, h⟩ else ⟨0, hCap⟩
```

**The real mistakes.** Writing `0` (or `cur + 1`) for a slot of a buffer of any size. The library's numerals at `Fin n` need an instance `NeZero n`, which Lean cannot find for an arbitrary `cap`, and no `0` could work for every `cap`, since `Fin 0` has no values (`demos/FirstSlotZero.lean`, `demos/FinNext.lean`; the three fixes are in `demos/FinZero.lean`):

```text
failed to synthesize instance of type class
  OfNat (Fin cap) 0
```

Reaching for a cast tactic to prove two slots equal; in core it refuses, and `Fin.ext h` is the step (`demos/ModCastFin.lean`):

```lean
/--
error: mod_cast has type
  ↑a = ↑b
but is expected to have type
  a = b
-/
#guard_msgs in
theorem same_slot_cast (cap : Nat) (a b : Fin cap) (h : (a : Nat) = (b : Nat)) : a = b := by
  exact_mod_cast h
```

And expecting `omega` to open a `∀` hypothesis about casts; it does not, and `exact_mod_cast h` does (`demos/CastsUnderBinder.lean`).

**More from the lesson: a coercion of your own.** A duration in the edge service, `Millis`, gets a `Coe` instance, and can then be added to a number (`demos/CoeKinds.lean`):

```lean
/-- A duration in milliseconds. -/
structure Millis where
  ms : Nat

instance : Coe Millis Nat := ⟨fun m => m.ms⟩

/-- The timeout, 500 ms after the given duration; `m + 500` needs a `Nat`. -/
def timeoutAfter (m : Millis) : Nat := m + 500

/--
info: def CoeKinds.timeoutAfter : Millis → Nat :=
fun m => m.ms + 500
-/
#guard_msgs in
#print timeoutAfter
```

`#print` shows the field access Lean inserted, `m.ms`: Lean found the instance when it checked the file and wrote the call into the definition. The instance is one line, `⟨fun m => m.ms⟩`: the anonymous constructor of {{lesson 02-01}} around the function that does the conversion. For `Fin n` to `Nat`, the library's instance does the same with `Fin.val`.

**Read more.** The Lean reference manual on [finite natural numbers](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Finite-Natural-Numbers/), [subtypes](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Subtypes/) and [coercions](https://lean-lang.org/doc/reference/4.36.0/Coercions/).

## 21-04 · Structures that carry invariants

**The idea.** A structure field may have a statement as its type, and then its value is a proof. `Split` stores a canary release's two traffic shares in basis points (10000 is all of the traffic) and a third field, `total : stable + canary = 10000`. The invariant relates two fields: neither share is wrong on its own, only the pair. Every way to build a `Split` must supply the proof. A literal gets it from `by decide`, which Lean checks when it checks the file. A number known only while the service runs goes through a **smart constructor** that tests it and returns an `Option`: `Split.ofCanary? c` is `some` split when `c ≤ 10000`, with the proof `by omega` using the `if`'s named hypothesis, and `none` otherwise. Inside, the invariant is free: any function that receives a `Split` reads `s.total` with no check and no hypothesis. The price is paid by every operation that returns a new value, such as a step `Split.shift` of the release, which must prove the sum again. A shape can be an invariant too: `NonEmptyList` is a `head` and a `tail`, so no empty value exists, and its first item needs no `Option`. Proofs are checked first, then erased by the compiler: the compiled program keeps the numbers only. A `sorry` in a proof field therefore costs nothing at run time and voids every theorem about such values.

![Figure I74: a number becomes a `Split` only through the smart constructor, which tests it on each call; every value inside carries its proof, and an operation that builds a new value owes a new one.](figures/I74-smart-constructor-gate.svg)

**For programmers.** This is a class invariant enforced by the type checker instead of by a private constructor and good intentions. Lean does not hide the constructor; anyone can write the fields, but only with a proof. The check costs nothing while the program runs.

**For mathematicians.** The values of `Split` are the points of {(s, c) ∈ ℕ² | s + c = 10000}, each with its certificate; there is one per stable share from 0 to 10000. Bundled algebraic structures (a carrier, operations, axioms as fields) work the same way.

**Worked example** (`examples/CanarySplit.lean`). `canary_le (s : Split) : s.canary ≤ 10000` has no hypothesis. `omega` reads only the goal and the context, so the proof first writes `have := s.total`, which adds `this : s.stable + s.canary = 10000`; then `omega` closes the goal.

**The real mistakes.**

- The right proof of the wrong numbers. A release ticket asks for one fifth on the canary, and the script writes `stable := 9000, canary := 2000` (`demos/SplitTooMuch.lean`). `decide` evaluates the closed sum and refuses:

```text
Tactic `decide` proved that the proposition
  9000 + 2000 = 10000
is false
```

  The mistake is the stable share, 8000; the invariant kept the bad split from existing.
- Calling `omega` on `s.canary ≤ 10000` without `have := s.total`. `omega` adds the bounds that `Subtype` and `Fin` values carry, but it never reads the proof field of a structure you define yourself, such as `Split`, so it sees one unknown number, the share, and finds a counterexample (`demos/OmegaWithoutField.lean`):

```lean
/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  a ≥ 10001
where
 a := ↑s.canary
-/
#guard_msgs in
theorem canary_le_bare (s : Split) : s.canary ≤ 10000 := by
  omega
```

- `total := by sorry`, on the grounds that proofs are erased (`demos/SorryField.lean`). The build warns once, on the definition; every theorem about its values depends on `sorryAx`, and the file proves both a bound and its negation.

**Read more.** Functional Programming in Lean, [structures](https://lean-lang.org/functional_programming_in_lean/Getting-to-Know-Lean/Structures/).

## 21-05 · Inside or beside the type

**The idea.** One rule, "at most `cap` connections are in use", can live in two places. **Inside the type:** `structure Pool (cap : Nat)` has a field `fits : inUse ≤ cap`, so every pool value carries the proof. A function that receives a pool may rely on it; one that builds a pool must prove it for the new value (`Pool.release` proves `p.inUse - 1 ≤ cap` from `p.fits`). **Beside the type:** the count is a plain `Nat`, `acquire` and `release` are plain functions, and the rule is a theorem about each, such as `release_fits (h : inUse ≤ cap) : release inUse ≤ cap`. Now the operations owe nothing, and every caller who wants the conclusion must supply the hypothesis. The literature calls these intrinsic and extrinsic invariants (figure I76).

![Figure I76: the pool's rule inside the type, where each operation owes a proof, and beside it, where each caller owes a hypothesis.](figures/I76-intrinsic-versus-extrinsic.svg)

Inside the type has two more costs. Taking a value apart must take the data and its proof apart together: matching on `r.events` gives a branch a new variable `rest` but no equation linking it to `r.events`, so `r.fits` says nothing about `rest`; matching on `r` itself does, and so does `match h : r.events with`, which names the equation (21-01; `demos/MatchForgets.lean`, a preview of 40-02). And a value that a type mentions is harder to rewrite: with `pool : Pool cap` in the context, `rw [h]` for `h : cap = 3` must change the type of `pool` too, which it cannot do. `subst h` replaces `cap` everywhere at once, types included.

Beside the type keeps the functions plain, so you can run and test them with no proofs attached, and it states every condition in the open; but a caller without the hypothesis gets no guarantee, and junk values (12-03) such as `release 0 = 0` stay possible. Neither style wins everywhere: inside suits an invariant that is cheap to keep and needed by every user (a port, a split that adds up); beside suits one that operations break for a moment or that depends on context. Many designs use both: a checked type at the boundary, plain functions with theorems inside.

**For programmers.** Inside is the newtype or typestate habit; beside is a documented precondition, except that in Lean the precondition is a checked theorem.

**For mathematicians.** Inside is "the bounded sequences" as a structure with the bound among its axioms; beside is all sequences plus closure lemmas for each operation.

**Worked example** (`examples/PoolBeside.lean`): releasing keeps the count in range, for a caller who knows it was in range.

```lean
theorem release_fits (cap inUse : Nat) (h : inUse ≤ cap) : release inUse ≤ cap := by
  unfold release -- @at c1
  omega -- @at c2
```

**The real mistakes.**

- Rewriting a value a hypothesis's type depends on. `rw [h]` on the goal `pool.inUse ≤ cap` fails (`demos/RewriteIndex.lean`):

```text
error: Tactic `rewrite` failed: motive is not type correct:
  fun _a => pool.inUse ≤ _a
Error: Application type mismatch: The argument
  pool
has type
  Pool cap
but is expected to have type
  Pool _a
```

- Expecting `rw [h] at pool` to edit `pool`. It adds a new `pool : Pool 3` and keeps the old one as `pool✝` when the goal mentions it (`demos/RewriteAtCopies.lean`); `rename_i` names it, and `subst h` avoids the copy.
- Matching on a field and expecting its proof to follow (`demos/MatchForgets.lean`): `omega` then lists `r.events.length` and `rest.length` as unrelated numbers.

**Read more.** The Lean reference manual on [inductive types](https://lean-lang.org/doc/reference/4.36.0/The-Type-System/Inductive-Types/) (structures are among them), [subtypes](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Subtypes/), and `subst` and `rw` in its [tactic reference](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/).
