---
id: 35-02
title: Limit laws by hand
minutes: 45
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [max, le_max_left, le_max_right, half_pos, add_halves, abs_add_le, abs_le, sub_self, abs_zero, abs_mul, div_pos]
requires: []
lens: both
lab: proof-theater
lab_model: 35-limits/examples/SumLaw
figures: [I3509, I141, I3503]
recall: [35-01-a, 35-01-b, 31-03-a]
skills: [intent, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. The first two are from {{lesson 35-01}}: which names the threshold `N` may depend on, and how to open the box that {{name exists_nat_gt}} hands you. Today a threshold depends on two other thresholds, and the sum law opens two boxes. The third is from {{lesson 31-03}}, where `linarith` arrived: it closes the sum law, once the right facts are in the context.

## COMMIT

In {{lesson 35-01}} you proved one limit from the definition. Proving every limit that way would be slow. The **limit laws** let you prove a law once and reuse it: if `a` tends to `A` and `b` tends to `B`, then the sum `a n + b n` tends to `A + B`. This lesson proves that law, and two more, from `TendsTo`.

A proof of the sum law starts as every limit proof does: someone names a tolerance `ε`. It then asks each sequence for a promise. A promise is what `TendsTo` hands back for a tolerance: a threshold, and the fact that from that index on every term is within the tolerance. `N₁` (read "N one"; the subscript is part of the name) is the threshold for `a`, and `N₂` the one for `b`. `max N₁ N₂` is the larger of the two and `min N₁ N₂` the smaller.

```commit
id: a
kind: choice
prompt: To prove that `a n + b n` tends to `A + B`, you take `N₁` for `a` and `N₂` for `b`, each with tolerance `ε / 2`. Which threshold works for the sum?
choice: x | `max N₁ N₂`: the later of the two thresholds. | correct
choice: y | `N₁`: one threshold is enough. | misc=first-threshold-enough
choice: z | `min N₁ N₂`: the earlier threshold covers more terms. | misc=earliest-threshold
feedback: y | `N₁` is the promise of `a` only. If `N₂` is later than `N₁`, then at the indices between them `b` has promised nothing, and its terms may be far from `B`. REASON shows the line where Lean stops a proof that tries this.
feedback: x | Right. From `max N₁ N₂` on, both indices are past their own thresholds, so both promises are in force at once.
feedback: z | Covering more terms is the problem, not the help. A threshold is a claim about every index from there on, and before the later of `N₁` and `N₂` one of the two promises is not yet in force. The sum's threshold must be at least both.
```

Each sequence was asked for `ε / 2`, not for `ε`. Why that number?

```commit
id: b
kind: choice
prompt: Why does the proof ask each sequence for `ε / 2`?
choice: x | It is the standard step for two sequences; a split such as ε/3 and 2ε/3 would not work. | misc=half-is-a-trick
choice: y | A smaller tolerance gives an earlier threshold, so ε/2 makes N₁ and N₂ arrive sooner. | misc=smaller-tolerance-earlier-threshold
choice: z | Two distances, each below ε/2, add up to less than ε; any split whose parts add up to ε would do. | correct
feedback: x | Halving is a choice, not a rule. The proof must end with a distance below `ε`, and it builds that distance from two pieces. Any two tolerances that add up to at most `ε` work, `ε / 3` and `2 * ε / 3` among them; halves are the simplest pair. The scalar law in REASON uses a different split.
feedback: z | Right. The sum's distance from `A + B` is at most the two distances added. Ask each piece for half, and the halves add up to the whole. `ε / 3` and `2 * ε / 3` would work as well.
feedback: y | It is the other way round: a smaller tolerance usually needs a later threshold, because the terms need longer to get that close. The proof asks for `ε / 2` because of what happens when the two distances are added, not to save indices.
```

## LAB

:::lab proof-theater model=35-limits/examples/SumLaw caption="What you're looking at: the proof of the sum law, tendsTo_add, one tactic at a time, with Lean's own context and goal after each step."
Step through `tendsTo_add`. Watch the two `obtain` lines: what does each add to the context, and for which tolerance? Find the threshold the proof commits to with `use`, and the two `specialize` lines that apply each promise at one index. Before the last step, say which facts `linarith` has to add up.
:::

:::reveal a
`max N₁ N₂`. The proof commits to it with `use max N₁ N₂`. After `intro n hn`, the hypothesis `hn` says that `n` is at least `max N₁ N₂`, and one line splits that into the two facts the promises need, `hn₁ : N₁ ≤ n` and `hn₂ : N₂ ≤ n`. REASON shows that state, and the error Lean gives when a proof commits to `N₁` instead.
:::

:::reveal b
Two distances below `ε / 2` add up to less than `ε`. The halves are a choice that makes the arithmetic come out exactly; any split whose parts add up to at most `ε` works. The scalar law in this lesson asks for `ε / (|c| + 1)`, and three sequences would each get `ε / 3`. Figure I141 shows the split, and what goes wrong without it.
:::

## REASON

### The budget

If you picked "it is the standard step for two sequences", you met `ε / 2` as a recipe. It is the answer to a question you can ask yourself in every limit proof: how far may each piece be off, so that the whole is within `ε`?

The sum's distance from its limit is `|(a n + b n) - (A + B)|`, which rearranges to `|(a n - A) + (b n - B)|`: the two sequences' own errors, added with their signs. The *triangle inequality* says that the absolute value of a sum is at most the sum of the absolute values: a detour is never shorter than the direct way.

:::figure I3509 caption="What you're looking at: three points on a number line. Going from x to z directly is never longer than going through y; and two numbers' sizes differ by at most their distance." misread="the triangle inequality is an equation"

At ℝ the first card below reads `|a + b| ≤ |a| + |b|`, and the second says that if `a` is positive, so is `a / 2`:

```lean
/--
info: abs_add_le.{u_1} {α : Type u_1} [Lattice α] [AddCommGroup α] [AddLeftMono α] (a b : α)
  : |a + b| ≤ |a| + |b|
-/
#guard_msgs (whitespace := lax) in
#check abs_add_le
```

```lean
/--
info: half_pos.{u_1} {α : Type u_1} [Semifield α] [PartialOrder α] [PosMulReflectLT α] {a : α}
  [IsStrictOrderedRing α] (h : 0 < a) : 0 < a / 2
-/
#guard_msgs (whitespace := lax) in
#check half_pos
```

Read the cards as {{lesson 35-01}} taught: skip the `.{u_1}` and the `#guard_msgs` line, and read the square brackets as requirements that ℝ meets. So the budget is a sum: ask each sequence for a distance below `ε / 2`, and the triangle inequality gives a distance below `ε / 2 + ε / 2`, which is `ε`. {{name half_pos}} supplies the proof that the tolerance `ε / 2` is positive, which `TendsTo` demands.

:::figure I141 caption="What you're looking at: each sequence, asked for ε/2, answers with its own threshold; from the later one on, the sum stays within ε/2 + ε/2 = ε of A + B. The last frame asks each for ε, and the sum overshoots." misread="ε/2 is a trick, not a choice"

:::deeper Three sequences: what do you ask each one for, to prove that `a n + b n + c n` tends to `A + B + C`?
`ε / 3` each. The triangle inequality, used twice, bounds the distance by the three errors added, and three thirds of `ε` add up to `ε`. Asking for `ε / 2` each would give `3 * ε / 2`, too much. Any three tolerances whose sum is at most `ε` work.
:::

### A threshold past both

The two promises start at different indices. A threshold for the sum must be one from which both are in force, and the first choice that comes to mind, `N₁`, is not. Lean says so at the first line that needs `b`'s promise:

:::read-the-error 35-limits/demos/OneThresholdOnly
- Lean underlines `hn` in `have h₂ := hN₂ n hn`, on line {{fact 35-limits/demos/OneThresholdOnly first_error_line}}: the call that asks for `b`'s promise at the index `n`.
- "The argument `hn` has type `n ≥ N₁`": that is what `intro n hn` provided, since the proof committed to `N₁`. "But is expected to have type `n ≥ N₂`": `hN₂` is the promise of `b`, and it applies only to indices from `N₂` on.
- The real cause is the line `use N₁`, a few lines earlier. It claimed that every index from `N₁` on works for the sum, and Lean cannot know that `N₁ ≥ N₂`. If `N₂` is the later threshold, the claim can be false at the indices between them.
- The fix: `use max N₁ N₂`, then `obtain ⟨hn₁, hn₂⟩ := max_le_iff.mp hn` to get one fact for each promise. The second error says the goal is still open at the end: the attempt stops after this line, and nothing closes it.
:::

:::fold Write something before opening: say `N₁ = 5` and `N₂ = 12`. Give an index from which the proof that commits to `N₁` claims too much.
Any index from 5 to 11, such as 7. The proof claims the sum is within `ε` there, but `b` has promised nothing before index 12: `b 7` may be far from `B`, and then so is the sum. From 12 on, both promises hold, and 12 is `max 5 12`.
:::

`max N₁ N₂` is read "the maximum of N₁ and N₂", the larger of the two. At ℝ, or at ℕ as here, this card says that a number is at least the maximum exactly when it is at least both:

```lean
/--
info: max_le_iff.{u_1} {α : Type u_1} [LinearOrder α] {a b c : α} : max a b ≤ c ↔ a ≤ c ∧ b ≤ c
-/
#guard_msgs (whitespace := lax) in
#check max_le_iff
```

`max_le_iff.mp` reads it from left to right, and it is the step that splits `hn`. Any threshold past both would do, `N₁ + N₂` included.

### The sum law, line by line

Here is the whole proof, from `examples/SumLaw.lean`:

```lean
theorem tendsTo_add {a b : ℕ → ℝ} {A B : ℝ} (ha : TendsTo a A) (hb : TendsTo b B) :
    TendsTo (fun n => a n + b n) (A + B) := by
  intro ε hε -- @at s1
  obtain ⟨N₁, hN₁⟩ := ha (ε / 2) (half_pos hε) -- @at s2
  obtain ⟨N₂, hN₂⟩ := hb (ε / 2) (half_pos hε) -- @at s3
  clear ha hb hε -- @at s4
  use max N₁ N₂ -- @at s5
  intro n hn -- @at s6
  change abs (a n + b n - (A + B)) < ε -- @at s7
  obtain ⟨hn₁, hn₂⟩ := max_le_iff.mp hn -- @at s8
  specialize hN₁ n hn₁ -- @at s9
  specialize hN₂ n hn₂ -- @at s10
  clear hn hn₁ hn₂ -- @at s11
  have e : a n + b n - (A + B) = (a n - A) + (b n - B) := by ring -- @at s12
  rw [e] -- @at s13
  linarith [abs_add_le (a n - A) (b n - B)] -- @at s14
```

`ha (ε / 2) (half_pos hε)` uses `ha` as a function, as {{lesson 35-01}} used `hN`: it hands over a tolerance and the proof that it is positive, and gets back a box `∃ N, …`, which `obtain` opens. `clear` ({{lesson 08-04}}) removes hypotheses the proof has finished with, so the context stays short. `change` ({{lesson 07-01}}) restates the goal without the `fun`: the statement writes the sequence as a function, and `(fun n => a n + b n) n` is by definition `a n + b n`. After the split of `hn`:

:::state 35-limits/examples/SumLaw@s8 after

Both promises are in the context, and so are the two facts that let you use them at `n`. `specialize` ({{lesson 06-01}}) replaces each promise by what it says at this `n`. `e` rearranges the distance with `ring`, and `rw [e]` puts it in the triangle inequality's shape:

:::state 35-limits/examples/SumLaw@s13 after

`linarith` treats each absolute value as an atom, a number it does not look inside. Given the triangle inequality in brackets, it sees the goal's atom bounded by two atoms, each below `ε / 2` by `hN₁` and `hN₂`, and it does the arithmetic `ε / 2 + ε / 2 = ε` itself.

### Two more laws

The file proves two more laws the same way, each with its own budget: the constant law `tendsTo_const`, that `c, c, c, …` tends to `c`, and the scalar law `tendsTo_const_mul`, that `c * a n` tends to `c * A` for every real `c`. The scalar law asks `a` for `ε / (|c| + 1)`: dividing by `|c|` fails when `c` is `0`, and `|c| + 1` is never 0. The statements and proofs are in the note below.

:::deeper The constant and scalar laws, proved
The statements:

```lean
theorem tendsTo_const (c : ℝ) : TendsTo (fun _ => c) c := by
```

```lean
theorem tendsTo_const_mul {a : ℕ → ℝ} {A : ℝ} (c : ℝ) (ha : TendsTo a A) :
    TendsTo (fun n => c * a n) (c * A) := by
```

**The constant law.** Every term is at distance `0` from `c`, so any threshold works for any tolerance, and the proof takes `0`. `fun _ => c` is the function that ignores its argument; `_` stands for a name you never use. `rw [sub_self, abs_zero]` turns `|c - c|` into `0`.

```lean
  intro ε hε -- @at c1
  use 0 -- @at c2
  intro n hn -- @at c3
  rw [sub_self, abs_zero] -- @at c4
  exact hε -- @at c5
```

**The scalar law.** The proof writes `abs c` for `|c|`; Lean prints it with bars.

```lean
  intro ε hε -- @at m1
  have hc : 0 < abs c + 1 := by positivity -- @at m2
  obtain ⟨N, hN⟩ := ha (ε / (abs c + 1)) (div_pos hε hc) -- @at m3
  clear ha -- @at m4
  use N -- @at m5
  intro n hn -- @at m6
  change abs (c * a n - c * A) < ε -- @at m7
  specialize hN n hn -- @at m8
  clear hn -- @at m9
  have e : c * a n - c * A = c * (a n - A) := by ring -- @at m10
  rw [e, abs_mul] -- @at m11
  calc abs c * abs (a n - A) ≤ abs c * (ε / (abs c + 1)) := by gcongr -- @at m12
    _ < (abs c + 1) * (ε / (abs c + 1)) := by gcongr; linarith -- @at m13
    _ = ε := by field_simp -- @at m14
```

After `rw [e, abs_mul]`, the goal says that `|c|` times `|a n - A|` is below `ε`. The `calc` chain ({{lesson 07-05}}) walks to `ε` in three links: `gcongr` ({{lesson 31-05}}) replaces `|a n - A|` by its bound, then raises `|c|` to `|c| + 1`, leaving `|c| < |c| + 1` for `linarith`; `field_simp` ({{lesson 31-04}}) cancels `|c| + 1`. The first link is ≤, not <: when c = 0 both sides are 0.
:::

### Assembling limits from laws

With the laws proved, a new limit needs no new ε. Two examples of one shape, from `examples/Assembled.lean`:

:::two-handed code name="the latency spike, assembled"
In {{lesson 35-01}}, the running mean after one slow request took a full ε–N proof to settle at 120 ms. Write the mean another way: 120 ms, plus the 880 extra milliseconds of the slow request spread over the readings so far.

```lean
theorem spikeMean_eq : spikeMean = fun n => 120 + 880 * recip n := by
  funext n -- @at e1
  rw [spikeMean, recip] -- @at e2
  field_simp -- @at e3
  ring -- @at e4
```

Then the limit is three laws: the constant `120`, the scalar `880` times the reciprocal sequence, and their sum.

```lean
theorem spikeMean_tendsTo : TendsTo spikeMean 120 := by
  rw [spikeMean_eq] -- @at k1
  convert tendsTo_add (tendsTo_const 120) -- @at k2
    (tendsTo_const_mul 880 recip_tendsTo_zero) using 1
  ring -- @at k3
```
:::

:::two-handed math name="a rational sequence, assembled"
The sequence 3, 5/2, 7/3, … has the term `(2n + 3)/(n + 1)` at index `n`. Long division gives 2, with remainder 1: each term is 2 plus a term of the reciprocal sequence.

```lean
theorem ratSeq_eq : ratSeq = fun n => 2 + recip n := by
  funext n -- @at q1
  rw [ratSeq, recip] -- @at q2
  field_simp -- @at q3
  ring -- @at q4
```

So the limit is the sum of a constant and a sequence you already know:

```lean
theorem ratSeq_tendsTo : TendsTo ratSeq 2 := by
  rw [ratSeq_eq] -- @at r1
  convert tendsTo_add (tendsTo_const 2) recip_tendsTo_zero using 1 -- @at r2
  ring -- @at r3
```
:::

In both, `funext n` ({{lesson 07-04}}) proves the equation of sequences one index at a time. Why do both limit proofs end with `convert` and `ring`? The laws hand back a limit in their own shape: in the latency spike, assembled, it is `120 + 880 * 0`, which equals `120` but is not written so. `exact` does no arithmetic, and it refuses (`demos/LawShape.lean`):

```lean
/--
error: Type mismatch
  tendsTo_add (tendsTo_const 120) (tendsTo_const_mul 880 recip_tendsTo_zero)
has type
  TendsTo (fun n => 120 + 880 * recip n) (120 + 880 * 0)
but is expected to have type
  TendsTo (fun n => 120 + 880 * recip n) 120
-/
#guard_msgs in
example : TendsTo (fun n => 120 + 880 * recip n) 120 := by
  exact tendsTo_add (tendsTo_const 120) (tendsTo_const_mul 880 recip_tendsTo_zero)
```

`convert` ({{lesson 32-03}}) accepts a proof whose type is close to the goal, and leaves an equation for each place where the two differ. `using 1` stops the comparison at the arguments of `TendsTo`: the two sequences match, and the two limits do not. One goal is left:

:::state 35-limits/examples/Assembled@k2 after

`ring` closes it, and does the same for `2 + 0` in a rational sequence, assembled. On paper you write "= 120" without a pause; in Lean the arithmetic of the limit is a step of its own.

### The squeeze

One more law, of a different kind. Suppose a sequence `b` sits between `a` and `c`, and `a` and `c` tend to the same limit `L`. Then `b` tends to `L` as well. It is enough that `b` sits between them from some index on; the Core asks you to state that in Lean and prove the law.

:::figure I3503 caption="What you're looking at: a below and c above, both inside the band L ± ε from max N₁ N₂ on, and b held between them, so inside too. Second panel: the outer limits differ, and b is only trapped." misread="the middle sequence is squeezed even when the outer limits differ"

The idea reuses the sum law's moves. Ask `a` and `c` for `ε` itself, and take a threshold past their thresholds. From there on, `a n` is above `L - ε`, `c n` is below `L + ε`, and `b n` lies between them:

L − ε < a n ≤ b n ≤ c n < L + ε

So `b n` is within `ε` of `L`. In Lean, {{name abs_sub_lt_iff}} from {{lesson 35-01}} does the translation in both directions: `|a n - L| < ε` exactly when `a n - L < ε` and `L - a n < ε`, which is the band `L - ε < a n < L + ε`.

:::fold Write something before opening: the sum law asked each sequence for `ε / 2`. Why may the squeeze ask `a` and `c` for `ε` itself?
Nothing is added up. The bound on `b n` comes from `a n` on one side and from `c n` on the other, each used once, so each may use the whole tolerance. A budget is needed only when errors are added.
:::

:::deeper The squeeze: why the shared limit matters, and a use
The second panel of figure I3503 shows why the shared limit matters: between two sequences with different limits, a middle sequence can jump back and forth forever.

The *damped alternating sequence* 1, −1/2, 1/3, −1/4, … is the alternating sequence 1, −1, 1, … divided by `n + 1`, so each term lies between `-recip n` and `recip n`. Both outer sequences tend to 0, the lower one by the scalar law with `c = -1`, since `-1` times `recip n` is `-recip n`, and the squeeze gives the limit 0, although the terms never settle on one side.
:::

:::deeper Cards for this lesson. Which library facts did the constant and scalar laws use, besides the ones shown above?
{{name sub_self}}, {{name abs_zero}}, {{name abs_mul}} and {{name div_pos}}. At ℝ: `a - a = 0`; `|0| = 0`; `|a * b| = |a| * |b|`; a positive number divided by a positive number is positive.

```lean
/-- info: sub_self.{u_1} {G : Type u_1} [AddGroup G] (a : G) : a - a = 0 -/
#guard_msgs (whitespace := lax) in
#check sub_self
```

```lean
/--
info: abs_zero.{u_1} {α : Type u_1} [Lattice α] [AddGroup α] [AddLeftMono α] : |0| = 0
-/
#guard_msgs (whitespace := lax) in
#check abs_zero
```

```lean
/--
info: abs_mul.{u_1} {α : Type u_1} [Ring α] [LinearOrder α] [IsOrderedRing α] (a b : α)
  : |a * b| = |a| * |b|
-/
#guard_msgs (whitespace := lax) in
#check abs_mul
```

```lean
/--
info: div_pos.{u_3} {G₀ : Type u_3} [GroupWithZero G₀] [PartialOrder G₀] [PosMulReflectLT G₀]
  {a b : G₀} (ha : 0 < a) (hb : 0 < b) : 0 < a / b
-/
#guard_msgs (whitespace := lax) in
#check div_pos
```
:::

:::paper
The sum law. Let ε > 0. Since a tends to A, there is N₁ such that |aₙ − A| < ε/2 for every n ≥ N₁; since b tends to B, there is N₂ such that |bₙ − B| < ε/2 for every n ≥ N₂. Let N = max(N₁, N₂) and n ≥ N. Then n ≥ N₁ and n ≥ N₂, so both bounds hold, and by the triangle inequality |(aₙ + bₙ) − (A + B)| = |(aₙ − A) + (bₙ − B)| ≤ |aₙ − A| + |bₙ − B| < ε/2 + ε/2 = ε. Since ε was arbitrary, aₙ + bₙ tends to A + B.
:::

:::not-proved
The three laws are theorems about your `TendsTo`, not about Mathlib's `Filter.Tendsto`: nothing here lets you use them on a statement written with Mathlib's definition. {{lesson 35-04}} proves the two definitions equivalent. The latency spike, assembled, is a model with exact readings: every later request takes 120 ms to the millisecond, with no jitter, no rounding and no clock. Real response times vary, and the theorem says nothing about them. Axioms of the sum law: {{fact 35-limits/examples/SumLaw axioms}}.
:::

:::from-code
An ε–N proof with several pieces is an error budget. An end-to-end latency target of 200 ms, split across two services, gives each a share, and the shares must add up to at most the target; any split works, and halves are the simplest. The threshold is the warm-up period: the system meets the target only once every service has warmed up, which is the latest of their warm-up periods, `max N₁ N₂`.
:::

:::from-math
Many textbooks take ε for each sequence, reach |(aₙ + bₙ) − (A + B)| < 2ε, and end with "since ε was arbitrary". In Lean that last sentence is a lemma you would have to state and prove: from "for every ε > 0, the distance is eventually below 2ε" to the definition. Asking for ε/2 at the start proves the definition as written. Mathlib proves the sum law once for every topological space where addition is continuous (`Filter.Tendsto.add`); {{lesson 35-04}} uses it.
:::

## IN YOUR EDITOR

Open `math/chapters/35-limits/examples/SumLaw.lean` and put the cursor at the end of the `obtain ⟨hn₁, hn₂⟩ := max_le_iff.mp hn` line, line {{fact 35-limits/examples/SumLaw#s8 line}}. The Infoview shows:

:::state 35-limits/examples/SumLaw@s8 after

Both promises are in the context, `hN₁` and `hN₂`, and so are the two facts that let you use them at `n`. Move the cursor one line up and compare: the two split facts are not there yet, only `hn : n ≥ max N₁ N₂`. Then check this lesson's exercises from the repository root:

```sh
./prove check 35-02
```

To check the worked file on its own, run `./prove check math/chapters/35-limits/examples/SumLaw.lean`. You should see:

:::expected 35-limits/examples/SumLaw

## PRACTICE

**Warm-up** (`35-02-ex1`): the sequence 6, 5, 14/3, … is `4` plus twice the reciprocal sequence. Prove that it tends to 4 from the laws, with no new ε.

**Core** (`35-02-ex2`): state "eventually between" yourself, test the statement, and prove the squeeze from the definition.

**Read the proof state** (`35-02-st`, off the clock): a teammate asked each sequence for the whole tolerance. Read the state where their proof stops, and find an index where its hypotheses hold and its goal does not.

:::exercises

## EXPLAIN IT

Open `math/chapters/35-limits/NOTES.md` (run `./prove notes 35` first if it does not exist yet) and answer the three prompts under 35-02, about the Core exercise `35-02-ex2`:

1. What I proved, and why the statement says what I meant.
2. Which hypothesis or definition, if changed, breaks it.
3. What this proof does not establish.

Compare your answers with "35-02 check your explanation" in `math/chapters/35-limits/HINTS.md`.

## CARDS

```card
id: 35-02-a
q: Thresholds `N₁` for `a` and `N₂` for `b`: which threshold works for `a n + b n`, and why?
a: `max N₁ N₂`: from there on both promises are in force.
```

```card
id: 35-02-b
q: Why `ε / 2`, and what would you use for three sequences?
a: The pieces must add up to at most `ε`; `ε / 3` for three.
```
