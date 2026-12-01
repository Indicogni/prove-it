<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Worked example, option (b): three sum identities and a divisibility lemma

This is a complete capstone for option (b), written the way a learner would write it: first the reading of the task, then the proofs in the order they were found, then the four documents. If you chose option (a), read all of it before you start. If you chose option (b), this is hint 4.

The reference file is `solutions/capstones/essentials/sums/Sums.lean`. Every Lean block below is copied from it.

## 1. Reading the task

Each identity is a claim about every `n`. A few `#eval` lines in a scratch file showed them holding at small values, which is worth doing before any proof: it catches a typo in a closed form in seconds. It also showed why each identity has a wrong version beside it. Worked out from its definition, `oddSumSlip` is 0, 0, 1, 4, 9 at `n = 0` to `4`, the squares shifted by one place, and an identity checked only at `n = 0` would pass it. The kills are there so that each identity is visibly about the right sum: a statement that held for the wrong sum too would say less than it seems to.

## 2. The identities

**`geo_closed`** was first written with `simp only [geo, pow2]` on the goal alone, then `omega`. It failed. In the step, the goal unfolded all the way down to `pow2 k`, while the induction hypothesis still said `geo k + 1 = pow2 (k + 1)`: to `omega`, `pow2 k` and `pow2 (k + 1)` are two unrelated atoms (an atom is a term `omega` treats as an unknown number, lesson 10-02). Unfolding in the hypothesis too, with `at ih ⊢`, puts both in terms of `pow2 k`:

```lean src=solutions/capstones/essentials/sums/Sums.lean
  induction n with
  | zero => decide
  | succ k ih =>
    simp only [geo, pow2] at ih ⊢
    omega
```

**`stepSum_closed`** failed the same way at first, for a different reason: after unfolding `stepSum`, both sides hold products such as `(k + 1 + 1) * (3 * (k + 1) + 2)`, and `omega` sees each product as an atom. The goal's product and the hypothesis's product are different atoms, so the arithmetic that relates them is invisible. Multiplying out, in both places, is the move of lesson 10-05:

```lean src=solutions/capstones/essentials/sums/Sums.lean
    simp only [stepSum, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at ih ⊢
```

After it, the products that remain have the same form on both sides, and `omega` finishes. For `oddSum_closed` the same lemmas, with `oddSum` in place of `stepSum`, are needed on the goal only: its induction hypothesis, `oddSum k = k * k`, has no sum of a successor to unfold and no product to multiply out.

```lean src=solutions/capstones/essentials/sums/Sums.lean
    simp only [oddSum, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul]
```

On paper the induction step of `stepSum_closed` is: `2 · stepSum (k + 1) = 2 · (3(k + 1) + 1) + 2 · stepSum k = 6k + 8 + (k + 1)(3k + 2) = 3k² + 11k + 10 = (k + 2)(3k + 5)`, which is `(n + 1)(3n + 2)` at `n = k + 1`. Lean's version is the same computation, with `omega` doing the last two equalities once the products are multiplied out.

## 3. The kills

Each kill assumes the identity for every `n`, picks one `n`, and lets `simp` compute both sides there:

```lean src=solutions/capstones/essentials/sums/Sums.lean
theorem oddSumSlip_killed : ¬ ∀ n, oddSumSlip n = n * n := by
  -- >>> GAP g6 (capstone): find one `n` where the two sides differ; what is `2 * 0 - 1`?
  intro h
  have h1 := h 1
  simp [oddSumSlip] at h1
  -- <<< GAP g6
```

`n = 0` would not do here: both sides are 0. At `n = 1`, `oddSumSlip 1` is `(2 * 0 - 1) + 0`, and on `Nat` subtraction stops at zero, so `2 * 0 - 1` is 0, not −1 (lesson 12-03). The slip hides behind a junk value, and the paper reading of the wrong sum (−1 + 0) is not what Lean computes. `geoSkipFirst` and `stepSumFromZero` are killed at `n = 0`.

## 4. The divisibility lemma

`three_dvd_geo` is about an odd `k`, and the induction wants a variable that counts the odd numbers. The first plan was to write `k` as `2 * (k / 2) + 1` and do the induction on `k / 2`. Lean accepts `induction k / 2`, but only by quietly replacing `k / 2` with a new variable, which is a move the Essentials path does not teach, and the capstone does not allow it. The honest version states the claim about a variable first, as a helper lemma in the `helpers` region:

```lean src=solutions/capstones/essentials/sums/Sums.lean
theorem three_dvd_geo_odd (m : Nat) : 3 ∣ geo (2 * m + 1) := by
  induction m with
  | zero => exact ⟨1, by decide⟩
  | succ m ih =>
    obtain ⟨c, hc⟩ := ih
    have e : 2 * (m + 1) + 1 = 2 * m + 1 + 1 + 1 := by omega
    rw [e]
    simp only [geo, pow2] at hc ⊢
    exact ⟨4 * pow2 (2 * m) + c, by omega⟩
```

The new quotient came from paper. Write `P` for `pow2 (2m)` and `G` for `geo (2m)`. The hypothesis, unfolded, says `2P + G = 3c`. The goal, unfolded, is `geo (2m + 3) = 8P + 4P + 2P + G = 14P + G`, and `14P + G = 12P + (2P + G) = 12P + 3c = 3 · (4P + c)`. So the quotient is `4P + c`, and `omega` checks the arithmetic.

The rewrite `e` is there because `simp` unfolds `geo` only at an index of the form `something + 1`, and `2 * (m + 1) + 1` has that form once, not three times.

The lemma itself is then three lines. From `hk : k % 2 = 1`, `omega` proves `k = 2 * (k / 2) + 1`; `rw` puts that into the goal, and the helper applies at `k / 2`:

```lean src=solutions/capstones/essentials/sums/Sums.lean
  have hk2 : k = 2 * (k / 2) + 1 := by omega
  rw [hk2]
  exact three_dvd_geo_odd (k / 2)
```

The witness applies the lemma at `k = 5` (`5 % 2 = 1` by `decide`), and `three_dvd_geo_needs_odd` kills the statement without its hypothesis at `k = 0`, where `geo 0 = 1`.

`./prove axioms` on the finished file lists only standard axioms for every theorem.

## 5. The documents

### STATEMENTS.md (all nine blocks)

### `geo_closed`

- **In English:** for every natural number `n`, the powers of 2 from 1 up to `2^n` add up to one less than `2^(n + 1)`.
- **In Lean:** `theorem geo_closed (n : Nat) : geo n + 1 = pow2 (n + 1)`
- **Wrong version it rejects, or witness:** `geoSkipFirst`, the same sum without its first term, 1; `geoSkipFirst_killed` proves the identity false for it at `n = 0`.
- **Why that wrong version is plausible:** a sum of powers is often started at `2^1` by habit, or a loop counter starts at 1; every value is then off by exactly 1, which a quick look at large `n` does not show.

### `geoSkipFirst_killed`

- **In English:** it is not true that, for every `n`, the sum without its first term plus 1 is `2^(n + 1)`.
- **In Lean:** `theorem geoSkipFirst_killed : ¬ ∀ n, geoSkipFirst n + 1 = pow2 (n + 1)`
- **Wrong version it rejects, or witness:** this theorem is the kill of `geoSkipFirst` by `geo_closed`'s statement, at `n = 0`, where the left side is 1 and the right side 2.
- **Why it is here:** it shows that `geo_closed` is about the sum that starts at 1: a statement that held for both sums would not say which one was meant.

### `stepSum_closed`

- **In English:** for every natural number `n`, twice the sum `1 + 4 + 7 + … + (3n + 1)` equals `(n + 1)(3n + 2)`.
- **In Lean:** `theorem stepSum_closed (n : Nat) : 2 * stepSum n = (n + 1) * (3 * n + 2)`
- **Wrong version it rejects, or witness:** `stepSumFromZero`, the sum `0 + 3 + 6 + …` that starts the progression at 0; `stepSumFromZero_killed` proves the identity false for it at `n = 0`.
- **Why that wrong version is plausible:** "start at 1, step by 3" is often written as `3 * k` instead of `3 * k + 1`; every later term is then off by one, and the sum by `n + 1`.

### `stepSumFromZero_killed`

- **In English:** it is not true that, for every `n`, twice the sum `0 + 3 + 6 + … + 3n` equals `(n + 1)(3n + 2)`.
- **In Lean:** `theorem stepSumFromZero_killed : ¬ ∀ n, 2 * stepSumFromZero n = (n + 1) * (3 * n + 2)`
- **Wrong version it rejects, or witness:** this theorem is the kill of `stepSumFromZero`, at `n = 0`, where the left side is 0 and the right side 2.
- **Why it is here:** it shows that `stepSum_closed` pins down where the progression starts.

### `oddSum_closed`

- **In English:** for every natural number `n`, the first `n` odd numbers add up to `n²`.
- **In Lean:** `theorem oddSum_closed (n : Nat) : oddSum n = n * n`
- **Wrong version it rejects, or witness:** `oddSumSlip`, which writes the `k`-th odd number with its index one too small; killed at `n = 1`.
- **Why that wrong version is plausible:** an index that starts at 0 in one place and at 1 in another is the most common slip in a sum; here it also passes through a junk value.

### `oddSumSlip_killed`

- **In English:** it is not true that, for every `n`, the slipped sum of odd numbers equals `n²`.
- **In Lean:** `theorem oddSumSlip_killed : ¬ ∀ n, oddSumSlip n = n * n`
- **Wrong version it rejects, or witness:** this theorem is the kill of `oddSumSlip`, at `n = 1`, where the slipped sum is `2 * 0 - 1 = 0` on `Nat` and `n²` is 1.
- **Why it is here:** at `n = 0` both sides are 0, so a check there would pass the slipped sum; the kill needs the first input where the junk value shows.

### `three_dvd_geo`

- **In English:** for every odd natural number `k`, 3 divides `1 + 2 + 4 + … + 2^k`.
- **In Lean:** `theorem three_dvd_geo (k : Nat) (hk : k % 2 = 1) : 3 ∣ geo k`
- **Wrong version it rejects, or witness:** witness `three_dvd_geo_witness`, `k = 5`; and `three_dvd_geo_needs_odd` shows that the statement without `hk` is false, at `k = 0`.
- **Why the witness matters:** a hypothesis written as `k % 2 = 2`, a plausible typo, could never hold, and the theorem would be about no number at all (lesson 12-02). The witness rules that out.

### `three_dvd_geo_witness`

- **In English:** 3 divides `1 + 2 + 4 + 8 + 16 + 32`, and `three_dvd_geo` proves it.
- **In Lean:** `theorem three_dvd_geo_witness : 3 ∣ geo 5`, whose proof applies `three_dvd_geo 5`
- **Wrong version it rejects, or witness:** this theorem is the witness: `k = 5` satisfies `k % 2 = 1`.
- **Why it is here:** a proof of `3 ∣ geo 5` by `decide` would say nothing about the lemma. Applying the lemma shows that its hypothesis holds for a real number, so the lemma is not vacuous.

### `three_dvd_geo_needs_odd`

- **In English:** it is not true that 3 divides `geo k` for every `k`.
- **In Lean:** `theorem three_dvd_geo_needs_odd : ¬ ∀ k, 3 ∣ geo k`
- **Wrong version it rejects, or witness:** this theorem is the kill of the statement with its hypothesis dropped.
- **Why it is here:** it shows the hypothesis is needed, so `three_dvd_geo` is not a weaker form of a claim that holds for every `k`.

### CONTRACT.lean

The option (b) section of the template: `pow2` supplied, `geo`, `stepSum` and `oddSum` with `sorry` bodies, and the four statements. Each closed form fixes the value of its sum at every `n`, so an implementer cannot return wrong numbers. An implementer can, though, compute the closed form directly, for example `geo n := pow2 (n + 1) - 1`, with no sum anywhere, and meet the contract. Whether that matters depends on why you wanted the sum.

### DECISIONS.md

| Choice | Why | An alternative, and what it would change |
|---|---|---|
| The numbers are `Nat` | sums of natural numbers, and `omega` decides linear arithmetic over `Nat` | `Int`: the same identities, and `2 * k - 1` would mean what it says on paper |
| `pow2` is defined in the file | its step, `pow2 (n + 1) = 2 * pow2 n`, holds by definition, so `simp only [pow2]` unfolds it | `2 ^ n`: its step needs a library lemma about `^` that the course has not introduced |
| Each sum is a recursive function | the recursion is the sum written left to right, and induction mirrors it (lesson 08-01) | a fold over a list of terms: the same values, and the proofs would need list lemmas |
| `stepSum`'s closed form is multiplied by 2 | it avoids `/`, which rounds down on `Nat` | `stepSum n = (n + 1) * (3 * n + 2) / 2`: true, since the product is even, but harder to prove and often misread |
| The hypothesis is `k % 2 = 1` | it is decidable, so a witness is one `decide` | `∃ m, k = 2 * m + 1`: equivalent, and closer to how the proof uses it |

Edge cases:

| Input | What the statement says there | Meant? |
|---|---|---|
| `n = 0` | `geo 0 + 1 = 2`, `2 * stepSum 0 = 2`, `oddSum 0 = 0` | yes: one term, one term, and the empty sum |
| the `- 1` in `oddSum` | `2 * (n + 1) - 1` is never below 1, so the subtraction never stops at zero | yes; in `oddSumSlip` it does stop, at `n = 1` |
| `k` even in `three_dvd_geo` | the statement says nothing | yes; `three_dvd_geo_needs_odd` shows the hypothesis cannot be dropped: the statement fails at `k = 0` |

**Not proved.**

- That `pow2 n` is `2 ^ n`. Nothing here connects the file's `pow2` to the library's `^`.
- Anything about `Int`, or about sums that start elsewhere.
- How fast the functions run: `geo` recomputes `pow2` at every step, so its running time grows with the square of `n`.
- That compiled code agrees with the definitions, or that the numbers fit in a machine word: `Nat` has no overflow, a 64-bit integer does.

### MEMO.md

**What I proved.** For every `n`, the three closed forms hold, and each one is false for a sum with one slip; for every odd `k`, 3 divides `geo k`, the hypothesis can hold, and it cannot be dropped. Evidence: `./prove check --capstone essentials` (once available), and `./prove axioms capstones/essentials/sums/Sums.lean`, which lists only standard axioms.

**The evidence table, for this option.**

| Method | What it covers here | What it leaves |
|---|---|---|
| `#eval` on `n = 0` to `4` | those values | every other `n` |
| `decide` | the base cases and `5 % 2 = 1` | nothing for those closed facts |
| `native_decide` (not used) | would have checked the same closed facts by running compiled code | it adds an axiom that records trust in the compiler, and graded work refuses it; `decide` was enough here |
| `omega` | each step's linear arithmetic, once the products are multiplied out | nothing for those steps |
| the kernel-checked theorems | the identities for every `n`, the lemma for every odd `k` | whether these are the sums someone needed; `pow2` versus `^`; compiled code |
| the kills | that each identity rejects its slipped sum | slips nobody wrote down |

**The audit (format only).** The capstone's audit part is the same for every learner, so this example shows the format on the sorting pull request of lesson 12-06 (`insertionSort_running` in `chapters/12-honest-statements/examples/AuditSteps.lean`).

- Verdict: reject.
- Evidence: the "no" is at question 1, found by reading. The pull request's theorem line, `theorem insertionSort_running : SortsTo [3, 1, 2, 1] (insertionSort [3, 1, 2, 1])`, beside the agreed `∀ xs, SortsTo xs (insertionSort xs)`: one input where every input was agreed. What makes the "no" decisive is a kill in the same file: `runningSort_running` shows that a sort which ignores its input passes the pull request's statement, and `runningSort_not_sorts` shows that the agreed statement rejects that sort at `[2, 1]`. `./prove check chapters/12-honest-statements/examples/AuditSteps.lean` shows that both theorems are proved. Its output is "goal met: pass": it shows the kill is a theorem, not the verdict. A question-1 "no" has no command of its own (lesson 12-06), so the review gives the input that shows it.
- Tag: `tests-not-proof`, a check on some inputs offered as a proof for all of them. It is the tag of the AI items `00-ai1` and `08-ai1`, and `audit/README.md` lists it with the other tags.
- The other questions: hypotheses, junk, axioms and constructs are all "yes" (the file uses standard axioms only), so no later command shows a "no"; the review notes say so.

**The hand-off, for my own contract.** An agent given my `CONTRACT.lean` must return functions with the right values: each closed form fixes the value of its sum at every `n`. It could return `geo n := pow2 (n + 1) - 1`, the closed form computed directly with no sum anywhere, and meet every statement. No theorem I add can rule that out. A Lean statement is about the values a function returns, not about how it computes them, and the closed-form `geo` has the same values as the summing one, so it satisfies every true statement about the summing one, the recursive equation `geo (n + 1) = pow2 (n + 1) + geo n` included. What I would tighten: if the sum's shape matters, for example because the function is meant to model a loop, the contract should supply `geo`'s definition, locked as in the capstone's own file, rather than leave it to the implementer. It could also return a `geo` that takes far longer than needed; a statement about values cannot catch that either.

**What I learned from Lean.** `omega` failed twice for the same kind of reason, unrelated atoms: in `geo_closed` because the hypothesis was not unfolded, in `stepSum_closed` because the products were not multiplied out. Reading the atoms in the failure message is what showed the difference. Library facts: `Nat.mul_add`, `Nat.add_mul`, `Nat.mul_one` and `Nat.one_mul`, from lesson 07-02, each checked with `#check`; no fact about `^` or `%` was needed, because `pow2` is defined in the file and `omega` handles `%` by a numeral.

## 6. Scoring this example against the rubric

No cap applies. Scores: `reading-goals` 3 (two stuck steps, each with what the failure showed); `intent` 3; `evidence` 3 (the table covers every method of the course's table, `native_decide` included, in this option's terms); `adversarial-inputs` 3 (`n = 0`, the junk value in the slipped sum, and even `k`); `abstraction` 3; `acceptance` 3 (every statement has its kill or its witness, and the hand-off names what the contract cannot rule out, why no statement can, and what to do instead); `search` 3 (each fact is named, checked with `#check`, and the memo says why no other was needed). Total 21.

These scores cover the option and its documents. The example does not audit the agent's package, so the audit's share of `evidence` and `acceptance` (the verdict line on the package, a wrong `toClock`) is scored on your own audit, against the rubric row.
