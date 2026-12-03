<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 33 · Number theory

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the step-by-step proof states and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

The chapter opened on 30031, the product of the first six primes plus one. It is 59 · 509, so "multiply primes and add one, and you get a prime" is false, and Lean accepted that false statement as a definition, without proving or refuting it. Lean checks proofs, not intentions: the first job is always to say what you mean. The rest of the chapter is a small toolbox for statements about whole numbers, and the question it keeps asking is which tool reaches which goal.

| The goal looks like | What reaches it | Lesson |
|---|---|---|
| `59 ∣ 30031`: numerals only | `decide` or `norm_num` | 33-01 |
| `¬ Nat.Prime 30031`, `Nat.Prime 509` | `norm_num` (`decide` can hit the recursion limit) | 33-01, review |
| `6 ∣ n → 3 ∣ n`: numeral divisors, variables elsewhere | `omega` | 33-01 |
| `a ∣ b → a ∣ 2 * b`: a variable divisor | `obtain ⟨c, hc⟩`, then a witness | 33-01 |
| `euclid 252 198 = 18`: a function defined with a measure | `norm_num [euclid]` (its equation); `#guard` to test | 33-02 |
| `∀ x : ZMod 4, …`: a finite type | `decide` | 33-04 |
| `∀ n : ℕ, n ^ 2 % 10 ≠ 7`: every natural number | bound the remainder, `Nat.pow_mod`, `interval_cases`, `omega` | 33-04 |
| `a ^ (p - 1) = 1` in `ZMod p` | `ZMod.pow_card_sub_one_eq_one`, with a `Fact (Nat.Prime p)` instance | 33-05 |
| "is this even true?" | `plausible`, `#guard` on many inputs: tests, never proofs | 33-01, 33-04 |

## 33-01 · Divisibility is an existential

**The idea.** `a ∣ b` (read "a divides b", typed `\mid`) is a statement, not a number. On ℕ, Lean defines it as `∃ c, b = a * c`: some `c` makes `b` equal to `a` times `c`. A proof of it is a pair, a witness and a proof of its equation, and a hypothesis `h : a ∣ b` is used by taking it apart with `obtain ⟨c, hc⟩ := h`. `/` is a different kind of thing: a function that returns a number for every input and rounds down. `30031 / 60` rounds down and drops the remainder (`demos/FloorDivision.lean` evaluates both), and `n / d * d = n` holds only when `d ∣ n`. Zero follows the definition: `0 ∣ 0` and `5 ∣ 0` hold (witness 0), `0 ∣ 5` does not.

![Figure I138: 59 ∣ 30031 as a statement whose proof is a witness with its equation, and 30031 / 60 as a computation that rounds down.](figures/I138-divisibility-as-an-existential.svg)

**Which tool.** On closed statements about numerals, `decide` and `norm_num` both settle divisibility; `norm_num` also settles primality of numbers where `decide` runs out of recursion depth. `omega` proves divisibility facts whose divisors are numerals, with variables elsewhere. A variable divisor is outside every one of the three: unfold to the `∃` and give the witness. Before proving, `plausible` looks for a counterexample on random inputs. When it finds none, it closes the goal with `sorry`; it is a test, never a proof.

**For programmers.** A divisibility test `n % d == 0` answers yes or no and forgets why. A proof of `d ∣ n` keeps the why: the quotient. The lesson's witness function, `quotientIfDivides`, returns that quotient inside an `Option`, and two theorems tie its `some` answers to `∣`. The remainder test and the `∃` meet only through a theorem (`Nat.dvd_of_mod_eq_zero`, `Nat.mod_eq_zero_of_dvd`), not through the definition.

**For mathematicians.** Nothing new in the definition: "a divides b" has always meant "b is a multiple of a". What is new is that the witness is an object you must name. The step "so 3 divides 6c" becomes `⟨2 * c, by rw [hc]; ring⟩`. Lean's ℕ also keeps total division, with `n / 0 = 0`, a junk value that no theorem about `∣` uses.

**A worked example (not an exercise).** If `a ∣ b` and `a ∣ c`, then `a ∣ b + c`. Take both apart: `b = a * k` and `c = a * m`. Then `b + c = a * (k + m)`, so the witness is `k + m`. In Lean: `obtain ⟨k, hk⟩ := hb`, `obtain ⟨m, hm⟩ := hc`, then `exact ⟨k + m, by rw [hk, hm]; ring⟩`.

**Real mistakes, with Lean's words.**

- Asking `omega` for a variable divisor. It turns the goal into a remainder by a variable and gives up:

```text
omega could not prove the goal:
a possible counterexample may satisfy the constraints
  b ≥ 1
where
 b := ↑(2 * n) % ↑a
```

- Giving `use` the witness you already had. For `a ∣ b + a` with `hc : b = a * c`, `use c` leaves `b + a = a * c`, which holds only when `a = 0`. The witness that works is `c + 1`.
- Taking `plausible`'s silence as a proof. Lean records it:

```text
declaration uses `sorry`
```

**Read more.** [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), the chapter on elementary number theory; [Theorem Proving in Lean 4, "Tactics"](https://lean-lang.org/theorem_proving_in_lean4/), for `obtain` and anonymous constructors; ["Natural Numbers" in the Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Natural-Numbers/), for `/` and `%` on ℕ; [the `plausible` repository](https://github.com/leanprover-community/plausible).

## 33-02 · gcd and Bézout

**The idea.** The gcd of `a` and `b` is the common divisor that every common divisor divides; when `a` and `b` are not both 0, it is the largest one. Euclid's algorithm replaces the pair `(a, b)` by `(b, a % b)` until the second number is 0; the first number is then the gcd. The gcd never changes: with `a = q * b + r`, the pairs `(a, b)` and `(b, r)` have the same common divisors. And the loop stops: the second number shrinks at every step, and a natural number cannot shrink forever.

![Figure I104, first frame: the 252 by 198 rectangle that Euclid's algorithm cuts into squares.](figures/I104-1-the-whole-rectangle.svg)

**Why Lean asks.** Every Lean function must return a value for every input. A looping definition such as `f n = f n + 1` states an equation no number satisfies, and accepting it would prove `0 = 1`. So Lean accepts recursion only when it sees why the calls end: each call on a piece of an input (*structural* recursion, which `a % b` is not), or a measure it can find. Here it finds none. `termination_by b` names the measure, and `decreasing_by exact Nat.mod_lt a (by omega)` proves the one fact Lean then asks for, `a % b < b` when `b ≠ 0`.

**Accepted is not unfolded.** Lean marks a definition built with a measure as irreducible, so `decide` and `rfl` at their default setting stop at it, while the program runner, `#eval` and `#guard`, runs it as compiled code. In place of unfolding, Lean gives the definition's equation, `euclid.eq_1`, and `norm_num [euclid]` rewrites with it once per call.

**Bézout's identity, two halves.** Every common divisor of `a` and `b` divides every sum `a * x + b * y`: the lesson's worked proof, in ℕ, where `set d := Nat.gcd a b with hd` names the gcd everywhere and records `hd`. The other half says that the gcd is itself such a sum, and it needs a negative coefficient: Mathlib's `Nat.gcd_eq_gcd_ab` lives in ℤ. Two numbers are *coprime* when their gcd is 1, and `Nat.Coprime m n` is by definition `Nat.gcd m n = 1`.

**For programmers.** `termination_by` is a loop variant, Dafny's `decreases` clause. The extended loop keeps the quotients and returns the Bézout coefficients, which give the private key of 33-05.

**For mathematicians.** Lean's demand is the well-foundedness of `<` on ℕ, made explicit for each definition. Bézout holds in every principal ideal domain.

**A worked example (not an exercise).** The gcd of 91 and 35: 91 = 2 · 35 + 21, 35 = 1 · 21 + 14, 21 = 1 · 14 + 7, 14 = 2 · 7 + 0, so it is 7. Substitute back: 7 = 21 − 14 = 21 − (35 − 21) = 2 · 21 − 35 = 2 · (91 − 2 · 35) − 35 = 2 · 91 − 5 · 35. The coefficient −5 is why the identity is stated in ℤ.

**Real mistakes, with Lean's words.**

- Writing the algorithm in one line. Lean refuses the definition and asks for the measure:

```text
error: fail to show termination for
  EuclidNeedsMeasure.euclid
with errors
failed to infer structural recursion:
```

- Proving a computed value with `decide`, after `#eval` printed it (`demos/EuclidComputes.lean`):

```lean
/--
error: Tactic `decide` failed to reduce
  @decide (euclid 252 198 = 18) (instDecidableEqNat (euclid 252 198) 18)
to `true` or `false`.

After unfolding the instances `instDecidableEqNat` and `Nat.decEq`, reduction got stuck at
  (euclid 252 198).beq 18
-/
#guard_msgs in
example : euclid 252 198 = 18 := by
  decide
```

- Reading the trace and the `#guard` test as a proof for every input. They cover the inputs they ran.

**Read more.** Euclid, *Elements*, Book VII, Proposition 2 ([D. E. Joyce's edition](https://mathcs.clarku.edu/~djoyce/elements/bookVII/propVII2.html)); ["Recursive Definitions" in the Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Definitions/Recursive-Definitions/#well-founded-recursion), on well-founded recursion and why it does not unfold; [Mathlib's `Nat.gcdA` and `Nat.gcd_eq_gcd_ab`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Data/Int/GCD.html).

## 33-03 · Euclid's theorem in your own words

**The idea.** "There are infinitely many primes" can be written several ways, and only some of them say it. `∀ n, ∃ p, n < p ∧ Nat.Prime p` does: past every number there is a prime, and the prime may depend on `n`. Swap the quantifiers, `∃ p, ∀ n, …`, and you ask for one prime above every number, itself included; that is false. `∀ n, ∃ p, Nat.Prime p ∧ p ∣ n + 2` is true and weaker: it gives a prime for every `n`, but never one above `n`. And the careless reading, "the product of the primes plus one is prime", is false: 30031. Euclid's own claim (IX.20) is the list form: any finite collection of primes leaves a prime out.

**The construction.** Multiply the listed primes, add one, and take `Nat.minFac` of the result, its smallest factor above one. `Nat.minFac_prime` says that factor is prime when the input is not 1. A listed prime divides the product; if it also divided the product plus one, it would divide their difference, 1 (`Nat.dvd_add_right`, `Nat.dvd_one`), and 1 is not prime. So the new prime is off the list. It need not be larger than the listed primes: from `[3, 5]` the construction gives 2. A 0 in the list would make the product 0 and the result `Nat.minFac 1`, which is 1; requiring every entry to be prime rules that out.

![Figure I139: two lists of primes, multiplied, plus one, then the smallest factor above one; each factor is a prime missing from its list.](figures/I139-euclids-construction-and-its-smallest-prime-factor.svg)

**Forbid by absence.** Mathlib already proves the theorem (`Nat.exists_infinite_primes`, `Nat.infinite_setOfPred_prime`). The exercises import only modules where it does not exist, and the grader checks that its names are absent. A list of forbidden names would leak: Mathlib keeps old names working as deprecated aliases.

**For programmers.** `newPrime ps := Nat.minFac (ps.prod + 1)` is a generator with a precondition: the input `[0, 5]` breaks its promise. Absence works like building against a restricted library: what is not linked cannot be called, under any name.

**For mathematicians.** The proof is finitary: it never mentions an infinite set, only an arbitrary finite one and a prime outside it.

**A worked example (not an exercise).** The list `[2, 7]`: the product is 14, plus one is 15, and the smallest factor of 15 above one is 3. Neither 2 nor 7 divides 15, so 3 is a prime missing from the list, larger than 2 and smaller than 7.

**Real mistakes, with Lean's words.**

- Asking for the library theorem under the exercise's imports. The name is not in the environment; Mathlib still has it:

```text
error: Unknown constant `Nat.exists_infinite_primes`
```

- Getting the quantifier order wrong. `demos/QuantifierOrderPrimes.lean` refutes the swapped statement: take its `p`, apply it at `n = p`, and `omega` sees `p < p`.
- Offering a prime factor of `m` itself as the prime that does not divide `m` (33-03-st). It divides `m`, so the goal `refine` leaves is false. The number one above `m` is the one to factor.

**Read more.** Euclid, *Elements*, Book IX, Proposition 20 ([D. E. Joyce's edition](https://mathcs.clarku.edu/~djoyce/elements/bookIX/propIX20.html)); [Mathlib's `Nat.minFac`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Data/Nat/Prime/Defs.html); the Euclid–Mullin sequence, [OEIS A000945](https://oeis.org/A000945); Hardy and Wright, *An Introduction to the Theory of Numbers*, chapter 2.

## 33-04 · Modular arithmetic

**The idea.** "Mod" has two meanings, and Lean keeps them apart. `a % n` is a function: it returns the remainder of `a` on division by `n`, a number, and leaves `a` alone; `7 % 4` is 3, and 7 is still not 3. `ZMod n` is a type, read "the integers modulo n": for `n ≠ 0` it has `n` elements, and its arithmetic wraps round, so in `ZMod 4` the numerals 7 and 3 name the same element and `(-1 : ZMod 4)` is 3. By definition `ZMod 4` is `Fin 4`, the numbers below 4, and `ZMod 0` is ℤ itself. One theorem links the two meanings: `ZMod.natCast_eq_natCast_iff'` says that `a` and `b` are equal in `ZMod c` exactly when `a % c = b % c`.

![Figure I105: ZMod 4 as a clock whose elements are each named by many numerals, and % as an arrow from a number to its remainder; a cast lemma links the two.](figures/I105-the-modular-clock.svg)

**Infinitely many cases, finitely many classes.** A claim about every natural number has infinitely many cases, and `decide` refuses it. But the remainder of `n ^ k` on division by `m` depends only on the remainder of `n` (`Nat.pow_mod`), which has `m` values. Split ℕ by remainder: bound it with `Nat.mod_lt`, record `Nat.pow_mod`, then `interval_cases` makes one goal per value and `omega` closes each. Or prove the claim in `ZMod m`, where `decide` tries every element, and carry it back with the cast lemma. `interval_cases` needs an upper bound on the expression it splits; on ℕ the lower bound 0 is free. The mathematician's "mod" is `a ≡ b [MOD n]`, `Nat.ModEq`, which unfolds to `a % n = b % n` and survives adding, multiplying and raising to a power on both sides (`Nat.ModEq.add`, `.mul`, `.pow`); over ℤ it is `a ≡ b [ZMOD n]`. For a divisibility in ℤ, `ZMod.intCast_zmod_eq_zero_iff_dvd` turns `(m : ℤ) ∣ e` into "the cast of `e` into `ZMod m` is 0", which a residue fact proved by `decide` settles (`examples/CubeResidues.lean`).

**For programmers.** `ZMod 256` behaves like an unsigned byte whose arithmetic wraps on overflow, except that here the wrapping is the specification, not an accident.

**For mathematicians.** `ZMod n` is isomorphic as a ring to ℤ/nℤ (`Int.quotientSpanNatEquivZMod`), and `ring` works inside it. A `decide` proof over `ZMod n` is an exhaustive check of the residues, which the kernel checks case by case.

**A worked example (not an exercise).** No cube leaves remainder 3 on division by 7. The cubes of 0 to 6 leave 0, 1, 1, 6, 1, 6, 6. In Lean, the last digit's three lines with 7 and the exponent 3 in place of 10 and 2:

```lean
theorem cube_mod_seven_ne_three (n : ℕ) : n ^ 3 % 7 ≠ 3 := by
  have h : n % 7 < 7 := Nat.mod_lt n (by norm_num)
  have hp := Nat.pow_mod n 3 7
  interval_cases hr : n % 7 <;> omega
```

**Real mistakes, with Lean's words.**

- Asking `decide` for a claim over all of ℕ. No procedure tries infinitely many numbers:

```text
error: failed to synthesize
  Decidable (∀ (n : ℕ), n ^ 2 % 4 = 0 ∨ n ^ 2 % 4 = 1)
```

- Asking `interval_cases` to split a number nothing bounds (`demos/IntervalCasesBounds.lean`):

```lean
/-- error: interval_cases failed: could not find upper bound on n -/
#guard_msgs in
theorem mod_four_cases (n : ℕ) : n % 4 = 0 ∨ n % 4 = 1 ∨ n % 4 = 2 ∨ n % 4 = 3 := by
  interval_cases n
```

- Reading `(7 : ZMod 4) = 3` as a fact about `%`. It is an equation between elements; it says nothing about remainders until a proof uses the cast lemma.
- Checking to 1000 and claiming every `n` (33-ai2). `decide` on `∀ n < 1000, …` stops at the maximum recursion depth, and even below 100 it covers only `n < 100`.

**Read more.** Carl Friedrich Gauss, *Disquisitiones Arithmeticae* (1801), Section I, where congruences and their notation begin; [Mathlib's `ZMod`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Data/ZMod/Defs.html); ["Finite Natural Numbers" in the Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Finite-Natural-Numbers/), for `Fin`; Hardy and Wright, *An Introduction to the Theory of Numbers*, chapter 5.

## 33-05 · Fermat's little theorem and a toy RSA

**The idea.** Fermat's little theorem: if `p` is prime, every nonzero `a` in `ZMod p` has `a ^ (p - 1) = 1`. Mathlib calls it `ZMod.pow_card_sub_one_eq_one`, and states a second form, `ZMod.pow_card`, with `x ^ p = x` for every `x`. The prime matters: in `ZMod 4`, `2 ^ 3` is 0. Both lemmas take an instance argument `[Fact (Nat.Prime p)]`, read "an instance saying p is prime". A `Fact P` holds one proof of `P`, and Lean finds it by instance search, never by searching for theorems. For a particular prime you supply it: `have : Fact (Nat.Prime 59) := ⟨by norm_num⟩`.

**Why the prime matters.** By Euclid's lemma (`Nat.Prime.dvd_mul`), on a prime clock multiplying by a nonzero `a` can be cancelled, so it reshuffles the nonzero positions; their product then equals `a ^ (p - 1)` times itself, and `a ^ (p - 1)` is 1. On the clock of 4, multiplying by 2 sends 1 and 3 both to 2: no reshuffle.

![Figure I105b: on the clock of 7 the powers of 3 visit every nonzero position and reach 1 at the sixth power; on the clock of 4 the powers of 2 fall to 0.](figures/I105b-powers-on-a-prime-clock.svg)

**Fermat's exponent.** For a prime `p`, `m ^ (k * (p - 1) + 1) = m` for every `m`, 0 included: split on `m = 0`; the zero case needs no Fermat, and the other is `k` laps that each multiply by 1. It is the identity behind RSA. The toy key has `n = 30031 = 59 · 509`, `e = 5` and `d = 5893`, where 5 · 5893 is 1 plus 508 · 58: Fermat's exponent modulo 59 with `k = 508`, and modulo 509 with `k = 58`. Since 59 and 509 share no factor, the Chinese remainder theorem (`Nat.modEq_and_modEq_iff_modEq_mul`) joins the two clocks, so every message comes back, those sharing a factor with `n` included. The key protects nothing: `Nat.minFac 30031` finds 59 at once.

![Figure I3301: the message 177 on the clock of 59, where it is 0, and on the clock of 509; the power e · d returns it on each.](figures/I3301-the-toy-key-on-two-clocks.svg)

**For programmers.** The `#guard` tested the messages below 2000; the Stretch proves every natural number, modulo 30031. Neither says anything about security or padding. An instance argument is dependency injection that Lean resolves when it checks the call.

**For mathematicians.** Fermat's little theorem is Lagrange's theorem for the group of nonzero residues (lesson 36-04), and Euler's theorem, `ZMod.pow_totient`, extends it to units modulo any `n`.

**A worked example (not an exercise).** 3^13 modulo 7, without the power: 13 = 2 · 6 + 1, so it is Fermat's exponent with `p = 7` and `k = 2`, and the answer is 3.

**Real mistakes, with Lean's words.**

- Applying the lemma to 59 with no instance in scope. Lean does not claim that 59 is composite; it found no instance:

```text
failed to synthesize instance of type class
  Fact (Nat.Prime 59)
```

- Using Fermat's lemma before the case split. `rw [… , ZMod.pow_card_sub_one_eq_one ?_]` leaves the goal `m ≠ 0`, which is false at `m = 0` (33-05-st).
- Taking a passing test for a proof: the `#guard` above.

**Read more.** [Mathlib's `ZMod` and finite fields](https://leanprover-community.github.io/mathlib4_docs/Mathlib/FieldTheory/Finite/Basic.html); Rivest, Shamir and Adleman, "A method for obtaining digital signatures and public-key cryptosystems", *Communications of the ACM* 21(2), 1978; Hardy and Wright, *An Introduction to the Theory of Numbers*, chapter 6; ["Type Classes" in the Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Type-Classes/), for instance arguments; [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), the chapter on number theory.
