---
id: 35-03
title: Uniqueness and boundedness
minutes: 45
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [abs_pos, abs_sub_le, abs_sub_comm, abs_sub_abs_le_abs_sub, abs_nonneg, abs_neg]
requires: []
lens: both
lab: proof-theater
lab_model: 35-limits/examples/Unique
figures: [I142, I3505, I3502, I3509]
recall: [35-02-a, 35-02-b, 05-06-a]
skills: [intent, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back, two from {{lesson 35-02}} and one from {{lesson 05-06}}. Today's proofs reuse all three: one index past two thresholds, a tolerance you choose on purpose, and a proof that starts by assuming the opposite of its goal.

## COMMIT

So far every sequence in the chapter had a limit, and you proved it. This lesson asks the questions a limit raises before you rely on one. Can a sequence have two limits? Does a sequence with a limit stay inside some fixed range? And what does a sequence with no limit look like?

As before, `ε` is read "epsilon" (typed `\epsilon`) and is a tolerance. `|x|` is read "the absolute value of x": the distance from `x` to 0. So `|a n - L|` is the distance between the term `a n` and the number `L`.

```commit
id: a
kind: choice
prompt: The sequence 1, 0, 1, 0, … keeps returning to 1 and to 0. Take the tolerance 1. Which numbers L pass the test "every term from some index on is within 1 of L"?
choice: x | Only 1/2: it is the middle of the two values. | misc=bounded-means-convergent
choice: y | 1 and 0: the terms return to each of them forever. | misc=two-limits-possible
choice: z | Every L strictly between 0 and 1: both values are less than 1 away from it. | correct
choice: w | None: a sequence with no limit fails the test at every tolerance. | misc=one-tolerance-decides
feedback: x | 1/2 passes, but it is not alone. The test asks only that both values, 0 and 1, be less than 1 away from L, and every L strictly between 0 and 1 does that: 0.9 is 0.9 from 0 and 0.1 from 1. A test passed by many numbers says little about which one is the limit.
feedback: y | 0 is exactly 1 away from 1, and "within 1" means a distance less than 1. So L = 1 fails at every index where the term is 0, and L = 0 fails at every index where the term is 1. Returning to a value forever is not enough: a limit needs every term from some index on to be close.
feedback: z | Right. At tolerance 1, both values fit in one band around any L between 0 and 1, so this tolerance cannot show that the sequence has no limit. A smaller tolerance, such as 1/2, can: no band of half-width 1/2 holds two values 1 apart.
feedback: w | A sequence with no limit fails the test at some tolerance, not at every one. At tolerance 1 the values 0 and 1 both fit around L = 1/2. To refute a limit you choose a tolerance small enough to separate the values the terms keep returning to; REASON does that for the alternating sequence.
```

```commit
id: b
kind: choice
prompt: A sequence `a` has a limit `L`, and from index `N` on, |a n − L| < 1. The size of a term is its absolute value |a n|. Is |L| + 1 a bound for |a n|, the size of every term?
choice: x | Not necessarily: terms before N can be larger. | correct
choice: y | Yes: every term is within 1 of L, so its size is at most |L| + 1. | misc=bounded-tail-is-enough
choice: z | No, and no number is: the terms before N can be as large as you like. | misc=finite-head-unbounded
feedback: y | The promise starts at index `N`. The terms before `N` are not in it: the sequence 7, 7, 0, 0, 0, … tends to 0, and from index 2 on every term is within 1 of 0, but the first two terms have size 7. The bound must cover the head of the sequence too.
feedback: x | Right. The band only covers the terms from `N` on. The terms before `N` are finitely many, so they have a largest size, and a bound for the whole sequence is the larger of the two.
feedback: z | Each term before `N` is one fixed number, and there are only `N` of them, so their sizes have a largest value. The head can be large, but it cannot escape every bound: the larger of that largest size and `|L| + 1` bounds the whole sequence.
```

## LAB

:::lab proof-theater model=35-limits/examples/Unique caption="What you're looking at: the proof that a sequence has at most one limit, one tactic at a time, with the goal and hypotheses Lean shows after each step."
Step through the proof once without reading ahead. Two things to look for: the step where the tolerance `|L - M| / 2` enters, and the step where the index `max N₁ N₂` from {{lesson 35-02}} comes back. Before the last step, write down the inequalities in the context that add up to a contradiction.
:::

:::reveal a
"Every L strictly between 0 and 1." At tolerance 1 the test is passed by many numbers, so it shows nothing about whether there is a limit. The sequence has none: take the tolerance 1/2. Past any threshold there is a term equal to 1 and a term equal to 0, and no band of half-width 1/2 holds both, because they are 1 apart. Refuting a limit means choosing a tolerance small enough to separate the values the terms keep returning to; REASON makes that choice for the alternating sequence 1, −1, 1, −1, … and proves it in Lean.
:::

:::reveal b
Not necessarily. From `N` on every term is within 1 of `L`, so its size is less than `|L| + 1`, but nothing is promised about the terms before `N`. There are finitely many of them, so their sizes have a largest value, and the larger of that value and `|L| + 1` bounds every term.
:::

## REASON

### One limit at most

If you picked "1 and 0: the terms return to each of them forever", you read "tends to" as "keeps coming back to". The definition asks for more: every term from some index on must stay close. That is the reason a sequence cannot tend to two different numbers.

Suppose a sequence `a` tends to `L` and to `M`, and `L ≠ M`. Their distance `|L - M|` is positive. Choose the tolerance `|L - M| / 2` for both promises. Around `L` it gives a band of half-width `|L - M| / 2`, and the same around `M`:

:::figure I142 caption="What you're looking at: bands of half-width |L − M|/2 around L and M. The bands are disjoint: their edges touch at the midpoint, which neither contains, so no term can lie in both." misread="a sequence can approach two limits"

:::deeper With numbers
Say `L = 0` and `M = 1`. The distance is 1 and the tolerance is 1/2. The band around 0 is every number strictly between −1/2 and 1/2; the band around 1 is every number strictly between 1/2 and 3/2. The bands touch at 1/2, and 1/2 is in neither, because each band is open: "within 1/2" means a distance less than 1/2, never equal to it.
:::

Each promise holds from its own threshold, `N₁` (read "N one") for `L` and `N₂` for `M`. At the index `max N₁ N₂` both hold, so the term there would sit in both bands. Measured through that term, the distance from `L` to `M` is less than `|L - M| / 2 + |L - M| / 2`, which is `|L - M|`. A number less than itself is impossible, so `L = M`.

:::fold Write something before opening: why half of |L − M|, and not |L − M| itself?
With the tolerance `|L - M|`, each band reaches the other limit, so the bands overlap, and a term halfway between `L` and `M` sits in both. The two distances then add up to less than `2 * |L - M|`, which contradicts nothing. Any tolerance up to half the distance works; half is the largest, and it makes the two pieces add up to exactly `|L - M|`.
:::

The Lean proof follows that paragraph line by line. It needs four new library facts. The first two turn `L ≠ M` (read "L is not equal to M") into a positive distance. At ℝ, {{name abs_pos}} says a number has positive size exactly when it is not 0, and {{name sub_ne_zero}} says `a - b` is not 0 exactly when `a ≠ b`:

```lean
/--
info: abs_pos.{u_1} {α : Type u_1} [AddGroup α] [LinearOrder α] [AddLeftMono α] {a : α}
  : 0 < |a| ↔ a ≠ 0
-/
#guard_msgs (whitespace := lax) in
#check abs_pos

/--
info: sub_ne_zero.{u_3} {G : Type u_3} [AddGroup G] {a b : G} : a - b ≠ 0 ↔ a ≠ b
-/
#guard_msgs (whitespace := lax) in
#check sub_ne_zero
```

The other two are the triangle inequality through a middle point, and the symmetry of distance. At ℝ, `abs_sub_le a b c` says going from `a` to `c` is no longer than going from `a` to `b` and then from `b` to `c`; `abs_sub_comm a b` says the distance from `a` to `b` is the distance from `b` to `a`:

```lean
/--
info: abs_sub_le.{u_1} {G : Type u_1} [AddCommGroup G] [LinearOrder G] [IsOrderedAddMonoid G]
  (a b c : G) : |a - c| ≤ |a - b| + |b - c|
-/
#guard_msgs (whitespace := lax) in
#check abs_sub_le

/--
info: abs_sub_comm.{u_1} {α : Type u_1} [Lattice α] [AddGroup α] (a b : α) : |a - b| = |b - a|
-/
#guard_msgs (whitespace := lax) in
#check abs_sub_comm
```

The proof and a flag from a health check have the same shape: two values whose bands cannot both hold the tail of a sequence.

:::two-handed math name="one limit at most"
```lean
theorem tendsTo_unique {a : ℕ → ℝ} {L M : ℝ} (hL : TendsTo a L) (hM : TendsTo a M) :
    L = M := by
  by_contra hne -- @at u1
  have hd : 0 < abs (L - M) := abs_pos.mpr (sub_ne_zero.mpr hne) -- @at u2
  obtain ⟨N₁, hN₁⟩ := hL (abs (L - M) / 2) (half_pos hd) -- @at u3
  obtain ⟨N₂, hN₂⟩ := hM (abs (L - M) / 2) (half_pos hd) -- @at u4
  specialize hN₁ (max N₁ N₂) (le_max_left N₁ N₂) -- @at u5
  specialize hN₂ (max N₁ N₂) (le_max_right N₁ N₂) -- @at u6
  have tri := abs_sub_le L (a (max N₁ N₂)) M -- @at u7
  rw [abs_sub_comm L (a (max N₁ N₂))] at tri -- @at u8
  linarith -- @at u9
```

`by_contra hne` ({{lesson 30-01}}) assumes `hne : ¬L = M` and leaves the goal `False`. The next line makes the distance positive: `sub_ne_zero.mpr hne` turns `hne` into `L - M ≠ 0`, and `abs_pos.mpr` turns that into `0 < |L - M|` (`.mpr` uses an `↔` from right to left, {{lesson 05-04}}). The two `obtain` lines ask both promises for half of it. {{name half_pos}} from {{lesson 35-02}} supplies the proof that the tolerance is positive. Both promises are then evaluated at `max N₁ N₂`, read "the larger of N₁ and N₂": `specialize` ({{lesson 06-01}}) replaces each promise by what it says at that one index. The rewrite names both arguments of {{name abs_sub_comm}}, so it turns around exactly the distance `|L - a (max N₁ N₂)|` and nothing else. The proof writes `abs (L - M)` where the paper writes `|L - M|`: {{name abs}} is the function behind the bars, and Lean prints it back with bars. Your own proof lines write `abs` the same way ({{lesson 35-01}}).
:::

:::two-handed code name="a flag that never settles"
A health check reports `1` (up) on even ticks and `-1` (down) on odd ticks, forever: the alternating sequence `alt`. An alert that waits for the flag to settle within 1 of some value would wait forever. In Lean:

```lean
def alt (n : ℕ) : ℝ := if n % 2 = 0 then 1 else -1
```

`n % 2` is the remainder of `n` on division by 2: 0 for even `n`, 1 for odd `n`.

```lean
theorem alt_not_tendsTo (L : ℝ) : ¬ TendsTo alt L := by
  intro h -- @at v1
  obtain ⟨N, hN⟩ := h 1 (by norm_num) -- @at v2
  have h₁ := hN (2 * N) (by omega) -- @at v3
  have h₂ := hN (2 * N + 1) (by omega) -- @at v4
  have e₁ : alt (2 * N) = 1 := by
    unfold alt -- @at v5
    simp -- @at v5s
  have e₂ : alt (2 * N + 1) = -1 := by
    unfold alt -- @at v6
    simp -- @at v6s
  rw [e₁, abs_sub_lt_iff] at h₁ -- @at v7
  rw [e₂, abs_sub_lt_iff] at h₂ -- @at v8
  linarith [h₁.1, h₂.2] -- @at v9
```

The tolerance is 1. Past the threshold `N` the proof looks at two ticks, `2 * N` (even, flag up) and `2 * N + 1` (odd, flag down); `omega` checks that both are at least `N`. Each tick's flag value is a small lemma, `e₁` and `e₂`, and {{name abs_sub_lt_iff}} ({{lesson 35-01}}) turns each distance into two inequalities. The states after `unfold alt` and after the first rewrite follow the pair.
:::

:::figure I3505 caption="What you're looking at: two tries at a band of half-width 1 around a limit L. One holds 1 but misses −1; one centred at 0 reaches both ends but holds neither." misread="a bounded sequence has a limit"

In a flag that never settles, `unfold alt` replaces the name by its definition, so the goal of `e₁` shows the `if` with the tick `2 * N` put in:

:::state 35-limits/examples/NeverSettles@v5 after

`simp` computes `2 * N % 2` as 0, picks the `then` branch, and closes the goal. After `rw [e₁, abs_sub_lt_iff] at h₁`, the distance at the even tick has become two inequalities:

:::state 35-limits/examples/NeverSettles@v7 after

The first half of `h₁`, `1 - L < 1`, says `L` is above 0. At the odd tick the same rewrite turns `h₂` into two inequalities as well:

:::state 35-limits/examples/NeverSettles@v8 after

`L - -1` is L minus −1, that is L + 1, so the second half of `h₂` says `L` is below 0. `linarith [h₁.1, h₂.2]` adds the two halves it needs; no `L` is both.

In the uniqueness proof, here is the state right before `linarith`. Every hypothesis it needs is in the context. The rewrite turned `|L - a (max N₁ N₂)|` in `tri` around, so that it matches `hN₁`:

:::state 35-limits/examples/Unique@u8 after

Together, `hN₁`, `hN₂` and `tri` say that `|L - M|` is less than itself, and `linarith` finds that contradiction.

### Bounded: the tail and the head

If you picked "Yes: every term is within 1 of L", you bounded the tail of the sequence and forgot its head. Bounded means one number `C` with `|a n| ≤ C` for every index `n`, the first terms included.

:::figure I3502 caption="What you're looking at: a sequence plotted by index. The band around L bounds the tail by |L| + 1, the largest size before N bounds the head, and the larger bound covers every term." misread="bounding the terms from N on bounds the whole sequence"

The tail comes from the band. Ask the promise for the tolerance 1: from some `N` on, `|a n - L| < 1`. A term within 1 of `L` has size at most `|L| + 1`, by the *reverse triangle inequality*, {{name abs_sub_abs_le_abs_sub}} (its card is in "Cards for this lesson" below). At ℝ it reads `|a| - |b| ≤ |a - b|`: two sizes differ by at most the distance between the numbers, the lower line of figure I3509:

:::figure I3509 caption="What you're looking at: three points on a number line. Going from x to z directly is never longer than going through y; and two numbers' sizes differ by at most their distance." misread="the triangle inequality is an equation"

With `a n` and `L` it reads `|a n| - |L| ≤ |a n - L|`, and the band says `|a n - L| < 1`, so `|a n| < |L| + 1` for every `n` from `N` on. For the sequence 7, 7, 0, 0, … with limit 0, that bound is 1, and it holds from index 2 on, not before. A proof that stops there leaves part of its goal open. In this demo, `one_pos` is the library fact `0 < 1`:

:::read-the-error 35-limits/demos/TailOnly
- Lean reports the error at the `by` that opens the proof, on line {{fact 35-limits/demos/TailOnly first_error_line}}: the proof block ended with a goal still open.
- `case neg` names the goal: `by_cases hn : n ≥ N` made two cases, `pos` (the claim holds) and `neg` (it does not). The bullet proved `pos` and nothing proved `neg`.
- In that case the context holds `hn : ¬n ≥ N`: the index comes before the threshold, and `hN` says nothing about it. The goal is still `|a n| ≤ |L| + 1`, which can be false there.
- The cause is the earlier line `use abs L + 1`: a bound for the tail only. The fix is a bound for the head too, then the larger of the two.
:::

The head is finitely many terms, `a 0` to the term before index `N`, and finitely many numbers have a largest size. The Core supplies that fact as `prefix_bounded`, with its proof.

:::fold Write something before opening: how would you prove that the first N terms have a bound, for every N?
By induction on `N` ({{lesson 08-01}}). No terms need any bound, so 0 works. If `C` bounds the first `k` terms, then the larger of `C` and `|a k|` bounds the first `k + 1`: the old terms are below `C`, and the new term is `a k`.

```lean
theorem prefix_bounded (a : ℕ → ℝ) (N : ℕ) : ∃ C, ∀ n < N, |a n| ≤ C := by
  induction N with
  | zero =>
    use 0
    intro n hn
    omega
  | succ k ih =>
    obtain ⟨C, hC⟩ := ih
    use max C (abs (a k))
    intro n hn
    by_cases hnk : n < k
    · have h₁ := hC n hnk
      have h₂ := le_max_left C (abs (a k))
      linarith
    · have e : n = k := by omega
      rw [e]
      exact le_max_right C (abs (a k))
```

In the `zero` case the hypothesis `hn : n < 0` is impossible, and `omega` closes the goal from it.
:::

With both bounds in hand, the larger one covers every index. Written out, that is the statement `TailOnly` set out to prove; the Core states it with a definition `Bounded` that you write first:

```lean
theorem bounded_of_tendsTo (a : ℕ → ℝ) (L : ℝ) (h : TendsTo a L) : ∃ C, ∀ n, |a n| ≤ C := by
```

Its contrapositive rules sequences out: a sequence with no bound has no limit.

:::deeper Cards for this lesson: which facts does the bound use?
`abs_sub_abs_le_abs_sub` is the reverse triangle inequality above; {{name le_max_left}} and {{name le_max_right}} say the larger of two bounds is at least each. At ℝ: `|a| - |b| ≤ |a - b|`; `a ≤ max a b`; `b ≤ max a b`.

```lean
/--
info: abs_sub_abs_le_abs_sub.{u_1} {G : Type u_1} [AddCommGroup G] [LinearOrder G]
  [IsOrderedAddMonoid G] (a b : G) : |a| - |b| ≤ |a - b|
-/
#guard_msgs (whitespace := lax) in
#check abs_sub_abs_le_abs_sub
```

```lean
/--
info: le_max_left.{u_1} {α : Type u_1} [LinearOrder α] (a b : α) : a ≤ max a b
-/
#guard_msgs (whitespace := lax) in
#check le_max_left
```

```lean
/--
info: le_max_right.{u_1} {α : Type u_1} [LinearOrder α] (a b : α) : b ≤ max a b
-/
#guard_msgs (whitespace := lax) in
#check le_max_right
```
:::

:::deeper What a bound does and does not give
The counting sequence 0, 1, 2, … has no bound, so it has no limit; the Warm-up proves that straight from the definition. The converse is false: the alternating sequence is bounded by 1 and has no limit, so "bounded" alone is not enough. Bounded and never decreasing is enough: that is the monotone convergence theorem of {{lesson 35-05}}.
:::

:::from-code
Sizing a buffer for a stream that settles works the same way. The steady state needs room for the limit plus the tolerance, the warm-up phase needs room for its own peak, and you provision the larger of the two. A load test that measures only the steady state misses the warm-up spike.
:::

:::from-math
Uniqueness holds in every Hausdorff space: two distinct points have disjoint neighbourhoods, and the two bands are such neighbourhoods. Mathlib states it for filters as `tendsto_nhds_unique`, which asks for `[T2Space X]` (T2 is another name for Hausdorff); {{lesson 35-04}} uses it. Without the Hausdorff condition it fails: in a two-point space whose only open sets are the empty set and the whole space, every sequence converges to both points. Boundedness of convergent sequences holds in every metric space, by the same head-and-tail argument.
:::

:::paper
Suppose `a` tends to `L` and to `M`, and `L ≠ M`. Then `d = |L − M|` is positive. Apply both definitions with the tolerance `d/2`: there are `N₁` and `N₂` with `|a n − L| < d/2` for every `n ≥ N₁` and `|a n − M| < d/2` for every `n ≥ N₂`. Let `n = max(N₁, N₂)`. By the triangle inequality, `d = |L − M| ≤ |L − a n| + |a n − M| < d/2 + d/2 = d`, so `d < d`, which is impossible. Hence `L = M`.
:::

:::not-proved
`tendsTo_unique` and `alt_not_tendsTo` are about the chapter's own `TendsTo`, for sequences indexed by ℕ with real values. They say nothing yet about Mathlib's `Filter.Tendsto`; {{lesson 35-04}} proves the two definitions agree. The proofs rest on Mathlib's facts about absolute values, whose proofs the kernel checked when Mathlib was built. `alt` models the values of a flag, not a clock or a real health check. Axioms of the uniqueness proof: {{fact 35-limits/examples/Unique axioms}}; of the flag: {{fact 35-limits/examples/NeverSettles axioms}}.
:::

## IN YOUR EDITOR

Open `math/chapters/35-limits/demos/TailOnly.lean` and put the cursor at the end of the `by_cases` line, line {{fact 35-limits/demos/TailOnly#t3 line}}. The Infoview shows {{fact 35-limits/demos/TailOnly#t3 goals_after}} goals, one per case:

:::state 35-limits/demos/TailOnly@t3 after

The two goals have the same target; only `hn` differs. Move the cursor down through the bullet and watch `pos` close while `neg` stays. Then check this lesson's exercises from the repository root:

```sh
./prove check 35-03
```

To check the worked uniqueness proof on its own, run `./prove check math/chapters/35-limits/examples/Unique.lean`. You should see:

:::expected 35-limits/examples/Unique

## PRACTICE

**Warm-up** (`35-03-ex1`): the counting sequence 0, 1, 2, … tends to no limit. Take the tolerance 1 and find an index past the threshold whose term is too large.

**Core** (`35-03-ex2`): state "bounded" yourself, test the statement, and prove that a sequence with a limit is bounded. `prefix_bounded` is supplied; you combine it with the band.

**Read the proof state** (`35-03-st`, off the clock): name the case `TailOnly` leaves open, then find the term that breaks its bound in one concrete sequence.

**Stretch** (`35-03-ex3`, off the clock): a sequence with a limit is a *Cauchy sequence*: for every ε > 0 there is an index from which any two terms are within ε of each other. The proof goes through the limit and the triangle inequality.

:::exercises

## EXPLAIN IT

Open `math/chapters/35-limits/NOTES.md` (run `./prove notes 35` first if it does not exist yet) and answer the three prompts under 35-03, about the Core exercise `35-03-ex2`:

1. What I proved, and why the statement says what I meant.
2. Which hypothesis or definition, if changed, breaks it.
3. What this proof does not establish.

Compare your answers with "35-03 check your explanation" in `math/chapters/35-limits/HINTS.md`.

## CARDS

```card
id: 35-03-a
q: Why can a sequence not tend to two different limits L and M?
a: Bands of half-width |L − M|/2 around L and M do not meet; from max N₁ N₂ on every term would lie in both.
```

```card
id: 35-03-b
q: A sequence's terms are within 1 of L from index N on. What bounds the whole sequence?
a: The larger of |L| + 1 and the largest |a n| for n < N (finitely many terms).
```
