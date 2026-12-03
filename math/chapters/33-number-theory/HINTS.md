<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 33 · Number theory

Four hints for every exercise, the Mixed item, the review, the AI items and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the shape of the goal and the move that opens it.
- **Hint 3** gives the first line, or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 33-01 · Divisibility is an existential

### 33-01-ex1 hint 1
`five_dvd_of_ten_dvd`: every number that ten divides is a number that five divides. `dvd_mul_of_dvd'`: if `a` divides `b`, it divides every multiple of `b`.

### 33-01-ex1 hint 2
Each hypothesis is an `∃` in disguise: `10 ∣ n` means `n = 10 * k` for some `k`. Take it apart with `obtain`, as the model does. Each goal is an `∃` too, so you prove it with a pair: a witness and a proof of its equation.

### 33-01-ex1 hint 3
Start both proofs with `obtain ⟨k, hk⟩ := h`. For `5 ∣ n`, ask which number times 5 is `10 * k`. For `a ∣ b * c`, with `hk : b = a * k`, ask which number times `a` is `a * k * c`. In each pair, prove the equation with `by rw [hk]; ring`.

### 33-01-ex1 hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/01-ex1-a-multiple-of-ten/MultipleOfTen.lean`.

### 33-01-ex2 hint 1
If `d` divides `n`, the remainder `n % d` is 0, so the function takes the `then` branch and returns `some (n / d)`. Split the `if` with `split`, as the worked example does: one goal per branch.

### 33-01-ex2 hint 2
The goal is about `quotientIfDivides d n`, whose body is an `if`. Replace the function by its body with `unfold`, then make one goal per branch with `by_cases` on the condition `n % d = 0`. In the `then` branch both sides are the same. In the `else` branch the condition is false, and `h` says otherwise.

### 33-01-ex2 hint 3
After `unfold quotientIfDivides`, write `split`, then `rfl` in the first goal. In the second goal (`next hne =>` names its hypothesis), `Nat.mod_eq_zero_of_dvd h` proves `n % d = 0`, and `absurd` combines it with `hne`. `by_cases hmod : n % d = 0` with `simp [hmod]` reaches the same two goals.

### 33-01-ex2 hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/01-ex2-the-witness-function/WitnessFunction.lean`.

### 33-01-st hint 1
In the demo, follow the goal step by step: it starts as `a ∣ b + a`, and after `use` it is an equation that must hold for every `a`. For your proof: `b + a` is `a` times what?

### 33-01-st hint 2
`use` is a CHOICE: it commits to a witness, and the equation it leaves must be provable. After `rw [hc]` the teammate's goal is `a * c + a = a * c`. Ask for which `a` that holds.

### 33-01-st hint 3
`dead_step` is the anchor of the `use` line. `b + a = a * c + a`, and `a * c + a` is `a` times one more than `c`. In the fix, after `use` with that witness, `rw [hc]` and `ring` finish.

### 33-01-st hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/01-st-the-wrong-witness/WitnessFix.lean`, and the answers are in `ANSWERS.toml` beside it.

### 33-01 check your explanation
**A good answer.** "I proved that when `d ∣ n`, `quotientIfDivides d n` returns `some (n / d)`: the function finds the quotient whenever there is one. With `eq_mul_of_quotientIfDivides` from the lesson, a `some` answer and divisibility match exactly. The hypothesis `d ∣ n` is what rules out the `else` branch: through `Nat.mod_eq_zero_of_dvd` it gives `n % d = 0`. Drop it and the statement is false, for example at `d = 2`, `n = 3`, where the function answers `none`. No hypothesis `0 < d` is needed: `0 ∣ n` forces `n = 0`, and `0 % 0` is 0, so the `then` branch is taken and `0 / 0` is the answer. The proof does not say the function is fast, says nothing about ℤ, and trusts Lean's core definitions of `/` and `%`."

**A weak answer.** "I proved the function is correct, by splitting the if."

**Why the weak one is weak.** "Correct" says nothing about which direction was proved or what was assumed: it never names the hypothesis that rules out the `else` branch, and never asks whether `d = 0` needs one.

## 33-02 · gcd and Bézout

### 33-02-ex1 hint 1
`gcd_dvd_three_terms`: the gcd of `a` and `b` divides `a * x + b * y + a * b * z`. The worked proof already shows it divides the first two terms; the third term is a multiple of `a`.

### 33-02-ex1 hint 2
The goal is a divisibility of a sum. Lean reads the sum as `(a * x + b * y) + a * b * z`, two parts, so one library fact about sums splits it: the worked proof's last line uses it. Name the gcd with `set` first, as the worked proof does, and record what it divides with two `have` lines.

### 33-02-ex1 hint 3
Copy the worked proof's first three lines. Then add `have h3 : d ∣ a * b * z := Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_right_of_dvd h1 b) z`: from `d ∣ a` to `d ∣ a * b`, then to `d ∣ a * b * z`. The last line is `Nat.dvd_add` applied to the worked proof's sum and `h3`.

### 33-02-ex1 hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/02-ex1-three-terms/ThreeTerms.lean`.

### 33-02-ex2 hint 1
`gcd_succ_eq_one`: whatever `n` is, the only number above 0 that divides both `n` and `n + 1` is 1.

### 33-02-ex2 hint 2
The goal is an equation `Nat.gcd n (n + 1) = 1`. Work forward: name the gcd with `set`, then collect facts about it with `have` until one of them says it equals 1. The gcd divides each of the two numbers; a number that divides `n` and `n + 1` divides 1; a number that divides 1 is 1.

### 33-02-ex2 hint 3
After `set d := Nat.gcd n (n + 1) with hd`, write `have h1 : d ∣ n := Nat.gcd_dvd_left n (n + 1)` and the same for `n + 1` with `Nat.gcd_dvd_right`. `Nat.dvd_add_right h1` is the equivalence `d ∣ n + 1 ↔ d ∣ 1`, and its `.mp` gives `d ∣ 1`. `Nat.dvd_one.mp` turns that into `d = 1`.

### 33-02-ex2 hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/02-ex2-consecutive-numbers/ConsecutiveCoprime.lean`.

### 33-02-st hint 1
In the demo, read the two error messages in order: the first is on the `decide` line, the second on the `rfl` line. For your proof: `euclid 30 12` is 6, and Lean needs a way to compute it that a proof can use.

### 33-02-st hint 2
`euclid` is defined with a measure, so the elaborator's reduction, which tactics use, does not unfold it at its default setting: `decide` and `rfl` both depend on unfolding. What Lean gives you instead is the definition's equation, `euclid a b = if b = 0 then a else euclid b (a % b)`. A tactic that rewrites with it, call by call, and computes each `if` and each remainder, finishes the job.

### 33-02-st hint 3
`first_error_line` is the line of the `decide` call. `stuck_at` is the expression on the last line of that message. The proof is one line: the tactic lesson 33-02 used for `euclid 252 198`, with the name of the definition in brackets.

### 33-02-st hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/02-st-the-stuck-decide/EuclidByEquation.lean`, and the answers are in `ANSWERS.toml` beside it.

### 33-02 check your explanation
**A good answer, for 33-02-ex2 (consecutive numbers).**

- *What I proved, and why the statement says what I meant:* "For every natural number `n`, the gcd of `n` and `n + 1` is 1: two consecutive numbers share no factor above 1. The statement is about all `n` at once, `n = 0` included, where `Nat.gcd 0 1` is 1."
- *Which hypothesis or definition, if changed, breaks it:* "There is no hypothesis; the `+ 1` carries the proof. With `n + 2` the statement is false: 4 and 6 have gcd 2. The proof used that a common divisor of `n` and `n + 1` divides 1, and that only 1 divides 1."
- *What this proof does not establish:* "It is about `ℕ` and about one gap of size 1. It rests on Lean's core definition of `Nat.gcd` and on `Nat.gcd_dvd_left`, `Nat.gcd_dvd_right`, `Nat.dvd_add_right` and `Nat.dvd_one`, which I did not prove, and its axioms are the ones `./prove check` lists. It says nothing about how to compute a gcd."

**A weak answer:** "I used set and have and the dvd lemmas, and the gcd came out as 1."

**Why it is weak:** it names moves, not the claim; it never says that the statement covers every `n`, never says which step needs the `+ 1`, and says nothing about what is left out.

## 33-03 · Euclid's theorem in your own words

### 33-03-ex1 hint 1
`exists_prime_not_dvd_le`: some prime does not divide the nonzero number `m`, and that prime is at most `m + 1`. The model already finds the prime; the new part is the size.

### 33-03-ex1 hint 2
The goal is an `∃` whose body is three facts joined by `∧`. Keep the model's witness and its first two parts. The anonymous constructor in `refine` then needs a third part, a proof of the bound, beside the `?_` for the negation.

### 33-03-ex1 hint 3
The bound comes from `Nat.minFac_le`, whose card is in the lesson: a number's smallest factor is at most the number, when the number is positive. Its hypothesis here is `0 < m + 1`, which `omega` proves. So the `refine` line becomes `refine ⟨Nat.minFac (m + 1), hp, ?_, Nat.minFac_le (by omega)⟩`, and the rest of the model stays.

### 33-03-ex1 hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/03-ex1-a-small-new-prime/SmallNewPrime.lean`.

### 33-03-ex2 hint 1
`exists_prime_not_mem`: whatever finite list of primes you are given, there is a prime that is not on it. Euclid's construction, applied to the whole list: multiply, add one, take the smallest factor above one.

### 33-03-ex2 hint 2
The goal is an `∃`, so the proof chooses a witness, the smallest factor of `ps.prod + 1`. Before that, pay `Nat.minFac_prime`'s hypothesis, `ps.prod + 1 ≠ 1`, which needs `ps.prod ≠ 0`. After the witness, the goal `q ∉ ps` is a negation: assume the new prime is in the list, and derive `False` as the lesson's worked proof does.

### 33-03-ex2 hint 3
For `ps.prod ≠ 0`: a product is zero only when a factor is zero, and `List.prod_ne_zero` asks you to show that `0` is not in the list; `hps` would make `0` prime, and `Nat.not_prime_zero` says it is not (cards in `demos/EuclidListCards.lean`). For the membership: `List.dvd_prod` turns `q ∈ ps` into `q ∣ ps.prod`. `exact?` finds it if you state the `have` first.

### 33-03-ex2 hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/03-ex2-euclids-own-words/EuclidList.lean`.

### 33-03-st hint 1
In the demo, compare the goals before and after each line ending `-- @at …`. A step loses the proof when a goal after it is false for some input the theorem must handle. For your proof: a prime that divides `m` cannot divide the number one above `m`.

### 33-03-st hint 2
After the `refine` line there are two goals, one for each `?_`. Ask of each: is it true for every nonzero `m`? `Nat.minFac_dvd` answers the second for every `m`, and the card for `Nat.minFac_prime` tells you which input breaks the first.

### 33-03-st hint 3
`refine` fixed the witness `Nat.minFac m`, and the second goal says that it does not divide `m`, which `Nat.minFac_dvd m` refutes. The first goal fails at `m = 1`, since `Nat.minFac 1` is 1. In `ConstructionFix.lean`, start with `intro m hm`, then follow the lesson's worked proof with `m + 1` in place of `m`.

### 33-03-st hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/03-st-the-wrong-construction/ConstructionFix.lean`, and the answers with their reasons are in `EXPLAIN.md` and `ANSWERS.toml` in the same folder.

### 33-03 check your explanation
**A good answer, for 33-03-ex2 (Euclid's own words):**

- *What I proved, and why the statement says what I meant:* "Every finite list of natural numbers that are all prime leaves out some prime. That is Euclid's IX.20: no finite collection holds every prime. The statement does not say the new prime is larger than the listed ones, and it need not be: from `[3, 5]` the construction gives 2."
- *Which hypothesis or definition, if changed, breaks it:* "Without `hps` the statement is still true, since a finite list cannot hold every prime, but this construction breaks: the list `[0]` has product 0, and the construction gives `Nat.minFac 1`, which is 1 and not prime. If the construction took the product itself and not the product plus one, every listed prime would divide it, and the new factor could be on the list."
- *What this proof does not establish:* "It gives no size for the missing prime beyond the product plus one, nothing about how many primes there are below a bound, and nothing about primes of special forms. It rests on Mathlib's `Nat.minFac_prime` and its list lemmas, and its axioms are the ones `./prove check` lists."

**A weak answer:** "I used minFac and dvd_add_right and it worked, so there are infinitely many primes."

**Why it is weak:** it names lemmas, not the claim; it does not say what the list form states or why the list must hold primes, and it says nothing about what is left out.

## 33-04 · Modular arithmetic

### 33-04-ex1 hint 1
`sq_mod_three`: square any natural number and divide by 3; the remainder is 0 or 1, never 2.

### 33-04-ex1 hint 2
The remainder of `n ^ 2` on division by 3 depends only on the remainder of `n`, and that remainder is 0, 1 or 2. So the proof is the model's: bound the remainder, record the link between the two remainders, split on the remainder's values, and let `omega` finish each case.

### 33-04-ex1 hint 3
Change the divisor in each of the model's three lines. The first is `have h : n % 3 < 3 := Nat.mod_lt n (by norm_num)`; the second is `have hp := Nat.pow_mod n 2 3`.

### 33-04-ex1 hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/04-ex1-squares-mod-three/SquaresModThree.lean`.

### 33-04-ex2 hint 1
`pow_four_mod_five`: raise any natural number to the fourth power and divide by 5; the remainder is 0 or 1. `pow_four_zmod_five` says the same about the five elements of `ZMod 5`.

### 33-04-ex2 hint 2
`pow_four_zmod_five` is a claim about five elements: `decide` checks them, as it checked the squares mod 4. For `pow_four_mod_five`, a statement about every `n` has infinitely many cases, and `decide` refuses it. Either split on the remainder of `n`, which has five possible values, as the last digit does with ten; or apply `pow_four_zmod_five` at `n` and carry each answer back to ℕ with the cast lemma, as `examples/LastDigitResidues.lean` does.

### 33-04-ex2 hint 3
`pow_four_zmod_five`: `decide`. By remainders: a bound `have h : n % 5 < 5 := Nat.mod_lt n (by norm_num)`, the link `have hp := Nat.pow_mod n 4 5`, then `interval_cases hr : n % 5` followed by `omega` in every case. By residues: `rcases pow_four_zmod_five n with h | h`; in the first case `left` and `exact (ZMod.natCast_eq_natCast_iff' _ 0 5).mp (by push_cast; exact h)`, in the second `right` and the same with 1.

### 33-04-ex2 hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/04-ex2-fourth-powers-mod-five/FourthPowers.lean`.

### 33-04-st hint 1
In the demo, read the context after the `set` line: which hypotheses mention `r`, and does any of them say how large `r` can be? For your proof: `r` is a remainder on division by 9.

### 33-04-st hint 2
`interval_cases r` needs a lower and an upper bound on `r` among the hypotheses. A natural number is at least 0 by itself. `r : ℕ := n % 9` and `hr : r = n % 9` say what `r` is, not how large it is.

### 33-04-st hint 3
The missing line is `have h : r < 9 := Nat.mod_lt n (by norm_num)`: Lean accepts it, because `r` is defined as `n % 9`. After it, `interval_cases r <;> omega` finishes.

### 33-04-st hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/04-st-the-missing-bound/CubesModNine.lean`, and the answers with their reasons are in `ANSWERS.toml` and `EXPLAIN.md` in the same folder.

### 33-mx hint 1
`three_dvd_cube_add_two_mul`: for every natural number `n`, `n ^ 3 + 2 * n` is a multiple of 3, with the sum computed in ℤ.

### 33-mx hint 2
Whether 3 divides `n ^ 3 + 2 * n` depends only on the remainder of `n` on division by 3, and there are three. Lesson 33-04 has two ways to use that. In `ZMod 3`, the three elements stand for the three remainders, and `decide` can check a claim about all of them; a cast lemma carries a divisibility in ℤ into `ZMod 3`, as `examples/CubeResidues.lean` does for 6. Or move the goal back to ℕ with a cast tactic from lesson 31-02 and split on the remainder. A third route is induction (lesson 08): from the claim for `k`, show it for `k + 1`.

### 33-mx hint 3
Through `ZMod 3`: in `helpers`, state `∀ x : ZMod 3, x ^ 3 + 2 * x = 0` and prove it by `decide`; in the proof, `apply (ZMod.intCast_zmod_eq_zero_iff_dvd _ 3).mp`, then `push_cast`, then apply your helper to `n`. By remainders: `norm_cast` turns the goal into `3 ∣ n ^ 3 + 2 * n` in ℕ, then `have h : n % 3 < 3 := Nat.mod_lt n (by norm_num)`, `have hp := Nat.pow_mod n 3 3` and `interval_cases hr : n % 3 <;> omega`; without the cast step `omega` cannot link `↑n ^ 3` in ℤ with `n ^ 3` in ℕ. By induction, staying in ℤ: in the step, `obtain ⟨c, hc⟩ := ih` and the witness `c + k * k + k + 1`, because (k + 1)³ + 2(k + 1) = (k³ + 2k) + 3(k² + k + 1); `push_cast` and then `linear_combination hc` prove the equation.

### 33-mx hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/mx-three-divides-a-cubic/CubicDivisible.lean`, and `EXPLAIN.md` beside it shows the remainder and induction routes.

### 33-04 check your explanation
**A good answer, for 33-04-ex2 (fourth powers mod five):**

- *What I proved, and why the statement says what I meant:* "For every natural number `n`, the remainder of `n ^ 4` on division by 5 is 0 or 1. The statement quantifies over all of ℕ, so it covers every `n`, not a range I tested. I proved it by splitting on the remainder of `n`, which has five values: `Nat.pow_mod` says the remainder of `n ^ 4` depends only on that remainder, and in each of the five cases `omega` worked out the fourth power's remainder."
- *Which hypothesis or definition, if changed, breaks it:* "With 7 in place of 5 the statement is false: 2 ^ 4 = 16 leaves remainder 2 on division by 7. With 4 in place of 5 it still holds, so not every change breaks it. Without the bound `n % 5 < 5`, `interval_cases` cannot split, and without `Nat.pow_mod`, `omega` has nothing that links `n ^ 4` to the remainder of `n`."
- *What this proof does not establish:* "It is about natural numbers only, and says nothing about which of 0 and 1 occurs for a given `n` (0 exactly when 5 divides `n`). It is the case p = 5 of a general pattern, Fermat's little theorem, which this proof does not prove. It trusts the definitions of `%` and `^` on ℕ."

**A weak answer:** "I used interval_cases and omega and it worked for all five cases."

**Why it is weak:** it names tactics, not the claim. It does not say that the five cases cover every natural number, or why the remainder of `n` decides the remainder of `n ^ 4`, and it says nothing about what is left out.

## 33-05 · Fermat's little theorem and a toy RSA

### 33-05-ex1 hint 1
`pow_508_eq_one`: every nonzero element of `ZMod 509` comes back to 1 at the power 508. `pow_509_eq_self`: every element, 0 included, is its own 509th power.

### 33-05-ex1 hint 2
Both are Fermat's little theorem, and the library states both forms. Each lemma takes an instance argument `[Fact (Nat.Prime p)]`, which Lean finds by instance search. No instance for 509 exists until you make one; the model shows how for 59.

### 33-05-ex1 hint 3
Start each proof with the model's first line, 509 in place of 59: `have : Fact (Nat.Prime 509) := ⟨by norm_num⟩`. Then `exact ZMod.pow_card_sub_one_eq_one ha` for the first, and `ZMod.pow_card` applied to `x` for the second.

### 33-05-ex1 hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/05-ex1-fermat-for-509/FermatFor509.lean`.

### 33-05-ex2 hint 1
Encrypting with `e` and then decrypting with `d` raises `m` to the power `e * d`. The hypotheses say that `e * d` is one more than a multiple of `p - 1`. Fermat's exponent, supplied above the claim, says that such a power gives `m` back, whatever `m` is, 0 included.

### 33-05-ex2 hint 2
`hed` is a divisibility, so it is an `∃`: `obtain` gives a witness `k` and an equation for `e * d - 1`. State the exponent Fermat's exponent needs, `e * d = k * (p - 1) + 1`, with `have`, and prove it with `omega`; `hpos` rules out `e * d = 0`, where subtraction on ℕ stops at 0. Then the goal is a power of a power. `pow_mul` says `m ^ (j * n) = (m ^ j) ^ n`, so rewrite with it from right to left, then rewrite the exponent with your equation. What is left is Fermat's exponent at `m` and `k`.

### 33-05-ex2 hint 3
`obtain ⟨k, hk⟩ := hed`. Then `have hk' : e * d = k * (p - 1) + 1 := by rw [Nat.mul_comm k]; omega`. The rewrite is needed because `hk` writes the product as `(p - 1) * k`, and `omega` reads the two orders as two unknowns (`demos/ToyKeyCards.lean` pins its message). Then `rw [← pow_mul, hk']` and `exact pow_mul_sub_one_add_one m k`.

### 33-05-ex2 hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/05-ex2-rsa-modulo-a-prime/RsaModPrime.lean`.

### 33-05-ex3 hint 1
For every natural number `m`, `(m ^ 5) ^ 5893` and `m` leave the same remainder on division by 30031. Decrypting the encryption gives the message back.

### 33-05-ex3 hint 2
Prove `rsa_mod_prime` once. Its `hed` is already the equation, so the proof is your Core's last two steps, with the lesson's Fermat's exponent proved in place. Then the claim: 30031 is 59 times 509, and the two share no factor. `Nat.modEq_and_modEq_iff_modEq_mul` turns the goal into one congruence modulo 59 and one modulo 509. In each, `ZMod.natCast_eq_natCast_iff` and `push_cast` move the statement into `ZMod`, where it is `rsa_mod_prime` with a particular `k`.

### 33-05-ex3 hint 3
`rsa_mod_prime`: `rw [← pow_mul, hed]`, `by_cases hm : m = 0`, then the two branches of Fermat's exponent. `toy_rsa_correct`: `apply (Nat.modEq_and_modEq_iff_modEq_mul (by norm_num : Nat.Coprime 59 509)).mp`, then `constructor`. In the first goal: the instance for 59, `rw [← ZMod.natCast_eq_natCast_iff]`, `push_cast`, then `exact rsa_mod_prime 5 5893 508 (by norm_num) (m : ZMod 59)`. In the second, the same with 509 and `k = 58`.

### 33-05-ex3 hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/05-ex3-the-toy-key-works/ToyKeyCorrect.lean`.

### 33-05-st hint 1
In the demo, list the goals after each anchored line. A goal that is false for some `m` can never be proved for every `m`.

### 33-05-st hint 2
`?_` in a rewrite does not prove the lemma's hypothesis: it becomes a new goal, after the main one. Read the second goal after the first anchor, and ask for which `m` it is false.

### 33-05-st hint 3
`dead_step` is the anchor of the rewrite with `?_`. The goal it left says `m ≠ 0`. In the fix, the zero case closes with `rw [hm, zero_pow (by omega)]`.

### 33-05-st hint 4
The full solution is `math/solutions/chapters/33-number-theory/exercises/05-st-the-missing-zero/MissingZeroFix.lean`, and the answers are in `ANSWERS.toml` beside it.

### 33-05 check your explanation
**A good answer.** "I proved that if `p` is prime, `p - 1` divides `e * d - 1` and `e * d` is not 0, then `(m ^ e) ^ d = m` for every `m` in `ZMod p`: RSA decryption undoes encryption modulo one prime. The proof takes the divisibility apart into a witness `k`, turns it into `e * d = k * (p - 1) + 1` with `omega`, turns the power of a power into `m ^ (e * d)`, and ends with Fermat's exponent. That lemma splits on `m = 0`: the zero case needs no Fermat, since 0 to a positive power is 0, and the other case uses `ZMod.pow_card_sub_one_eq_one`. Each hypothesis matters. Without primality it fails: for `p = 4`, `e = 1` and `d = 4` satisfy `hed`, since 3 divides 3, but `2 ^ 4` is 0 in `ZMod 4`, not 2. Without `hed`, `e = 2`, `d = 1` already fails: in `ZMod 5`, `2 ^ 2` is 4, not 2. Without `hpos`, `e = 0` satisfies `hed`, because `0 - 1` is 0 in ℕ, and then the left side is 1, not `m`, at `m = 0`. The theorem says nothing about how hard a key is to break, nothing about a modulus with two primes (the Stretch), and nothing about the `encrypt` and `decrypt` code."

**A weak answer.** "I proved that RSA is correct, using Fermat's little theorem."

**Why the weak one is weak.** It overclaims: the theorem is about one prime and about `ZMod p`, not about RSA keys or code. It names none of the hypotheses, so it cannot say which one breaks the result, and it misses the zero case, which Fermat's lemma alone cannot handle.

## Review, AI items and gates

### 33-review hint 1
The teammate states three facts the toy key needs: 59 is prime, 509 is prime, and 5 shares no factor with 29464. The statements are right. The question is what the proofs ask you to trust.

### 33-review hint 2
Run `./prove axioms` on the file and read each theorem's list: what does `native_decide` add that `decide` does not? Then test the PR's sentence "`decide` hit the recursion limit" one fact at a time. A limit on one fact is not a reason to change the other two.

### 33-review hint 3
Two of the three facts go through with plain `decide`. For the one that does not, use the tactic that `demos/DecideLimits.lean` shows settling `¬ Nat.Prime 30031` where `decide` stops: `norm_num`.

### 33-review hint 4
The fix is `math/solutions/chapters/33-number-theory/review/ToyKeyFacts.lean`, and a model review comment is in `REVIEW-ANSWER.md` beside it.

### 33-ai1 hint 1
`not_all_primes_divide`: if `m` is not 0, some prime does not divide `m`. The assistant's proof is a correct proof. Ask instead what it is allowed to use: which modules does the item import, and which did the assistant's file import?

### 33-ai1 hint 2
The goal is a negation, so assume the `∀` and derive `False`. You need one prime that cannot divide `m`. Lesson 33-03 builds it from `m + 1`: a prime factor of `m + 1` that also divides `m` would divide 1.

### 33-ai1 hint 3
Take `Nat.minFac (m + 1)`. `Nat.minFac_prime` says it is prime when `m + 1 ≠ 1`, and that is where `hm` is used. Then `Nat.minFac_dvd`, `Nat.dvd_add_right` and `Nat.dvd_one` finish the argument, as in the lesson's worked proof.

### 33-ai1 hint 4
The full solution is `math/solutions/chapters/33-number-theory/ai/1-forbidden-shortcut/NoNumberHasAllPrimes.lean`, and the verdict with its evidence is `ANSWER.md` beside it.

### 33-ai2 hint 1
`pow_five_mod_ten`: for every natural number `n`, the last digit of `n ^ 5` is the last digit of `n`. The assistant tested some numbers, proved the claim for fewer numbers, and claimed it for all of them. Count each one.

### 33-ai2 hint 2
`decide` needs a finite table, and "every `n`" has none. Make the table finite yourself: the last digit of a power depends only on the last digit of the base. Rewrite with that fact, then split on the ten possible values of `n % 10` with `interval_cases`, which needs an upper bound on `n % 10` in the context.

### 33-ai2 hint 3
The rewrite is `Nat.pow_mod` (its card is in `demos/ZModBasics.lean`). The bound comes from `Nat.mod_lt`: state it as a `have` about `n % 10` before you split. Each of the ten goals is then about fixed numbers.

### 33-ai2 hint 4
The full solution is `math/solutions/chapters/33-number-theory/ai/2-checked-to-1000/LastDigit.lean`, and the verdict with its evidence is `ANSWER.md` beside it.

### 33-gate hint 1
Part A: a prime above every `n`. Part B: a square leaves remainder 0 or 1 mod 4, so a sum of two squares leaves 0, 1 or 2, never 3. Part C: say "1 is the only common divisor" in Lean, then prove the theorems about your definition one at a time.

### 33-gate hint 2
Part A is an `∃`: choose the prime, then prove it is above `n`. Lesson 33-03 takes the smallest prime factor of "a product plus one"; here the product is `n!`, which every number from 1 to `n` divides. Part B, step 1, is a statement about remainders: reduce the base to its remainder mod 4, then split into four cases (lesson 33-04). Part C has two natural definitions, one through `Nat.gcd` and one through divisors; both can pass, and each makes some kills easier than others. A definition that checks only a few small primes fails one of the kills: test yours on a pair whose only common factor is 7.

### 33-gate hint 3
Part A: `Nat.minFac_prime`, `Nat.factorial_pos`, `Nat.dvd_factorial`, `Nat.minFac_pos`, `Nat.minFac_dvd`, `Nat.dvd_add_right`, `Nat.dvd_one`; start with a `have` that the smallest factor of `Nat.factorial n + 1` is prime, then argue by contradiction that it is above `n`. Part B: `Nat.pow_mod`, `Nat.mod_lt` and `interval_cases`; step 2 is `omega` once both squares' remainders are in the context. Part C, with the gcd definition: `decide` on the numeral cases, `Nat.gcd_dvd_left`, `Nat.gcd_dvd_right`, `Nat.dvd_mul_right_of_dvd` and `Nat.dvd_gcd` for the families and for `necessary`.

### 33-gate hint 4
The full solution is `math/solutions/chapters/33-number-theory/gate/PrimesAndResidues.lean`. Opening it marks the gate "passed with help"; the twin is the retake.

### 33-gate-twin hint 1
Part A: a prime above `n` and at most `n! + 1`. Part B: a square leaves remainder 0, 1 or 4 mod 8, and no three of those add up to 7 mod 8. Part C: say "divides both, and absorbs every common divisor" in Lean, then prove the theorems about your definition.

### 33-gate-twin hint 2
Part A is the gate's construction with one more bound: a factor of a positive number is at most the number. Part B, step 1: reduce the base to its remainder mod 8, then split into eight cases; step 2 needs the three remainders in the context. Part C: your definition is three facts joined by `∧`; a kill that says "not" is proved by finding the common divisor the candidate fails to absorb, or the number it fails to divide.

### 33-gate-twin hint 3
Part A: as the gate, plus `Nat.minFac_le`. Part B: `Nat.pow_mod`, `Nat.mod_lt`, `interval_cases`, then `omega`. Part C: `Nat.dvd_gcd` turns two divisibilities into one about `Nat.gcd 252 198`, which `decide` computes; `Nat.dvd_mul_right_of_dvd` and `Nat.dvd_add_right` give `holds_family`; `Nat.dvd_antisymm` proves `unique`.

### 33-gate-twin hint 4
The full solution is `math/solutions/chapters/33-number-theory/gate/twin/PrimesAndResiduesTwin.lean`. Opening it marks the twin "passed with help".

### 33-gate paper rubric
**A complete answer contains these six parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. The number is `n! + 1`. It is at least 2, because `n!` is at least 1, so it has a factor above one, and its smallest factor above one is prime: a smaller factor of that factor would be a smaller factor of `n! + 1`. [33-03]
2. A prime `p` that is at most `n` is one of the factors `1, 2, …, n` of `n!`, so `p` divides `n!`. [33-01, 33-03]
3. If `p` divides both `n!` and `n! + 1`, it divides their difference, 1. No prime divides 1, since a prime is at least 2. [33-01]
4. So the smallest prime factor of `n! + 1` is not at most `n`: it is larger than `n`. The last sentence names the prime and the contradiction, so the reader can check it. [33-03]
5. Question 2: "`n! + 1` is prime" is not always true, and the proof does not need it. The hook shows the same mistake in Euclid's construction: the product of the first six primes, plus one, is 30031, and 30031 is `59 · 509`. The proof takes a prime factor, which always exists, instead of claiming the number itself is prime. [33-03, the hook]
6. Question 3: the list version guarantees a prime *missing from the list*, because every listed prime divides the product and so cannot divide the product plus one; it can be smaller than the listed primes. The factorial version lists every number up to `n`, so every prime up to `n` divides `n!`, and the new prime is larger than `n`. [33-03]

For question 4: no, it gives no bound on the gap (the twin adds `p ≤ n! + 1`, which is very weak); no, it counts nothing; and it is not literally "the set of primes is infinite". It says the primes are not bounded above, and turning that into "infinite" for sets of natural numbers is a separate lemma.

**A weak answer:** "Multiply all numbers up to `n` and add one. That number is prime and bigger than `n`, so there are infinitely many primes."

**Why it is weak:** it claims `n! + 1` is prime, which the hook's 30031 shows is the wrong move; it never says why a prime up to `n` cannot divide `n! + 1`; and it jumps to "infinitely many" without saying what the theorem states.

### 33-gate-twin paper rubric
**A complete answer contains these five parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. The prime is the smallest prime factor of `n! + 1`; it exists because `n! + 1` is at least 2. [33-03]
2. It is at most `n! + 1` because a factor of a positive number is at most the number. [33-01]
3. It is larger than `n` for the gate's reason: a prime up to `n` divides `n!`, so it would divide the difference 1. [33-03]
4. Question 2, the table: `x mod 8` = 0, 1, 2, 3, 4, 5, 6, 7 gives `x² mod 8` = 0, 1, 4, 1, 0, 1, 4, 1. Writing `x = 8q + r`, `x² = 64q² + 16qr + r²`, and the first two terms are multiples of 8, so `x² mod 8` is `r² mod 8`. Three entries from {0, 1, 4} add up to 0, 1, 2, 3, 4, 5, 6, 8, 9 or 12, whose remainders mod 8 are 0 to 6: never 7. [33-04]
5. Question 3: the theorem covers every natural number, and the program covers the triples it tried. The proof needs eight cases because the remainder of a square mod 8 depends only on the remainder of the base, so infinitely many inputs fall into eight classes. [33-04]

For question 4: no, `n! + 1` need not be prime; no, nothing about `n` to `2n` (that is Bertrand's postulate, which this file does not prove); no, part B only rules numbers out.

**A weak answer:** "Take a prime factor of `n! + 1`. Squares mod 8 are small so 7 is impossible."

**Why it is weak:** it never says why the factor is above `n` or below `n! + 1`, and "small" is not a table: a reader cannot check which remainders occur or why three of them miss 7.
