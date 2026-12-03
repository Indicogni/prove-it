---
id: 33-03
title: Euclid's theorem in your own words
minutes: 38
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [Nat.minFac_prime, Nat.minFac_dvd, Nat.minFac_le, Nat.Prime.ne_one, List.prod, List.dvd_prod, List.prod_ne_zero, Nat.not_prime_zero]
requires: []
lens: both
lab: proof-theater
lab_model: 33-number-theory/examples/PrimeNotDividing
figures: [I139]
recall: [06-05-a, 33-02-a, 12-02-a]
skills: [intent, search]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. The first is about the order of `∀` and `∃` ({{lesson 06-05}}): today one of the candidate statements gets that order wrong, and it is false. The second is the move this lesson's proof ends on: a number that divides two neighbours divides their difference, 1; {{lesson 33-02}}'s Core is one place it appears. The third is about witnesses ({{lesson 12-02}}): every exercise of this lesson ends with a supplied theorem that applies yours to concrete numbers, so you can see its hypotheses hold.

## COMMIT

The chapter opened on 30031: multiply the first six primes, add one, and the result is not prime. This lesson proves what Euclid did claim. First, say it in Lean.

```commit
id: a
kind: choice
prompt: Which Lean statement says "there are infinitely many primes"? `Nat.Prime p` is read "p is prime", and `ps.prod` is the product of the numbers in the list `ps`.
choice: y | `∃ p, ∀ n, n < p ∧ Nat.Prime p` | misc=M18
choice: z | `∀ ps : List ℕ, (∀ p ∈ ps, Nat.Prime p) → Nat.Prime (ps.prod + 1)` | misc=euclid-number-prime
choice: w | `∀ n, ∃ p, Nat.Prime p ∧ p ∣ n + 2` | misc=true-but-weaker
choice: x | `∀ n, ∃ p, n < p ∧ Nat.Prime p` | correct
feedback: x | Right. For every number `n` there is a prime above it, so no number is past all the primes. The witness `p` may depend on `n`, because `n` comes first. This is the statement of the chapter's gate; this lesson proves a different form of it, and leaves that one to you.
feedback: y | The `∃` comes first, so one `p` must work for every `n` at once, `n = p` included, and `p < p` fails. That is the order swap of {{lesson 06-05}}: in `∀ n, ∃ p` the prime may depend on `n`; in `∃ p, ∀ n` it may not. The reveal shows the refutation.
feedback: z | This is the careless reading from the chapter's hook. The first six primes give 30031, which is 59 · 509 and not prime, so the statement is false. Euclid never said that the product plus one is prime.
feedback: w | It is true, and it does not say what you meant. Every number from 2 up has a prime factor, so it holds for every `n`, but the prime can be small: at `n = 2` the number is 4, and its only prime factor, 2, is not above `n`. Nothing in the statement puts a prime above `n`, so it does not say that the primes go on.
```

```commit
id: b
kind: number
prompt: `newPrime ps` multiplies the numbers of the list `ps`, adds one, and returns `Nat.minFac` of the result: its smallest factor above one. What is `newPrime [3, 5]`?
answer: {{fact 33-number-theory/demos/NewPrimeEvals#threeFive eval}}
band: exact | Right: 3 · 5 + 1 = 16, and the smallest factor of 16 above one is 2. It is a prime missing from the list, and it is smaller than both listed primes.
band: =16 | 16 is the product plus one, and it is not prime: 16 = 2 · 8. The function returns the smallest factor of 16 above one, not 16 itself. | misc=euclid-number-prime
band: =7 | 7 is the next prime above the list, a natural guess if the construction always climbs. It does not climb: the answer is a factor of 16, and 7 does not divide 16. | misc=new-prime-is-larger
band: =3 | 3 is in the list. You factored the product 15 before adding one; adding one is what pushes every listed prime out, since no listed prime divides 16. | misc=euclid-number-prime
band: =5 | 5 is in the list. You factored the product 15 before adding one; adding one is what pushes every listed prime out, since no listed prime divides 16. | misc=euclid-number-prime
band: =8 | 8 is 16 divided by its smallest factor, the other half of 16 = 2 · 8. The function returns the smallest factor itself, not the larger half. | misc=new-prime-is-larger
band: =15 | 15 is the product before adding one. The function adds one, then takes the smallest factor of the result. | misc=euclid-number-prime
band: low | The answer is a factor of 16 above one, so it is at least 2. | misc=new-prime-is-larger
band: high | The answer is a factor of 16 above one, and the smallest such factor is far below your guess. The construction does not search upwards for a larger prime. | misc=new-prime-is-larger
band: other | If you said 1, the function never returns 1 here: 16 is not 1, so its smallest factor above one is a prime. If you said 4, 4 divides 16, but a smaller factor above one does too. | misc=minfac-always-prime
```

## LAB

Settle commit b first. Open `math/chapters/33-number-theory/demos/NewPrimeEvals.lean` in your editor and put the cursor on the line `#eval newPrime [3, 5]`: the Infoview prints the value. Compare it with your guess, then read the three lines around it, which run `newPrime` on other lists. From the shell:

```sh
./prove check math/chapters/33-number-theory/demos/NewPrimeEvals.lean
```

:::expected 33-number-theory/demos/NewPrimeEvals

Commit a is settled in REASON, which sets the four statements side by side. Then step through the lesson's worked proof:

:::lab proof-theater model=33-number-theory/examples/PrimeNotDividing caption="What you're looking at: the prime that divides nothing given, one step at a time, with SAFE and CHOICE badges and the goal Lean prints after each step. Step with Next and Previous, or the arrow keys."
Before each step, predict the goal after it. Which step is the CHOICE? The `have` line before it already names the number the proof will use. Why is that line still SAFE?
:::

:::reveal a
`∀ n, ∃ p, n < p ∧ Nat.Prime p`. Past every number there is a prime. Swap the quantifiers and the claim becomes one prime above every number, itself included. `demos/QuantifierOrderPrimes.lean` refutes it in four lines: take the `p`, apply its promise at `n = p`, and `omega` sees `p < p`.

```lean
/-- No single prime is larger than every natural number. -/
theorem no_prime_beats_every_n : ¬ ∃ p, ∀ n, n < p ∧ Nat.Prime p := by
  intro h
  obtain ⟨p, hp⟩ := h
  have hlt : p < p := (hp p).1
  omega
```

REASON sets the four statements side by side, with Mathlib's own.
:::

:::misconception M18 src=math/chapters/33-number-theory/demos/QuantifierOrderPrimes.lean
Quantifier order is the whole claim here. `∀ n, ∃ p` lets the prime grow with `n`, and that is what "infinitely many" means. `∃ p, ∀ n` asks for one prime that beats every number, and no number does that.
:::

:::reveal b
{{fact 33-number-theory/demos/NewPrimeEvals#threeFive eval}}. The product is 15, plus one is 16, and the smallest factor of 16 above one is 2: a prime missing from `[3, 5]`, and smaller than both. `demos/NewPrimeEvals.lean` runs the same function on more lists. On the first six primes it returns {{fact 33-number-theory/demos/NewPrimeEvals#firstSix eval}}, the smallest factor of 30031. On `[0, 5]` it returns {{fact 33-number-theory/demos/NewPrimeEvals#withZero eval}}, which is not a prime at all: a 0 in the list makes the product 0. REASON says what the function must assume about its input.
:::

## REASON

### What Euclid claimed

If you picked the statement about `ps.prod + 1` in commit a, you read Euclid as "multiply the primes and add one, and you get a prime". He did not say that. Book IX of the *Elements*, Proposition 20, in your own words: give me any finite collection of primes, and I will find a prime that is not in it.

:::math src=https://mathcs.clarku.edu/~djoyce/elements/bookIX/propIX20.html
"Prime numbers are more than any assigned multitude of prime numbers." Euclid takes three primes, forms the least number they all measure (their product), and adds one. Either the result is prime, or some prime measures (divides) it; either way that prime is none of the three, since it would then measure the unit. D. E. Joyce's online edition of the *Elements* gives the proof with its figure.
:::

Four statements met in commit a, and their verdicts:

| Statement | Verdict |
|---|---|
| `∀ n, ∃ p, n < p ∧ Nat.Prime p` | true: infinitely many primes |
| `∃ p, ∀ n, n < p ∧ Nat.Prime p` | false: one `p` cannot beat every `n` |
| `∀ ps : List ℕ, (∀ p ∈ ps, Nat.Prime p) → Nat.Prime (ps.prod + 1)` | false: 30031 = 59 · 509 |
| `∀ n, ∃ p, Nat.Prime p ∧ p ∣ n + 2` | true, but weaker: no prime above `n` |

Mathlib states the result too, more than once. `demos/InfinitudeInMathlib.lean` asks for two of its forms:

```lean
/-- info: Nat.exists_infinite_primes (n : ℕ) : ∃ p, n ≤ p ∧ Nat.Prime p -/
#guard_msgs in
#check Nat.exists_infinite_primes
```

```lean
/-- info: Nat.infinite_setOfPred_prime : {p | Nat.Prime p}.Infinite -/
#guard_msgs in
#check Nat.infinite_setOfPred_prime
```

The first has `n ≤ p` where commit a's answer has `n < p`. Both say that the primes never run out: apply the `≤` form at `n + 1` and you get the `<` form. The second reads "the set of primes is infinite", with the sets of {{lesson 32-01}}. You will read these two today, and not use them.

### The construction

Euclid needs a prime that a given collection leaves out. He builds a number and takes a prime factor of it. Lean's tool for "a prime factor" is `Nat.minFac n`, read "the smallest factor of `n` above one". Lean prints `Nat.minFac n` as `n.minFac`, with the same dot notation as `a.gcd b`. `demos/PrimeCards.lean` runs it: `Nat.minFac 30031` is {{fact 33-number-theory/demos/PrimeCards#minFac30031 eval}}, `Nat.minFac 16` is {{fact 33-number-theory/demos/PrimeCards#minFac16 eval}}, and `Nat.minFac 1` is {{fact 33-number-theory/demos/PrimeCards#minFac1 eval}}. The last one is not prime, and the library says exactly when the answer is:

```lean
/-- info: Nat.minFac_prime {n : ℕ} (n1 : n ≠ 1) : Nat.Prime n.minFac -/
#guard_msgs in
#check Nat.minFac_prime
```

{{name Nat.minFac}} is prime when its input is not 1. Every use of it in this lesson pays for that hypothesis. Two more cards from the same file: the smallest factor divides the number, and it is at most the number when the number is positive.

```lean
/-- info: Nat.minFac_dvd (n : ℕ) : n.minFac ∣ n -/
#guard_msgs in
#check Nat.minFac_dvd
```

```lean
/-- info: Nat.minFac_le {n : ℕ} (H : 0 < n) : n.minFac ≤ n -/
#guard_msgs in
#check Nat.minFac_le
```

Last, two cards about another product, the factorial `n!`: the product `1 · 2 · … · n`, which Lean writes `Nat.factorial n` and prints `n.factorial` (`Nat.factorial 6` is {{fact 33-number-theory/demos/FactorialCards#six eval}}). Read the first as "every number from 1 to `n` divides `n!`", and the second as "`n!` is never 0":

```lean src=math/chapters/33-number-theory/demos/FactorialCards.lean
/-- info: Nat.dvd_factorial {m n : ℕ} : 0 < m → m ≤ n → m ∣ n.factorial -/
#guard_msgs in
#check Nat.dvd_factorial

/-- info: Nat.factorial_pos (n : ℕ) : 0 < n.factorial -/
#guard_msgs in
#check Nat.factorial_pos
```

:::figure I139 caption="What you're looking at: two lists of primes, multiplied, plus one, then the smallest factor above one; neither result is prime, and each factor is a prime missing from its list. Below, why no listed prime divides the result." misread="the product plus one is prime"

Why is the new prime missing from the list? A listed prime `p` divides the product. If `p` also divided the product plus one, it would divide their difference, which is 1. Only 1 divides 1, and 1 is not prime. It is the move from {{lesson 33-02}}'s Coprime section, where a common factor of `n` and `n + 1` had to divide 1. Two cards from `demos/PrimeCards.lean` state it:

```lean
/-- info: Nat.dvd_add_right {a b c : ℕ} (h : a ∣ b) : a ∣ b + c ↔ a ∣ c -/
#guard_msgs in
#check Nat.dvd_add_right
```

```lean
/-- info: Nat.dvd_one {n : ℕ} : n ∣ 1 ↔ n = 1 -/
#guard_msgs in
#check Nat.dvd_one
```

Read the first as: once `a` divides `b`, it divides `b + c` exactly when it divides `c`. The figure's first list is commit b: from `[3, 5]` the prime is 2, smaller than every listed prime: the construction does not climb. From the first six primes, 30031 is not prime, and its smallest factor 59 is the new prime.

:::fold Write something before opening: the two factorial cards say that every number from 1 to `n` divides `n!`, and that `n!` is never 0. Why would a prime factor of `n! + 1` be larger than `n`? Ask what a prime `p ≤ n` does to `n!`.
A prime `p` with `p ≤ n` is one of the numbers from 1 to `n`, so it divides `n!`. If it also divided `n! + 1`, it would divide two neighbours, and so their difference, 1: the same move as for `ps.prod + 1`, where a listed prime divides the product and so cannot divide the product plus one. So every prime factor of `n! + 1` is above `n`. Turning that into Lean is part of the chapter's gate, and this lesson leaves it to you.
:::

The same construction, once as a program and once as a theorem.

:::two-handed code name="the prime generator"
A function that takes a list and returns a new prime. `examples/NewPrime.lean` defines it and runs it:

```lean
def newPrime (ps : List ℕ) : ℕ := Nat.minFac (ps.prod + 1)
```

`ps.prod` is the product of the list ({{name List.prod}}; the empty list has product 1). On the first six primes it returns {{fact 33-number-theory/examples/NewPrime#firstSix eval}}, on `[3, 5]` it returns {{fact 33-number-theory/examples/NewPrime#threeFive eval}}, and on `[0, 5]` it returns {{fact 33-number-theory/examples/NewPrime#withZero eval}}. The last is the edge case: the product is 0, plus one is 1, and `Nat.minFac 1` is 1. So the function's promise needs a precondition. The weakest one is "0 is not on the list"; the file asks that every listed number be prime, which rules 0 out and is what Euclid's collections are. It states the promise as a definition of a `Prop`:

```lean
def NewPrimeSpec : Prop :=
  ∀ ps : List ℕ, (∀ p ∈ ps, Nat.Prime p) → Nat.Prime (newPrime ps) ∧ newPrime ps ∉ ps
```

`∀ p ∈ ps` is read "for every `p` in `ps`", and `∉` is read "is not in", typed `\notin`. The file proves nothing about the spec. Your Core exercise proves Euclid's form, that some prime is missing. The same steps, with `newPrime ps` as the witness, prove this spec too, with two facts about lists on top of the math hand's. On paper: a product of nonzero numbers is nonzero, and a prime is never 0, so a list of primes has a product other than 0; and a number in a list divides the list's product. The library states both:

```lean src=math/chapters/33-number-theory/demos/EuclidListCards.lean
/--
info: List.prod_ne_zero.{u_4} {M₀ : Type u_4} [MonoidWithZero M₀] {l : List M₀} [Nontrivial M₀] [NoZeroDivisors M₀]
  (hL : ¬0 ∈ l) : l.prod ≠ 0
-/
#guard_msgs in
#check List.prod_ne_zero
```

```lean src=math/chapters/33-number-theory/demos/PrimeCards.lean
/-- info: List.dvd_prod.{u_3} {M : Type u_3} [CommMonoid M] {a : M} {l : List M} (ha : a ∈ l) : a ∣ l.prod -/
#guard_msgs in
#check List.dvd_prod
```

Read the first as: if 0 is not in the list `l`, its product is not 0. The bracketed conditions say the type has a multiplication with a zero, more than one element, and no zero divisors, which ℕ meets. Read the second as: an element of a list divides the list's product.
:::

:::two-handed math name="the prime that divides nothing given"
No nonzero number is divisible by every prime. `examples/PrimeNotDividing.lean` imports one Mathlib module, `Mathlib.Data.Nat.Prime.Basic`, and proves it:

```lean
theorem exists_prime_not_dvd (m : ℕ) (hm : m ≠ 0) : ∃ p, Nat.Prime p ∧ ¬ p ∣ m := by
  have hp : Nat.Prime (Nat.minFac (m + 1)) := Nat.minFac_prime (by omega) -- @at s1 -- @safe
  refine ⟨Nat.minFac (m + 1), hp, ?_⟩ -- @at s2 -- @choice
  intro hdvd -- @at s3 -- @safe
  have h1 : Nat.minFac (m + 1) ∣ 1 := (Nat.dvd_add_right hdvd).mp (Nat.minFac_dvd (m + 1)) -- @at s4 -- @safe
  exact hp.ne_one (Nat.dvd_one.mp h1) -- @at s5 -- @safe
```

The first line pays {{name Nat.minFac_prime}}'s hypothesis: `omega` proves `m + 1 ≠ 1` from `hm`. The `refine` line is the CHOICE: it fixes the witness and leaves {{goals 33-number-theory/examples/PrimeNotDividing@s2}}. A negation is an arrow into `False` ({{lesson 05-03}}), so `intro hdvd` assumes the new prime divides `m`. `Nat.dvd_add_right hdvd` turns "divides `m + 1`" into "divides 1", and {{name Nat.minFac_dvd}} supplies "divides `m + 1`". Last, `hp.ne_one`, short for `Nat.Prime.ne_one hp`, says a prime is not 1. This is a form of Euclid's theorem: if the primes were finite in number, their product would be a nonzero number divisible by every prime.
:::

:::fold Write something before opening: the have line already names Nat.minFac (m + 1). Why is it SAFE, while the refine line is a CHOICE?
`have` proves a fact and adds it to the context; the goal does not change. Whatever could be proved before can still be proved after, so the step can never hurt, whatever fact it adds. `refine ⟨Nat.minFac (m + 1), hp, ?_⟩` replaces the goal `∃ p, …` by a claim about one number. If that number is wrong, the new goal is false and no later line can close it. The read-the-proof-state item of this lesson shows a teammate making that choice with the wrong number.
:::

:::fold Write something before opening: why does the statement need m ≠ 0? Which prime divides 0?
Every prime divides 0, since `0 = p * 0` ({{lesson 33-01}}). So for `m = 0` the statement is false, and no proof can exist. In the proof, `hm` is spent on the first line: without it, `m + 1 ≠ 1` fails at `m = 0`, and `Nat.minFac 1` is 1, not a prime. The hypothesis is where the edge case of the prime generator, the list `[0, 5]`, shows up on the math side.
:::

### In your own words, under a narrow import list

Mathlib proves all of this already, so how can an exercise ask you to prove it yourself? By building the exercise so that Mathlib's theorem is out of reach. `demos/InfinitudeAbsent.lean` imports two modules, `Mathlib.Data.Nat.Prime.Basic` and `Mathlib.Data.Nat.Factorial.Basic`, and asks for the theorem by name:

:::read-the-error 33-number-theory/demos/InfinitudeAbsent
- Lean underlines the name `Nat.exists_infinite_primes`, on line {{fact 33-number-theory/demos/InfinitudeAbsent first_error_line}}, the `#check` line.
- Lean calls every named definition or theorem a *constant*. "Unknown constant" means the name is not in this file's environment: the declarations of the modules it imports, and of their imports. It does not mean that Mathlib lacks the theorem. With all of Mathlib imported, `demos/InfinitudeInMathlib.lean` checks the same name.
- The cause is the import list. The module that proves the theorem is not among the two, nor among their imports. The `#check Nat.minFac_prime` line above it succeeds, so the tools for the proof are present.
- There is no fix inside the file, and that is the point. An exercise built this way leaves you one route: prove it yourself.
:::

This is **forbid by absence**. Each item names its own import list in its `check.toml`, the protected file that tells the grader what to check (the chapter's gate adds `Mathlib.Tactic.IntervalCases` to the two modules above), and the grader confirms that the forbidden names are absent there and refuses any import you add.

:::deeper why not forbid the name
A list of names leaks. Mathlib says the same thing in several ways, and when it renames a theorem it keeps the old name working for a while. The underlined letters in the hint mark the part of the name that changed:

```lean
/--
warning: `Nat.infinite_setOf_prime` has been deprecated: Use `Nat.infinite_setOfPred_prime` instead

Hint: Replace the deprecated name:
  Nat.infinite_setOfP̲r̲e̲d̲_prime
-/
#guard_msgs in
/-- The old name still works, for now. -/
example : {p | Nat.Prime p}.Infinite :=
  Nat.infinite_setOf_prime
```

A list that forbade the new name would let the old one through, with a warning and a passing proof. Absence closes every name at once, including ones added after the list was written.
:::

:::paper
The prime that divides nothing given, as you would write it. Let m be a nonzero natural number, and let p be the smallest factor of m + 1 above 1. Since m ≠ 0, m + 1 ≠ 1, so p is prime. Suppose p divides m. It also divides m + 1, so it divides their difference, 1. The only natural number that divides 1 is 1, and 1 is not prime: a contradiction. So p is a prime that does not divide m.
:::

:::not-proved
`exists_prime_not_dvd` finds one prime that does not divide `m`. Its statement gives no bound on that prime (the construction keeps it at most `m + 1`, and the Warm-up proves that), says nothing about how many primes lie below a given number, and nothing about primes of special forms, such as primes that leave remainder 1 on division by 4. It rests on Mathlib's `Nat.minFac_prime`, checked by the kernel when Mathlib was built. Axioms: {{fact 33-number-theory/examples/PrimeNotDividing axioms}}.
:::

:::from-math
Euclid's proof never mentions an actual infinity: it takes any finite collection and exhibits a prime outside it, and the list form of your Core exercise keeps that shape. Euler gave an analytic proof: for every N, the product over the primes p ≤ N of 1/(1 − 1/p) is at least 1 + 1/2 + … + 1/N, and that sum grows without bound, so there cannot be finitely many factors. Furstenberg gave a topological one in 1955. Both are further reading.
:::

:::from-code
The prime generator never runs dry: give it any list of primes and it returns one that is not on the list. Start from `[2]` and append `newPrime` of the list so far, again and again, and you get the Euclid–Mullin sequence (OEIS A000945); `examples/NewPrime.lean` prints its first terms, {{fact 33-number-theory/examples/NewPrime#mullin eval}}. The terms jump around because the smallest factor, not the size, picks each one. Whether every prime eventually appears in it is an open question.
:::

## IN YOUR EDITOR

Open `math/chapters/33-number-theory/examples/PrimeNotDividing.lean` and put the cursor at the end of the `refine` line, line {{fact 33-number-theory/examples/PrimeNotDividing#s2 line}}. The Infoview shows:

:::state 33-number-theory/examples/PrimeNotDividing@s2 after

The witness is fixed and `hp` supplied the primality part; only the negation is left. Move the cursor to the end of the `have h1` line: the goal is now {{goals 33-number-theory/examples/PrimeNotDividing@s4}}, and `h1` has joined the context. Then check this lesson's exercises from the repository root:

```sh
./prove check 33-03
```

To check the worked file on its own, run `./prove check math/chapters/33-number-theory/examples/PrimeNotDividing.lean`. You should see:

:::expected 33-number-theory/examples/PrimeNotDividing

## PRACTICE

**Warm-up** (`33-03-ex1`): the prime that divides nothing given is supplied; adapt it to say that the prime is at most `m + 1`.

**Core** (`33-03-ex2`): Euclid's own form, from a locked statement and a blank proof: every finite list of primes leaves out a prime. The import list leaves Mathlib's infinitude theorems out, and finding the list lemmas is part of the task.

**Read the proof state** (`33-03-st`, off the clock): a teammate offers the smallest factor of `m` itself as the prime and gets stuck. Find the step that lost the proof, and prove the statement.

**AI** (`33-ai1`, off the clock): an assistant's proof that no nonzero `m` is divisible by every prime, stated as `¬ ∀ p, Nat.Prime p → p ∣ m`. Judge it before you run anything.

:::exercises

## EXPLAIN IT

Open `math/chapters/33-number-theory/NOTES.md` (run `./prove notes 33` first if it does not exist yet) and answer the three prompts under 33-03, about the Core exercise `33-03-ex2`.

Compare your answers with "33-03 check your explanation" in `math/chapters/33-number-theory/HINTS.md`.

## CARDS

```card
id: 33-03-a
q: Why take `Nat.minFac (m + 1)` and not `m + 1` itself?
a: `m + 1` need not be prime (30031 = 59 · 509). Its smallest factor above 1 is prime when `m + 1 ≠ 1`, and it does not divide `m`.
```

```card
id: 33-03-b
q: How does this course forbid a library theorem in an exercise, and why not by its name?
a: By absence: the import list leaves out the module, and the grader checks the names are absent. Mathlib states results several ways and keeps old names as aliases, so a name list leaks.
```
