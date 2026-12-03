---
id: 33-05
title: Fermat's little theorem and a toy RSA
minutes: 40
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [Fact, ZMod.pow_card_sub_one_eq_one, ZMod.pow_card, Nat.modEq_and_modEq_iff_modEq_mul, pow_succ, pow_mul, pow_mul', zero_pow, one_pow, one_mul, ZMod.pow_totient, Nat.totient]
requires: []
lens: both
lab: proof-theater
lab_model: 33-number-theory/examples/FermatExponent
figures: [I105, I105b, I3301]
recall: [33-04-a, 33-02-a, 12-02-a]
skills: [intent, search]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what separates `7 % 4` from `(7 : ZMod 4)` ({{lesson 33-04}}), why `#eval` computes Euclid's algorithm while `decide` gets stuck on it ({{lesson 33-02}}), and why a theorem with hypotheses needs a witness ({{lesson 12-02}}). Today the clock of residues gets powers, a key is first run with `#eval` and then proved correct, and a theorem that assumes "p is prime" is applied to primes you name.

## COMMIT

This lesson raises numbers to powers on the clock of {{lesson 33-04}}. `^` is read "to the power", and `ZMod p` is read "the integers modulo p". On paper, Fermat's little theorem says: if p is prime and p does not divide a, then a^(p−1) leaves the remainder 1 on division by p. In `ZMod p` that is the equation `a ^ (p - 1) = 1` for every `a ≠ 0`.

```commit
id: a
kind: number
prompt: Fermat's little theorem: modulo a prime p, a^(p−1) = 1 when p does not divide a. Lean evaluates `(2 : ZMod 4) ^ 3`. What does it print?
answer: {{fact 33-number-theory/demos/FermatCards#composite4 eval}}
band: exact | Right. 2 · 2 is 4, which is 0 on the clock of 4, and 0 · 2 stays 0. Fermat's theorem says nothing here, because 4 is not prime.
band: =1 | That is what Fermat's theorem would give if it applied. It does not: 4 is not prime. Compute instead: 2 · 2 is 4, which wraps to 0 on the clock of 4, and every later power stays 0. | misc=fermat-any-modulus
band: =8 | 2 · 2 · 2 is 8 in ℕ, but `ZMod 4` has only four elements, and a numeral wraps around ({{lesson 33-04}}): 8 is 0 on the clock of 4. | misc=zmod-literal-range
band: =2 | 2 is the base itself, as if the powers never moved. Multiply: 2 · 2 is 4, which is 0 on the clock of 4, and 0 times anything is 0. | misc=fermat-any-modulus
band: =3 | 3 is one less than the modulus, as if the power stepped back once. Multiply instead: 2 · 2 is 4, which is 0 on the clock of 4, and 0 · 2 stays 0. | misc=fermat-any-modulus
band: low | `ZMod 4` has no negative elements: Lean prints one of 0, 1, 2 and 3. Compute the power one factor at a time, wrapping at 4 after each product. | misc=zmod-literal-range
band: high | Lean prints one of 0, 1, 2 and 3, and the power is none of the larger numbers. Compute it one factor at a time, wrapping at 4 after each product. | misc=zmod-literal-range
band: other | Compute the power one factor at a time, wrapping at 4 after each product. | misc=fermat-any-modulus
```

The second question uses a toy version of RSA, the public-key cipher of Rivest, Shamir and Adleman (1978). The modulus n and the exponent e are public, so anyone can encrypt; only the holder of the private exponent d can decrypt. The modulus is 30031, from the chapter's opening.

```commit
id: b
kind: choice
prompt: The toy key: n = 30031 = 59 · 509, encryption m ↦ m^5 mod n, decryption c ↦ c^5893 mod n. Message 177 = 3 · 59 shares the factor 59 with n. Does decrypting its encryption give 177?
choice: x | No: decryption needs the message to be coprime to n. | misc=rsa-needs-coprime
choice: y | Yes: every message below n comes back. | correct
choice: z | No: its encryption is a multiple of 59, so the information is lost. | misc=rsa-needs-coprime
choice: w | Only if it happens to be among the messages the key was tested on. | misc=M2
feedback: y | Right. Modulo 59 the message is 0, and 0 to any positive power is 0, so it comes back as itself; modulo 509 Fermat's theorem brings it back. REASON proves it for every message.
feedback: x | Many textbook proofs of RSA assume that the message shares no factor with n, because they use Fermat's theorem, whose hypothesis is a ≠ 0 modulo p. That assumption belongs to those proofs, not to the key. Modulo 59, 177 is 0, and 0 to a positive power is 0 again. The lab's first branch is this case.
feedback: z | Its encryption is a multiple of 59, but that is a fact modulo 59 only, where the message was 0 already. Modulo 509 the encryption still carries the message, and decryption reads it back from both clocks together.
feedback: w | A key is two exponents, not a list of messages. Decryption is the same arithmetic for every message, so whether it works is a question about all of them at once. A test checks some messages; REASON proves the answer for every one.
```

## LAB

Settle commit a first. Open `math/chapters/33-number-theory/demos/FermatCards.lean` in your editor and put the cursor on the line `#eval (2 : ZMod 4) ^ 3`: the Infoview prints the power. The line above it raises 2 to the 58th power on the clock of 59. Compare both with your guess before you open reveal a. From the shell:

```sh
./prove check math/chapters/33-number-theory/demos/FermatCards.lean
```

:::expected 33-number-theory/demos/FermatCards

Then step through the theorem behind commit b:

:::lab proof-theater model=33-number-theory/examples/FermatExponent caption="What you're looking at: Fermat's exponent, one tactic at a time, with Lean's own goals. The first step splits on whether m is 0; each branch closes by rewriting."
Before you step past `by_cases`, predict how many goals it leaves and what each one knows about `m`. Before the rewrite with `ZMod.pow_card_sub_one_eq_one hm`, predict what it turns `m ^ (p - 1)` into, and why it needs `hm`. Which branch holds the message 177, read modulo 59?
:::

:::reveal a
{{fact 33-number-theory/demos/FermatCards#composite4 eval}}. In `ZMod 4`, 2 · 2 is 4, which is 0 on the clock, and 0 · 2 is 0 again. On the clock of the prime 59, the same base comes back to 1, as Fermat says (`demos/FermatCards.lean`):

```lean src=math/chapters/33-number-theory/demos/FermatCards.lean
#eval (2 : ZMod 59) ^ 58 -- @at prime59

#eval (2 : ZMod 4) ^ 3 -- @at composite4
```

The first prints {{fact 33-number-theory/demos/FermatCards#prime59 eval}}, the second {{fact 33-number-theory/demos/FermatCards#composite4 eval}}. The theorem's hypothesis "p is prime" is doing work.
:::

:::reveal b
Yes. `examples/ToyRsa.lean` defines the key and runs it on 177:

```lean src=math/chapters/33-number-theory/examples/ToyRsa.lean
#eval encrypt 177 -- @at enc177

#eval encrypt 177 % 59 -- @at enc177mod59

#eval decrypt (encrypt 177) -- @at dec177
```

The encryption is {{fact 33-number-theory/examples/ToyRsa#enc177 eval}}, a multiple of 59 (its remainder on division by 59 is {{fact 33-number-theory/examples/ToyRsa#enc177mod59 eval}}), and decryption gives back {{fact 33-number-theory/examples/ToyRsa#dec177 eval}}. The lab's first branch, `m = 0`, is the reason: modulo 59, the message 177 is 0, and 0 to a positive power is 0.
:::

## REASON

### Fermat's little theorem in the library

If you answered 1 in commit a, you applied Fermat's theorem to a modulus it does not cover. Read the library's statement and find the word "prime" in it:

```lean src=math/chapters/33-number-theory/demos/FermatCards.lean
/--
info: ZMod.pow_card_sub_one_eq_one {p : ℕ} [Fact (Nat.Prime p)] {a : ZMod p} (ha : a ≠ 0) : a ^ (p - 1) = 1
-/
#guard_msgs in
#check ZMod.pow_card_sub_one_eq_one
```

"card" in the name is the number of elements of `ZMod p`, which is `p`. Lean fills in the arguments in braces, `{p}` and `{a}`, from the goal. `ha : a ≠ 0` is an ordinary hypothesis. The new piece is `[Fact (Nat.Prime p)]`, read "an instance saying p is prime". Square brackets mark an instance argument, as `[C α]` did in {{lesson 02-05}}: a standing assumption, like "throughout, p is prime", that you do not pass by hand. Lean discharges it by *instance search*, a lookup through the instances it knows and the ones in your context. {{name Fact}} turns a hypothesis into something instance search can find; it is the smallest class there is:

```lean src=math/chapters/33-number-theory/demos/ToyKeyCards.lean
/--
info: class Fact (p : Prop) : Prop
number of parameters: 1
fields:
  Fact.out : p
constructor:
  Fact.mk {p : Prop} (out : p) : Fact p
-/
#guard_msgs in
#print Fact
```

A value of `Fact P` holds one proof of `P`, in its field `out`. Why wrap a proof in a class? Mathlib finds much of what it knows about `ZMod p` by instance search, and some of it, such as division, holds only for a prime `p`. Instance search looks only at instances, so the primality must be one. Apply {{name ZMod.pow_card_sub_one_eq_one}} to the prime 59 as it stands (`demos/FermatNeedsFact.lean`):

```lean src=math/chapters/33-number-theory/demos/FermatNeedsFact.lean
theorem pow_58_eq_one (a : ZMod 59) (ha : a ≠ 0) : a ^ 58 = 1 :=
  ZMod.pow_card_sub_one_eq_one ha
```

:::read-the-error 33-number-theory/demos/FermatNeedsFact
- Lean reports the error on line {{fact 33-number-theory/demos/FermatNeedsFact first_error_line}}, where the proof term starts, not on the statement.
- "failed to synthesize instance of type class" means instance search ran and found nothing. The next line names what it looked for, `Fact (Nat.Prime 59)`: an instance holding a proof that 59 is prime.
- It is not a claim that 59 is composite. Lean does not prove primality during instance search, and nothing in scope declares that instance.
- The fix: prove the fact and put it in the context. `have : Fact (Nat.Prime 59) := ⟨by norm_num⟩` proves `Nat.Prime 59` with `norm_num` and wraps the proof as a `Fact` with `⟨…⟩`; instance search also looks at the context.
:::

:::deeper asking instance search directly
`#synth C` asks instance search for an instance of the class `C` and prints what it finds. `Field` is Mathlib's name for a field, a number system where every element other than 0 has an inverse. With no instance saying 59 is prime in scope, the search fails:

```lean src=math/chapters/33-number-theory/demos/ToyKeyCards.lean
/--
error: failed to synthesize
  Field (ZMod 59)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
#synth Field (ZMod 59)
```

In the same file, the example stated as `Field (ZMod 59)` puts `Fact (Nat.Prime 59)` in the context first, and the search succeeds.
:::

```lean src=math/chapters/33-number-theory/demos/FermatCards.lean
/-- Fermat for `59`, with the instance supplied from a proof that `59` is prime. -/
theorem pow_58_eq_one (a : ZMod 59) (ha : a ≠ 0) : a ^ 58 = 1 := by
  have : Fact (Nat.Prime 59) := ⟨by norm_num⟩
  exact ZMod.pow_card_sub_one_eq_one ha
```

The library says `a ^ (59 - 1)` where the statement says `a ^ 58`, and Lean computes `59 - 1` to 58 when it compares the two. A second form needs no hypothesis on the element, since 0 to the power p is 0:

```lean src=math/chapters/33-number-theory/demos/FermatCards.lean
/-- info: ZMod.pow_card {p : ℕ} [Fact (Nat.Prime p)] (x : ZMod p) : x ^ p = x -/
#guard_msgs in
#check ZMod.pow_card
```

### The prime matters

{{lesson 33-04}} drew `ZMod 4` as a clock:

:::figure I105 caption="What you're looking at: from lesson 33-04, ZMod 4 as a clock of four elements, and % as a function on ℕ. This lesson walks powers around such clocks." misread="`%` and `ZMod` are the same thing"

Powers walk around a clock. On a prime clock they come back to 1 by the power p − 1, and sometimes sooner, at a divisor of p − 1; on the clock of 4 they need not:

:::figure I105b caption="What you're looking at: on the clock of 7, powers of 3 visit every nonzero position, reaching 1 at the sixth; powers of 2 reach 1 at the third; on the clock of 4, powers of 2 fall to 0." misread="every nonzero residue comes back to 1, whatever the modulus"

Why does a prime bring the powers back? The answer is a reshuffle.

:::fold Write something before opening: on the clock of 7, multiply each of 1, 2, 3, 4, 5, 6 by 3. What do you get, and what does that say about 3^6?
First the fact that needs a prime, *Euclid's lemma*: if a prime divides a product, it divides one of the factors. The library states it for ℕ (`demos/FermatCards.lean`):

```lean src=math/chapters/33-number-theory/demos/FermatCards.lean
/-- info: Nat.Prime.dvd_mul {p m n : ℕ} (pp : Nat.Prime p) : p ∣ m * n ↔ p ∣ m ∨ p ∣ n -/
#guard_msgs in
#check Nat.Prime.dvd_mul
```

Without "prime" it is false: {{lesson 33-01}}'s `plausible` refuted it at 12, which is not prime. On a prime clock it gives cancellation: if `a * x = a * y` with `a ≠ 0`, the prime divides `a * (x - y)` and not `a`, so it divides `x - y`, and `x = y`. So multiplying by 3 sends the six positions 1 to 6 to six different positions: you get 3, 6, 2, 5, 1, 4, the same six in another order. Multiply the six results together. Counted as the same six positions, the product is 1 · 2 · 3 · 4 · 5 · 6; counted as six multiplications by 3, it is 3^6 times that product. Cancelling the product, by the same fact, leaves 3^6 = 1. On the clock of 4, multiplying by 2 sends 1 and 3 both to 2: no reshuffle, and no conclusion.
:::

Fermat's theorem also works backwards, as a test. If 30031 were prime, the power below would be 1:

```lean src=math/chapters/33-number-theory/demos/FermatCards.lean
#eval (2 : ZMod 30031) ^ 30030 -- @at toyModulus
```

Lean prints {{fact 33-number-theory/demos/FermatCards#toyModulus eval}}. So 30031 is not prime, and the test says so without finding the factor 59. The test only runs one way: an odd prime always passes it, and some composite numbers pass it too. The smallest is 341 = 11 · 31: `(2 : ZMod 341) ^ 340` is {{fact 33-number-theory/demos/FermatCards#pseudo341 eval}} (`demos/FermatCards.lean`).

### Two examples of one shape

RSA rests on one identity about exponents. First the key, as code; then the theorem behind it.

:::two-handed code name="the toy RSA key"
The key lives in `examples/ToyRsa.lean`. `toyN` and `toyE` are public; `toyD` is private:

```lean src=math/chapters/33-number-theory/examples/ToyRsa.lean
/-- The public modulus, the product of the primes `59` and `509`. -/
def toyN : ℕ := 30031

/-- The public exponent. -/
def toyE : ℕ := 5

/-- The private exponent, from the extended remainder loop of lesson 33-02 (`Nat.gcdA 5 29464`). -/
def toyD : ℕ := 5893

/-- Encryption: the remainder of `m ^ toyE` on division by `toyN`. -/
def encrypt (m : ℕ) : ℕ := m ^ toyE % toyN

/-- Decryption: the remainder of `c ^ toyD` on division by `toyN`. -/
def decrypt (c : ℕ) : ℕ := c ^ toyD % toyN
```

The message 1234 encrypts to {{fact 33-number-theory/examples/ToyRsa#enc1234 eval}} and decrypts to {{fact 33-number-theory/examples/ToyRsa#dec1234 eval}}. Where did 5893 come from? From the extended remainder loop of {{lesson 33-02}}: `Nat.gcdA 5 29464` is {{fact 33-number-theory/demos/BezoutCards#inverseA eval}}, so 5 · 5893 is one more than a multiple of 29464. And 29464 is (59 − 1)(509 − 1); the next section shows why exactly that number. Nothing about `d` is secret except the factors: anyone who factors `n` computes `d` the same way, and `Nat.minFac 30031` finds {{fact 33-number-theory/demos/PrimeCards#minFac30031 eval}} at once. The file checks the arithmetic:

```lean src=math/chapters/33-number-theory/examples/ToyRsa.lean
/-- The modulus, factored. -/
example : 30031 = 59 * 509 := by norm_num

/-- One less than each prime, multiplied. -/
example : (59 - 1) * (509 - 1) = 29464 := by norm_num

/-- The two exponents multiply to one more than that product. -/
example : 5 * 5893 = 29464 + 1 := by norm_num
```

Then it tests the round trip on every message below 2000. `#guard` fails the file unless the Boolean after it evaluates to `true`:

```lean src=math/chapters/33-number-theory/examples/ToyRsa.lean
#guard (List.range 2000).all (fun m => decrypt (encrypt m) == m)
```
:::

:::two-handed math name="Fermat's exponent"
For a prime p, every m in `ZMod p` and every k, raising m to the power k · (p − 1) + 1 gives m back:

```lean src=math/chapters/33-number-theory/examples/FermatExponent.lean
theorem pow_mul_sub_one_add_one {p : ℕ} [Fact (Nat.Prime p)] (m : ZMod p) (k : ℕ) :
    m ^ (k * (p - 1) + 1) = m := by
  by_cases hm : m = 0 -- @at f1
  · rw [hm] -- @at f2
    rw [zero_pow (by omega)] -- @at f3
  · rw [pow_succ] -- @at f4
    rw [pow_mul'] -- @at f5
    rw [ZMod.pow_card_sub_one_eq_one hm] -- @at f6
    rw [one_pow, one_mul] -- @at f7
```

Read the exponent as k laps of length p − 1, then one more factor of m. For `m ≠ 0`, each lap multiplies by `m ^ (p - 1)`, which is 1. For `m = 0`, Fermat's lemma does not apply, and none is needed: 0 to a positive power is 0. The rewrites use five library facts, shown here for `m` in `ZMod p` (`demos/ToyKeyCards.lean`):

```lean src=math/chapters/33-number-theory/demos/ToyKeyCards.lean
/-- info: pow_succ m n : m ^ (n + 1) = m ^ n * m -/
#guard_msgs in
#check pow_succ m n

/-- info: pow_mul m j n : m ^ (j * n) = (m ^ j) ^ n -/
#guard_msgs in
#check pow_mul m j n

/-- info: pow_mul' m j n : m ^ (j * n) = (m ^ n) ^ j -/
#guard_msgs in
#check pow_mul' m j n

/-- info: zero_pow : n ≠ 0 → 0 ^ n = 0 -/
#guard_msgs in
#check (zero_pow : n ≠ 0 → (0 : ZMod p) ^ n = 0)

/-- info: one_pow n : 1 ^ n = 1 -/
#guard_msgs in
#check (one_pow n : (1 : ZMod p) ^ n = 1)

/-- info: one_mul m : 1 * m = m -/
#guard_msgs in
#check one_mul m
```
:::

The two examples are one shape: the key's exponents multiply to 1 plus a multiple of p − 1, and Fermat's exponent says what such a power does. `by_cases hm : m = 0` leaves {{fact 33-number-theory/examples/FermatExponent#f1 goals_after}} goals:

:::state 33-number-theory/examples/FermatExponent@f1 after

The first goal, `case pos`, knows `hm : m = 0`. That is commit b's case: 177 is 0 modulo 59. The second knows `hm : ¬m = 0`, which is what the library lemma asks for (`≠` unfolds to `¬ … = …`). `inst✝ : Fact (Nat.Prime p)` is the instance, a hypothesis that instance search reads; the `✝` marks a name you cannot type. The first branch closes after two rewrites. The second branch is where the exponent turns into laps. After `rw [pow_succ]` the last factor of `m` stands apart:

:::state 33-number-theory/examples/FermatExponent@f4 after

After `rw [pow_mul']` the k laps are one power of `m ^ (p - 1)`:

:::state 33-number-theory/examples/FermatExponent@f5 after

After Fermat's lemma, each lap is the element `1`, and {{name one_pow}} and {{name one_mul}} finish:

:::state 33-number-theory/examples/FermatExponent@f6 after

:::misconception M2 src=math/chapters/33-number-theory/demos/ToyKeyTested.lean
The `#guard` passed for every message below 2000. The modulus has 30031 residues, so the messages from 2000 up were never tried. A test covers the inputs it runs, and nothing else: past the modulus, `decrypt (encrypt 30031)` is {{fact 33-number-theory/demos/ToyKeyTested#decN eval}}: decryption returns a remainder, so a message is only ever recovered modulo 30031. Fermat's exponent covers every `m` and every prime `p` at once.
:::

### Why the toy key works for every message

The key's exponents multiply to 5 · 5893 = 29465, which is 1 + 508 · 58. Read that number on each clock. Modulo 59, 58 is 59 − 1, so the exponent is 508 · (59 − 1) + 1: Fermat's exponent with k = 508. Modulo 509, 508 is 509 − 1, so it is 58 · (509 − 1) + 1: Fermat's exponent with k = 58. On both clocks, every message comes back, including 0, which is where a multiple of 59 or of 509 lands.

Joining the two clocks is the Chinese remainder theorem, which says that two numbers that agree modulo coprime numbers `m` and `n` agree modulo `m * n`. Their difference is a multiple of `n`, say `n · k`, and a multiple of `m`. Since `m` and `n` share no factor, `m` divides `n · k` only when `m` divides `k` (Euclid's lemma, which follows from {{lesson 33-02}}'s Bézout), so the difference is a multiple of `m * n`. 59 and 509 are coprime, so agreeing on both clocks is agreeing on the clock of 30031.

:::fold Write something before opening: 12 is a multiple of 4 and a multiple of 6. Is it a multiple of 4 · 6? Which step of the argument fails for 4 and 6?
No: 4 · 6 is 24, and 12 is not a multiple of 24. Write 12 as 6 · 2. The argument needs 4 to divide 2, and it does not; 4 divides 6 · 2 because 4 and 6 share the factor 2, not because 4 divides 2. That is the step coprimality pays for: when `m` and `n` share no factor, `m ∣ n · k` forces `m ∣ k`.
:::

:::figure I3301 caption="What you're looking at: the message 177 on the clock of 59, where it is 0, and on the clock of 509; the power e · d returns it on each, so it returns on the clock of 30031." misread="a message that shares a factor with the modulus breaks the round trip"

The Stretch, `33-05-ex3`, puts these pieces together in Lean and proves the round trip for every natural number `m`; its README shows the library cards it needs, for the theorem that joins the clocks and for moving a congruence from ℕ into `ZMod 59`.

<!-- lint-allow: number reason=the 0 and 1 of the paper proof are terms of the formula, not counts -->
:::paper
Fermat's exponent, as you would write it. Let p be a prime, m an integer and k a natural number; we show m^(k(p−1)+1) ≡ m (mod p). If p divides m, both sides are congruent to 0, since the exponent is at least 1. Otherwise Fermat's little theorem gives m^(p−1) ≡ 1 (mod p), so m^(k(p−1)+1) = (m^(p−1))^k · m ≡ 1^k · m = m (mod p).
:::

:::not-proved
Fermat's exponent and the Stretch prove that decryption inverts encryption, as equations modulo 59, 509 and 30031, for every message. They say nothing about how hard the key is to break: `Nat.minFac 30031` returns {{fact 33-number-theory/demos/PrimeCards#minFac30031 eval}} at once, and the private exponent then follows from {{lesson 33-02}}'s loop. Real RSA adds padding and moduli of thousands of bits. The `#guard` ran compiled `Nat.pow` on messages below 2000; the proofs are about `ZMod` and {{name Nat.ModEq}}, not about the code of `encrypt` and `decrypt`. Fermat's exponent uses the axioms {{fact 33-number-theory/examples/FermatExponent axioms}}.
:::

:::from-code
Real keys use moduli of 2048 bits or more and often the public exponent 65537. No one encrypts a raw message: a padding scheme such as OAEP mixes in randomness first, since the toy key sends equal messages to equal ciphertexts. `decrypt` computes the whole power `c ^ 5893` before taking the remainder; real code reduces after every squaring, so the numbers never grow past the modulus. Implementations also decrypt modulo each prime and join the results, the step of the I3301 figure, because it is faster. None of this changes the identity proved here.
:::

:::from-math
Fermat's little theorem is Lagrange's theorem (the size of a subgroup divides the size of the group) for the multiplicative group of nonzero residues: the order of `a`, the first power that gives 1, divides p − 1. {{lesson 36-04}} proves it that way. Euler's theorem extends it to any modulus, for residues coprime to n, with p − 1 replaced by φ(n), the number of such residues. Mathlib states it for the units of `ZMod n`, the elements with an inverse (`(ZMod n)ˣ`):

```lean src=math/chapters/33-number-theory/demos/ToyKeyCards.lean
/-- info: ZMod.pow_totient {n : ℕ} (x : (ZMod n)ˣ) : x ^ n.totient = 1 -/
#guard_msgs in
#check ZMod.pow_totient
```

For the toy modulus, `Nat.totient 30031` is {{fact 33-number-theory/demos/ToyKeyCards#totient eval}}. Euler's theorem covers only units; the proof in this lesson also covers the non-units, through the two primes.
:::

## IN YOUR EDITOR

Open `math/chapters/33-number-theory/examples/FermatExponent.lean` and put the cursor at the end of the `by_cases hm : m = 0` line (line {{fact 33-number-theory/examples/FermatExponent#f1 line}}). The Infoview shows:

:::state 33-number-theory/examples/FermatExponent@f1 after

Move down a line at a time: the first goal closes after the two rewrites in its branch, then the second goal changes with each rewrite until it closes. Then check this lesson's exercises from the repository root:

```sh
./prove check 33-05
```

To check the worked file on its own, run `./prove check math/chapters/33-number-theory/examples/FermatExponent.lean`. You should see:

:::expected 33-number-theory/examples/FermatExponent

## PRACTICE

**Warm-up** (`33-05-ex1`): adapt the supplied proof for 59 to 509, the other prime of the toy key, in both of the library's forms of Fermat's little theorem. Supply the instance yourself.

**Core** (`33-05-ex2`): RSA modulo one prime, with the key condition as RSA usually states it. If `p - 1` divides `e * d - 1` (and `e * d` is not 0), then `(m ^ e) ^ d = m` for every `m` in `ZMod p`. Fermat's exponent is supplied with its proof; your work is to turn the divisibility into the exponent it needs. The statement is locked and the proof is blank; a supplied witness applies it to the toy key modulo 59.

**Stretch** (`33-05-ex3`, off the clock, the chapter's one Stretch): the toy key works: `(m ^ 5) ^ 5893 ≡ m [MOD 30031]` for every natural number `m`, in the congruence notation of {{lesson 33-04}}.

A step about powers, such as Fermat's exponent, can be its own helper lemma in the `helpers` region, stated with `^`, or be proved in place, inside the theorem that needs it.

**Read the proof state** (`33-05-st`, off the clock): a teammate rewrites with Fermat's lemma before splitting on `m = 0`. Find the step after which the proof could no longer be finished, and the value of `m` that breaks the goal it left.

The chapter's review, `33-review`, also uses the toy key: a teammate proves its facts by a route this course does not accept. Find out which, and why.

:::exercises

## EXPLAIN IT

Open `math/chapters/33-number-theory/NOTES.md` (run `./prove notes 33` first if it does not exist yet) and answer the three prompts under 33-05, about the Core exercise (`33-05-ex2`).

Compare your answers with "33-05 check your explanation" in `math/chapters/33-number-theory/HINTS.md`.

## CARDS

```card
id: 33-05-a
q: What does `[Fact (Nat.Prime p)]` ask for, and how do you supply it for 59?
a: An instance holding a proof that p is prime; `have : Fact (Nat.Prime 59) := ⟨by norm_num⟩` puts one in the context.
```

```card
id: 33-05-b
q: Why does RSA decrypt a message that shares a factor with n = p · q?
a: Fermat's exponent m^(k(p−1)+1) = m holds for every m in ZMod p, 0 included; so decryption works modulo p and modulo q, and so modulo n.
```
