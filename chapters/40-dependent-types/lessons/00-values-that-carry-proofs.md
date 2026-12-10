---
id: 40-00
title: "Values that carry proofs: subtypes and `Fin` from zero"
minutes: 44
track: mastery
branch: mastery
lane: bridge
for_paths: [mastery-math]
experimental: false
explain: proof
introduces: []
constructs: [Fin n, "{x : α // p x}", .val, .property, Fin.ext, Fin.val_inj]
requires: []
lens: both
lab: proof-theater
lab_model: 40-dependent-types/examples/ResidueMap#residue_val_lt
figures: [I4000, I75b, I76b]
recall: [33-04-a, 32-01-a, 07-01-a]
skills: [abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: `7 % 4` versus `(7 : ZMod 4)` ({{lesson 33-04}}), what a `Set α` is ({{lesson 32-01}}), and why `rfl` proves `n + 0 = n` but not `0 + n = n` ({{lesson 07-01}}). This lesson opens a type that {{lesson 33-04}} used and looks at what its values are made of; the third card returns in {{lesson 40-01}}.

## COMMIT

This lesson is on the mathematics Mastery path only. It teaches subtypes and `Fin` from zero, which the rest of chapter 40 takes for granted. You met a subtype briefly in {{lesson 32-01}}.

The running example is a positive divisor. Its type is written `{d : Nat // 0 < d}` and read "the `d` in `Nat` such that `0 < d`". The `//` is typed as two slashes and is read "such that".

```commit
id: a
kind: choice
prompt: You hold `d : {d : Nat // 0 < d}`. What is `d` made of?
choice: y | A number and a proof that it is positive, packed together. | correct
choice: x | A number, which Lean checks for positivity each time `d` is used. | misc=subtype-checked-at-use
choice: z | A plain number; the condition `0 < d` is a note for the reader. | misc=subtype-is-annotation
choice: w | A natural number that also lies in the set of positive numbers, so `d + 1` is a `Nat` with no conversion. | misc=subtype-is-set
feedback: x | Nothing checks `d` again. A proof was supplied once, when the value was built, and from then on it travels inside the value. REASON shows where it sits.
feedback: z | The condition is not a comment. Lean refuses to build a value of this type without a proof of it; REASON shows the error for the number 0.
feedback: w | The members of the set `{d | 0 < d}` of {{lesson 32-01}} are natural numbers. The braces with `//` make a different thing, a type whose values are pairs. `d + 1` works only when Lean knows it wants a `Nat` and inserts a conversion to the number inside; otherwise it is refused (`demos/SubtypeIsNotNat.lean`).
```

`Fin 5` is read "fin 5", and its values are the numbers below 5. `#eval` asks Lean to compute a term and print the result.

```commit
id: b
kind: choice
prompt: What does `#eval (7 : Fin 5)` print?
choice: x | `7` | misc=fin-is-plain-nat
choice: y | An error: 7 is not below 5. | misc=fin-numeral-refused
choice: z | `2` | correct
choice: w | `4`, the largest value of `Fin 5`. | misc=fin-numeral-clamps
feedback: x | A value of `Fin 5` has a number below 5 inside it, so it cannot hold 7. The numeral has to be turned into such a value somehow; the reveal shows how.
feedback: y | Lean accepts the numeral and turns it into a value below 5. The numeral that is refused is one in `Fin 0`, which has no values at all; REASON shows that message.
feedback: w | Lean does not stop at the top. Think of {{lesson 33-04}}: in `ZMod 4`, the numeral 7 named the same element as 3.
```

## LAB

The worked file `examples/ResidueMap.lean` defines `residue d n`, the remainder of `n` on division by a positive divisor `d`. `d.1` is the number inside the divisor and `d.2` its proof of positivity (the fields of {{lesson 32-01}}); the result is a value of `Fin d.1`, read "a number below `d.1`":

```lean
/-- The residue of `n` modulo a positive divisor `d`: the remainder, packed with its bound. -/
def residue (d : {d : Nat // 0 < d}) (n : Nat) : Fin d.1 :=
  ⟨n % d.1, Nat.mod_lt n d.2⟩
```

Its theorem `residue_val_lt` says that the number inside a residue is below the divisor. The proof starts by taking the divisor apart. Lean prints `d.1` as `d.val`; REASON says why.

:::lab proof-theater model=40-dependent-types/examples/ResidueMap#residue_val_lt caption="What you're looking at: the proof that a residue's number is below its divisor, one tactic at a time, with Lean's own goals before and after each step."
Step through `residue_val_lt`. Before each step, say what will change.

- Before `obtain`: how many hypotheses mention the divisor, and what is the type of `d`? `obtain ⟨v, hv⟩ := d` is the move of {{lesson 05-01}}, which took apart a proof of "and". Here it takes apart a value. What does `d` turn into?
- `show n % v < v` ({{lesson 04-04}}) replaces the goal by one that means the same by computation. Why is that allowed here?
- `exact Nat.mod_lt n hv`: which hypothesis supplies the fact that the divisor is positive?
:::

:::reveal a
A number and a proof, packed together: a value can carry a proof. In the lab, `obtain` replaced the one hypothesis `d` by two: a number `v : Nat` and a proof `hv : 0 < v`. Those are the two parts that `d` held all along. `show` was accepted because `residue ⟨v, hv⟩ n` computes to a pair whose number is `n % v`, and `⟨v, hv⟩.1` computes to `v`. The last step used `hv`, the proof part, and no step checked positivity again.

If you chose "a natural number that also lies in the set of positive numbers": `d` is a pair, and Lean adds it to 1 only by inserting a conversion to its number (`demos/SubtypeIsNotNat.lean`):

```lean
/-- info: three.val + 1 : Nat -/
#guard_msgs in
#check (three + 1 : Nat)
```

Without the expected type `Nat`, `three + 1` is refused: there is no addition of a pair and a number.
:::

:::reveal b
`2`. Lean reads a numeral in `Fin 5` modulo 5, as it read 7 in `ZMod 4` in {{lesson 33-04}} (`demos/FinPieces.lean`):

```lean
/-- info: 2 -/
#guard_msgs in
#eval (7 : Fin 5)
```

The value is the number 2 with a proof that 2 is below 5. This is the reading you met in {{lesson 33-04}}: `ZMod (n + 1)` is by definition `Fin (n + 1)` for every `n` (while `ZMod 0` is ℤ), so numerals read the same way in both. REASON opens `Fin` and shows both parts.
:::

## REASON

### A value that carries a proof

"Checked each time" pictures a run-time guard, and "a note for the reader" a comment: both put the condition outside the value. Ask Lean what the braces stand for (`demos/SubtypePieces.lean`):

```lean
/--
info: structure Subtype.{u} {α : Sort u} (p : α → Prop) : Sort (max 1 u)
number of parameters: 2
fields:
  Subtype.val : α
  Subtype.property : p self.val
constructor:
  Subtype.mk.{u} {α : Sort u} {p : α → Prop} (val : α) (property : p val) : Subtype p
-/
#guard_msgs in
#print Subtype
```

`Subtype` is a structure, a record with named fields, as in chapter 02; ignore `.{u}` and `Sort u`, which let it work for any type `α`. Its field `val` is the value, here a number, and `property` is a proof that the value has the property `p`, here `0 < d`. The type of the second field, `p self.val`, mentions the *value* of the first (`self` is the pair being taken apart). That is new: in a pair of numbers, the type of the second part never depends on the first. Here the pair `⟨3, h⟩` needs `h : 0 < 3`, and `⟨5, h⟩` needs `h : 0 < 5`.

`{d : Nat // 0 < d}` is the subtype for the property "is positive". You build a value with the anonymous constructor `⟨v, h⟩` (typed `\<` and `\>`), giving a number and a proof:

```lean
/-- A divisor that is safe to divide by: a number with a proof that it is not zero. -/
def three : {d : Nat // 0 < d} := ⟨3, by decide⟩
```

`three.1` is the number and `three.2` the proof, the two projections of the pair ({{lesson 32-01}}). Lean prints them by their field names (`demos/PairPositions.lean`):

```lean
/-- info: three.val : Nat -/
#guard_msgs in
#check three.1

/-- info: three.property : 0 < three.val -/
#guard_msgs in
#check three.2
```

When is the proof checked? Once, when the value is built. For the number 0 there is no proof to give, and `by decide` says so (`demos/NoZeroDivisor.lean`):

```lean
/-- A divisor for a remainder: it must be positive. -/
def zeroDivisor : {d : Nat // 0 < d} := ⟨0, by decide⟩
```

:::read-the-error 40-dependent-types/demos/NoZeroDivisor
- Lean underlines `decide` inside the pair, on line {{fact 40-dependent-types/demos/NoZeroDivisor first_error_line}}: the proof part failed.
- "Tactic `decide` proved that the proposition … is false": `decide` computed `0 < 0`, the property with 0 put in, and found it false.
- The cause: the second part must prove the property of the first, and 0 is not positive, so no proof would do.
- The fix is a different number: no value of this type can be built from 0.
:::

:::fold Write something before opening: `same_number` below packs 3 with two proofs, `h₁` and `h₂`, that you know nothing about. Will `rfl` say the two pairs are equal?
Yes. Lean treats any two proofs of the same proposition as equal by definition, so `h₁` and `h₂` count as the same proof. The two pairs then have the same number and the same proof: they differ in nothing, and `rfl` sees that by computation alone.
:::

What about the same number with two different proofs? `same_number` packs 3 with each of two unknown proofs of `0 < 3`:

```lean
/-- Two proofs of the same fact, packed with the same number. -/
theorem same_number (h₁ h₂ : 0 < 3) :
    (⟨3, h₁⟩ : {d : Nat // 0 < d}) = ⟨3, h₂⟩ := rfl
```

`rfl` accepts it: the proof part never tells two values apart, so a value of a subtype is fixed by its number.

:::deeper
Lean's logic treats any two proofs of the same proposition as equal by definition, so `h₁ = h₂` holds by `rfl` for any `h₁ h₂ : 0 < 3`. Logicians call this *proof irrelevance*, and Lean builds it into its notion of definitional equality for `Prop`. It is a choice in the foundations, not a theorem; *Theorem Proving in Lean 4*, chapter "Axioms and Computation", discusses it. {{lesson 41-04}} returns to it.

The `Sort u` in `#print Subtype` ranges over Lean's *universes*, the levels of types: `Sort 0` is `Prop` and `Sort 1` is `Type` (`demos/SubtypePieces.lean` checks both by `rfl`). A definition stated for every `u` works for propositions and data alike; {{lesson 41-01}} explains universes.
:::

:::figure I4000 caption="What you're looking at: the type Nat; the subset {d | 0 < d} inside it; and the subtype, a separate type of pairs ⟨d, proof⟩ that .val maps back into Nat. 0 cannot enter." misread="a set is a smaller type"

If you chose "a natural number that also lies in the set" in commit a, compare the middle panel, whose members stay in `Nat`, with the bottom one, a type of its own.

:::from-math
On paper, {d ∈ ℕ | 0 < d} is a subset of ℕ, and its elements are natural numbers. In Lean a `Set ℕ` wraps a predicate ({{lesson 32-01}}), and its members are still values of type `Nat`; `5 ∈ s` is a statement about one of them. The subtype is a new type, and its elements are pairs ⟨d, proof that 0 < d⟩: a dependent pair whose second component is a proof. `.val` is the inclusion map back into ℕ. Over each d the pairs ⟨d, h⟩ form a fibre with at most one point, since any two proofs h are equal (`same_number`), so `.val` is injective and the subtype is in bijection with the subset. When Lean needs a set where a type is expected, it uses this subtype, which is what `↑{n | Even n}` meant in {{lesson 32-01}}.
:::

### `Fin n` from zero

Now `Fin` (`demos/FinPieces.lean`):

```lean
/--
info: structure Fin (n : Nat) : Type
number of parameters: 1
fields:
  Fin.val : Nat
  Fin.isLt : ↑self < n
constructor:
  Fin.mk {n : Nat} (val : Nat) (isLt : val < n) : Fin n
-/
#guard_msgs in
#print Fin
```

The same shape: a number `val`, and a proof `isLt` (read "is less than") that it is below `n`. `Fin n` is the subtype idea for "below `n`", written once in the library because numbers below a bound are everywhere. `↑self` is how Lean prints `self.val`. The arrow `↑` is read "coercion" and typed `\u`: a conversion Lean inserts from one type to another ({{lesson 31-02}} called it a cast; the function `cast` of {{lesson 40-04}} is a different operation). Here it marks the number inside a `Fin` value:

```lean
/-- info: fun i => ↑i : Fin 3 → Nat -/
#guard_msgs in
#check fun (i : Fin 3) => (i : Nat)
```

:::fold Write something before opening: in the lab, Lean printed the residue's number as `↑(residue d n)` but the divisor's as `d.val`. Why two spellings for the same kind of field?
Core Lean prints the number inside a `Fin` value with the arrow and the number inside a subtype value with `.val`. Both are the first field of a pair. With Mathlib loaded, as in {{lesson 32-01}}, a subtype's number also prints with the arrow.
:::

:::figure I75b caption="What you're looking at: a value of Fin 8, the number 5 with a proof that 5 is below 8; a five-position clock where numerals wrap; Fin 8 beside the subset {0, …, 7} of Nat." misread="`Fin n` is the subset {0, …, n − 1} of ℕ"

Numerals wrap. The answer `7` reads `Fin 5` as `Nat` with a promise attached, "an error" expects Lean to refuse a number out of range, and `4` expects it to stop at the top. Lean reads a numeral in `Fin 5` modulo 5, as `ZMod` did in {{lesson 33-04}}, so `(7 : Fin 5)` holds the number 2:

```lean
/-- The numeral `7`, read as a value of `Fin 5`, and the number inside it. -/
theorem seven_val : (7 : Fin 5).val = 2 := rfl
```

`Fin 0` is different. Its values would need a number below 0, and there is none, so `Fin 0` has no values at all. {{lesson 40-02}} uses it as a type with no values.

:::fold Write something before opening: what should Lean say to `(3 : Fin 0)`?
It refuses every numeral in `Fin 0` (`demos/NoNumeralInFinZero.lean`):

{{output 40-dependent-types/demos/NoNumeralInFinZero}}

Read the message from the top. `OfNat (Fin 0) 3` is the name of the rule Lean looked for: an *instance*, a rule that says how to read the numeral 3 at the type `Fin 0`. "failed to synthesize" means it found none; for `Fin 0` the library has none, since none could work. The rest of the message says the same in words.
:::

:::fold Write something before opening: when are two `Fin` values equal?
When their numbers are, for the reason `same_number` gave: the proof parts never differ. The library states it as a lemma:

```lean
/-- info: Fin.ext {n : Nat} {a b : Fin n} (h : ↑a = ↑b) : a = b -/
#guard_msgs in
#check Fin.ext
```

Read it as: from `h`, a proof that the numbers inside `a` and `b` are equal, `Fin.ext` gives `a = b`.
:::

### A function whose result type mentions an argument

Here is `residue` from the lab, and the type Lean gives it (`demos/ResidueInType.lean`):

```lean
/-- info: residue : (d : { d // 0 < d }) → Nat → Fin d.val -/
#guard_msgs in
#check @residue
```

Compare a plain function on numbers:

```lean
/-- Beside the type: a plain function on numbers. Its bound is a separate theorem. -/
def plainResidue (d n : Nat) : Nat := n % d

/-- info: plainResidue : Nat → Nat → Nat -/
#guard_msgs in
#check @plainResidue
```

In `Nat → Nat → Nat` the result type is fixed: whatever numbers you pass, you get a `Nat`. In the type of `residue`, the first argument has a name, `d`, and the result type, `Fin d.val`, mentions it:

| The divisor `d` (its number) | The type of `residue d` | What `residue d 17` is |
|---|---|---|
| 5 | `Nat → Fin 5` | a number below 5, with its proof |
| 12 | `Nat → Fin 12` | a number below 12, with its proof |
| 0 | none: no divisor with number 0 can be built | nothing |

Read `(d : { d // 0 < d }) → Nat → Fin d.val` as "for each `d`, a function from `Nat` to `Fin d.val`". A function type whose result type depends on the value of an argument is a **dependent function type**. You have met one: in {{lesson 06-01}} a proof of `∀ n, P n` is a function whose result, a proof of `P n`, has a type that mentions `n`. `residue` is the same kind of function, returning data. {{lesson 40-01}} puts a length in the type of a list.

:::two-handed math name="the residue map"
On paper, reduction modulo d is one map ℕ → {0, …, d − 1} for each positive d. In Lean it is one function whose result type follows `d` (`examples/ResidueMap.lean`):

```lean
/-- The divisor 5, built as a pair: the number 5 and a proof that it is positive. -/
def five : {d : Nat // 0 < d} := ⟨5, by decide⟩

#eval residue five 17 -- @at r17
```

The residue of 17 modulo 5 is {{fact 40-dependent-types/examples/ResidueMap#r17 eval}}. The bound comes from {{name Nat.mod_lt}}, which needs the divisor's positivity, and `d.2` supplies it: the divisor's proof pays for the residue's. As a mathematical object, `residue` is an element of the product ∏_d (ℕ → Fin d), over the positive d: one map for each divisor, each with its own codomain.
:::

:::two-handed code name="the clock face"
A clock face with twelve marks, numbered 0 to 11, is `Fin 12`. Every function from hours to hours must land on the face, and the type says so (`examples/ClockFace.lean`):

```lean
/-- The hour across the face from `h`: six marks further on, wrapping past 11 back to 0. -/
def opposite (h : Fin 12) : Fin 12 :=
  ⟨(h.val + 6) % 12, Nat.mod_lt _ (by decide)⟩
```

Across from 3 is {{fact 40-dependent-types/examples/ClockFace#three eval}}, and across from 9 is {{fact 40-dependent-types/examples/ClockFace#nine eval}}. The proof part is `Nat.mod_lt` again, with `by decide` proving that 12 is positive. Without `% 12` it would have to prove that `h.val + 6` is below 12, false from hour 6 on: the type forces the wrap. Across and back again is the same mark:

```lean
/-- Across the face and back again: the same mark. Where does the fact that `h` is below 12 come
from? -/
theorem opposite_opposite (h : Fin 12) : (opposite (opposite h)).val = h.val := by
  show ((h.val + 6) % 12 + 6) % 12 = h.val -- @at c1
  omega -- @at c2
```

`omega` handles `% 12`, a remainder by a constant. The statement is false for the number 12, so `omega` uses the bound `h.val < 12` that `h` carries, unprompted.
:::

### Inside the type or beside it

The bound on a remainder can live in two places. In `residue` it lives *inside* the result type, proved once, in the definition. With `plainResidue` it lives *beside* the function, as a theorem:

```lean
/-- The bound of `plainResidue`, proved once, beside it. -/
theorem plainResidue_lt (d n : Nat) (hd : 0 < d) : plainResidue d n < d :=
  Nat.mod_lt n hd
```

Every use of the bound now needs `hd`, at every call, and nothing stops a call with 0:

```lean
/-- info: 17 -/
#guard_msgs in
#eval plainResidue 0 17
```

That is the junk value of {{lesson 12-03}}: `n % 0` is `n`, a "residue" that is not below its divisor. With `residue`, the divisor 0 cannot even be built.

:::figure I76b caption="What you're looking at: the bound of a remainder inside the type, proved once by residue's definition, or beside it, a theorem whose hypothesis every caller owes; plainResidue 0 17 is the junk case." misread="one style is always better"

| Where the bound lives | Example | Who proves it, and how often |
|---|---|---|
| inside the type | `residue d n : Fin d.1` | the definition, once; whoever builds `d` proves positivity, once |
| beside the type | `plainResidue_lt` with `hd : 0 < d` | every caller, at every use |

Neither is always better. Inside the type, values carry their facts and the junk case disappears; but every function that returns such a value must build a proof, and types that mention values make matching and rewriting harder, as this chapter shows ({{lesson 40-05}}).

:::from-code
A subtype resembles Python's `NewType` with a smart constructor, a function `make_divisor(n)` that checks `n > 0` and returns `Divisor(n)`, or a TypeScript branded type such as `number & { __brand: "Positive" }` with one function that checks and brands. Rust's `NonZeroU32` is the same idea. The analogy breaks in one place. There, the invariant is a convention that the constructor promises to keep: nothing stops other code from calling `Divisor(0)` or casting to the brand, and the check runs while the program runs. Here the proof is part of the value, Lean checks it when it checks the file, and there is no way in without one.
:::

:::paper
Let d be a positive divisor, given as a number v together with a proof that v > 0, and let n be a natural number. The residue of n is the remainder r of n on division by v. Since v > 0, division with remainder gives n = qv + r with 0 ≤ r < v. So the number inside the residue is below v, which is the divisor.
:::

:::not-proved
`residue_val_lt` says that Lean's `n % v` is below `v` when `v` is positive. It does not show that `%` computes the r of the paper argument, with n = qv + r, a separate fact about the library's `%`, and says nothing about how a compiled program stores a `Fin` value. The proofs in `examples/ResidueMap.lean` use these axioms: {{fact 40-dependent-types/examples/ResidueMap axioms}}. Those in `examples/ClockFace.lean` use {{fact 40-dependent-types/examples/ClockFace axioms}}.
:::

## IN YOUR EDITOR

Open `chapters/40-dependent-types/examples/ResidueMap.lean` and put the cursor at the end of the `obtain` line, line {{fact 40-dependent-types/examples/ResidueMap#p1 line}}. The Infoview shows:

:::state 40-dependent-types/examples/ResidueMap@p1 after

`d` is gone; in its place are `v` and `hv`, and the goal mentions the pair `⟨v, hv⟩`. Move the cursor one line up to compare. Then check this lesson's exercises from the repository root:

```sh
./prove check 40-00
```

To check the worked file on its own, run `./prove check chapters/40-dependent-types/examples/ResidueMap.lean`. You should see:

:::expected 40-dependent-types/examples/ResidueMap

## PRACTICE

In these exercises, the two fields of a subtype value are `d.1` and `d.2`, the two projections of the pair, as in {{lesson 32-01}}; Lean prints them as `d.val` and `d.property`, and your lines may use either spelling. The fields of a `Fin` value are written `i.val` and `i.isLt`.

**Warm-up** (`40-00-ex1`): five short facts about the residue map, from blank proofs.

**Core** (`40-00-ex2`, code lens): write `tick`, the hour one mark later on the clock face, and prove the locked theorems that pin it down; then write the statement "moves every hour somewhere else" yourself and prove it for `tick`.

**Core** (`40-00-ex2m`, math lens): write `addRes`, the sum of two residues modulo a positive divisor, and prove the locked theorems that pin it down; then write the statement "the order of the two residues does not matter" yourself and prove it for `addRes`.

**Read the proof state** (`40-00-st`, off the clock): a teammate took a divisor apart with `obtain` and stopped. Read what the pair held, then finish the proof.

:::exercises

## EXPLAIN IT

Open `chapters/40-dependent-types/NOTES.md` (run `./prove notes 40` first if it does not exist yet) and answer the three prompts under 40-00, about the Core exercise you did, `40-00-ex2` or `40-00-ex2m`.

Compare your answers with "40-00 check your explanation" in `chapters/40-dependent-types/HINTS.md`.

## CARDS

```card
id: 40-00-a
q: What is a value of `{d : Nat // 0 < d}` made of, and when is its proof checked?
a: A pair: a number (`.1`, printed `.val`) and a proof that it is positive (`.2`, printed `.property`). The proof is checked once, when the value is built; for 0 there is none, so no such value exists. Later uses take the proof from the value.
```

```card
id: 40-00-b
q: What does the type `(d : { d // 0 < d }) → Nat → Fin d.val` say that `Nat → Nat → Nat` does not?
a: Its result type depends on the first argument: for each positive `d`, the result is a value of `Fin d.val`, a number together with a proof that it is below `d`. The bound is part of the type; with `Nat → Nat → Nat` it needs a separate theorem and a hypothesis `0 < d` at every use.
```
