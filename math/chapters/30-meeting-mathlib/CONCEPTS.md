<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 30 · Meeting Mathlib

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the labs, the proof states and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs on paper, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned Mathlib), and where to read more.

## The chapter on one card

The chapter follows one fact through five lessons: for real numbers `a` and `b`, `2 * a * b ≤ a ^ 2 + b ^ 2`. Mathlib proves it as `two_mul_le_add_sq`. Each lesson asks one question about using a fact that someone else proved. How do you reach the library? How do you find the name? What do you do when finding fails? What does the lemma ask of your numbers? Why is a lemma that looks right refused?

| You have | The move | Lesson |
|---|---|---|
| a file that needs Mathlib | `import Mathlib`, in the `math/` package, after `lake exe cache get` once | 30-01 |
| a goal you expect Mathlib to prove | spell its conclusion in the naming convention: that is a guess | 30-02 |
| a guess | `#check` it, and compare the card after its last colon with your goal | 30-02 |
| no guess that fits | climb the ladder: `exact?`, `apply?`, `hint`, Loogle, search by words, then ask a person | 30-03 |
| a search that says no | restate the goal in the library's written form, then search again | 30-03 |
| a lemma with square brackets | Lean answers each bracket by instance search; "failed to synthesize" means your type lacks that structure | 30-04 |
| a lemma that prints like your goal and is refused | look for what the printer hides: a cast, a type, `≥`, `Set` against `Finset`, a definition | 30-05 |

![Figure I27: a Mathlib name cut into tokens, each token pointing at the symbols it spells, and the loop that uses it: guess, #check, use, and back to guessing when the card disagrees.](figures/I27-decoding-a-mathlib-name.svg)

Two rules sit under the table, and most of the chapter's errors are one of them met in a new place. First, **a name is a guess until Lean prints its card.** Names change between Mathlib versions (`demos/OldNames.lean`), and the convention leaves gaps, such as which side `left` means. Second, **Lean compares terms up to unfolding definitions, not up to theorems.** A search, `exact` and `rw` all work on the goal as written; `exact` also unfolds definitions such as `≥`, but no tactic of this chapter applies a theorem such as `Nat.cast_mul` by itself. Two expressions that are equal as numbers but written differently, or that print alike but differ in a hidden part, are different to them. The fix is always the same kind of step: make the difference visible, then remove it.

## 30-01 · Setting up the math package, and what changes

**The idea.** Mathlib is a library: a file reaches its definitions, notation and tactics only by importing it. A file with no import sees Lean core alone; a file that imports Mathlib also sees Batteries and Mathlib (figure I3001). The course keeps Mathlib in a second package, `math/`, so the core course never needs the download. `cd math && lake exe cache get` fetches Mathlib's compiled files for the course's pin once; never build Mathlib from source, and never `lake update` inside the course. `./prove my-proofs init --math` gives you a private folder on the same Mathlib, and `./prove my-proofs export --math <dir>` a standalone project whose `lean-toolchain` names Mathlib's Lean version and whose manifest records Mathlib's exact commit.

**What changes in a Mathlib file.** `ℕ`, `ℤ`, `ℚ`, `ℝ` (read "N", "Z", "Q", "R"; typed `\N`, `\Z`, `\Q`, `\R`) are spellings of `Nat`, `Int`, `Rat` and `Real`; `ℕ = Nat` holds by `rfl`. Three new tactics. `use w` gives a witness and may leave a goal to close. `by_contra h` assumes the negation of the goal as `h` and asks for `False`. `push Not` moves `¬` inward past `∀`, `∃`, `≤` and `<`, on the goal or, with `at h`, on a hypothesis; moving it past `∀` (and turning `¬ x ≤ M` into `M < x` over ℝ) are classical steps, so such proofs carry `Classical.choice` even over ℕ; moving it past `∃` needs no classical axiom (`demos/ByContraFootprint.lean` pins both). `by_contra` is SAFE in classical logic: with `h : ¬p` in hand, `False` is provable exactly when `p` was. The witness you give `use` is a CHOICE: a wrong one leaves a false goal.

**For programmers.** The pin works like a lockfile, and `lake exe cache get` like a binary cache keyed by it. A Mathlib tactic in a file without the import is a call into a package you never installed. `use` and core's `exists` do the same job from two libraries, and differ in what they do after the witness.

**For mathematicians.** `use w` is "take x = w" in a proof of existence; you still owe the check that `w` works. `by_contra` is "suppose not", and Lean records that the step is classical: the axiom list of such a proof includes `Classical.choice`.

**A worked example (not an exercise).** No real number is at least every real number. `push Not` turns `¬ ∃ M : ℝ, ∀ x : ℝ, x ≤ M` into "for every `M`, some `x` has `M < x`"; then `intro M`, `use M + 1`, and `lt_add_one M` proves `M < M + 1`:

```lean
theorem no_largest_real : ¬ ∃ M : ℝ, ∀ x : ℝ, x ≤ M := by
  push Not -- @at p1
  intro M -- @at p2
  use M + 1 -- @at p3
  exact lt_add_one M -- @at p4
```

**Real mistakes, with Lean's words.**

- A Mathlib tactic in a file without `import Mathlib`. Lean underlines the tactic's name:

```text
error: unknown tactic
```

- Expecting `use` to finish an `∃` goal. On `∃ n : ℕ, 3 < n`, `use 4` leaves the comparison of 3 and 4 open, and the proof needs one more line, such as `decide`.
- Taking a deprecation warning for a removal, or ignoring it. On this pin `push_neg` still runs, and its warning names `push Not` as the replacement; update the line while the warning still tells you how.

**Read more.** Mathlib's guide to [using Mathlib in a project](https://leanprover-community.github.io/install/project.html); [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), chapter 3 ("Logic"), for `use`, `by_contra` and pushing negations; [Namespaces and Sections](https://lean-lang.org/doc/reference/4.36.0/Namespaces-and-Sections/) and [Lake](https://lean-lang.org/doc/reference/4.36.0/Build-Tools-and-Distribution/Lake/) in the Lean language reference.

## 30-02 · Names you can guess

**The idea.** Mathlib names a lemma by its statement, following a written convention. The name describes the conclusion, a word for each symbol in the order the symbols are written: `mul_pos` is `0 < a * b`, read "a product is positive", and `lt_of_le_of_lt` begins with its conclusion, `lt`. When the conclusion alone does not pick out one lemma, the hypotheses follow, each after `_of_`, in the order the lemma takes them: `lt_of_le_of_lt` concludes `a < c` from `a ≤ b` and then `b < c`. Often they are left out: `mul_pos` takes `0 < a` and `0 < b` and names neither. Comparisons with zero have short words: `pos` for `0 < x`, `nonneg` for `0 ≤ x`. `_iff` marks the iff form beside a one-way lemma (`max_le`, `max_le_iff`), but some iffs carry no `_iff` (`sub_nonneg : 0 ≤ a - b ↔ b ≤ a`). A fact stated once for every kind of number carries no `Nat.` or `Real.` in front (`mul_comm`); facts about one type or its own definitions do (`Nat.cast_mul`, `Nat.prime_def`). A card is read in parts: the name, implicit arguments in braces, requirements in square brackets, the explicit arguments you pass, and after the last colon the conclusion (figure I3021). A lemma applied to its arguments is a proof, so it can be the argument of another: `mul_pos (mul_pos ha hb) hc`.

**Guess, then check.** The convention guides a guess; it does not guarantee one. `left` and `right` name variants without telling you the side: on this pin Mathlib's `add_le_add_left h z` proves `x + z ≤ y + z` from `h : x ≤ y`, while core's `Nat.add_le_add_left h k` proves `k + n ≤ k + m`. A name can state more than it says: `add_pos` proves `b < c + a` from `b < c` and `0 < a`. So every guess goes through `#check` (or a hover), and you compare the statement after the card's last colon with your goal as written.

**For programmers.** A Mathlib name is a function signature written as prose: `lt_of_le_of_lt` is "returns `<`, takes `≤` then `<`". As with an unfamiliar API, read the signature before you call it; the name does not fix the argument order.

**For mathematicians.** On paper you cite a result by a person's name or a short description. Mathlib's names are compressed statements, so you can rebuild a name from the statement you want; the dictionary is small.

**A worked example (not an exercise).** Goal: `0 ≤ x ^ 2` for a real `x`. The conclusion is "a square is at least zero": `sq` for the square, `nonneg` for "at least zero", so the guess is `sq_nonneg`. `#check sq_nonneg` prints a card that ends `(a : R) : 0 ≤ a ^ 2`: one explicit argument, the number. The proof is `exact sq_nonneg x` (`examples/GuessedNames.lean`).

**Real mistakes, with Lean's words.**

- Trusting the word `left`. The goal `z + x ≤ z + y` from `h : x ≤ y`, closed with `exact add_le_add_left h z`:

```text
Type mismatch
  add_le_add_left h z
has type
  x + z ≤ y + z
but is expected to have type
  z + x ≤ z + y
```

  The term proves `z` on the right. `add_le_add_right h z` puts it on the left.

- Applying an iff as if it were a function. `exact max_le_iff h` for `x ≤ 1 ∧ y ≤ 1` from `h : max x y ≤ 1`:

```lean src=math/chapters/30-meeting-mathlib/demos/IffWithoutDirection.lean
/--
error: Function expected at
  max_le_iff
but this term has type
  max ?m.18 ?m.19 ≤ ?m.20 ↔ ?m.18 ≤ ?m.20 ∧ ?m.19 ≤ ?m.20

Note: Expected a function because this term is being applied to the argument
  h
-/
#guard_msgs in
example (x y : ℝ) (h : max x y ≤ 1) : x ≤ 1 ∧ y ≤ 1 := by
  exact max_le_iff h
```

  The `?m` names stand for the parts Lean has not filled yet. An iff holds two directions; take one out with `.mp` (left to right) or `.mpr`: `max_le_iff.mp h`.

- Using a name that does not exist. The dictionary's spelling of the chapter's inequality, `two_mul_le_sq_add_sq`, is refused with "Unknown identifier" before anything else happens. That is the cheapest failure there is: guess again, or climb the search ladder of 30-03, which finds the name.

**Read more.** [Mathlib's naming conventions](https://mathlib.org/contribute/naming.html); [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), chapter 2 ("Basics"), which uses `mul_pos`, `add_pos` and the order lemmas; the [Mathlib documentation](https://leanprover-community.github.io/mathlib4_docs/), where every card is a page.

## 30-03 · The search ladder at Mathlib scale

**The idea.** The search ladder of chapter 11 works on Mathlib unchanged: hover, guess the name and `#check` it, `exact?`, `apply?` and `rw?`, Loogle, then ask a person. Two rungs are new: `hint`, which tries tactics from a list in order of priority and stops at the first that closes the goal, and search by words, which takes a question in English. Every search compares the goal **as written** with what the library states. `a * b * 2` and `2 * a * b` are equal numbers but different expressions, so a failed search often means "restate the goal", not "Mathlib lacks this". A search result also stays a search: replace `exact?` or `hint` by the line it printed, so the file names its lemma and does not search again on every check.

**For programmers.** A search that misses `a * b * 2` and finds `2 * a * b` behaves like an exact-text lookup: `grep` for one misses the other. The rewrites of this lesson are the normalisation a search index would do, done by hand, into the form the library chose.

**For mathematicians.** On paper, reordering a product before citing a lemma is not a step you write down. In Lean it is a step here, because the library states each fact in one written form, and the search compares forms. From 31-03 on, `ring` and `linarith` absorb such steps; until then, and whenever no such tactic fits, restate the goal and search again.

**A worked example (not an exercise).** The reordered inequality, `a * b * 2 ≤ a ^ 2 + b ^ 2` for real `a` and `b`. `exact?` fails on it. `rw [mul_comm]` swaps the two factors of the outermost product, giving `2 * (a * b)`: the 2 is in front, but the product is grouped around `a * b`. `rw [← mul_assoc]` regroups it as `2 * a * b`, which is `(2 * a) * b`, the left side of `two_mul_le_add_sq`. Then `exact two_mul_le_add_sq a b` closes the goal (`demos/SearchLadder.lean`, anchors `r1` to `r3`).

**Real mistakes, with Lean's words.**

- Reading a failed search as "no such lemma". On the reordered inequality, as a theorem of its own:

```text
`exact?` could not close the goal. Try `apply?` to see partial suggestions.
```

  The search finished and nothing matched the goal as written. A search that runs out of time says "timeout" and names the heartbeat limit instead.

- Handing the lemma to `exact` without restating the goal. With the squares added in the other order:

```lean src=math/chapters/30-meeting-mathlib/demos/SearchFailsAsWritten.lean
/--
error: Type mismatch
  two_mul_le_add_sq a b
has type
  2 * a * b ≤ a ^ 2 + b ^ 2
but is expected to have type
  2 * a * b ≤ b ^ 2 + a ^ 2
-/
#guard_msgs in
example (a b : ℝ) : 2 * a * b ≤ b ^ 2 + a ^ 2 := by
  exact two_mul_le_add_sq a b
```

  "has type" is what the lemma proves; "but is expected to have type" is the goal. They differ only in the order of the sum: `rw [add_comm]` first.

- Keeping `hint` in the file. It prints a report every time the file is checked, and when no tactic in its list closes the goal it closes the goal with `sorry`, so the file builds with a warning (`demos/HintFindsNothing.lean`). Keep the marked line instead.

- Trusting a name from an old post. `pow_le_pow_left` is "Unknown identifier" on this pin; the fact is `pow_le_pow_left₀` (`demos/OldNames.lean`). `#check` every name a website or an assistant gives you.

**Asking for help.** One file that imports Mathlib only, the smallest statement that fails the same way, the exact message and the versions, posted on the Lean Zulip chat (`demos/SearchFailsOnVariant.lean` has that shape).

**Read more.** [Loogle](https://loogle.lean-lang.org/), whose page explains its patterns; the community's pages on [minimal working examples](https://leanprover-community.github.io/mwe.html) and [the Zulip chat](https://leanprover-community.github.io/meet.html); [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), chapter 2 ("Basics").

## 30-04 · How Lean knows ℝ is a field

**The idea.** A Mathlib lemma is stated once, for a type `R`, and lists what it needs from `R` in square brackets. Many files declare such arguments once for a section, as in `variable {G : Type*} [Group G]`: `Type*` ("type star") is a type at a size level Lean names for you, and `[Group G]` asks for a group structure on it. `two_mul_le_add_sq` needs six things: a commutative semiring (addition and multiplication with the commutative-semiring laws; no subtraction is asked for), a linear order, and four laws that tie the order to `+` and `*`. Each square bracket is a class applied to `R`, a question about the type, and each is answered by **instance search**: Lean looks among the declared instances, in Mathlib and in your file, for a value of that type. `{R}` itself is filled by unification, from the types of `a` and `b`. Nothing is optional and nothing is assumed: if one search finds nothing, the line is refused with "failed to synthesize". An instance is a value, a package of operations and proofs of laws (`Real.instField : Field ℝ`): Mathlib proved the field laws once for its construction of ℝ, and every search finds that value.

**How the search climbs.** A goal such as `Semifield ℝ` may have no direct answer. Then Lean applies a rule that would produce it, `Field.toSemifield` (every field is a semifield), and searches for the smaller goal that rule leaves, `Field ℝ`, which `Real.instField` answers. Mathlib's algebraic structures form a hierarchy of such rules (figure I95): classes extend classes, each `extends` clause gives a function the search can apply, and other rules are declared as instances on their own. The type ℝ inherits nothing. Mathlib keeps one instance per type and class, so a second structure on the same numbers gets a new type, such as `OrderDual ℝ`. `#synth C T` prints the instance found, and `set_option trace.Meta.synthInstance true in` before it prints the search.

**For programmers.** Instance search is the compiler resolving a trait or type-class implementation from the type, as Rust or Haskell do. The difference: here an implementation carries proofs of laws, so no honest one exists for a type where a law fails.

**For mathematicians.** "Let R be a linearly ordered commutative semiring" at the top of a paper is the bracket list, split into one class per assumption. A lemma asks for exactly the structure its proof uses, which is why `two_mul_le_add_sq` applies to ℕ, which is not a ring.

**A worked example (not an exercise).** The two-squares inequality for rationals: `exact two_mul_le_add_sq p q` with `p q : ℚ`. Lean sets `R` to ℚ from the types of `p` and `q`, then finds an instance for each square bracket; the first is `Rat.commSemiring` (`demos/InstanceCards.lean`). Written out, `@two_mul_le_add_sq ℚ _ _ _ _ _ _ p q` shows the slots: the type, six `_` that search fills, the two numbers.

**Real mistakes, with Lean's words.**

- Using the lemma on bytes, `UInt8`, whose arithmetic wraps past 255:

```text
failed to synthesize instance of type class
  CommSemiring UInt8
```

  The first square bracket has no answer, although bytes obey every ring law: Mathlib declares that instance only inside a scope, so this first stop is about library layout, not truth. With the scope open, the search stops at the order, and that is the mathematical reason the lemma cannot apply: wrapping breaks three of the order laws, so no honest instance can exist, and at `a = 1`, `b = 200` the inequality itself is false on bytes (`demos/BytesWrap.lean`, `demos/InstanceCards.lean`). Do not declare the missing instances; prove a different statement.

- Using an additive-group lemma on natural numbers. `sub_nonneg.mpr h` for `0 ≤ a - b` over ℕ:

```text
failed to synthesize instance of type class
  AddGroup ℕ
```

  ℕ has no negatives, and `a - b` stops at `0`, so `sub_nonneg`'s iff is false there. Natural numbers have their own lemmas, under `Nat.`.

- Reading `two_mul_le_add_sq 3 4` as a statement about reals. With bare numerals nothing fixes `R`, so the numerals take their default type, ℕ; `(R := ℝ)` fixes it, and both forms print the same text (`demos/RealInstances.lean`, then lesson 30-05).

**Read more.** [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), the chapter "Hierarchies"; the Lean reference manual on [type classes](https://lean-lang.org/doc/reference/4.36.0/Type-Classes/); the [Mathlib documentation](https://leanprover-community.github.io/mathlib4_docs/), where each class and instance has a page.

## 30-05 · Hidden differences

**The idea.** What Lean prints is a short rendering of a term, and the printer leaves parts out: where a cast sits, which type the numbers have (ℕ, whose subtraction stops at zero, or ℤ), which kind of set a membership is about, the body of a definition. `exact` and `rw` work on the whole term. Lean accepts two terms as the same when unfolding definitions makes them identical: `a ≥ b` unfolds to `b ≤ a`, but `↑(m * n)` and `↑m * ↑n` do not unfold to each other, so their equality is a theorem, `Nat.cast_mul`. Lean compares up to unfolding definitions, not up to theorems. So a lemma can print almost like your goal and still be refused. When that happens, ask what the printer is hiding, and print it: the type-mismatch message itself, a hover, `#check`, `set_option pp.all true in`, `#print`.

**Five hidden differences.** A **cast** (`↑`, read "cast") in another place: `↑(2 * m * n)` casts a product computed in ℕ, `2 * ↑m * ↑n` multiplies casts in ℝ; they are equal by `Nat.cast_mul`, not the same term. A **different type**: `0 ≤ a - b` on ℕ and on ℤ print alike, but under `pp.all` the subtraction is `instSubNat` or `Int.instSub`, two different functions. **`≥` for `≤`**: `a - b ≥ 0` unfolds to `0 ≤ a - b`, so `exact` accepts either, but `rw [sub_nonneg]` looks for the written pattern and fails; rewrite with `ge_iff_le` first. **`Set` for `Finset`**: `Set.Iio 5` is a test and `Finset.range 5` a list of members that Lean can compute with; they have the same members and different types, so `Finset.mem_range` refuses a hypothesis about the first. **A more general definition**: Mathlib's `Nat.Prime p` is `Irreducible p`, a monoid notion; `Nat.prime_iff` relates it to the ring-theoretic `Prime p`, and the bridge lemma `Nat.prime_def` gives the textbook definition.

**For programmers.** A cast is an implicit conversion. In a program `(double)(a * b)` and `(double)a * (double)b` can differ, because `a * b` may overflow first; from ℕ to ℝ they are equal, but only by a theorem you apply. `pp.all` prints every hidden argument.

**For mathematicians.** On paper ℕ sits inside ℝ and the inclusion map is never written. Lean writes it every time, as `↑`, and reasoning across it uses the facts that the inclusion respects `+`, `*` and `≤` (`Nat.cast_add`, `Nat.cast_mul`, `Nat.cast_le`).

**A worked example (not an exercise).** The goal `↑(2 * m * n) ≤ ↑m ^ 2 + ↑n ^ 2`, for natural `m` and `n`: on the left one cast around a product computed in ℕ, on the right casts on each variable. One line moves the cast inward, one applies the lemma (`examples/CastFixed.lean`):

```lean
theorem two_mul_le_cast_fixed (m n : ℕ) :
    ((2 * m * n : ℕ) : ℝ) ≤ (m : ℝ) ^ 2 + (n : ℝ) ^ 2 := by
  simp only [Nat.cast_mul, Nat.cast_ofNat] -- @at c1
  exact two_mul_le_add_sq (m : ℝ) n -- @at c2
```

After the first line the goal reads `2 * ↑m * ↑n ≤ ↑m ^ 2 + ↑n ^ 2`, the lemma's own shape for the real numbers `↑m` and `↑n`. `simp?` finds such a list; keep the `simp only` line it prints.

**Real mistakes, with Lean's words.**

- Applying the lemma before moving the cast. `exact two_mul_le_add_sq (m : ℝ) n` against the goal above:

```text
Type mismatch
  two_mul_le_add_sq ↑m ↑n
has type
  2 * ↑m * ↑n ≤ ↑m ^ 2 + ↑n ^ 2
but is expected to have type
  ↑(2 * m * n) ≤ ↑m ^ 2 + ↑n ^ 2
```

  One arrow around the product in the goal, one on each factor in the term.

- Using `sub_nonneg` on natural numbers. Lean cannot find `AddGroup ℕ`, and a second error follows from the first: the lemma's `0` and `-` are built from the instance that was never found, so its statement cannot match the goal. Read the first error first. On ℕ, `0 ≤ a - b` holds for every `a` and `b`, since subtraction stops at zero; the statement you meant is about integers, or uses ℕ's own subtraction lemmas, under `Nat.`.

- `rw [sub_nonneg]` on a goal written `a - b ≥ 0`: "Did not find an occurrence of the pattern". Rewrite with `ge_iff_le` first, or state goals with `≤`.

**Read more.** [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), chapter 2 ("Basics"), which states its inequalities with `≤` and `<`; the coercions chapter of the [Lean language reference](https://lean-lang.org/doc/reference/4.36.0/); the [Mathlib documentation](https://leanprover-community.github.io/mathlib4_docs/) for `Nat.cast_mul`, `Nat.cast_sub` and `Nat.prime_def`.
