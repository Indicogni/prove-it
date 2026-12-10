---
id: 23-04
title: Safe midpoint, safe compare
minutes: 42
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [">>>", Bool.and_eq_true, decide_eq_true_eq]
requires: []
lens: both
lab: proof-theater
lab_model: 23-bits/examples/SafeCanAfford
figures: [I135, I2303]
recall: [23-01-b, 23-02-a, 12-03-b]
skills: [adversarial-inputs, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `omega` does with a comparison of `UInt64` words ({{lesson 23-01}}), why `decide` cannot check a claim about every pair of 64-bit words ({{lesson 23-02}}), and why a guard such as `a ≠ 0` belongs in a statement ({{lesson 12-03}}). The last one matters most today. Both repairs in this lesson are correct only behind a guard, and the proofs show exactly where each guard is used.

## COMMIT

Two pieces of code broke in {{lesson 23-02}}. The payments check `canAfford` approved a price of `0xFFFF_FFFF_FFFF_FFFF` plus a fee of 2 for a balance of 100, because the sum wrapped. The midpoint `(lo + hi) / 2` of a binary search over the byte offsets of a large log file left the range `lo` to `hi` near the top of the 64-bit range, for the same reason. Today you repair both, and prove the repairs for every input.

On `UInt64`, `/` divides and rounds down, as on `Nat` (`UInt64.toNat_div`, {{lesson 23-01}}). {{lesson 23-03}} proved `lo + (hi - lo) / 2` safe with `bv_decide`. Two other midpoints avoid the sum `lo + hi` as well.

```commit
id: a
kind: choice
prompt: Three midpoints that never compute `lo + hi`: `lo + (hi - lo) / 2`, `hi - (hi - lo) / 2` and `lo / 2 + hi / 2`. Which stay between `lo` and `hi` for every pair of `UInt64` words with `lo ≤ hi`?
choice: z | `lo + (hi - lo) / 2` and `hi - (hi - lo) / 2` | correct
choice: x | Only `lo + (hi - lo) / 2`; the other two can leave the range | misc=mid-from-top-unsafe
choice: y | `lo + (hi - lo) / 2` and `lo / 2 + hi / 2` | misc=halve-first-safe
choice: w | All three: none of them computes the sum that wraps | misc=halve-first-safe
feedback: z | Right. With `lo ≤ hi`, the gap `hi - lo` cannot wrap, and half of it is at most the gap: adding it to `lo` cannot pass `hi`, and taking it from `hi` cannot pass below `lo`. Halving first loses remainders.
feedback: x | Subtracting from `hi` is as safe as adding to `lo`: half the gap is at most the gap, so `hi` minus it is at least `hi` minus the gap, which is `lo`. Nothing wraps, because the amount taken away is at most `hi`.
feedback: y | Nothing wraps there, that part is true: each half is below `2 ^ 63`. But each halving rounds down and drops a remainder of 0 or 1, and two odd ends lose both. For `lo = hi = 1` the result is 0, below `lo`.
feedback: w | `lo / 2 + hi / 2` never wraps, but each halving rounds down and drops a remainder of 0 or 1. With both ends odd, both remainders are lost: for `lo = hi = 1` the result is 0, below `lo`.
```

The second repair is for the payments check. Each candidate below avoids the wrapped sum `cost + fee` in its own way.

```commit
id: b
kind: choice
prompt: Which check says `true` exactly when the price plus the fee, as natural numbers, is at most the balance, for every balance, price and fee?
choice: x | `fee ≤ bal - cost` | misc=subtraction-is-safe
choice: y | `cost ≤ bal && fee ≤ bal - cost` | correct
choice: z | `cost ≤ bal && cost + fee ≤ bal` | misc=guard-one-operand
feedback: x | A subtraction of words wraps too. When the price is above the balance, `bal - cost` wraps to `2 ^ 64 - (cost - bal)`, which is near `2 ^ 64` when the gap is small, and almost every fee is below it.
feedback: y | Right. The first test makes `bal - cost` an honest difference; the second compares the fee with what is left. No sum is computed.
feedback: z | The guard covers the price, not the fee. A fee near `2 ^ 64` makes `cost + fee` wrap to a small number even when `cost ≤ bal` holds.
```

## LAB

Both commits are settled by Lean below the lab: a proof or a counterexample for each candidate, as `#eval` and `bv_decide` print them. First the lab. It steps through the proof that the right check of commit b means what it should:

```lean src=chapters/23-bits/examples/SafeCanAfford.lean
def safeCanAfford (bal cost fee : UInt64) : Bool := cost ≤ bal && fee ≤ bal - cost

theorem safeCanAfford_iff (bal cost fee : UInt64) :
    safeCanAfford bal cost fee = true ↔ cost.toNat + fee.toNat ≤ bal.toNat := by
```

:::lab proof-theater model=23-bits/examples/SafeCanAfford caption="What you're looking at: safeCanAfford_iff proved one tactic at a time, with Lean's own goals after each step; the proof splits on the guard cost ≤ bal and moves every fact about words to Nat."
Before each step, find every hypothesis and every part of the goal that still compares two `UInt64` words. Which step makes the last one disappear in the first case? Which step uses the guard `h`, and what for? In the second case, `omega` closes a goal that still holds a word inside `.toNat`: why is that enough?
:::

:::reveal a
"`lo + (hi - lo) / 2` and `hi - (hi - lo) / 2`". The first is proved in `demos/BvDecideFootprint.lean` ({{lesson 23-03}}). The second subtracts half the gap from the top, and `bv_decide` proves it for every pair with `lo ≤ hi` (`demos/MidFromTop.lean`). On the pair near the top of the range that broke `(lo + hi) / 2` in {{lesson 23-02}}, it gives a value between the two:

```lean src=chapters/23-bits/demos/MidFromTop.lean
/-- info: 18446744073709551607 -/
#guard_msgs in
#eval midTop 0xFFFF_FFFF_FFFF_FFF0 0xFFFF_FFFF_FFFF_FFFE

theorem midTop_in_range (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midTop lo hi ∧ midTop lo hi ≤ hi := by
  unfold midTop
  bv_decide
```

The two safe midpoints differ by one when the gap is odd: one rounds the average down, the other up. Halving first fails. It loses two remainders when both ends are odd. `demos/HalveFirst.lean` checks one small pair by hand and then asks `bv_decide` about every 64-bit pair:

```lean src=chapters/23-bits/demos/HalveFirst.lean
/-- info: 0 -/
#guard_msgs in
#eval midHalves 1 1

/--
error: The prover found a counterexample, consider the following assignment:
hi = 18446744073709551615
lo = 18446744073709551615
-/
#guard_msgs in
theorem midHalves_in_range (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midHalves lo hi ∧ midHalves lo hi ≤ hi := by
  unfold midHalves
  bv_decide
```

The solver's pair is the largest word twice. It is odd, so each half drops a 1, and the result is one below `lo`. REASON proves the first safe midpoint a second way, with the standard axioms only.
:::

:::reveal b
`cost ≤ bal && fee ≤ bal - cost` is right; the lab proves it. Each wrong choice has a triple that it approves although the price plus the fee is more than the balance. Without the guard, the subtraction wraps (`demos/SubtractUnguarded.lean`):

```lean src=chapters/23-bits/demos/SubtractUnguarded.lean
/-- info: 18446744073709551516 -/
#guard_msgs in
#eval (100 : UInt64) - 200

/-- info: true -/
#guard_msgs in
#eval restCovers 100 200 5
```

With the guard on the price only, the fee makes the sum wrap (`demos/GuardOneOperand.lean`):

```lean src=chapters/23-bits/demos/GuardOneOperand.lean
/-- info: 0 -/
#guard_msgs in
#eval (1 : UInt64) + 0xFFFF_FFFF_FFFF_FFFF

/-- info: true -/
#guard_msgs in
#eval guardCost 100 1 0xFFFF_FFFF_FFFF_FFFF
```

Each demo then proves its counterexample as a theorem, by `decide` on the three numerals: the check returns `true`, and the price plus the fee, as natural numbers, is more than the balance.
:::

## REASON

### Repair 1: never compute the sum

If you picked "only `lo + (hi - lo) / 2`" in commit a, you trusted one direction of the gap: subtracting half of it from `hi` is as safe. If you picked `fee ≤ bal - cost` in commit b, you trusted subtraction more than addition; both wrap. Guarding the price protects one operand of a sum that has two.

Amounts count the smallest currency unit, so what the check must mean is a statement about natural numbers: `cost.toNat + fee.toNat ≤ bal.toNat`. On words the sum can wrap, so the code rearranges the inequality. For natural numbers with `c ≤ b`, `c + f ≤ b` says the same as `f ≤ b - c`. The repaired check tests `cost ≤ bal` first and only then compares the fee with what is left. When `cost ≤ bal` is false, the `&&` is `false` whatever `bal - cost` is, so a wrapped difference never decides the answer.

The theorem `safeCanAfford_iff` says the check returns `true` exactly when the statement about numbers holds. A *bridge lemma* is a library fact that relates a word operation to the same operation on `.toNat` ({{lesson 23-01}}). The proof in the lab makes four moves, the shape of every proof by the `.toNat` route:

1. **Split on the guard.** `by_cases h : cost ≤ bal` gives one goal where the guard holds and one where it fails.
2. **Use the guard on the difference.** `UInt64.toNat_sub_of_le` needs `h`, and gives `hsub : (bal - cost).toNat = bal.toNat - cost.toNat`. This is the only step that uses `h` as evidence.
3. **Move every word fact to `Nat`.** `rw [UInt64.le_iff_toNat_le] at h` rewrites the hypothesis. On the goal, `simp only` turns the `Bool` check into a proposition and every comparison into a comparison of `.toNat` values, with the two cards below; `hsub` in its list replaces the difference.
4. **Finish with `omega`.** Every term is now a `Nat`, and the rest is linear arithmetic.

Here is the whole proof, from `examples/SafeCanAfford.lean`; the anchors `s1` to `s9` mark the steps the lab shows:

```lean src=chapters/23-bits/examples/SafeCanAfford.lean
  unfold safeCanAfford -- @at s1
  by_cases h : cost ≤ bal -- @at s2
  · have hsub := UInt64.toNat_sub_of_le bal cost h -- @at s3
    rw [UInt64.le_iff_toNat_le] at h -- @at s4
    simp only [Bool.and_eq_true, decide_eq_true_eq, UInt64.le_iff_toNat_le, hsub] -- @at s5
    omega -- @at s6
  · rw [UInt64.le_iff_toNat_le] at h -- @at s7
    simp only [Bool.and_eq_true, decide_eq_true_eq, UInt64.le_iff_toNat_le] -- @at s8
    omega -- @at s9
```

The `simp only` lines use two library cards:

```lean src=chapters/23-bits/demos/SafeCompareCards.lean
/-- info: Bool.and_eq_true (a b : Bool) : ((a && b) = true) = (a = true ∧ b = true) -/
#guard_msgs in
#check Bool.and_eq_true

/-- info: decide_eq_true_eq {p : Prop} [Decidable p] : (decide p = true) = p -/
#guard_msgs in
#check decide_eq_true_eq
```

`Bool.and_eq_true` reads: a `&&` is `true` when both sides are. `decide_eq_true_eq` reads: `decide p` is `true` exactly when `p` holds. Why is there a `decide` at all? In the definition, `cost ≤ bal` is a proposition used where a `Bool` is expected, so Lean wrapped it in `decide`; the goal after `unfold` shows it. After the `simp only` of the first case, nothing in the goal is a word comparison:

:::state 23-bits/examples/SafeCanAfford@s5 after

Without the second move, the proof fails in an instructive way. `demos/ForgotSubLemma.lean` makes the other three moves and leaves out the line that creates `hsub`:

:::read-the-error 23-bits/demos/ForgotSubLemma
- Lean underlines the `omega` of the first case, line {{fact 23-bits/demos/ForgotSubLemma first_error_line}}. The second case closed; this one did not.
- "a possible counterexample may satisfy the constraints": `omega` found values for its atoms that satisfy every fact it could read and break the goal. After `where` it lists the atoms, and one of them is `↑(bal - cost).toNat`: the difference of words, read as an unknown number.
- The real cause is the missing line. Nothing told `omega` that this atom equals `bal.toNat - cost.toNat`, so it may take any value. In the counterexample, `c - d ≥ 0` says the fee fits in it, and `a - b - d ≤ -1` says the price plus the fee is more than the balance: the left side of the iff holds and the right side fails.
- The fix is the second move: `have hsub := UInt64.toNat_sub_of_le bal cost h`, and `hsub` in the `simp only` list.
:::

:::lean src=chapters/23-bits/demos/ForgotSubLemma.lean
`omega` treats `x.toNat` of any word expression as an unknown natural number. It knows nothing about `(bal - cost).toNat` until a lemma says what that number is.
:::

:::fold Write something before opening: the second case has the same unknown, `(bal - cost).toNat`, and no `hsub`. Why does `omega` close it?
In the second case `h` says `cost.toNat > bal.toNat`. Then the left side of the iff is false, because its first conjunct is `cost.toNat ≤ bal.toNat`, and the right side is false, because a price above the balance plus a fee is above the balance. An iff between two false statements holds, whatever the unknown is. That is the guard at work: when it fails, the difference does not matter.
:::

The four moves are mechanical once the facts are named, and `grind` ({{lesson 10-03}}) can make them without being told the facts. After `unfold`, a bare `grind` proves the same statement (`demos/BareGrind.lean`):

```lean src=chapters/23-bits/demos/BareGrind.lean
theorem safeCanAfford_iff (bal cost fee : UInt64) :
    safeCanAfford bal cost fee = true ↔ cost.toNat + fee.toNat ≤ bal.toNat := by
  unfold safeCanAfford
  grind
```

Its built-in support for `UInt64` knows the `.toNat` facts of {{lesson 23-01}}. Both proofs depend on {{fact 23-bits/examples/SafeCanAfford axioms}}, the standard axioms ({{lesson 12-05}}). What the one-line proof does not show is where the guard is used: the stepped proof does, at `s3`. That is why the gate and the exercises of this chapter ask for the `.toNat` lemmas by name.

The guard works as `i < len && buf[i] == x` does in code, and the repair never computes `cost + fee` on words. On the opening example the check now gives {{fact 23-bits/examples/SafeCanAfford#hookNew eval}}, where the shipped one gave {{fact 23-bits/examples/SafeCanAfford#hookOld eval}}.

### Repair 2: the midpoint

`midSafe lo hi := lo + (hi - lo) / 2` has the same shape: a difference that is honest behind a guard. Here the guard is not in the code but in the statement, `lo ≤ hi`, and a binary search keeps it true at every step. Drop it, and `bv_decide` finds a pair (`demos/MidSafeNeedsOrder.lean`):

```lean src=chapters/23-bits/demos/MidSafeNeedsOrder.lean
/--
error: The prover found a counterexample, consider the following assignment:
lo = 18446744073709551613
hi = 9223372036854775802
-/
#guard_msgs in
theorem midSafe_in_range_any (lo hi : UInt64) :
    lo ≤ midSafe lo hi ∧ midSafe lo hi ≤ hi := by
  unfold midSafe
  bv_decide
```

In that pair `lo` is above `hi`, so `hi - lo` wraps. The precondition is part of the contract: it belongs in the statement, and the caller must keep it.

:::figure I135 caption="What you're looking at: lo and hi in the upper half of the range. Their sum runs past 2 ^ 64 and wraps, so its half lands far below lo; lo plus half the gap stays between lo and hi." misread="overflow is a theoretical concern"

With the guard, the claim holds, and there are two ways to prove it. `bv_decide` proves it at the bit level in `demos/BvDecideFootprint.lean`, with the axiom list {{fact 23-bits/demos/BvDecideFootprint axioms}}: the standard three and the *native axiom* of {{lesson 23-03}}, which records that the certificate checker ran as compiled code and returned `true`. The other way is the `.toNat` route, through a statement about numbers: the safe midpoint, read as a natural number, is the floor of the average. It is this lesson's math Core exercise, so here is only its statement:

```lean src=chapters/23-bits/exercises/04-ex2m-floor-of-the-average/FloorAverage.lean
theorem midSafe_toNat (lo hi : UInt64) (h : lo ≤ hi) :
    (midSafe lo hi).toNat = (lo.toNat + hi.toNat) / 2 := by
```

Its proof makes the same four moves, with one detail that trips every midpoint proof. After `UInt64.toNat_div`, the divisor is the word 2, read as a number (`examples/WordTwo.lean`):

:::state 23-bits/examples/WordTwo@w1 after

A numeral at type `UInt64` is a word, and `omega` does not compute the `.toNat` of a word: it treats `UInt64.toNat 2` as an unknown, and a division by an unknown is outside its territory. So prove `(2 : UInt64).toNat = 2` first, by `decide`, and rewrite with it; then the divisor is the number 2. The Warm-up proves the range claim the same way, with most lines given.

### One bit trick, proved

The safe midpoint needs `lo ≤ hi`. A trick from *Hacker's Delight* (Warren, 2012, section 2-5) computes the floor average of any two words, in either order, without overflow:

```lean src=chapters/23-bits/examples/AvgBits.lean
def avgBits (a b : UInt64) : UInt64 := (a &&& b) + ((a ^^^ b) >>> 1)
```

It uses a new operator. `>>>` is read "shift right" and typed as three `>` signs: `x >>> k` moves every bit `k` places to the right, and the lowest `k` bits fall off. Shifting right by one halves and rounds down: the byte `0b1101` (13) shifted right by one is {{fact 23-bits/examples/AvgBits#shr eval}}.

The trick reuses `&&&` (bitwise and) and `^^^` (bitwise xor) from {{lesson 23-03}}. Why does it work? Look at one bit position i at a time. With bits a_i and b_i there, the half adder of {{lesson 23-03}} says, row by row:

| a_i | b_i | a_i AND b_i | a_i XOR b_i | a_i + b_i |
|---|---|---|---|---|
| 0 | 0 | 0 | 0 | 0 = 2 ⋅ 0 + 0 |
| 0 | 1 | 0 | 1 | 1 = 2 ⋅ 0 + 1 |
| 1 | 0 | 0 | 1 | 1 = 2 ⋅ 0 + 1 |
| 1 | 1 | 1 | 0 | 2 = 2 ⋅ 1 + 0 |

So a_i + b_i = 2 ⋅ (a_i AND b_i) + (a_i XOR b_i) at every position: the `half_adder` theorem. A number is the sum of its bits weighted by `2 ^ i`. Multiply each position's equation by `2 ^ i` and add them all: a + b = 2 ⋅ (a AND b) + (a XOR b), where AND and XOR now act on the whole rows. No carry appears anywhere: each position's equation stands alone, and the weights do the rest.

:::two-handed math name="the carry identity"
From a + b = 2 ⋅ (a AND b) + (a XOR b), divide by 2 and round down: ⌊(a + b) / 2⌋ = (a AND b) + ⌊(a XOR b) / 2⌋, because 2 ⋅ (a AND b) is even and drops out of the rounding whole. Every value on the right fits the width of a and b: a AND b is at most a, half of a XOR b is below half the range, and their sum is the floor average, which lies between a and b. So nothing on the right can wrap.
:::

:::two-handed code name="averaging two timestamps"
For 12 and 10, as rows of four bits (`examples/AvgBits.lean`):

| | bits | value |
|---|---|---|
| `12` | {{fact 23-bits/examples/AvgBits#bits12 eval}} | 12 |
| `10` | {{fact 23-bits/examples/AvgBits#bits10 eval}} | 10 |
| `12 &&& 10` | {{fact 23-bits/examples/AvgBits#bitsShared eval}} | {{fact 23-bits/examples/AvgBits#shared eval}} |
| `12 ^^^ 10` | {{fact 23-bits/examples/AvgBits#bitsDiffer eval}} | {{fact 23-bits/examples/AvgBits#differ eval}} |

Twice the shared row plus the differing row is {{fact 23-bits/examples/AvgBits#carry eval}}, the sum. `avgBits 12 10` is {{fact 23-bits/examples/AvgBits#small eval}}. Near the top of the range, `avgBits` of the pair that broke `midNaive` in {{lesson 23-02}} gives {{fact 23-bits/examples/AvgBits#top eval}}, the same in either order ({{fact 23-bits/examples/AvgBits#topSwapped eval}}), and equal to the safe midpoint ({{fact 23-bits/examples/AvgBits#topSafe eval}}). A service that averages two 64-bit timestamps can use it without knowing which is earlier.
:::

Is the trick the safe midpoint in disguise? At the bit level, `bv_decide` settles that for every pair:

```lean src=chapters/23-bits/examples/AvgBits.lean
theorem avgBits_eq_midSafe (lo hi : UInt64) (h : lo ≤ hi) : avgBits lo hi = midSafe lo hi := by
  unfold avgBits midSafe
  bv_decide
```

Its axioms are {{fact 23-bits/examples/AvgBits axioms}}: a native axiom again, because the solver ran.

### Two routes, and when to take each

:::figure I2303 caption="What you're looking at: two routes from a claim about words to a theorem. bv_decide works on bits, and its compiled checker run is an axiom; the .toNat route works on numbers, with omega or grind, and adds no axiom." misread="both routes rest on the same trust"

Take the bit level to explore: `bv_decide` finds counterexamples, as in both reveals, and proves word identities such as `avgBits_eq_midSafe` with no plan. Take the number level when the statement is about numbers, such as "the balance covers the price plus the fee", or when the proof must rest on the standard axioms; the four moves show where each guard is used. The chapter's gate asks for both, so there you use `bv_decide` to find bugs and the `.toNat` lemmas to prove the repair.

:::fold Write something before opening: `bv_decide` proves that the square of an odd 64-bit word leaves remainder 1 on division by 8. Does that prove the same for every odd natural number?
No. `demos/OddSquare.lean` proves `odd_sq_word (x : UInt64) (h : x % 2 = 1) : x * x % 8 = 1` by `bv_decide`, and it says nothing about natural numbers at or above `2 ^ 64`. The same claim about `Nat`, given to `omega`, stops (`demos/OddSquareNat.lean`): `n * n` is a product of two unknowns, outside linear arithmetic ({{lesson 10-02}}), so `omega` treats the square as an unknown number and cannot connect it to the hypothesis. The claim is true, and the fix is an idea, not a tactic: write `n = 2k + 1`; then `n * n = 4k(k + 1) + 1`, and one of `k` and `k + 1` is even, so `4k(k + 1)` is a multiple of 8. {{lesson 23-05}} comes back to why a finite check and a proof about every number differ.
:::

:::paper
Let b, c, f be the balance, price and fee as natural numbers, each below `2 ^ 64`. Suppose c ≤ b. Then b − c is the true difference, and the word difference `bal - cost` equals it. The check holds exactly when f ≤ b − c, that is, when c + f ≤ b. Suppose instead c > b. The check is false, because its first test fails, and c + f ≤ b is false too, because c + f ≥ c > b. In both cases the check holds exactly when c + f ≤ b.
:::

:::not-proved scope=system
`safeCanAfford_iff` is about this Lean function. The deployed payments service is written in another language and must implement the same check with the same unsigned 64-bit arithmetic; nothing here checks that it does, and the from-code note names the bridges that can. The balance can change between the check and the debit. The fee is computed upstream and may itself have wrapped before it arrives. Nothing here proves that the ledger stays consistent. Axioms of the worked file: {{fact 23-bits/examples/SafeCanAfford axioms}}.
:::

:::from-code
The other common repair detects the wrap. Rust's `checked_add` returns `None` when the sum would not fit; a wrapped sum is smaller than either operand, so the code can test for it after the addition (`demos/CheckedAdd.lean`):

```lean src=chapters/23-bits/demos/CheckedAdd.lean
def checkedAdd (a b : UInt64) : Option UInt64 :=
  if a + b < a then none else some (a + b)
```

```lean src=chapters/23-bits/demos/CheckedAdd.lean
def checkedCanAfford (bal cost fee : UInt64) : Bool :=
  match checkedAdd cost fee with
  | none => false
  | some total => total ≤ bal
```

The demo proves `checkedCanAfford_iff`, the same statement about numbers, by the same route: split on whether the true sum fits, cross every word fact with `UInt64.toNat_add` and `UInt64.lt_iff_toNat_lt`, finish with `omega`. It also proves that the two repairs agree on every input, with the standard axioms. C's `__builtin_add_overflow` detects the wrap the same way.
:::

:::from-code
"Use a wider type" moves the boundary, it does not remove it: `UInt64` sums wrap at `2 ^ 64` as `UInt32` sums wrap at `2 ^ 32`, and an attacker picks the input. A proof about a Lean model reaches shipped code in Go, Rust or C by one of three bridges: write the code in Lean, compile it and ship that; turn each counterexample into a regression test in the real codebase; or check the real code at the bit level with a tool such as CBMC or Kani ({{lesson 23-02}}). The midpoint bug sat in widely used binary searches for years: J. Bloch, "Extra, Extra – Read All About It: Nearly All Binary Searches and Mergesorts are Broken" (Google Research blog, 2006). <!-- lint-allow: number reason=publication years and type widths -->
:::

:::from-math
Natural-number subtraction is truncated subtraction, sometimes called monus: b ∸ c = max(b − c, 0). The law c + f ≤ b ⇔ f ≤ b ∸ c holds for all b, c, f in ℕ only from left to right. Without c ≤ b the other direction fails: b ∸ c truncates to 0, so a price above the balance with a fee of 0 passes. On 64-bit words, compared by their values, the comparison of the wrapped sum is wrong even with the guard: with balance 100, price 1 and the largest fee (`demos/GuardOneOperand.lean`, in reveal b), `cost + fee ≤ bal` holds because the sum wraps, while `fee ≤ bal - cost` fails. So the repair never computes the sum, and the guard c ≤ b makes `bal - cost` the true difference. The identity a + b = 2 ⋅ (a AND b) + (a XOR b) is the half adder's equation at every bit position, summed with weights `2 ^ i`; Warren derives the average trick from it.
:::

## IN YOUR EDITOR

Open `chapters/23-bits/examples/SafeCanAfford.lean` and put the cursor at the start of the `omega` line of the first case, line {{fact 23-bits/examples/SafeCanAfford#s6 line}}. The Infoview shows the goal `omega` closes, with no word comparison left in it:

:::state 23-bits/examples/SafeCanAfford@s6 before

To change anything, work on a copy, not on the course file. Run `./prove my-proofs init` once if you have no `my-proofs/` folder, and copy the example to `my-proofs/SafeCanAfford.lean`. In the copy, comment out the `have hsub` line, remove `hsub` from the `simp only` list, and watch `omega` fail with the message from REASON: that is `demos/ForgotSubLemma.lean`. Undo the two edits, or delete the copy: a file in `my-proofs/` that does not build breaks every later export ({{lesson 23-02}}). Then check this lesson's exercises from the repository root:

```sh
./prove check 23-04
```

Each exercise reports "starter state" until you fill its GAPs. The worked file checks clean:

:::expected 23-bits/examples/SafeCanAfford

## PRACTICE

**Warm-up** (`23-04-ex1`): prove that the safe midpoint stays between `lo` and `hi` by the `.toNat` route. Most lines are given; you supply the value of the word 2 as a number, and the rewrites that finish the proof.

**Core, code** (`23-04-ex2`): a binary parser reads the byte at index `off + k` in a buffer of `cap` bytes. Show that the shipped check `off + k < cap` accepts an index past the end of the buffer, state a helper lemma of your own, then prove the repaired check equivalent to the strict bound on natural numbers.

**Core, math** (`23-04-ex2m`): prove that the safe midpoint, read as a natural number, is the floor of the average. Do either Core variant; both count.

**Read the proof state** (`23-04-st`, off the clock): the lab's proof with anchors. Find where the guard is used and where the last word comparison leaves the hypotheses, then use the theorem once.

The bit trick comes back as the Stretch of {{lesson 23-05}}, on bytes, where you state its order-free property yourself.

:::exercises

## EXPLAIN IT

Open `chapters/23-bits/NOTES.md` (run `./prove notes 23` first if it does not exist yet) and answer the three prompts under 23-04, about the Core exercise you did (`23-04-ex2` or `23-04-ex2m`).

Compare your answers with "23-04 check your explanation" in `chapters/23-bits/HINTS.md`.

## CARDS

```card
id: 23-04-a
q: Why is `fee ≤ bal - cost` safe only after `cost ≤ bal`?
a: Without the guard, a price above the balance makes `bal - cost` wrap to `2 ^ 64 - (cost - bal)`, which is near `2 ^ 64` when the gap is small, and almost every fee passes. With `cost ≤ bal`, the difference is the true one, `bal.toNat - cost.toNat` (`UInt64.toNat_sub_of_le`).
```

```card
id: 23-04-b
q: Name the two routes to a 64-bit fact and what each trusts.
a: Bit level: `bv_decide`, automatic, statement stays about words; when the SAT solver runs, the proof gains a native axiom for the compiled certificate checker. Number level: the `.toNat` lemmas, then `omega`, moves you choose (a bare `grind` often finds them too, without showing where a guard is used); the kernel and the standard axioms only.
```
