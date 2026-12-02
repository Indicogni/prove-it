---
id: 23-03
title: How `bv_decide` is trusted
minutes: 39
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: ["&&&", "|||", "^^^", "^^", "!=", Bool.toNat]
requires: []
lens: both
lab: none
figures: [I2304, I2301, I36, I2306]
recall: [12-05-a, 12-05-b, 23-02-a]
skills: [evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: the trust ladder and its commands ({{lesson 12-05}}), what you trust when `native_decide` closes a goal (also {{lesson 12-05}}), and why `decide` cannot check a claim about every pair of 64-bit words ({{lesson 23-02}}). The second matters most today. This lesson asks the same question of `bv_decide` when the claim is true.

## COMMIT

In {{lesson 23-02}}, `bv_decide` found inputs that break the naive midpoint `(lo + hi) / 2` of a binary search over 64-bit byte offsets. On the safe midpoint `midSafe lo hi`, which is `lo + (hi - lo) / 2`, it finds nothing and proves the claim instead. Here is the whole proof, from `demos/BvDecideFootprint.lean`:

```lean src=chapters/23-bits/demos/BvDecideFootprint.lean
theorem midSafe_in_range (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midSafe lo hi ∧ midSafe lo hi ≤ hi := by
  unfold midSafe
  bv_decide
```

Two questions about that proof.

```commit
id: a
kind: choice
prompt: `bv_decide` proved `midSafe_in_range` for every pair of 64-bit numbers with `lo ≤ hi`. How could it, with far too many pairs to try?
choice: x | It tried every pair, running compiled code fast enough to finish. | misc=M62
choice: z | A SAT solver sent a certificate of "no pair", and a proved checker checked it. | correct
choice: y | It asked a SAT solver, and Lean accepts what the solver answers. | misc=M62
choice: w | It checked the 4-bit version, and the result carries over to 64 bits. | misc=small-width-verdict-transfers
feedback: z | Right. The solver searches; it is not believed. Its "none" comes with a certificate, and a small checker, which is a Lean function proved correct in Lean, checks it. REASON takes each step apart.
feedback: x | There are `2 ^ 128` pairs of 64-bit words. No computer tries them all, compiled or not: {{lesson 23-02}} saw `decide` give up on pairs of bytes. `bv_decide` never lists inputs. It turns the claim into a formula about bits and reasons about that formula.
feedback: y | A SAT solver is a large, fast, hand-tuned program, and it can have bugs. If Lean believed its answer, every proof would rest on that program. Instead the solver must hand over a certificate, and a checker written in Lean, and proved correct in Lean, checks it.
feedback: w | A claim can hold at one width and fail at another: "the value fits in four bits" holds for every 4-bit word and fails for most 64-bit words. `bv_decide` works at the width in the statement, 64 bits here, and never relies on a smaller case.
```

```commit
id: b
kind: choice
prompt: The file builds with no error and no warning. Which axioms does the proof of `midSafe_in_range` depend on?
choice: x | Only the standard three, as for any proof that uses the library. | misc=bv-decide-standard-axioms
choice: z | None at all: the kernel checked every step of the proof. | misc=kernel-checks-everything
choice: w | `sorryAx`: a solver's answer is not a proof, so a hole remains. | misc=solver-answer-is-sorry
choice: y | The standard three and one more, made for this proof alone. | correct
feedback: y | Right. The extra axiom records one fact: a certain check, run as compiled code, answered `true`. The LAB shows the list, and REASON says which check.
feedback: x | That holds for many `bv_decide` proofs, and the LAB shows one. Here part of the proof was not checked by the kernel, and Lean says so in the axiom list.
feedback: z | The kernel checked most of the proof, but not one step: a computation that ran as compiled code, outside the kernel. Lean records that step as an axiom, as it does for `native_decide` ({{lesson 12-05}}).
feedback: w | `sorryAx` appears only where someone wrote `sorry`, or where an error left a hole. The solver's answer is not taken on trust, and it is not skipped either: it is checked, by a checker that is much cheaper to run than the solver's search.
```

## LAB

What you're looking at: two files of proofs by `bv_decide`, and the course's command that lists each theorem's axioms. You run two commands from the repository root and compare the lists.

The first file is the midpoint proof of commit a. The second, `demos/BvDecideNoSat.lean`, proves two other claims about `UInt64` with `bv_decide`: `x + y = y + x`, and that the largest `UInt64` plus 2 wraps to 1. Before you run anything, predict which file's lists are longer, and by how much.

```sh
./prove axioms chapters/23-bits/demos/BvDecideFootprint.lean
./prove axioms chapters/23-bits/demos/BvDecideNoSat.lean
```

A proof's **footprint** is its axiom list: everything the proof trusts beyond the kernel's own rules ({{lesson 12-05}}). `./prove axioms` prints one line per declaration of the file, `def`s included; skip the `def` lines, which are about the definitions the theorem uses. A theorem's line has two parts. First the footprint, after `axioms:`. Then, in brackets, the course's verdict on it: "within this file's allow-list" when every name is one the course admits by default, the standard three, or "outside this file's allow-list", followed by the names that are not. For a demo of this lesson, an entry outside the list is expected, not a failure: the demo was written to show it, and its own check says "as expected". Compare the two files' theorem lines, then open the reveal of commit b.

:::reveal a
"A SAT solver sent a certificate of "no pair", and a proved checker checked it." `bv_decide` never enumerates. It writes the claim's negation, "some pair with `lo ≤ hi` has its midpoint out of range", as a formula about the 128 bits of `lo` and `hi`, and asks a SAT solver whether any assignment of bits makes that formula true. The solver says no, and hands over a certificate. Lean does not believe the solver; it runs a checker on the certificate.
:::

:::misconception M62 src=chapters/23-bits/demos/CertificateChecker.lean
If you picked "it tried every pair, running compiled code" or "Lean accepts what the solver answers", you met the two halves of M62. `bv_decide` bit-blasts the negation of the claim to a SAT problem. The solver is outside the proof: a checker, an ordinary Lean function whose soundness is a theorem in Lean's library, checks the solver's certificate. The check runs as compiled code, and the proof's axiom list records that.
:::

Trying every pair is what `decide` does. `demos/MidSafeDecideEight.lean` asks it to check the safe midpoint on every pair of bytes, `2 ^ 16` of them:

:::read-the-error 23-bits/demos/MidSafeDecideEight
- Lean underlines `by` on line {{fact 23-bits/demos/MidSafeDecideEight first_error_line}}: the proof as a whole did not finish.
- "(deterministic) timeout … maximum number of heartbeats": Lean measures work in heartbeats, and each proof has a budget. `decide` used it up partway through the pairs.
- The cause is the method: `decide` evaluates the claim on every input, and each extra bit doubles the inputs. At 64 bits no budget would do.
- The fix is a tool that does not enumerate (`bv_decide`), or, at width 8, an evaluator without the elaborator's budget (`decide +kernel`, {{lesson 23-05}}).
:::

:::reveal b
"The standard three and one more, made for this proof alone." The midpoint proof's list is {{fact 23-bits/demos/BvDecideFootprint axioms}}: `propext`, `Classical.choice` and `Quot.sound`, then a name that starts with the theorem's own name and contains `_native.bv_decide`. Each theorem of `BvDecideNoSat` shows only {{fact 23-bits/demos/BvDecideNoSat axioms}}. So the extra axiom comes from some `bv_decide` proofs, not all: REASON says which. `Classical.choice` is in both lists: library instances and lemmas a proof uses can bring it in, and only a name containing `_native` is new trust. If you check the midpoint in your editor, the extra name may end in a different number; the course tool and the editor number it differently, and both name the same theorem.
:::

## REASON

`bv_decide` proved a claim about `2 ^ 128` pairs without trying them, and its proof carries one extra axiom. Figure I36 draws why. First, operations that see a word as bits.

### A word is a row of bits

Three operations treat a word as a row of bits and combine two rows position by position, with no carries between positions. `&&&` is read "bitwise and": a result bit is 1 where both bits are 1. `|||` is "bitwise or": 1 where either bit is 1. `^^^` is "bitwise xor", three carets: 1 where the two bits differ. On the rows `1100` and `1010` (`examples/BitOps.lean`):

| Operation | Bit by bit | Lean prints |
|---|---|---|
| `0b1100 &&& 0b1010` | `1000` | {{fact 23-bits/examples/BitOps#and eval}} |
| `0b1100 \|\|\| 0b1010` | `1110` | {{fact 23-bits/examples/BitOps#or eval}} |
| `0b1100 ^^^ 0b1010` | `0110` | {{fact 23-bits/examples/BitOps#xor eval}} |

Lean prints a `UInt8` in decimal; the middle column is the same number in binary. A row that keeps some bits and clears the rest is a **mask**. **Flags** pack yes-or-no facts into one word, one bit each, as Unix permissions do: read `0b001`, write `0b010`, execute `0b100`. `|||` sets a flag: granting write to read-and-execute, `0b101 ||| 0b010`, gives {{fact 23-bits/examples/BitOps#grantWrite eval}}, all three bits. `&&&` tests one: on the new word, `0b111 &&& 0b010` keeps only the write bit, {{fact 23-bits/examples/BitOps#testWrite eval}}, which is the write flag itself, so write is granted.

:::figure I2304 caption="What you're looking at: a byte, a mask and the bits bitwise and keeps; below, three permission flags in one word: or grants write, and and tests the new word for it." misread="bitwise operations add or carry like arithmetic"

### From words to bits: bit-blasting

A `UInt64` is 64 bits ({{lesson 23-01}}), so the inputs of a claim about two words `lo` and `hi` are 128 Boolean variables. **Bit-blasting** turns the claim about words into a formula about single bits: each operation on words becomes the circuit of bit operations a processor uses for it. `&&&` on two words is 64 separate one-bit "and"s, with no wire between positions.

Addition is the main case. Binary numbers add column by column from the right, and a column total of 2 or 3 carries 1 (if your route included {{lesson 23-00}}, it added 6 and 7 this way; on the Code lens this is new). The rightmost column has no carry coming in. Its circuit, a **half adder**, is in `examples/HalfAdder.lean`:

```lean src=chapters/23-bits/examples/HalfAdder.lean
/-- The sum bit of a column with no carry in: `true` (1) when exactly one input is `true`.
`^^` is xor on `Bool`. -/
def halfSum (a b : Bool) : Bool := a ^^ b

/-- The carry out of that column: `true` (1) when both inputs are `true`. -/
def halfCarry (a b : Bool) : Bool := a && b
```

`^^` is read "xor" and typed as two carets: `a ^^ b` is true when exactly one side is, as is `a != b`, read "a differs from b". A bit is a `Bool`, `true` for 1. To say that the circuit adds, read bits as numbers: `b.toNat`, read "b as a natural number", is 1 for `true` and 0 for `false`. The two cards, from `demos/BoolBitCards.lean`:

```lean src=chapters/23-bits/demos/BoolBitCards.lean
/-- info: Bool.toNat (b : Bool) : Nat -/
#guard_msgs in
#check Bool.toNat

/-- info: (false, true, true, false) -/
#guard_msgs in
#eval (false ^^ false, false ^^ true, true ^^ false, true ^^ true)
```

The circuit on all four rows, each row read as a number, the sum bit plus twice the carry (`examples/HalfAdder.lean`):

| `a` | `b` | (sum, carry) | sum + 2 ⋅ carry |
|---|---|---|---|
| false | false | {{fact 23-bits/examples/HalfAdder#zeroZero eval}} | {{fact 23-bits/examples/HalfAdder#valueZeroZero eval}} |
| false | true | {{fact 23-bits/examples/HalfAdder#zeroOne eval}} | {{fact 23-bits/examples/HalfAdder#valueZeroOne eval}} |
| true | false | {{fact 23-bits/examples/HalfAdder#oneZero eval}} | {{fact 23-bits/examples/HalfAdder#valueOneZero eval}} |
| true | true | {{fact 23-bits/examples/HalfAdder#oneOne eval}} | {{fact 23-bits/examples/HalfAdder#valueOneOne eval}} |

In every row the last column counts the inputs that are `true`. The theorem says so for all four rows, and `decide` checks them:

```lean src=chapters/23-bits/examples/HalfAdder.lean
theorem half_adder : ∀ a b : Bool,
    (halfSum a b).toNat + 2 * (halfCarry a b).toNat = a.toNat + b.toNat := by
  decide -- @at s1
```

Every other column also has a carry coming in, so it adds three bits. That circuit is a **full adder**; the Warm-up has you write its carry. A 64-bit adder is 64 full adders in a chain, each carry feeding the next column.

:::from-code
A processor adds two 64-bit registers with a chain of full adders, each a few gates: xor for the sum, and and or for the carry. The carry out of the top column has no wire to go to, which is why `UInt64` addition wraps. `bv_decide` writes the same circuit as a formula. Comparison is a circuit too: subtract, and look at the borrow, that is, whether the subtraction needed to borrow from beyond the top bit. Halving moves every bit one place right ({{lesson 23-04}} names that operation), so it is only wiring.
:::

:::from-math
A column adds three bits, a, b and the carry in c, so its total is between 0 and 3. The digit written is the parity of the total, a ⊕ b ⊕ c, where ⊕ is xor; the carry out is 1 exactly when at least two of the three are 1, the majority of a, b and c. Together they satisfy a + b + c = s + 2 ⋅ carry, the full adder's equation, which the Warm-up checks on all eight rows. <!-- lint-allow: number reason=bit values and column totals in a paper argument -->
:::

So the bit-blasted midpoint claim is built from copies of small circuits. Its free variables are the 128 input bits; each internal wire, such as a carry, gets a variable too, fixed by clauses from its gate's inputs.

:::fold Write something before opening: `decide` tries every input. Why does bit-blasting reach 64 bits when trying every input does not?
Each extra bit doubles the inputs of one word, so listing them doubles in cost too: `decide` already ran out of budget on pairs of bytes (the LAB's error, and {{lesson 23-02}}). Bit-blasting adds a few clauses per bit of each operation, so the formula grows with the width times the number of operations, not with the number of inputs. Whether the solver then finishes depends on the formula, not on a count of inputs.
:::

### The question the solver is asked

If your route included {{lesson 23-00}} (the Math lens and Both do), this recaps it; on the Code lens it is new. A **SAT problem** is a formula over Boolean variables, written as **clauses**, each an "or" of variables and negated variables, all of which must hold. A **literal** of a clause is one variable or its negation, such as `p` or `¬p`. An assignment that makes every clause true is a **satisfying assignment**; a formula with none is **unsatisfiable**. A **SAT solver** searches for a satisfying assignment.

A solver can only find assignments, so `bv_decide` asks it for a bad one: the bit-blasted **negation** of the claim, "some `lo ≤ hi` whose midpoint is out of range". If it is satisfiable, the assignment, read back as words, is a **counterexample** ({{lesson 23-02}}). If it is unsatisfiable, the claim holds for all `2 ^ 128` pairs at once.

### The solver is not trusted: certificates

Lean's toolchain, the set of programs installed with Lean, includes a SAT solver, CaDiCaL. It is large and tuned for speed, which makes it hard to trust, so `bv_decide` does not take its word. With "unsatisfiable", the solver must write a **certificate**: a list of new clauses ending in the **empty clause**, the "or" of nothing, which no assignment makes true.

The simplest certificates use one rule, **resolution**: from two clauses where one contains a variable and the other its negation, such as `p ∨ q` and `¬p ∨ r`, derive what remains, `q ∨ r`. Every assignment that satisfies both parents satisfies the result. Figure I2301 resolves four clauses to the empty clause in three steps:

:::figure I2301 caption="What you're looking at: four clauses resolved step by step: q ∨ r from the first two, then r, then the empty clause from r and ¬r, which no assignment satisfies." misread="a certificate lists every assignment and shows that each one fails"

Real solvers write a richer format, **LRAT**: each new clause lists the earlier clauses that justify it, so checking is a local step at a time, cheap even when the search was not.

The **checker** is a Lean function. `demos/CertificateChecker.lean` shows its type, the theorem about it, and the definition that theorem uses:

```lean src=chapters/23-bits/demos/CertificateChecker.lean
/-- info: Std.Tactic.BVDecide.Reflect.verifyBVExpr (bv : BVLogicalExpr) (cert : String) : Bool -/
#guard_msgs in
#check Reflect.verifyBVExpr

/--
info: Std.Tactic.BVDecide.Reflect.unsat_of_verifyBVExpr_eq_true (bv : BVLogicalExpr) (c : String)
  (h : Reflect.verifyBVExpr bv c = true) : bv.Unsat
-/
#guard_msgs in
#check Reflect.unsat_of_verifyBVExpr_eq_true

/--
info: def Std.Tactic.BVDecide.BVLogicalExpr.Unsat : BVLogicalExpr → Prop :=
fun x => ∀ (f : BVExpr.Assignment), BVLogicalExpr.eval f x = false
-/
#guard_msgs in
#print BVLogicalExpr.Unsat
```

`verifyBVExpr` takes the negated claim as data and the certificate as a string, and returns a `Bool`. The data is a `BVLogicalExpr`, a **syntax tree**: the formula as a data value, one node per operation. `verifyBVExpr` bit-blasts it itself, then replays the certificate. The theorem: if it returns `true`, the formula is `Unsat`. The definition: `Unsat` means every assignment evaluates the formula to `false`.

:::lean src=chapters/23-bits/demos/CertificateChecker.lean
The checker's soundness is a library theorem, checked by the kernel when the library was built. The SAT solver appears nowhere in it.
:::

:::fold Write something before opening: what happens if the solver has a bug and returns a wrong certificate?
Some step will not follow from the clauses it cites, or the list will not end in the empty clause, so `verifyBVExpr` returns `false`. Then the soundness theorem gives nothing, and `bv_decide` fails: no theorem is added. A buggy solver can waste your time; it cannot make a false claim into a theorem. (No course demo can trigger this, since the shipped solver does not lie on demand, so the course does not quote the message.)
:::

:::figure I36 caption="What you're looking at: the path from a claim to a bv_decide theorem; the solver, dotted, is outside the proof, the checker is proved, and its one compiled run, hatched, is listed as an axiom." misread="the SAT solver is trusted"

:::from-math
A counterexample makes "some input breaks the claim" checkable: evaluate the claim at it. The surprise is that "no input breaks it", a claim about all `2 ^ 128` inputs, is checkable too. A resolution refutation is a proof in a system with one rule, and an LRAT certificate is a proof in a system with a few more, each step checked on its own. Statements of the form "no assignment satisfies this formula" make up the class complexity theory calls coNP; resolution is a proof system for them, though some of them, such as the pigeonhole formulas, have no short resolution proof.
:::

:::from-code
An external service sorts a million records for you, and you never read its code. You can still accept its answer if your own small checker does: one pass for order, one count to see the same records came back. The checker is short enough to review, or to prove correct. `bv_decide` treats the solver as such a service.
:::

### From the claim to data and back

Four steps, each proved in Lean, connect the checker's theorem, about data, to your claim about words (figure I2306):

1. **The claim becomes data.** The tactic writes your negated claim as a `BVLogicalExpr`, and turns your variables `lo` and `hi` into an assignment of values to the data's variables.
2. **The data means the claim.** Evaluating the data at that assignment (`BVLogicalExpr.eval`, pinned in `demos/CertificateChecker.lean`) gives `true` exactly when your negated claim holds. The tactic proves this for your goal with one library lemma per operation, saying that evaluating that node computes that operation.
3. **Unsat covers that assignment too.** `Unsat` says every assignment evaluates the data to `false`, so the one made of your variables does.
4. **So the claim holds.** Suppose some `lo`, `hi` made the negated claim true. By the second step the data evaluates to `true` at that assignment; by the third it evaluates to `false`. A `Bool` is not both (`Reflect.Bool.false_of_eq_true_of_eq_false` in the same demo), so no such `lo`, `hi` exists.

:::figure I2306 caption="What you're looking at: your negated claim; the data evaluated at your variables, which means that claim; and Unsat, which covers that assignment." misread="the certificate checker reads your Lean claim directly"

Writing a claim as data so that a function proved correct can decide it is called **proof by reflection**. The kernel checks every step except one fact under the third: that the checker's run returned `true`.

### Who runs the checker: the native axiom

Someone has to compute `verifyBVExpr` on this formula and certificate. The kernel can evaluate it, as it does for `decide`, but slowly, and certificates can run to many thousands of clauses. So `bv_decide` runs the checker as **compiled code** (machine instructions made by the compiler), outside the kernel, and adds an axiom, made for this one proof, stating that the run returned `true`: the extra name in the midpoint's footprint. Lean's source calls the function that makes it "the basis for `native_decide` and `bv_decide`", hence `_native` in the name: a **native axiom** ({{lesson 12-05}}). Trusting it means trusting the compiler and the runtime for that one run.

`native_decide` trusts the same kind of run for your own decision procedure; `bv_decide`, for one fixed function whose soundness is a theorem. {{lesson 23-05}} compares four deciders by footprint.

The `BvDecideNoSat` file had no extra axiom. Before bit-blasting, `bv_decide` rewrites the goal and computes with constants, and for both claims there that closed the goal: no formula was left, so no solver and no checker ran.

```lean src=chapters/23-bits/demos/BvDecideNoSat.lean
theorem add_swap (x y : UInt64) : x + y = y + x := by
  bv_decide

/-- info: 'BvDecideNoSat.add_swap' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms add_swap
```

Which goals it closes can change between Lean releases: read each footprint.

:::paper
Why a certificate convinces. A clause is true under an assignment when at least one of its literals is. Resolution takes two clauses that disagree on one variable, `(x ∨ A)` and `(¬x ∨ B)`, and derives `(A ∨ B)`. It is sound: if `x` is true, the second clause forces `B`; if `x` is false, the first forces `A`; so `A ∨ B` holds under every assignment that satisfies both. By induction on the steps, every derived clause holds under every assignment that satisfies the original formula. LRAT's RAT steps add clauses that need not follow, with a weaker invariant that is enough: each step keeps the set satisfiable if it was. Either way, if the original formula had a satisfying assignment, so would the final set. The empty clause has no literals, so no assignment makes it true. Once it is derived, the original formula is unsatisfiable, and the claim whose negation it encodes holds.
:::

:::not-proved
`midSafe_in_range` rests on the kernel, the standard axioms its list shows, and one compiled run of `verifyBVExpr`, which trusts the Lean compiler and runtime: {{fact 23-bits/demos/BvDecideFootprint axioms}}. The bit-blasting and the certificate check are proved in Lean; the SAT solver is not trusted. The theorem covers `UInt64` as Lean defines it, at 64 bits, not a midpoint in a C or Rust binary whose arithmetic you have not modelled.
:::

:::deeper
**LRAT, DRAT and the trim pass.** A SAT solver that answers "unsatisfiable" usually records its reasoning as a **DRAT** proof: the clauses it learned, in order. Most are RUP clauses (reverse unit propagation): assume all the clause's literals false, apply unit propagation to the clauses so far, and you reach a conflict. A DRAT checker must rediscover which earlier clauses take part in each propagation, which is costly. **LRAT** adds those hints: each step lists the earlier clauses in the order the propagation uses them, so a checker only follows the list. That makes checking simple enough to prove correct. Cruz-Filipe, Heule, Hunt, Kaufmann and Schneider-Kamp defined LRAT and gave checkers for it whose correctness is proved in a proof assistant ("Efficient Certified RAT Verification", CADE 2017); `bv_decide` follows the same plan with a checker written and proved in Lean. Some steps are RAT steps (resolution asymmetric tautology): they add clauses that do not follow from the formula but keep it satisfiable if it was, which is enough for a proof of unsatisfiability. Solvers also write many clauses the final contradiction never uses, so by default `bv_decide` runs a **trim** pass that keeps only the steps the empty clause depends on. Its options, such as `trimProofs` and the solver timeout, are in the Lean reference manual's entry for `bv_decide`.
:::

## IN YOUR EDITOR

Open `chapters/23-bits/examples/HalfAdder.lean` and put the cursor at the start of the `decide` line of `half_adder`. The Infoview shows the goal `decide` receives:

:::state 23-bits/examples/HalfAdder@s1 before

Move the cursor to the end of the line: no goals remain. Now open `chapters/23-bits/demos/BvDecideFootprint.lean` and put the cursor on the `#print axioms midSafe_in_range` line. The Infoview lists the axioms. Compare the last name with the one `./prove axioms` printed in the LAB: the theorem's name (the editor may leave out the namespace in front), then `_native.bv_decide`, then a number at the end that may differ. Check the demo with the course tool:

```sh
./prove check chapters/23-bits/demos/BvDecideFootprint.lean
```

You should see:

:::expected 23-bits/demos/BvDecideFootprint

"as expected" means the course wrote this demo to have exactly that extra axiom. Then check this lesson's exercises from the repository root:

```sh
./prove check 23-03
```

## PRACTICE

**Warm-up** (`23-03-ex1`): write the carry of a full adder, one column of a 64-bit adder, and check the adder's equation on all eight rows with `decide`.

**Core** (`23-03-ex2`): a file service keeps each file's permissions in one byte, one bit per permission. Prove that granting write makes the write check say yes, and leaves the execute check as it was, for every one of the 256 permission bytes. Then read the footprints of your proofs and of a supplied 64-bit `bv_decide` version, and answer two questions about them.

**Read the proof state** (`23-03-st`, off the clock): three proofs about permission flags, one by `decide` and two by `bv_decide`. Read their footprints and say which proof ran the SAT solver.

:::exercises

## EXPLAIN IT

Open `chapters/23-bits/NOTES.md` (run `./prove notes 23` first if it does not exist yet) and answer the three prompts under 23-03, about the Core exercise (`23-03-ex2`). For the third prompt, name what the byte proof covers and what it does not, and what the 64-bit `bv_decide` version would add to the footprint.

Compare your answers with "23-03 check your explanation" in `chapters/23-bits/HINTS.md`.

## CARDS

```card
id: 23-03-a
q: What does a `bv_decide` proof trust, and what does it not trust?
a: It trusts the kernel, the standard axioms its list shows, and one compiled run of a certificate checker proved sound in Lean (one native axiom for that proof). It does not trust the SAT solver: the solver's certificate is checked.
```

```card
id: 23-03-b
q: A `bv_decide` proof's axiom list shows only the standard three. What happened?
a: Its preprocessing (rewriting, and computing with the numerals in the goal) closed the goal, so no SAT problem was left: no solver ran, no certificate was checked, no native axiom was added.
```
