---
id: 35-00
title: Limits on paper, from zero
minutes: 43
track: core
branch: math
lane: first-time
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: software
lab: quantifier-game
lab_model: 35-limits/eps-n
figures: [I110, I3506, I3505, I154, I3501]
recall: [06-05-a, 06-06-a, 06-03-a]
skills: [intent, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards from chapter 06 come back, each with a job here. Quantifier order ({{lesson 06-05}}): a limit is defined by three quantifiers in a row, and swapping two of them changes which sequences have a limit. Negation ({{lesson 06-06}}): "this sequence has no limit" is a negation, proved in its pushed-in form. The sealed box of `∃` ({{lesson 06-03}}): a hypothesis "from some index N on, …" hands you an N you did not choose.

This lesson has no Lean to write. It teaches, on paper, what chapter 35 turns into Lean: limits of sequences, continuity at a point, and least upper bounds. If you studied analysis, the four predictions tell you whether you can skip it.

## COMMIT

A *sequence* is an endless list of numbers, one for each position 0, 1, 2, and so on. The position is the *index*, and the number at index n is the *term* with index n. Most people already have a feeling for "the terms approach a number". Predict from that feeling; the lesson then pins it down.

```commit
id: a
kind: choice
prompt: The sequence 2, 3/2, 4/3, 5/4, … (the term with index n is 1 + 1/(n + 1)) gets closer to 0 at every step. Does it tend to 0?
choice: x | No: its terms never come within 1 of 0; they tend to 1. | correct
choice: y | Yes: it gets closer to 0 at every step, and that is what tending to 0 means. | misc=closer-means-limit
choice: z | No: no term equals 0, and a sequence tends to L only when it reaches L. | misc=limit-must-be-reached
choice: w | We cannot tell until we know its last term. | misc=eventually-means-at-the-end
feedback: y | Closer is not close. Every term is above 1, so the distance to 0 shrinks at every step and never drops below 1. The same sequence also gets closer to −5 at every step. Tending to 0 asks for more: for every tolerance, from some index on, every term is within that tolerance of 0.
feedback: z | A limit need not be reached. The reciprocal sequence 1, 1/2, 1/3, … never equals 0, and it tends to 0: the LAB tables are consistent with that, and REASON proves it. This sequence fails for another reason: it stays more than 1 away from 0.
feedback: w | A sequence has no last term: after every index comes another. Whether it has a limit depends on what happens from some index on, forever, and the formula for the term with index n already tells you that.
```

The tolerance is usually called ε, read "epsilon".

```commit
id: b
kind: number
prompt: The reciprocal sequence 1, 1/2, 1/3, …: the term with index n is 1/(n + 1), and indices start at 0. Take the tolerance ε = 1/100. What is the smallest index N such that every term from index N on is less than 1/100?
answer: {{fact 35-limits/demos/FirstTerms#hundredth eval}}
exact: true
band: exact | Right. 1/(N + 1) < 1/100 means N + 1 > 100, and from that index on the terms only shrink.
band: =99 | The term with index 99 is 1/100 itself, and 1/100 is not less than 1/100: the comparison is strict. Index 99 is where the term equals the tolerance, one index too early. | misc=off-by-one-index
band: close | Near, but the answer is one exact index. Above it, every index also works, because the terms keep shrinking, yet the question asks for the smallest. Below it, the term at your index is still at least 1/100. | misc=smallest-threshold-matters
band: low | Too low: early terms are large, and the term at your index is still at least 1/100. If you turned 1/(N + 1) < 1/100 into N + 1 < 100, the inequality went the wrong way round: for positive numbers, taking reciprocals reverses `<`, so a smaller term needs a larger index. | misc=reciprocal-order-kept
band: high | Too high. Every index after the answer works as well, since the terms keep shrinking, but the question asks for the smallest one. The definition of a limit never needs the smallest threshold; this question does. | misc=smallest-threshold-matters
band: other | Solve 1/(N + 1) < 1/100 for N: multiply both sides by 100(N + 1), which is positive. The reveal in LAB shows the first index where the term drops below 1/100, computed by Lean.
```

Two more predictions, one on the order of the words in the definition and one on least upper bounds. An *upper bound* of a sequence is a number at least as large as every term.

```commit
id: c
kind: choice
prompt: Here are the parts of the definition in another order: "there is an index N such that, for every tolerance ε > 0, every term from index N on is within ε of 0". Is this sentence true for the reciprocal sequence 1, 1/2, 1/3, …?
choice: x | True: the terms drop below every tolerance, and that is what the sentence says. | misc=M18
choice: y | True: N = 100 works, since every term from index 100 on is at most 1/101. | misc=one-threshold-for-all
choice: z | False: no term is ever within a tolerance of 0, since no term equals 0. | misc=limit-must-be-reached
choice: w | False: whatever N is named, the tolerance 1/(N + 1) is not beaten by the term with index N. | correct
feedback: x | Same words, another order. Here N is named before ε, so one index must serve every tolerance at once. For the reciprocal sequence each tolerance needs its own index: the LAB table shows the threshold moving later as ε shrinks.
feedback: y | From index 100 on, every term is at most 1/101, so it beats 1/100. The sentence asks the same N to work for every tolerance, and the tolerance 1/1000 already fails at index 100.
feedback: z | The terms do come within every tolerance of 0, from some index on: below 1/1000 from index 1000 on. What fails is one index for all tolerances.
```

```commit
id: d
kind: choice
prompt: The *least upper bound* of a sequence is the smallest of its upper bounds. What is the least upper bound of the climbing sequence 0, 1/2, 2/3, 3/4, … (the term with index n is 1 − 1/(n + 1))?
choice: x | There is none: the sequence has no largest term. | misc=sup-is-largest-term
choice: y | 1, although no term equals 1. | correct
choice: z | The last term, the one the sequence reaches at infinity. | misc=eventually-means-at-the-end
feedback: x | A least upper bound need not be a term. Every term is below 1, so 1 is an upper bound, and no smaller number is one, since late terms pass it. The sequence has no largest term and still has a least upper bound.
feedback: y | Right. Every term is below 1, and any number below 1 is passed by a late term, so 1 is the smallest upper bound, and no term equals it.
feedback: z | A sequence has no last term: after every index comes another. Its least upper bound is a number compared with all the terms, here 1, which no term reaches.
```

The four predictions are also a placement check: the reveal of d, in LAB, says what to do with your results.

## LAB

Lean cannot compute with real numbers ({{lesson 31-01}}), so `math/chapters/35-limits/demos/FirstTerms.lean` computes the chapter's sequences over the rationals ℚ and prints their first terms with `#eval`. Every value below is Lean's output, copied by the build. The values are exact fractions, not rounded decimals: the thresholds below compare a term with a tolerance exactly, and a rounded 0.01 would hide whether a term is below 1/100 or equal to it.

| Sequence | Term with index n | First terms, index 0, 1, 2, … |
|---|---|---|
| reciprocal | 1/(n + 1) | {{fact 35-limits/demos/FirstTerms#recip eval}} |
| alternating | 1 if n is even, −1 if n is odd | {{fact 35-limits/demos/FirstTerms#alt eval}} |
| running mean (ms) | (1000 + 120n)/(n + 1) | {{fact 35-limits/demos/FirstTerms#spike eval}} |
| climbing | 1 − 1/(n + 1) | {{fact 35-limits/demos/FirstTerms#climb eval}} |
| one plus reciprocal | 1 + 1/(n + 1) | {{fact 35-limits/demos/FirstTerms#onePlus eval}} |

The last sequence is prediction a's. The same file prints the distance of its first terms to 0 and to 1:

| Distance of 1 + 1/(n + 1) | Index 0, 1, 2, … |
|---|---|
| to 0 | {{fact 35-limits/demos/FirstTerms#onePlusTo0 eval}} |
| to 1 | {{fact 35-limits/demos/FirstTerms#onePlusTo1 eval}} |

You can open the file in the Lean playground: {{live 35-limits/demos/FirstTerms}}

The same file searches, for a tolerance ε, for the first index N at which the reciprocal sequence drops below ε:

| Tolerance ε | First index N with 1/(N + 1) < ε |
|---|---|
| 1/10 | {{fact 35-limits/demos/FirstTerms#tenth eval}} |
| 1/100 | {{fact 35-limits/demos/FirstTerms#hundredth eval}} |
| 1/1000 | {{fact 35-limits/demos/FirstTerms#thousandth eval}} |

The terms only shrink, so the first index below ε is also the index from which the terms *stay* below ε. Read the second column downward: each time the tolerance shrinks, the threshold moves later, and no single index serves every tolerance. **The threshold N depends on ε.** That sentence is the heart of this lesson.

The running mean behaves the same way: it is within 1 ms of 120 ms from index {{fact 35-limits/demos/FirstTerms#spike1 eval}} on. A looser tolerance gives an earlier threshold, which you compute in the Warm-up.

:::reveal a
"No: its terms never come within 1 of 0; they tend to 1." The term with index n is 1 plus 1/(n + 1), so every term is more than 1 away from 0: for the tolerance 1, no term is within it of 0, let alone every term from some index on. Its distance to 1 is 1/(n + 1), the reciprocal sequence itself. The distance table is consistent with the sequence tending to 1, though eight terms prove nothing about the rest; REASON proves that the reciprocal sequence tends to 0, which is the same claim. "Closer to 0" is true and beside the point; the terms also get closer to −5 each time.
:::

:::reveal b
{{fact 35-limits/demos/FirstTerms#hundredth eval}}. 1/(N + 1) < 1/100 means N + 1 > 100. The term with index 99 is exactly 1/100, and "less than" is strict, so 99 is one index too early. Every later index works too: the question asked for the smallest, while the definition of a limit asks only for one that works.
:::

:::reveal c
"False: whatever N is named, the tolerance 1/(N + 1) is not beaten by the term with index N." The term with index N is 1/(N + 1), equal to that tolerance and so not less than it. Named first, N cannot know the tolerance, and the tolerance can be chosen to defeat it. REASON, in "The order of the moves", plays both orders as a game, and its lab lets you try to name an N.
:::

:::reveal d
"1, although no term equals 1." Read the climbing row of the first table: every term is below 1, and the terms pass 0.9, 0.99 and every other number below 1 from some index on. So 1 is an upper bound and no smaller number is; REASON draws it.

**Placement.** If you answered all four predictions correctly, each at 90 % confidence or more, you already read limits, the order of their quantifiers and least upper bounds the way this chapter does: do the read-the-state item below and go on to {{lesson 35-01}}. If any answer was wrong or below 90 %, stay; the rest of the lesson builds each idea from zero.
:::

## REASON

### A sequence is a function

If you picked "we cannot tell until we know its last term", you pictured a list that ends. A sequence gives one real number for each natural number: it is a function of type `ℕ → ℝ`, read "a function from ℕ to ℝ". It has a value at every natural number: there is no last term. `a n` is the term with index n of a sequence `a`, written side by side as for every function in Lean ({{lesson 01-03}}, or {{lesson 01-00}} on the fast lane). Indices start at 0, so the reciprocal sequence's term 1/100 has index 99.

:::two-handed code name="the slow first request"
The first request after a deploy takes 1000 ms, while the caches are cold; every later request takes 120 ms. A dashboard shows the running mean, whose term with index n is the mean of the first n + 1 readings, (1000 + 120n)/(n + 1): {{fact 35-limits/demos/FirstTerms#spike eval}}. Subtract 120 and simplify: (1000 + 120n − 120(n + 1))/(n + 1) = 880/(n + 1). So the mean is 120 ms plus 880/(n + 1). It falls toward 120 ms and never reaches it.
:::

:::two-handed math name="the reciprocal sequence"
The term with index n is 1/(n + 1): {{fact 35-limits/demos/FirstTerms#recip eval}}. No term equals 0, yet the terms drop below 1/1000 from index {{fact 35-limits/demos/FirstTerms#thousandth eval}} on, and below any positive number later still.
:::

### Within ε, and staying there

The *absolute value* of a real number x, written |x| and read "the absolute value of x", is its distance from 0 on the number line: |3| = 3 and |−3| = 3. So |a n − L| is the distance between the term a n and the number L. Lean writes it the same way, with ASCII bars.

A *tolerance* is a positive real number, usually named ε (typed `\epsilon`). The term a n is *within ε of L* when |a n − L| < ε, that is, when L − ε < a n < L + ε: inside a band of half-width ε around L. Step through the frames:

:::figure I110 caption="What you're looking at: a sequence drawn as dots over its indices; the band from L − ε to L + ε; a threshold N from which every dot stays inside; and a smaller ε that needs a later N." misread='"eventually" means "at the end"'

:::familiar math
A sequence a *tends to* L, and L is its *limit*, when:

for every ε > 0 there is an index N such that, for every index n ≥ N, |a n − L| < ε.

Whatever tolerance you name, from some index on, every term is within it of L. "From some index on" is what *eventually* means: a sequence has no last index, so "eventually" never means "at the end".
:::

**Every** ε > 0: all tolerances, not three from a table. **An index** N: a position, not a value. **Every** n ≥ N: the terms stay in the band; visiting it and leaving again does not count.

### The order of the moves

Read the definition as a game, as in {{lesson 06-05}}: each "for every" is the sceptic's move, each "there is" is yours, from left to right; each move sees only the moves before it.

1. The sceptic names a tolerance ε > 0.
2. You answer with a threshold N. You have seen ε, so N may depend on it.
3. The sceptic names an index n ≥ N.
4. You win if |a n − L| < ε.

The sequence tends to L when you have a rule that turns every ε into a winning N; for the reciprocal sequence and L = 0, "any natural number above 1/ε". Step through two rounds of the game:

:::figure I3506 caption="What you're looking at: the limit game for 1/(n + 1) and L = 0. Round 1 goes ε, then N, then n: you win. Round 2 names N first; the sceptic picks ε after it, and you lose." misread="winning one round proves the limit"

:::lab quantifier-game model=35-limits/eps-n caption="What you're looking at: the limit game, played. The course names a tolerance ε, you answer with a threshold N, and the course searches for an index n ≥ N whose term is not within ε."
Play the reciprocal sequence first and write down each N you answer with: does one N serve every tolerance? Then play the running mean, and decide before you start whether the sign that flips can be won at all.
:::

Against the alternating sequence you lose at every L: the sceptic names ε = 1/2, a band 1 wide, and after any N picks an index whose term, 1 or −1, lies outside it. That is the negation, pushed inward as in {{lesson 06-06}}: for every L there is an ε > 0 such that, for every N, some n ≥ N has |a n − L| ≥ ε. Even a band twice as wide fails:

:::figure I3505 caption="What you're looking at: two tries at a band of half-width 1 around a limit L. One holds 1 but misses −1; one centred at 0 reaches both ends but holds neither." misread="a bounded sequence has a limit"

Now move "there is N" to the front: *there is an index N such that, for every ε > 0 and every n ≥ N, |a n − L| < ε.* You commit to N before ε, and then the statement leaves no room at all: only sequences that are constant from some index on qualify (the note below says why). The reciprocal sequence fails, since against any N the sceptic names ε = 1/(N + 1) and the index N. The chapter's opening `TendsTo'` is this swapped order; {{lesson 35-01}} settles it in Lean.

:::deeper Why only constant sequences pass the swapped order
The next two moves, ε and n, both belong to the sceptic, and one player's two moves in a row can be made in either order: fix any n ≥ N first, then the statement says |a n − L| < ε for every ε > 0. If that distance were some positive number d, the statement at ε = d would say d < d. So a n = L from N on.
:::

:::fold Write something before opening: the swapped sentence holds for 5, 5, 5, … and L = 5. Does that make it a good definition of a limit?
It holds, and it is still a bad definition. It accepts only sequences that are constant from some index on, so it rejects 1, 1/2, 1/3, …, the first sequence anyone would call convergent. A definition earns trust by accepting the objects it should accept and rejecting the ones it should reject; testing it on one object of each kind is how you find out which sentence you wrote.
:::

### Two paper proofs, with blanks

Two facts carry the proofs. The *Archimedean property*: above every real number there is a natural number. The *triangle inequality*: |x − z| ≤ |x − y| + |y − z|; a detour through y is never shorter. Fill the blanks, then open the fold.

:::paper
**The reciprocal sequence tends to 0.** Let ε > 0. Choose a natural number N with N > ___ (the Archimedean property). Let n ≥ N. Then n + 1 > N > 1/ε, and taking reciprocals of positive numbers reverses an inequality, so 1/(n + 1) < ___. As 1/(n + 1) is positive, |1/(n + 1) − 0| = 1/(n + 1) < ε. Since ε was any positive number, the sequence tends to 0.
:::

:::fold Write something before opening: your two blanks, in order.
1/ε; ε. Notice where the proof chooses N: after ε, using ε.
:::

:::deeper A second paper proof: the alternating sequence has no limit
**The alternating sequence has no limit.** Suppose it tends to L. Take ε = ___. From some index N on, |a n − L| < ___. Take an even n ≥ N, for example n = 2N; then n + 1 is odd and also at least N, so a n = 1 and a (n + 1) = −1. By the triangle inequality, 2 = |1 − (−1)| ≤ |1 − L| + |L − (−1)|, and both distances are below ___: |1 − L| is the distance from a n to L, and |L − (−1)| is the distance from a (n + 1) to L, since distance is the same in either direction. So 2 < ___, which is false. So no L is a limit.

The blanks, in order: 1; 1; 1; 2. The first may be any ε with 0 < ε ≤ 1 (the game used 1/2); the next two are then the same ε, and the last is 2ε. With ε = 1 the last line reads "2 < 2", which is false. Here you do not choose N at all: the assumption hands it to you sealed, as in {{lesson 06-03}}, and the argument must work for whatever N is inside.
:::

### Continuity: a window inside a band

A function f from ℝ to ℝ is *continuous at* a point x₀ (read "x zero") when:

for every ε > 0 there is δ > 0 such that, for every x with |x − x₀| < δ, |f(x) − f(x₀)| < ε.

δ is read "delta" (typed `\delta`). ε draws a band around the value f(x₀), δ draws a window around the point x₀, and over the window the graph stays inside the band.

:::figure I154 caption="What you're looking at: the graph of f, a band of half-width ε around the value f(x₀), and a window of half-width δ around x₀ over which the graph stays inside the band." misread="the window must be the widest δ that works"

For f(x) = 2x + 5, |f(x) − f(x₀)| = 2|x − x₀|, so δ = ε/2 works. The order is the limit's: ε first, then δ, which may depend on ε. When one δ, chosen before the point, must serve every point, the property is *uniform continuity* ({{lesson 35-05}}).

### Upper bounds and the least upper bound

An *upper bound* of a sequence is a number at least as large as every term. The climbing sequence, 1 − 1/(n + 1), starts {{fact 35-limits/demos/FirstTerms#climb eval}}. Every term is below 1, so 1 is an upper bound; so are 2 and 7. No number below 1 is: a term's distance below 1 is 1/(n + 1), which drops below any gap, so late terms pass 0.9. So 1 is the *least upper bound*, or *supremum*, and no term equals it. Mathlib writes the least upper bound of the terms of a sequence a as `⨆ n, a n`, read "the supremum over n of a n"; {{lesson 35-05}} reads it in a theorem.

:::figure I3501 caption="What you're looking at: the climbing sequence's terms crowding toward 1 on a number line; 1 is the least upper bound and is not a term; 2 and 7 are upper bounds too; later terms pass 0.9." misread="the least upper bound is the largest term"

:::fold Write something before opening: what is the largest term of the climbing sequence?
There is none. Each term is below the next, so whichever term you name, the next one is larger. The least upper bound, 1, is not a term at all. When a sequence does have a largest term, such as 3, 1, 2, 2, 2, …, that term is its least upper bound; in general the least upper bound is a number the terms approach or reach, never more than that.
:::

:::deeper Completeness: do the rationals q with q · q < 2 have a least rational upper bound?
They have the rational upper bound 3/2. No. The *completeness* of ℝ, taken as given in this chapter, says that every nonempty set of real numbers with an upper bound has a least upper bound. The rationals lack it: for this set the least upper bound is √2, and √2 is not rational. That last fact is also taken on trust here; Mathlib proves it (`demos/IrrationalCard.lean`):

```lean
/-- info: irrational_sqrt_two : Irrational √2 -/
#guard_msgs in
#check irrational_sqrt_two
```

{{lesson 35-05}} uses completeness through the intermediate value theorem.
:::

### When a proof ignores the order

The chapter's Lean definition `TendsTo` has the same three quantifiers in the same order (IN YOUR EDITOR reads it). `demos/FixedThreshold.lean` starts to prove that the reciprocal sequence tends to 0, picks the threshold 100 straight after the sceptic's ε, and stops:

:::read-the-error 35-limits/demos/FixedThreshold
- Lean reports on line {{fact 35-limits/demos/FixedThreshold first_error_line}}, at the theorem's `by`, where the unfinished proof began.
- What is left: after `intro ε hε`, `use 100`, `intro n hn` and `rw [recip, sub_zero]`, which unfolds the definition `recip` of the reciprocal sequence and removes the `- 0`, Lean still needs 1/(n + 1) within ε of 0, knowing only `hε : ε > 0` and `hn : n ≥ 100`. `↑n` is read "cast n", the natural number n seen as a real ({{lesson 31-02}}). `case h` is the name `use` gives to what is left of the `∃` once N is chosen.
- The cause is the `use 100` line: it chose N without looking at ε.
- No later line can repair it: for ε = 1/1000 at n = 500 the claim reads 1/501 < 1/1000, which is false. The fix is a threshold that depends on ε, which {{lesson 35-01}} writes.
:::

:::not-proved
These paper proofs were checked by you, not by a machine. They take the Archimedean property as given, and use school algebra, such as "taking reciprocals of positive numbers reverses an inequality", without writing out each use. They are about the paper definition, which nothing here ties to the Lean definition `TendsTo`, and a blank filled wrongly would pass unnoticed. From {{lesson 35-01}} on, Lean checks every step.
:::

:::from-code
Read ε as the tolerance of an approximate-equality assertion, `abs(actual - expected) < tol`, and N as a warm-up period. The definition then says: for every tolerance you might configure, there is a warm-up after which every reading passes, and keeps passing. A metric that passes, fails and passes again forever has no limit, however often it passes. A health check that is "eventually green" must stay green from some tick on, which is the alternating sequence's lesson read as an alert.
:::

:::from-math
Bolzano and Cauchy stated limits in words in the 1810s and 1820s; the form with explicit quantifiers over ε and N became standard through Weierstrass and his students later in the century. The definition is the limit in the metric space ℝ with the distance d(x, y) = |x − y|, and {{lesson 35-04}} connects it to Mathlib's `Filter.Tendsto`, which states limits for every topological space. Completeness is what separates ℝ from ℚ; Dedekind's construction of ℝ from cuts of ℚ (1872) was built to make it hold.
:::

## IN YOUR EDITOR

Open `math/chapters/35-limits/demos/ReadTheDefinition.lean`. Lean prints the chapter's definition back:

```lean
/--
info: def ReadTheDefinition.TendsTo : (ℕ → ℝ) → ℝ → Prop :=
fun a L => ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε
-/
#guard_msgs in
#print TendsTo
```

Read the second line against the paper sentence. `TendsTo a L` is a `Prop`, a statement, which proves nothing by being written. `∀ ε > 0,` is the sceptic's first move; `∃ N,` is yours (N is a natural number, since it is compared with an index); `∀ n ≥ N,` is the sceptic's second move; `|a n - L| < ε` is the band.

Now open `math/chapters/35-limits/demos/FixedThreshold.lean` and put the cursor at the end of the `intro n hn` line (line {{fact 35-limits/demos/FixedThreshold#s3 line}}). The Infoview shows:

:::state 35-limits/demos/FixedThreshold@s3 after

Read it as the paper sentence with N = 100: "for this ε > 0, and this index n ≥ 100, the term with index n is within ε of 0". `recip n` is the term with index n of the reciprocal sequence, which the demo defines under that name. The ε is one the sceptic chose, and nothing in the state ties 100 to it. Move the cursor to the line before and compare: there the threshold is already 100, and n is not yet named.

Then check this lesson's answer files from the repository root:

```sh
./prove check 35-00
```

Before you write anything, each item reports starter state and names its unanswered questions. Once every answer is in, an item whose answers are all right reports "goal met"; a wrong answer is named with a hint and a link to this lesson, never with the answer. To check the demo on its own, run `./prove check math/chapters/35-limits/demos/FixedThreshold.lean`. You should see:

:::expected 35-limits/demos/FixedThreshold

## PRACTICE

**Warm-up** (`35-00-ex1`): read the first terms of three sequences, and find by hand the index from which the running mean stays within 10 ms of 120 ms.

**Core** (`35-00-ex2`): decide the two quantifier orders on three sequences, and name a least upper bound.

**Read the proof state** (`35-00-st`, off the clock): read the printed definition and the stopped proof in your editor, and say who chooses what, and when.

**Paper** (off the clock): the two proofs with blanks in REASON. Check your blanks against the rubric in "35-00 check your explanation", in `math/chapters/35-limits/HINTS.md`.

:::exercises

## EXPLAIN IT

Open `math/chapters/35-limits/NOTES.md` (run `./prove notes 35` first if it does not exist yet) and answer the three prompts under 35-00, about the paper proof that the reciprocal sequence tends to 0:

1. What I proved, and why the statement says what I meant.
2. Which hypothesis or definition, if changed, breaks it.
3. What this proof does not establish.

Compare your answers with "35-00 check your explanation" in `math/chapters/35-limits/HINTS.md`.

## CARDS

```card
id: 35-00-a
q: In "for every ε > 0 there is N such that every term from index N on is within ε of L", what may N depend on?
a: On ε, which is chosen before it. Not on the index n, which is chosen after N.
```

```card
id: 35-00-b
q: What is the least upper bound of 0, 1/2, 2/3, 3/4, …, and is it one of the terms?
a: 1. No term equals 1, so a least upper bound need not be a value of the sequence.
```
