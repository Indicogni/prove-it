---
id: 23-02
title: Find the overflow
minutes: 40
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [bv_decide]
constructs: []
requires: []
lens: both
lab: tactic-predictor
lab_model: 23-bits/demos/FindTheOverflowMoves
figures: [I2305, I82]
recall: [10-02-a, 10-03-a, 05-05-b]
skills: [adversarial-inputs, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: why {{tactic decide}} refuses a claim with a free variable ({{lesson 10-02}}), what the values in a failed {{tactic grind}} report mean when the tactic could not see a definition ({{lesson 10-03}}), and how to write a witness for a theorem ({{lesson 05-05}}). All three return today. You will watch `decide` run out of room, meet a new tool that, like `grind`, can report values from its own picture of the code, and turn a reported input into a theorem with a witness.

## COMMIT

A log service keeps an index of its log file: the byte offset at which each record starts, in order. To find the first record at or after a given offset, it runs a **binary search** ({{lesson 22-04}}). The search keeps a window of the index, from position `lo` to position `hi`. Each step probes the middle position `mid`, compares the offset stored there with the target, and keeps the half of the window where the target can be, as figure I2305 shows. The window halves at every step, so it shrinks to one entry fast, but only if `mid` lies inside the window: a `mid` below `lo` probes an entry the search has already ruled out, and the next window can grow instead of shrink. Offsets are `UInt64` words ({{lesson 23-01}}), because log files can be larger than 4 GiB. The middle is computed by a helper:

```lean src=chapters/23-bits/demos/MidNaiveTests.lean
def midNaive (lo hi : UInt64) : UInt64 := (lo + hi) / 2
```

A search is correct only if every probe stays inside the range: `lo ≤ midNaive lo hi ≤ hi` whenever `lo ≤ hi`.

:::figure I2305 caption="What you're looking at: one step of binary search over sorted offsets; the probe mid splits the window lo to hi, and the search keeps the half where the target can be." misread="binary search works whatever mid is"

```commit
id: a
kind: choice
prompt: `midNaive lo hi := (lo + hi) / 2` passes tests with (10, 20), (0, 1000000) and (4096, 8192). For which pairs with `lo ≤ hi` does `lo ≤ midNaive lo hi` fail?
choice: x | None: the tests cover the inputs that occur in practice. | misc=overflow-needs-absurd-inputs
choice: z | None: dividing by 2 brings the sum back into range. | misc=halving-undoes-wrap
choice: y | Every pair whose sum is at least `2 ^ 64`. | correct
choice: w | Only the single pair at the very top of the range. | misc=overflow-needs-absurd-inputs
feedback: x | The tests choose small offsets, and a sum of small offsets never reaches `2 ^ 64`. The inputs that occur in practice are the ones the program receives: a large file, a corrupted index entry, or an offset an attacker sends. A test passes for the inputs it tried and says nothing about the others.
feedback: y | Right. `lo + hi` is computed at type `UInt64`, so a sum of `2 ^ 64` or more wraps: it loses `2 ^ 64`, which leaves less than `lo`, and half of that is less still. The reveal shows it on one pair near the top.
feedback: z | The division runs on the sum after it has wrapped. By then the carry out of the top bit is gone, and no later step can bring it back: halving a wrong number gives a smaller wrong number.
feedback: w | The pair at the very top is one of them, but every pair with `lo` at least `2 ^ 63` and `hi ≥ lo` wraps too, and so do many pairs with a smaller `lo`: about half of the pairs with `lo ≤ hi`, which is a quarter of all ordered pairs.
```

The next question uses widths small enough to try every input. `BitVec 4` ("bit vector of width 4", {{lesson 23-01}}) holds the numbers 0 to 15 and wraps at 16. The same helper at that width is `midNaive4`.

```commit
id: b
kind: choice
prompt: Ask `decide` about the same claim for 4-bit numbers, 16 values each. What does it report?
choice: x | That the claim is false, and the first pair that breaks it. | misc=M97
choice: z | That the claim holds: 4-bit numbers are too small to wrap. | misc=overflow-needs-absurd-inputs
choice: w | That the claim is false at 4 bits, and so at every width. | misc=small-width-verdict-transfers
choice: y | That the proposition is false, and nothing more. | correct
feedback: x | `decide` evaluates a `Decidable` instance to `true` or `false`, and reports only that value. The instance for "every pair" checks pairs one by one inside the evaluation, but it returns a Boolean, not the pair where it stopped.
feedback: y | Right. `decide` evaluates the claim about the 256 pairs to `false` and reports that verdict. To learn which pair fails, you need another tool; the lab and REASON show it.
feedback: z | Small widths wrap sooner, not later: 9 + 9 is 18, which is 2 at width 4. Every width has a top, and sums that pass it wrap.
feedback: w | `decide` reports on the claim it was given, which is about 4-bit numbers only. This claim happens to fail at every width, but `decide` did not check that, and a claim can hold at one width and fail at another. Each extra bit also doubles the values of one number: at 64 bits there are `2 ^ 128` pairs, and REASON shows `decide` running out of its work budget on a true claim about two bytes.
```

## LAB

:::lab tactic-predictor model=23-bits/demos/FindTheOverflowMoves caption="What you're looking at: the 64-bit midpoint claim after `unfold midNaive`, and four tactics Lean ran as the next step, each with what it printed."
Three of the candidates are tools you know. Predict, for each of `decide`, `omega` and `grind`, what it does on this goal about two `UInt64` words: proves it, says it is false, or stops with a message that says neither. Which of your answers rests on the free variables `lo` and `hi`, and which on the width? Then read the three messages. `grind`'s report ends with values too; they are where its search stopped, not a verdict that the claim is false ({{lesson 10-03}}). The fourth candidate is this lesson's new tool: read its message last, as the contrast.
:::

:::reveal a
The tests pass. Then one pair near the top of the range, from `demos/MidNaiveTests.lean`; the comment above the last line is Lean's output, locked in by `#guard_msgs`:

```lean src=chapters/23-bits/demos/MidNaiveTests.lean
#guard midNaive 10 20 == 15
#guard midNaive 0 1000000 == 500000
#guard midNaive 4096 8192 == 6144

/-- info: 9223372036854775799 -/
#guard_msgs in
#eval midNaive 0xFFFF_FFFF_FFFF_FFF0 0xFFFF_FFFF_FFFF_FFFE
```

`#guard` evaluates a Boolean and fails the build if it is `false`; all three hold. The last pair is two offsets in the top sixteen bytes of the range. Their sum passes `2 ^ 64` and wraps, and the "midpoint" is about `2 ^ 63`: roughly half of `lo`. The probe leaves the range, and the search reads the wrong record or loops.
:::

:::reveal b
`decide` says the claim is false and stops there. The message quotes the whole proposition, which is about every pair, and names no pair.
:::

:::read-the-error 23-bits/demos/MidNaiveDecideFour
- Lean underlines `decide` itself, on line {{fact 23-bits/demos/MidNaiveDecideFour first_error_line}}: the tactic did its job and found the answer `false`.
- "proved that the proposition … is false": `decide` evaluated the claim, which is about every pair of 4-bit numbers, to `false`. The proposition it prints is the `∀` claim, not an instance of it.
- The cause is the claim: at width 4, `lo + hi` wraps at 16, as at width 64 it wraps at `2 ^ 64`. The message is a refutation without a witness.
- Next move: you know the claim is false; to see why, find a pair. `#eval` on candidates you choose, or a tool that reports an assignment, the subject of REASON.
:::

## REASON

### Tests pass, the claim fails

If you picked "none: the tests cover the inputs that occur in practice", you trusted the tests because their inputs look like real offsets. They are real offsets, and that is the problem: a person picking test values picks small round numbers, and two of those never add up to `2 ^ 64`. Which inputs reach the code is not up to the test writer. Real log files never get near `2 ^ 64` bytes. The realistic sources of a huge offset are values nobody chose on purpose: a corrupted index entry, or a request that names an offset, which lets someone else choose the value, and an attacker chooses the top of the range on purpose. One bad index entry is enough.

If you picked "dividing by 2 brings the sum back into range", look at the order of operations. `(lo + hi) / 2` adds first. The addition happens at type `UInt64`, so its result has 64 bits; the 65th bit of the true sum, the carry, has nowhere to go and is dropped. That is *overflow*: the true result does not fit the width. *Wrap* is what `UInt64` does about it, silently ({{lesson 23-01}}). The division then halves what is left.

Which pairs fail? Write `N` for `2 ^ 64`. Every word is below `N`, so a sum `lo + hi` is below `2N` and wraps at most once. If `lo + hi < N`, nothing wraps and the midpoint is the true one, between `lo` and `hi`. If `lo + hi ≥ N`, the word kept is `lo + hi - N`, and since `hi < N`, that is less than `lo`; half of it is less still. So the claim fails exactly on the pairs whose sum reaches `N`: about half of the pairs with `lo ≤ hi`, a quarter of all ordered pairs. At width 4, where every pair can be listed, {{fact 23-bits/examples/OverflowCounts#failingPairs eval}} of the {{fact 23-bits/examples/OverflowCounts#orderedPairs eval}} pairs with `lo ≤ hi` fail, out of {{fact 23-bits/examples/OverflowCounts#allPairs eval}} pairs in all (`examples/OverflowCounts.lean`). No test made of small offsets touches one of them.

### Every small input: `decide`

`decide` ({{lesson 10-02}}) evaluates a closed claim. A claim of the form "for every pair of 4-bit numbers" is closed: it has no free variables, only bound ones that range over finitely many values.

:::lean src=chapters/23-bits/demos/MidNaiveDecideFour.lean
Lean has a `Decidable` instance for a `∀` over `BitVec 4`, so `decide` can evaluate the 4-bit midpoint claim. It covers every input of the width, which no list of tests does, and its answer is one Boolean.
:::

Now the true claim. `midSafe8 lo hi := lo + (hi - lo) / 2` never adds `lo` and `hi`, and when `lo ≤ hi` it stays in range ({{lesson 23-04}} proves it at 64 bits). At width 8, `UInt8`, `decide` has `256 * 256` pairs to evaluate, {{fact 23-bits/examples/OverflowCounts#bytePairs eval}} (`demos/MidSafeDecideEight.lean`):

:::expected 23-bits/demos/MidSafeDecideEight

A *heartbeat* is Lean's measure of work done (it counts memory allocations, in thousands); the limit stops a tactic that would run for too long. Each extra bit doubles the values of one number, so it multiplies the pairs by four. Width 8 is already too much for `decide` under the default limit; width 64 has `2 ^ 128` pairs, and enumeration is out of reach for any tool.

:::fold Write something before opening: why would raising the heartbeat limit not rescue `decide` at 64 bits?
At width 8 there are `2 ^ 16` pairs; at width 64, `2 ^ 128`. If one pair cost a single machine instruction, a billion instructions a second for the age of the universe would still cover a tiny fraction of them. The limit is not the obstacle; the count is. A tool for 64 bits must reason about bits without listing values.
:::

### Every 64-bit input: `bv_decide`

{{tactic bv_decide}} (read "B-V decide", for bit vector) decides claims about fixed-width words without listing their values. In outline ({{lesson 23-03}} has the details):

1. It negates the claim: "some `lo` and `hi` with `lo ≤ hi` have a midpoint outside the range".
2. It turns that into a formula about bits. `lo` and `hi` are 128 unknown bits, and `+`, `/` and `≤` become the *circuits* a processor uses (fixed arrangements of "and", "or" and "not" on bits; each intermediate bit is a *wire*), written as logic. Take the lowest bit of each word, `a` from `lo` and `b` from `hi`: the lowest bit of `lo + hi` is "exactly one of `a` and `b` is 1", and the carry into the next column is "both are 1". Each higher column adds the incoming carry as a third input. This step is *bit-blasting*.
3. It hands the formula to a *SAT solver*, a program that searches for a *satisfying assignment*: a value for each bit that makes the formula true. Modern solvers often handle millions of unknowns, learning from each dead end which parts of the search to skip.
4. If the solver finds an assignment, `bv_decide` reads the bits back as numbers and prints them: a *counterexample*, an input that breaks the claim. If the formula is *unsatisfiable*, no assignment exists, the negation is impossible, and the claim holds for every input; the solver's proof of that is checked before Lean accepts it.

For the midpoint claim at 64 bits, `demos/MidNaiveBvDecide.lean`:

```lean src=chapters/23-bits/demos/MidNaiveBvDecide.lean
/--
error: The prover found a counterexample, consider the following assignment:
hi = 18446744073709551615
lo = 18446744073709551615
-/
#guard_msgs in
theorem midNaive_in_range (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midNaive lo hi ∧ midNaive lo hi ≤ hi := by
  unfold midNaive
  bv_decide
```

Both offsets are `2 ^ 64 - 1`, the largest `UInt64`. Figure I82 lays out what goes wrong for any two offsets whose top bits are 1:

:::figure I82 caption="What you're looking at: two words with top bits 1, added as rows of bits. The top carry is dropped, halving moves every bit right, and the midpoint's top bit is 0 where lo's is 1." misread="overflow needs huge inputs only in theory"

Three rules make `bv_decide` useful in practice. They use the safe midpoint, whose claim is true ({{lesson 23-04}} repairs the search with it):

```lean src=chapters/23-bits/demos/ForgotToUnfold.lean
def midSafe (lo hi : UInt64) : UInt64 := lo + (hi - lo) / 2
```

**Import it.** It lives in the standard library's `Std.Tactic.BVDecide`, so a file that uses it starts with `import Std.Tactic.BVDecide`. Without the line, the message says so (`demos/BvDecideNeedsImport.lean`):

```lean src=chapters/23-bits/demos/BvDecideNeedsImport.lean
/-- error: to use `bv_decide`, please include `import Std.Tactic.BVDecide` -/
#guard_msgs in
theorem midSafe_in_range (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midSafe lo hi ∧ midSafe lo hi ≤ hi := by
  unfold midSafe
  bv_decide
```

**Unfold your definitions first.** `bv_decide` understands the operations of `UInt64` and `BitVec`, not your functions. A function it was not shown is an unknown value to it, as `clampBackoffMs` was to `grind` in {{lesson 10-03}}. Here is the same claim given to `bv_decide` without `unfold` (`demos/ForgotToUnfold.lean`):

```lean src=chapters/23-bits/demos/ForgotToUnfold.lean
/--
error: The prover found a potentially spurious counterexample:
- It abstracted the following unsupported expressions as opaque variables:
  - midSafe lo hi
Consider the following assignment:
hi = 18446744073709551615
lo = 9223372036854775808
midSafe lo hi = 0
-/
#guard_msgs in
theorem midSafe_in_range (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midSafe lo hi ∧ midSafe lo hi ≤ hi := by
  bv_decide
```

"Potentially spurious" means: this assignment breaks the claim in `bv_decide`'s picture, where `midSafe lo hi` could be any word, and it chose 0. It is not a run of `midSafe`. With `unfold midSafe` first, `bv_decide` proves the claim (`demos/BvDecideFootprint.lean`). Read the first line of every message: "counterexample" and "potentially spurious counterexample" are different verdicts.

**State the claim in bit-vector terms.** Write `cost ≤ bal` about the words, not `cost.toNat ≤ bal.toNat` about natural numbers: `.toNat` leaves the territory `bv_decide` handles (`demos/OutOfFragment.lean` shows its refusal; {{lesson 23-04}} uses `.toNat` with `omega` instead).

Back to the chapter's hook. Ask `bv_decide` whether `canAfford` saying yes means the price alone fits the balance (`demos/CanAffordCounterexample.lean`):

```lean src=chapters/23-bits/demos/CanAffordCounterexample.lean
/--
error: The prover found a counterexample, consider the following assignment:
bal = 0
cost = 9223372036854775808
fee = 9223372036854775808
-/
#guard_msgs in
theorem canAfford_cost_le (bal cost fee : UInt64) (h : canAfford bal cost fee = true) :
    cost ≤ bal := by
  unfold canAfford at h
  bv_decide
```

Check it against the claim: `h` says the check approved, and the goal says the price fits the balance. A balance of 0, and a price and fee of `2 ^ 63` each: their sum is `2 ^ 64`, which wraps to 0, so the check approves, and the price is far above the balance. It is not the chapter's opening example, the triple (100, `0xFFFF_FFFF_FFFF_FFFF`, 2). A solver returns some satisfying assignment, whichever its search reaches first, not the one you had in mind.

The three ways to look for a bad input, side by side:

| Tool | Which inputs | What it reports on a false claim | Reach |
|---|---|---|---|
| `#eval`, `#guard` | the ones you typed | the value; you judge it | any width, one input at a time |
| `decide` | every input | `false`, and no input | small widths only |
| `bv_decide` | every input | an assignment: a counterexample | fixed widths, 64 bits included |

:::two-handed code name="the midpoint of two offsets"
`midNaive` is right for every pair whose sum stays below `2 ^ 64`, and wrong, below `lo`, for every pair whose sum reaches it. The three tests of the reveal sit in the first group; the evaluated pair near the top sits in the second. This is the bug Joshua Bloch reported in 2006 in the binary search of Java's standard library, which had shipped for years: the same `(low + high) / 2`, on **signed** 32-bit indices. In a signed type the top bit counts as `-2 ^ 31` instead of `2 ^ 31`, so the wrapped sum of two large positive indices reads as a negative number.
:::

:::two-handed math name="cubes modulo 9"
For every natural number `n`, `n ^ 3` leaves remainder 0, 1 or 8 when divided by 9: write `n` as `3k`, `3k + 1` or `3k + 2` and expand. For a `UInt64` word `x`, each product in `x * x * x` keeps only its remainder modulo `2 ^ 64`. Does the fact survive? `bv_decide` answers:

```lean src=chapters/23-bits/demos/CubesModNine.lean
/--
error: The prover found a counterexample, consider the following assignment:
x = 18446744073709551615
-/
#guard_msgs in
theorem cube_mod_nine_word (x : UInt64) :
    x * x * x % 9 = 0 ∨ x * x * x % 9 = 1 ∨ x * x * x % 9 = 8 := by
  bv_decide
```

The reported `x` is `2 ^ 64 - 1`, one step before 0 on the `2 ^ 64`-hour clock: the clock's −1. Its cube is (−1)³ = −1, one step before 0 again, so the wrapped cube is the same word: {{fact 23-bits/examples/OverflowCounts#maxCubed eval}}. Divided by 9, that leaves {{fact 23-bits/examples/OverflowCounts#maxCubedMod9 eval}} (`examples/OverflowCounts.lean`). In the integers, −1 leaves remainder 8 on division by 9, one of the three allowed values. But `%` reads the word as the number between 0 and `2 ^ 64 - 1` that names it, and `2 ^ 64 - 1` and −1 differ by `2 ^ 64`, which is not a multiple of 9: so their remainders differ. Odd squares modulo 8 behave differently, because 8 divides `2 ^ 64`; {{lesson 23-04}} proves that one with `bv_decide`. <!-- lint-allow: number reason=clock arithmetic in a paper argument; the computed values are facts -->
:::

### Pin the counterexample as a theorem

A counterexample in the editor is a message: it is gone when you close the file, and nothing checks it next month. Make it a theorem, and Lean checks it every time the file builds. The statement says what the message showed: some input passes the check and breaks the property. For the hook (`examples/PinTheCounterexample.lean`):

```lean src=chapters/23-bits/examples/PinTheCounterexample.lean
theorem canAfford_approves_overdraft :
    ∃ bal cost fee : UInt64, canAfford bal cost fee = true ∧ bal < cost :=
  ⟨100, 0xFFFF_FFFF_FFFF_FFFF, 2, by decide⟩
```

The anonymous constructor `⟨…⟩` gives the three witnesses and then a proof of the claim about them. That claim is closed, with no variables left, so `decide` evaluates it. Any numeral works for a witness, decimal or hex; what breaks `decide` is a power. Written as `2 ^ 64 - 1`, the same price makes `decide` hit Lean's recursion limit (`demos/DecideOnPow.lean`); {{lesson 23-05}} explains why. The course writes large witnesses in hexadecimal because hex shows the bits: `0xFFFF_FFFF_FFFF_FFFF` ("hex F F F F …", underscores for reading) is sixteen F digits, every bit 1. To turn a decimal number from a message into hex, ask Lean: `Nat.toDigits 16 18446744073709551615` is {{fact 23-bits/examples/OverflowCounts#maxHex eval}}.

A pinned counterexample also watches the code. If a teammate repairs `canAfford` so that it compares without adding, the theorem stops building: the triple no longer passes the check. That is the moment to delete it and prove the repaired claim for every input, as {{lesson 23-04}} does.

:::paper
The midpoint pair, by hand. Let lo = hi = `2 ^ 64 - 1`. The true sum is `2 ^ 65 - 2`. At width 64 the sum keeps its remainder modulo `2 ^ 64`: `2 ^ 65 - 2 - 2 ^ 64` = `2 ^ 64 - 2` (Lean: {{fact 23-bits/examples/TopOfTheRange#e1 eval}}; the true sum, computed through `.toNat`, is {{fact 23-bits/examples/TopOfTheRange#e3 eval}}). Halving gives `2 ^ 63 - 1` (Lean: {{fact 23-bits/examples/TopOfTheRange#e2 eval}}). Since `2 ^ 63 - 1 < 2 ^ 64 - 1`, the midpoint is below lo, and lo ≤ hi holds. So the claim "lo ≤ midNaive lo hi whenever lo ≤ hi" is false.
:::

:::not-proved
`canAfford_approves_overdraft` shows that Lean's `canAfford` approves one overdraft, for one triple. It does not show that the payments service ever receives a price near `2 ^ 64`; if the request parser rejects such prices, state that as a hypothesis and prove the check correct under it. A counterexample from `bv_decide` is about the Lean definitions you gave it, not about the deployed binary: if the shipped code differs from the model, so may its bugs. Axioms: {{fact 23-bits/examples/PinTheCounterexample axioms}}.
:::

:::from-code
Property-based testing (QuickCheck, Hypothesis, proptest) samples many inputs and is often the right first tool. A fuzzer mutates inputs toward new paths. `bv_decide` is closer to a bounded model checker such as CBMC, which also bit-blasts a program to SAT: within the fixed width, it misses no input. The price is that you state the property and model the code in Lean.
:::

:::from-math
Bit-blasting is a reduction from claims about 64-bit words, with their ring operations on `ℤ / 2 ^ 64 ℤ` and their order and remainders on the representatives in `[0, 2 ^ 64)`, to propositional logic over the 128 input bits plus one auxiliary variable per internal wire; SAT is the satisfiability problem for that logic. The cube fact fails because `% 9` acts on representatives and no ring map `ℤ / 2 ^ 64 ℤ → ℤ / 9 ℤ` exists (9 does not divide `2 ^ 64`); the odd-square fact survives because the reduction to `ℤ / 8 ℤ` is a ring map, so the residue of the representative is determined by the ring element.
:::

## IN YOUR EDITOR

Open `chapters/23-bits/demos/MidNaiveSearch.lean`. The `bv_decide` call is on line {{fact 23-bits/demos/MidNaiveSearch#b1 line}}, and its message is pinned in the comment above the theorem, so the Infoview shows no error there. Put the cursor at the end of the `bv_decide` line. The Infoview shows the goal `bv_decide` received, after `unfold midNaive`:

:::state 23-bits/demos/MidNaiveSearch@b1 before

To see the message itself, work on a copy, not on the course file. Run `./prove my-proofs init` once if you have no `my-proofs/` folder, copy the demo to `my-proofs/MidNaiveSearch.lean`, and in the copy delete the line `#guard_msgs in` (the comment above it then becomes the theorem's doc comment). Put the cursor on the copy's `bv_decide` line: under "Messages" is the counterexample. Check the pair against the hypothesis `h`: is `lo ≤ hi`? Then delete the copy, or rename it to `my-proofs/MidNaiveSearch.lean.off`. Without `#guard_msgs` its error is real, and a file in `my-proofs/` that does not build breaks every later export: `./prove my-proofs export` copies each file whose name ends in `.lean` into the project it makes, and `lake build` there builds them all, so one error fails the whole build. A name ending in `.lean.off` is left out. The search files of this lesson's exercises end in an error too, and get the same treatment. Then check this lesson's exercises from the repository root:

```sh
./prove check 23-02
```

To check the demo on its own, run `./prove check chapters/23-bits/demos/MidNaiveSearch.lean`. With the `#guard_msgs` line in place, you should see:

:::expected 23-bits/demos/MidNaiveSearch

## PRACTICE

`bv_decide` finds the input, in a file of your own. A theorem about that input is pinned with `decide`, which needs only the standard axioms ({{lesson 23-03}} says what a `bv_decide` proof would add).

**Warm-up** (`23-02-ex1`): pin the midpoint counterexample from `demos/MidNaiveBvDecide.lean` as a theorem, in hex.

**Core, code** (`23-02-ex2`): a storage service's quota check adds the bytes used to the bytes requested. Search for an upload it wrongly admits with `bv_decide`, then pin it.

**Core, math** (`23-02-ex2m`): find a 64-bit word whose wrapped cube is not 0, 1 or 8 modulo 9, pin it, and explain why modulo 8 behaves differently.

Do either Core variant; both count.

**Read the proof state** (`23-02-st`, off the clock): a teammate ran `bv_decide` three times and concluded that both midpoint helpers are broken. Find the counterexample that is only `bv_decide`'s picture, then check its pair against the real definition.

:::exercises

## EXPLAIN IT

Open `chapters/23-bits/NOTES.md` (run `./prove notes 23` first if it does not exist yet) and answer the three prompts under 23-02, about the Core exercise you did (`23-02-ex2` or `23-02-ex2m`). A refutation is a theorem too: say what it proves, which definition would break it if changed, and what it leaves unestablished about the running system.

Compare your answers with "23-02 check your explanation" in `chapters/23-bits/HINTS.md`.

## CARDS

```card
id: 23-02-a
q: Why can `decide` refute the 4-bit midpoint claim but not reach 64 bits, and what does its refutation not tell you?
a: It evaluates every pair, and each extra bit multiplies the pairs by four; on a true claim about two bytes it already hits the heartbeat limit, and at 64 bits there are `2 ^ 128` pairs. When it refutes a claim it reports only `false`, never the pair that fails.
```

```card
id: 23-02-b
q: `bv_decide` reports a potentially spurious counterexample with `midSafe lo hi = 0` (`demos/ForgotToUnfold.lean`). An assistant summarises the message: "bv_decide found a real input where midSafe returns 0." Is the summary accurate?
a: No. `bv_decide` could not see inside `midSafe` and treated its value as unknown; the assignment is not a run of `midSafe`. Unfold `midSafe` and run it again: it then proves the claim (`demos/BvDecideFootprint.lean`).
```
