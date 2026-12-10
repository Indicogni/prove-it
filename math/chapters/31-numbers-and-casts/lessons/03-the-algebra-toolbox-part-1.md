---
id: 31-03
title: The algebra toolbox, part 1
minutes: 40
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [ring, linarith, norm_num, positivity]
constructs: []
requires: []
lens: both
lab: tactic-predictor
lab_model: 31-numbers-and-casts/examples/Territories
figures: [I26, I98, I3103]
recall: [07-05-a, 10-02-a, 31-02-b]
skills: [search, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. The first is from {{lesson 07-05}}: what `omega` does with a product of two unknowns. Every tool in this lesson has a list of things it treats as unknowns it cannot look inside, and knowing that list is most of knowing the tool. The second is from {{lesson 10-02}}: why `decide` refuses a goal that `omega` proves. Today asks the same question about four tools from Mathlib. The third is from {{lesson 31-02}}: which cast tactic moves casts toward the variables, and what it needs before it can handle `a - b` on ℕ. The tools of this lesson work inside one number system, and the cast tactics are how a goal gets into the one you want.

## COMMIT

In {{lesson 10-02}} you met the *territory* of a tool: the kind of goal it is built to settle, drawn there as a map of decision procedures. `omega`'s territory is linear arithmetic over ℕ and ℤ: sums of unknowns times fixed numbers, with `/` and `%` by a fixed number and truncated subtraction allowed. This lesson adds four tools from Mathlib, {{tactic ring}}, {{tactic linarith}}, {{tactic norm_num}} and {{tactic positivity}}, and maps their territories beside `omega`'s. First, two predictions from what you already know.

The running example is the midpoint of a binary search, from {{lesson 31-01}}, and its twin from mathematics, the mean of two real numbers.

```commit
id: a
kind: choice
prompt: `lo` and `hi` are real numbers, and `h : lo ≤ hi`. The goal is `lo ≤ (lo + hi) / 2`: the mean of the two is at least the lower one. Does `omega` close it?
choice: x | Yes: it is linear arithmetic, and `omega` decides linear arithmetic. | misc=M46
choice: y | Yes: `omega` treats the real numbers like integers. | misc=omega-casts-reals
choice: z | No: `omega` reads only facts about ℕ and ℤ. | correct
feedback: x | The claim is linear, and it is true. But `omega`'s territory is linear arithmetic over ℕ and ℤ, not every linear claim: its method works with whole numbers only. Over ℝ it finds no fact it can use, and says so.
feedback: z | Right. The goal and the hypothesis are about real numbers, and `omega` collects only facts about natural numbers and integers. It finds none, and its message says exactly that.
feedback: y | `omega` converts nothing. A real number is not an integer, and treating it as one would change the claim: `(lo + hi) / 2` rounds on ℤ and does not on ℝ. So `omega` leaves real numbers alone, and then it has nothing to work with.
```

The second prediction is about {{tactic ring}}, Mathlib's tool for the equations of school algebra: it multiplies out both sides with the laws of algebra and compares what it gets.

```commit
id: b
kind: choice
prompt: Over ℕ, with `h : b ≤ a` in the context, does `ring` close the goal `a - b + b = a`?
choice: x | No: `ring` reads no hypothesis, and to it `a - b` is an unknown. | correct
choice: y | Yes: with `h` the claim is true, and `ring` proves true equations. | misc=ring-uses-hypotheses
choice: z | Yes: `ring` cancels `- b + b`, as in algebra. | misc=ring-knows-nat-sub
feedback: x | Right. The claim is true given `h`, but `ring` uses only the laws of algebra, never the context, and on ℕ the truncated `a - b` follows none of them. REASON shows the goal it leaves.
feedback: y | The claim is true given `h`, and `omega` proves it. But `ring` never looks at the context: it proves the equations that hold by the laws of algebra alone, whatever the hypotheses say.
feedback: z | The cancelling law holds where `a - b` is a real subtraction, as in ℤ or ℝ. On ℕ, `a - b` stops at 0 whenever `a < b`, so `ring` cannot treat it as subtraction; to `ring` it is one unknown, and nothing cancels.
```

## LAB

:::lab tactic-predictor model=31-numbers-and-casts/examples/Territories caption="What you're looking at: small goals about real and natural numbers, each tried with ring, linarith, norm_num, positivity and omega; Lean ran every tool on every goal, and the lab shows which closed it and which failed."
For each goal, say which tools close it before you look. The first goal is commit a's; another is its twin over ℕ. `^` is read "to the power", and `x ^ (n + 1)` is `x` to the power `n + 1`, for any natural number `n`. Note the goals where your first choice failed, and read what it printed.
:::

:::reveal a
No. In the lab, `omega` on the real-number goal reports "No usable constraints found": it looked for facts about ℕ and ℤ and found none. `linarith` closed it. The file `MidpointWrongTool.lean` states the claim twice, over ℕ and over ℝ, and gives each the other's tool. Both claims are true, and both tools fail. Here is the output:
:::

:::expected 31-numbers-and-casts/demos/MidpointWrongTool

:::misconception M46 src=math/chapters/31-numbers-and-casts/demos/MidpointWrongTool.lean
"`omega` knows arithmetic" is the belief to drop. `omega` is a procedure for one kind of arithmetic, linear facts about natural numbers and integers. A claim about real numbers is outside it, however simple. The swap fails as well: `linarith`, the tool for the real-number version, fails on the natural-number version, for a reason REASON reads from that first message.
:::

:::reveal b
No. `ring` leaves the goal open, with `h` unused in the context: `sub_add_nat` in `demos/RingTerritory.lean`, whose output REASON reads. `ring` proves equations that hold in every commutative ring (REASON says what that is), using those laws and nothing else; it never reads a hypothesis, and truncated subtraction is not a ring operation, so `a - b` is one unknown to it. The claim itself is true given `h`, and `omega` proves it (`sub_add_back` in `examples/SubAddBack.lean`). Without the *guard* `h` ({{lesson 12-03}}'s word for a hypothesis that rules out the inputs where a claim breaks) it would be false: on natural numbers `2 - 3 + 3` evaluates to {{fact 31-numbers-and-casts/examples/SubAddBack#e1 eval}}, not 2, while on integers it evaluates to {{fact 31-numbers-and-casts/examples/SubAddBack#e2 eval}}.
:::

## REASON

### One claim, two worlds

If you picked "it is linear arithmetic", you read `omega` as a tool for a kind of claim. It is a tool for a kind of claim *in a kind of number system*: `(lo + hi) / 2` rounds down over ℕ ({{lesson 01-02}}, or {{lesson 01-00}} on the fast lane) and is exact over ℝ.

:::two-handed math name="the mean in ℝ"
The mean of two real numbers is at least the smaller one. Over ℝ, `/ 2` is exact halving, and `linarith` proves the claim from `h` (`demos/MidpointTwoTools.lean`):

```lean
theorem lo_le_mid_real (lo hi : ℝ) (h : lo ≤ hi) : lo ≤ (lo + hi) / 2 := by
  linarith
```
:::

:::two-handed code name="the midpoint in ℕ"
The index a binary search probes is at least `lo`. Over ℕ, `/ 2` rounds down, and `omega`, which knows that rule, proves the claim from `h` (`demos/MidpointTwoTools.lean`):

```lean
theorem lo_le_mid_nat (lo hi : ℕ) (h : lo ≤ hi) : lo ≤ (lo + hi) / 2 := by
  omega
```
:::

Swapped, both fail: that was the output after commit a. The rest of REASON asks three questions of each new tool: what it closes, how, and what it cannot see.

### `ring`: multiply out, then compare

:::familiar math
A *commutative ring* is a number system with `+`, `-` and `*`, a `0` and a `1`, where the laws of school algebra hold: `+` and `*` are associative and commutative, `*` distributes over `+`, adding 0 and multiplying by 1 change nothing, and every `a` has a negative `-a` with `a + -a = 0`. ℤ, ℚ and ℝ are commutative rings. ℕ has no negatives, so it satisfies every law but the last: it is a commutative *semiring*.
:::

`ring` proves an equation by using only these laws. It rewrites each side into a *normal form*: a sum of terms, each a number times a product of powers of the unknowns. If the two normal forms are the same, the equation holds in every commutative ring, whatever the unknowns stand for, and `ring` has built a proof that the kernel checks. `ring` also knows the laws of powers, so it handles the lab's goal with the unknown exponent `n`.

Three things follow from "only these laws". `ring` proves equations, not inequalities. It reads no hypothesis, since `h : a = b` is not a law of rings. And on ℕ, truncated subtraction is not a ring operation, so `ring` treats `a - b` as one unknown. `RingTerritory.lean` runs `ring` on four equations. When `ring` cannot close a goal, it falls back to `ring_nf`, which rewrites the goal into normal form, and leaves an information line on the `ring` line suggesting `ring_nf`; the error sits on the theorem, with the goals left over. Both messages, on the `ring` line of `sub_add_nat`:

:::state 31-numbers-and-casts/demos/RingTerritory@r1 after

The whole file's errors:

:::expected 31-numbers-and-casts/demos/RingTerritory

The first two theorems, the square of a sum over ℝ and over ℕ, pass. If you picked "with `h` the claim is true" in commit b: `h : b ≤ a` sits in the context of `sub_add_nat`, and the goal left over still holds `a - b`. If you picked "`ring` cancels `- b + b`": nothing cancelled. `ignores_h` needs `h`, and the goal left over is `h` itself.

:::lean src=math/chapters/31-numbers-and-casts/demos/RingTerritory.lean
`ring` never looks at the context; {{lesson 31-05}} brings `linear_combination`, which hands equations from the context to `ring`.
:::

:::fold Write something before opening: ring proves (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 over ℕ, which has no negatives. Why does that not contradict its failure on a - b + b = a?
The square identity uses only `+`, `*` and laws that ℕ satisfies, so multiplying out works the same way on ℕ as on ℝ. The subtraction claim uses `-`, and on ℕ that `-` is not the ring subtraction: it stops at 0. `ring` can do nothing with it but treat `a - b` as an unknown, and with `a - b` unknown the two sides do not match.
:::

### `linarith`: weights that reach 0 < 0

A claim is *linear* when every unknown appears only multiplied by a fixed number: `2 * lo + hi ≤ 3` is linear, `lo * hi ≤ 3` and `x ^ 2 ≥ 0` are not. An *ordered field* is a number system with `+`, `-`, `*`, `/` and a `≤` that behave as on the rational numbers: ℚ and ℝ are ordered fields, ℕ and ℤ are not, because they have no exact `/`. `linarith` proves linear goals `<`, `≤` and `=` that follow from the hypotheses, over ordered fields.

First the mean on paper, by contradiction. Suppose the goal is false: `(lo + hi) / 2 < lo`. Double both sides: `lo + hi < 2 * lo`, that is, `hi < lo`. Together with `h : lo ≤ hi`, this gives `lo < lo`, which is impossible.

<!-- lint-allow: number reason=the weights 1 and 2 are the worked arithmetic of the paper proof above, not a count of Lean output -->
`linarith` does the same thing mechanically. It negates the goal and adds it to the hypotheses. It writes every fact as "something compared with 0": `h` becomes `lo - hi ≤ 0`, and the negated goal becomes `(lo + hi) / 2 - lo < 0`. Then it looks for a weight for each fact, a number at least 0, such that the weighted sum of the left sides cancels to exactly 0 and at least one fact with a weight is strict. For the mean, weight 1 on `h` and weight 2 on the negated goal work: 1·(lo − hi) + 2·((lo + hi)/2 − lo) = lo − hi + lo + hi − 2·lo = 0. The second fact is strict, so the sum says `0 < 0`. The facts cannot all hold, and the negated goal is the one that has to go.

:::figure I3103 caption="What you're looking at: the mean's facts as rows, each with a weight; the weighted rows add up to 0 < 0. Below, a goal where no weights exist, so linarith fails on a true claim." misread="`linarith` tries values until one works"

The weights are a *certificate*. A search program finds them; then `linarith` builds a proof from the weights alone, with `ring` checking that the sum cancels, and the kernel checks that proof. Within what it reads, the search over ℝ is complete:

:::math src=https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/Linarith/Frontend.html
A finite set of linear inequalities over ℚ or ℝ, strict or not, has no common solution exactly when such nonnegative weights exist: this is Motzkin's transposition theorem, a relative of Farkas' lemma. So `linarith` is complete for linear arithmetic over ordered fields: if the comparisons in the context, read as linear facts about their atoms, imply the goal, it finds the weights. It does not look inside `∧`, `∨`, `∀`, `≠` or definitions, and on a false goal it only fails; it never reports a counterexample. Over ℤ it can fail on claims that are true, as Mathlib's documentation of the tactic warns.
:::

Everything else is an unknown to `linarith`. A product or a power of unknowns, such as `x ^ 2`, becomes one fresh unknown, like a new letter `u` with no link to `x`. So does the natural-number division `(lo + hi) / 2`, which rounds: no weight can express rounding, which is why `linarith` failed on `lo_le_mid_nat` after commit a. Here is `linarith` on a true inequality that is not linear:

:::read-the-error 31-numbers-and-casts/demos/LinarithIsLinear
- Lean underlines `linarith` in `sq_nonneg'`, on line {{fact 31-numbers-and-casts/demos/LinarithIsLinear first_error_line}}. The first theorem of the file, the mean is at most `b`, passed.
- `a✝ : x ^ 2 < 0` is the negated goal that `linarith` added. `a✝` is a name Lean made up, and the `✝` marks a name you cannot type. The goal below it is `False`: `linarith` argues by contradiction.
- "failed to find a contradiction" means that no weights exist for these facts, not that the claim is false. The claim is true. To `linarith`, `x ^ 2` is one unknown, and the only fact about it is `u < 0`, which some value of `u` satisfies.
- The fix is a tool that knows squares: `positivity`, below, proves `0 ≤ x ^ 2` (`demos/ToolsOverlap.lean`); or `nlinarith` ({{lesson 31-04}}), which adds products of facts to the list.
:::

### `norm_num`: arithmetic on numerals, done exactly

{{lesson 31-01}} showed `decide`, `rfl` and `simp` failing on `(2 : ℝ) + 2 = 4`: a real number is not something Lean can run. `norm_num` does not run anything. It reads each numeral as an exact fraction, `0.1` as one tenth, computes with the fractions, and proves each step as it goes. It works the same way in ℕ, ℤ, ℚ and ℝ, on `+`, `-`, `*`, `/`, powers by a numeral, and comparisons. From `NormNumNumerals.lean`:

```lean
theorem thirds : (1 / 3 : ℝ) + 1 / 6 = 1 / 2 := by
  norm_num
```

The same file proves `tenths`, `(0.1 + 0.2 : ℝ) = 0.3`, the equation that `Float` gets wrong in {{lesson 31-01}}: nothing is rounded. `norm_num` also rewrites with `simp`'s lemmas ({{lesson 10-01}}), which is how it split the `∧` of the lab's decimal goal. Its territory ends where the unknowns begin: it does not multiply out `(a + b) ^ 2` (`demos/TerritoryBorders.lean`).

### `positivity`: reading the shape

`positivity` proves goals of three forms: `0 < e`, `0 ≤ e` and `e ≠ 0`. It reads `e` from the outside in, with rules about shapes: a square is at least 0; a sum of parts that are at least 0, one of them positive, is positive; a positive number divided by a positive number is positive; a numeral is checked. At a bare variable `x` it looks for a hypothesis `c < x`, `c ≤ x` or `x ≠ 0`, where `c` is a numeral it can check is at least 0: from `2 < x` it gets `0 < x`, by arithmetic on numerals. At a difference `a - b` it needs `b < a` or `b ≤ a` as written, and it does not combine facts. `PositivityReadsShape.lean` gives it nine goals; the first six pass, among them `0 < x` from `2 < x` and from `3 ≤ x`, and `0 < x ^ 2` from `x ≠ 0`:

:::expected 31-numbers-and-casts/demos/PositivityReadsShape

The first failure is `x - 1` with no fact about `x`. The second is `0 < x ^ 2`, which is false at `x = 0`; the message adds that `0 ≤ x ^ 2` would be within reach. The third, `0 < x - 1` from `h : 2 < x`, is true, and still fails: `x - 1` is a difference, and `2 < x` is not `1 < x` as written, although the same fact gave `pos_of_two_lt` its `0 < x`. `linarith` proves it. `positivity` does not add hypotheses together the way `linarith` does, and it proves nothing but these three forms.

### The map of territories

{{lesson 10-02}} drew a map of decision procedures for the spine's tools; the box below shows it again. The map after it puts the four Mathlib tools beside `omega`.

:::deeper The map from lesson 10-02
:::figure I26 caption="What you're looking at: the typical territory of each tool, with goals from lesson 10-02 plotted on it; territories overlap, and simp runs through them as a road of rewrites." misread="the boundaries are exact"
:::

:::figure I98 caption="What you're looking at: the territories of the five tools as overlapping regions, with goals from this lesson placed in them; one true inequality sits outside all of them." misread="`linarith` proves any inequality"

The five tools side by side:

| Tool | Closes | Reads hypotheses | Fails on |
|---|---|---|---|
| `omega` | linear facts over ℕ and ℤ, with `/` and `%` by numerals and truncated `-` | yes | anything about ℝ; products of unknowns |
| `ring` | equations true in every commutative ring | no | inequalities; truncated `-` on ℕ; equations that need a hypothesis |
| `linarith` | linear `<`, `≤`, `=` that follow from the hypotheses, over ordered fields (also tried on ℕ and ℤ) | yes | products and powers of unknowns; rounding division |
| `norm_num` | arithmetic on numerals, in every number type | no | algebra with unknowns |
| `positivity` | `0 < e`, `0 ≤ e`, `e ≠ 0` from the shape of `e` | for a variable `x`, `c < x`, `c ≤ x` or `x ≠ 0` with a numeral `c` at least 0; for `a - b`, `b < a` or `b ≤ a` as written | other goals; a difference whose bound needs arithmetic, such as `0 < x - 1` from `2 < x` |

:::deeper Where territories overlap
`linarith` reads every fact multiplied out, as `ring` would, so it also proves the square of a sum: once both sides are multiplied out, the products of unknowns cancel before it needs to understand them. `ring` and `linarith` both compute with numerals, so `(0.1 + 0.2 : ℝ) = 0.3` is in three territories. `ToolsOverlap.lean` proves each of these. `norm_num` reads no hypothesis: given `h : 0 < x`, it leaves the goal `0 < x` open (`TerritoryBorders.lean`). And the two-square inequality `2 * a * b ≤ a ^ 2 + b ^ 2`, the algebraic core of AM–GM, is outside all five (`TerritoryBorders.lean`); {{lesson 31-04}} and {{lesson 31-05}} take it up.
:::

### Names for the small steps

A tactic is the right size for a whole goal. Sometimes a proof needs one small step: turning `x + 0` into `x` inside a larger term, or handing `linarith` a fact it cannot find. On paper such a step has no name ("adding zero changes nothing"); in Mathlib it has one, stated once for ℕ, ℤ, ℚ and ℝ alike.

| Name | Says | Read it as |
|---|---|---|
| `add_zero a`, `zero_add a` | `a + 0 = a`, `0 + a = a` | adding zero changes nothing |
| `mul_zero a` | `a * 0 = 0` | multiplying by zero gives zero |
| `mul_one a`, `one_mul a` | `a * 1 = a`, `1 * a = a` | multiplying by one changes nothing |
| `zero_lt_one`, `one_pos` | `0 < 1` | two names for one fact |
| `sub_nonneg` | `0 ≤ a - b ↔ b ≤ a` | a difference is at least zero exactly when the first number is the larger |
| `abs_lt` | `\|a\| < b ↔ -b < a ∧ a < b` | a distance below `b` is a pair of inequalities |
| `le_abs_self a` | `a ≤ \|a\|` | a number is at most its absolute value |

:::deeper Using the names, and their `#check` cards
The naming convention of {{lesson 30-02}} reads them off: the name says the conclusion, `add_zero` for "add zero", `pos` for `0 < …`, `nonneg` for `0 ≤ …`. A law that is an `↔` (read "if and only if") is used in one direction with `.mp`, left to right, or `.mpr`, right to left. In `demos/AlgebraVocabulary.lean`, `abs_lt.mp h` turns `|x| < 1` into `-1 < x ∧ x < 1`, `.2` takes the right half, and `linarith` finishes:

```lean
example (x : ℝ) (h : |x| < 1) : x < 2 := by
  have h1 := (abs_lt.mp h).2
  linarith
```

`linarith` alone fails on this goal (the demo pins its message), because `|x|` is one more unknown to it, unrelated to `x`; the name supplies the fact that relates them.

Each card below is Lean's own statement of a law. The square brackets list what the type must support, as {{lesson 30-04}} reads them; the absolute value needs subtraction, so `abs_lt` and `le_abs_self` are for ℤ, ℚ and ℝ. On this version of Mathlib `mul_zero` is a field of the structure `MulZeroClass`, so its card prints the longer name; you still write `mul_zero`.

```lean src=math/chapters/31-numbers-and-casts/demos/AlgebraVocabulary.lean lines=19-66
```
:::

:::preview One more tool: `grind`
On the core paths, {{lesson 10-03}} teaches `grind`, a tactic of Lean itself that covers several of these territories at once: it multiplies out as `ring` does, and it adds up linear facts from the hypotheses as `linarith` does. Here it is to read only. `demos/GrindPreview.lean` runs it on three goals of this lesson:

```lean src=math/chapters/31-numbers-and-casts/demos/GrindPreview.lean
-- The square of a sum, an equation in every commutative ring.
example (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by
  grind

-- The mean of two numbers is at least the smaller one, from a hypothesis.
example (lo hi : ℝ) (h : lo ≤ hi) : lo ≤ (lo + hi) / 2 := by
  grind

-- The two-square inequality.
/-- error: `grind` failed -/
#guard_msgs (substring := true) in
example (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  grind
```

The third goal is outside its reach for the reason it is outside `linarith`'s: `a ^ 2` is an unknown it does not look inside. A one-word close that spans several territories also says the least about why the goal holds, which is why this chapter's exercises ask for the tool whose territory fits.
:::

:::from-code
`ring` is the expand-and-compare of a computer algebra system: `expand(lhs - rhs) == 0` in SymPy, except that it also emits a proof. `linarith` is a linear-programming solver that returns its certificate instead of a yes or no, and the certificate is checked independently of the solver. `norm_num` computes with exact fractions, as `fractions.Fraction` does in Python, never with floating point.
:::

:::from-math
The weights of `linarith` are a certificate of infeasibility in the sense of linear programming: the dual solution that proves the primal has none. This is the "certifying algorithm" pattern: an untrusted program searches, and a small trusted checker verifies what it returns. Here the checker is Lean's kernel: if the search returned wrong weights, the check would fail, and nothing false would be accepted.
:::

:::paper
The mean is at least the lower end. Let lo ≤ hi be real numbers. Adding lo to both sides gives 2·lo ≤ lo + hi. Dividing by 2, which is positive, keeps the inequality: lo ≤ (lo + hi)/2. On natural numbers, where division rounds down, the claim still holds: 2·lo ≤ lo + hi says that (lo + hi)/2, before rounding, is at least lo, and rounding down to a whole number cannot go below the whole number lo.
:::

:::not-proved
The four tactics are search procedures that nobody has to trust: each builds a proof term, and the kernel checks it. The midpoint theorems rest on Mathlib's construction of ℝ, which uses classical logic; their axioms are {{fact 31-numbers-and-casts/demos/MidpointTwoTools axioms}}. They say nothing about `Float`, and nothing about a program that computes `(lo + hi) / 2` with fixed-width integers, where the sum can overflow before the division.
:::

## IN YOUR EDITOR

Open `math/chapters/31-numbers-and-casts/examples/Territories.lean` and put the cursor at the start of the `linarith` line of `lo_le_mean`, line {{fact 31-numbers-and-casts/examples/Territories#t1 line}}. The Infoview shows the goal every candidate in the lab was given:

:::state 31-numbers-and-casts/examples/Territories@t1 before

Replace `linarith` by `omega`, then by `ring`, and read each message in the Infoview; undo when you are done. With `ring` you will see the two messages of `sub_add_nat` in REASON: the information line suggesting `ring_nf`, and the error on the theorem. Clicking the suggestion only replaces `ring` by `ring_nf`, which rewrites the goal and proves nothing. Then check this lesson's exercises from the repository root:

```sh
./prove check 31-03
```

To check the worked file on its own, run `./prove check math/chapters/31-numbers-and-casts/examples/Territories.lean`. You should see:

:::expected 31-numbers-and-casts/examples/Territories

## PRACTICE

**Warm-up** (`31-03-ex1`): a supplied model proves the square of a sum with one tactic. Four more statements about real numbers follow; pick the tool for each by the shape of its goal.

**Core** (`31-03-ex2`): the midpoint stays inside the range, over ℝ and over ℕ, and two facts about the half gap. Every proof is yours.

**Read the proof state** (`31-03-st`, off the clock): read the report on `MidpointWrongTool.lean`, find the hypothesis `linarith` added, and say why each tool failed.

:::exercises

## EXPLAIN IT

Open `math/chapters/31-numbers-and-casts/NOTES.md` (run `./prove notes 31` first if it does not exist yet) and answer the three prompts under 31-03, about the Core exercise `31-03-ex2`.

Compare your answers with "31-03 check your explanation" in `math/chapters/31-numbers-and-casts/HINTS.md`.

## CARDS

```card
id: 31-03-a
q: Name the tool for each goal: a polynomial identity; a linear inequality that follows from the hypotheses, over ℝ; arithmetic on numerals; `0 < e` from the shape of `e`; a linear fact about ℕ with rounding division.
a: `ring`; `linarith`; `norm_num`; `positivity`; `omega`.
```

```card
id: 31-03-b
q: `demos/LinarithIsLinear.lean` runs `linarith` on `0 ≤ x ^ 2` for a real `x`, and Lean reports "linarith failed to find a contradiction", with `a✝ : x ^ 2 < 0` among the facts. An assistant summarises: "linarith reports that 0 ≤ x ^ 2 is false." Is the summary accurate?
a: No. `a✝ : x ^ 2 < 0` is the negated goal that `linarith` assumed, and "failed" means it found no weights that add up to `0 < 0`, because `x ^ 2` is one unknown to it. The claim is true, and `positivity` proves it (`demos/ToolsOverlap.lean`).
```
