<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Worked example, software: a bill split among friends

This is a complete your-theorem capstone on the software path, from milestone 1 to the export, written the way a learner would write it. The learner works on an app that splits a restaurant bill among friends. The amounts are whole cents, and the app must never lose a cent or invent one. That is the claim.

The files are in `capstones/your-theorem/worked/software/`: `Split.lean` (the claim, finished), `stages/FirstPlan.lean`, `stages/Plan.lean` and `stages/Leaves.lean` (the blueprint's stage 1 as first written, stage 1 as restated, and stage 2), `stages/Attempts.lean` (the two proof attempts whose goals this page shows), `CONTRACT.lean`, `CONTRACT_KILLS.lean` and `Settle.lean` (milestone 7 and D3). Every Lean block below is copied from them, every goal is what `./prove goals` prints on `Attempts.lean`, and the course checks each file. In a learner's copy they would sit in `my-proofs/`, each in its own namespace (`Split`, `SplitPlan`, `SplitLeaves`, …), so that the export builds them side by side.

## Milestone 1 (lesson 01-05): a test

The app's code hands out the cents one share at a time: everyone pays the total divided by the number of people, rounded down, and the first few people pay one cent more until the remainder is used up. In Lean:

```lean src=capstones/your-theorem/worked/software/Split.lean
/-- Hand out `n` shares of `q` cents; the first `extra` of them get one cent more. -/
def deal : (n q extra : Nat) → List Nat
  | 0, _, _ => []
  | n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra - 1)

/-- Split `total` cents among `n` people: everyone pays `total / n`, and the first
`total % n` people pay one cent more. -/
def shares (total n : Nat) : List Nat := deal n (total / n) (total % n)
```

`total / n` is division rounded down and `total % n` is the remainder (lesson 01-02). The tests pick the inputs where something could surprise: a remainder to hand out, a division with none, and nobody at the table.

```lean src=capstones/your-theorem/worked/software/Split.lean
theorem test_hundred_three : shares 100 3 = [34, 33, 33] := by decide
theorem test_exact : shares 12 4 = [3, 3, 3, 3] := by decide
theorem test_nobody : shares 7 0 = [] := by decide

#guard (List.range 200).all fun t => (List.range 8).all fun n => (shares t (n + 1)).sum == t
```

The `#guard` line checks every total below 200 for one to eight people. It says `n + 1`, not `n`, because the learner noticed while writing it that zero people would fail: `shares 7 0` is the empty list, whose sum is 0, not 7. The third test pins that down.

What the learner wrote in `MILESTONES.md`:

> Not covered: totals of 200 cents and more, nine people or more, and zero people (which fails). The claim I want for every input: for every total and every positive number of people, the shares add up to the total.

## Milestone 2 (lesson 03-04): the claim in three languages

- **Prose.** For every total and every positive number of people, the shares add up to the total.
- **Logic.** ∀ t n, n > 0 → sum (shares t n) = t.
- **Lean**, with `sorry` at the time:

```lean src=capstones/your-theorem/worked/software/stages/Plan.lean
theorem shares_sum (total n : Nat) (hn : 0 < n) : (shares total n).sum = total
```

Writing the Lean forced two decisions the sentence left open. "Positive" became the hypothesis `hn : 0 < n`, the one the `#guard` had dodged with `n + 1`. And the amounts became `Nat`, whole cents with no negative values, which rules out refunds; that choice goes into `DECISIONS.md`.

## Milestone 3 (lesson 06-05): the quantifiers

A second property came up: the split is fair, everyone pays one of two neighbouring amounts. Written out, "for every bill and every number of people, there is a base amount `q` such that every share is `q` or `q + 1`". The `∃ q` comes after `∀ total` and `∀ n`, so `q` may depend on both, and it does: it is `total / n`.

```lean src=capstones/your-theorem/worked/software/Split.lean
/-- Fairness, in the order meant: the base amount `q` depends on the bill and on `n`. -/
theorem shares_fair (total n : Nat) : ∃ q, ∀ s ∈ shares total n, s = q ∨ s = q + 1 :=
  ⟨total / n, deal_fair n (total / n) (total % n)⟩

/-- The swapped order is false: no single base amount serves every bill. -/
theorem shares_fair_swapped_false : ¬ ∃ q, ∀ total n, ∀ s ∈ shares total n, s = q ∨ s = q + 1 := by
  intro ⟨q, h⟩
  have h0 := h 0 1 0 (by decide)
  have h2 := h 2 1 2 (by decide)
  omega
```

With `∃ q` moved to the front, the claim says one base amount serves every bill, which is false: a bill of 0 cents for one person forces `q = 0`, and a bill of 2 cents for one person then has a share of 2, which is neither 0 nor 1. That refutation is one of the capstone's kills.

## Milestone 4 (lesson 08-04): the induction

`shares` is not recursive; `deal` is, on `n`, the number of shares left. The claim about `shares` therefore goes through a lemma about `deal`, with `q` and `extra` as free arguments, which the learner wrote as "the shares of `deal n q extra` add up to `n * q + extra`". The induction is on `n`. In the recursive call, `extra` changes to `extra - 1`, so the learner first tried `induction n` without generalizing, went to the `succ` case, where the induction hypothesis is used, and unfolded `deal` once with `simp only [deal, List.sum_cons]`. The goal then (`./prove goals …/stages/Attempts.lean@m4`):

```text
case succ
q extra k : Nat
ih : (deal k q extra).sum = k * q + extra
⊢ (if 0 < extra then q + 1 else q) + (deal k q (extra - 1)).sum = (k + 1) * q + extra
```

The hypothesis `ih` talks about `deal k q extra`; the goal needs `deal k q (extra - 1)`. That gap names the fix: `induction n generalizing extra`, which gives a hypothesis for every `extra`. The milestone asks for the induction the claim needs, not the proof, so the learner stopped there: the lemma about `deal`, generalized, is a node of the blueprint. The `zero` case was not looked at yet; D2 tells what it held.

## Milestone 5 (lesson 12-06): the audit

- **Witness.** `shares_sum_witness` applies the theorem at 100 cents and 3 people, so its hypothesis can hold.
- **Junk values.** `total / 0` is 0 and `total % 0` is `total`, so at `n = 0` the shares are the empty list and the claim is false: `shares_sum_needs_people` proves the claim without `0 < n` false. `extra - 1` stops at zero when `extra` is 0; that is harmless, because `deal` then pays `q` and passes 0 down. `total < n` gives some shares of 0 cents (`shares 2 5` is `[1, 1, 0, 0, 0]`): true, and meant, but worth a line in `DECISIONS.md`.
- **Axioms.** `./prove axioms` on the finished file prints, for the claim:

```text
theorem Split.shares_sum: axioms: propext, Quot.sound (within this file's allow-list)
```

Verdict on its own theorem, as for a teammate's: accept, with the witness, the kill and the axiom list as evidence.

## Milestone 6 (lesson 21-05): the invariant inside or beside the type

The invariant of a split is that its shares add up to the bill. Inside a type, a `Bill total` carries the proof, and the smart constructor checks it:

```lean src=capstones/your-theorem/worked/software/Split.lean
/-- Inside: a bill's shares, with the proof that they add up to its total. -/
structure Bill (total : Nat) where
  shares : List Nat
  adds_up : shares.sum = total

/-- The smart constructor: it checks the invariant and returns `none` when it fails. -/
def Bill.ofList? (total : Nat) (xs : List Nat) : Option (Bill total) :=
  if h : xs.sum = total then some ⟨xs, h⟩ else none

/-- An even split is a bill; `0 < n` is the price of the proof. -/
def Bill.even (total n : Nat) (hn : 0 < n) : Bill total :=
  ⟨Split.shares total n, shares_sum total n hn⟩

/-- Add a tip to the first share (a bill with no shares gets one share, the tip). -/
def addFirst : List Nat → Nat → List Nat
  | [], t => [t]
  | x :: xs, t => (x + t) :: xs

theorem addFirst_sum (xs : List Nat) (t : Nat) : (addFirst xs t).sum = xs.sum + t := by
  cases xs with
  | nil => simp [addFirst]
  | cons x xs => simp [addFirst]; omega

/-- Inside the type, the operation must build the proof. -/
def Bill.tip {total : Nat} (b : Bill total) (t : Nat) : Bill (total + t) :=
  ⟨addFirst b.shares t, by rw [addFirst_sum, b.adds_up]⟩
```

Beside the type, the same tip on plain lists, and a theorem with the invariant as a hypothesis:

```lean src=capstones/your-theorem/worked/software/Split.lean
/-- Beside the type: plain lists, and the invariant as a hypothesis. -/
theorem tip_keeps (xs : List Nat) (total t : Nat) (h : xs.sum = total) :
    (addFirst xs t).sum = total + t := by
  rw [addFirst_sum, h]
```

`Bill.even` needed a proof of `0 < n` from its caller, and `Bill.tip` had to build a new proof. Beside the type, every caller of `addFirst` needs a hypothesis instead. The learner kept both: the type at the app's boundary, where a bill comes in from the network and `Bill.ofList?` rejects one that does not add up, and plain lists inside, where the theorems carry the invariant.

## Milestone 7 (lesson 26-05): the contract

After the split, people pay their shares one at a time, and the app keeps a ledger: what is still owed, and the payments so far. That is a small system, and the learner wrote its contract, the file a teammate or a coding agent would implement against:

```lean src=capstones/your-theorem/worked/software/CONTRACT.lean
/-- The rules. A payment must be positive and at most what is still owed; only a recorded payment
can be reversed. -/
inductive Step : Ledger → Event → Ledger → Prop where
  | pay (l : Ledger) (a : Nat) (h : 0 < a ∧ a ≤ l.remaining) :
      Step l (Event.pay a) { remaining := l.remaining - a, paid := a :: l.paid }
  | undo (r a : Nat) (ps : List Nat) :
      Step { remaining := r, paid := a :: ps } Event.undo { remaining := r + a, paid := ps }

/-- The safety property, over the data the ledger keeps: what is owed plus what was paid is the
bill's total. -/
def AddsUp (total : Nat) (l : Ledger) : Prop := l.remaining + l.paid.sum = total
```

The safety statement, `AddsUp`, is about the data the ledger keeps, never about a flag a code path sets (lesson 26-04). The implementer writes `step` and proves four statements: sound and complete against `Step`, the ledger keeps adding up, and a witness. `./prove axioms` on the contract shows exactly what is left to the implementer:

```text
def SettleContract.step: axioms: sorryAx (uses sorry)
theorem SettleContract.step_adds_up: axioms: sorryAx (uses sorry)
theorem SettleContract.step_complete: axioms: sorryAx (uses sorry)
theorem SettleContract.step_sound: axioms: sorryAx (uses sorry)
theorem SettleContract.step_witness: axioms: sorryAx (uses sorry)
```

`CONTRACT_KILLS.lean` holds three wrong implementations, each rejected by a statement it fails: one never checks the amount (`step_adds_up` rejects it), one forgets to record a payment (`step_adds_up` again), and one refuses every event. The last is the instructive one: it is sound and it keeps every ledger adding up, because it never takes a step. Only completeness and the witness reject it:

```lean src=capstones/your-theorem/worked/software/CONTRACT_KILLS.lean
/-- Wrong 3: it refuses every event. It is sound, and it keeps every ledger adding up, because it
never takes a step. -/
def stepNothing (_ : Ledger) (_ : Event) : Option Ledger := none

theorem nothing_is_sound (l l' : Ledger) (e : Event) (h : stepNothing l e = some l') : Step l e l' := by
  cases h

/-- `step_complete` rejects it: the rules allow paying 4 of 10. -/
theorem nothing_killed : ¬ ∀ (l l' : Ledger) (e : Event), Step l e l' → stepNothing l e = some l' := by
```

## Milestone 8: the capstone

### D1: the claim, proved, and what each statement rejects

`Split.lean` holds the claim, its tests, the fairness property, the invariant of milestone 6, two wrong implementations and the kills. `./prove check` on it:

```text
capstones/your-theorem/worked/software/Split.lean
elaborated: no errors
goal met: pass  (no sorry; axioms: propext, Quot.sound, Classical.choice)
```

Two wrong implementations show why the file needs both statements. `sharesFloor` charges everyone `total / n` and loses the remainder; `sharesFirstPays` puts the whole remainder on the first person.

| Wrong implementation | `shares_sum` (adds up) | `shares_fair` (within one cent) |
|---|---|---|
| `sharesFloor` | rejects it: `floor_killed` (100 cents among 3 add up to 99) | accepts it |
| `sharesFirstPays` | accepts it: `firstPays_sum_ok` | rejects it: `firstPays_killed` (5 cents among 3 gives 3, 1, 1) |

The claim is about a function on natural numbers, so `./prove mutate` applies. The learner wrote `dealSpec`, a decidable statement of what `deal` should do that never mentions its code, and a list of `inputs`:

```lean src=capstones/your-theorem/worked/software/Split.lean
/-- Inputs `(n, q, extra)` to decide the statement on. -/
def inputs : List (Nat × Nat × Nat) :=
  [(0, 5, 0), (1, 5, 0), (1, 5, 1), (3, 33, 1), (3, 33, 2), (4, 0, 3), (5, 7, 5), (6, 2, 0)]

/-- `deal n q extra`, said without its code: `n` shares, adding up to `n * q + extra` when
`extra ≤ n`, any two within one cent of each other. -/
def dealSpec (f : Nat → Nat → Nat → List Nat) : Prop :=
  ∀ p : Nat × Nat × Nat,
    (f p.1 p.2.1 p.2.2).length = p.1 ∧
    (p.2.2 ≤ p.1 → (f p.1 p.2.1 p.2.2).sum = p.1 * p.2.1 + p.2.2) ∧
    ∀ a ∈ f p.1 p.2.1 p.2.2, ∀ b ∈ f p.1 p.2.1 p.2.2, a ≤ b + 1
```

The report on `./prove mutate capstones/your-theorem/worked/software/Split.lean --spec dealSpec --impl deal`:

```text
capstones/your-theorem/worked/software/Split.lean: systematic mutants of `deal` (line 15), statement `dealSpec` decided over `inputs`
  M1  line 17: `| n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra - 1)` → `| n + 1, q, extra => (if 0 ≤ extra then q + 1 else q) :: deal n q (extra - 1)`  killed
  M2  line 17: `| n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra - 1)` → `| n + 1, q, extra => (if 1 < extra then q + 1 else q) :: deal n q (extra - 1)`  killed
  M3  line 17: `| n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra - 1)` → `| n + 1, q, extra => (if 0 < extra then q + 2 else q) :: deal n q (extra - 1)`  killed
  M4  line 17: `| n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra - 1)` → `| n + 1, q, extra => (if 0 < extra then q + 0 else q) :: deal n q (extra - 1)`  killed
  M5  line 17: `| n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra - 1)` → `| n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra - 2)`  killed
  M6  line 17: `| n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra - 1)` → `| n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra - 0)`  killed
  M7  line 17: `| n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra - 1)` → `| n + 1, q, extra => []`  killed
  M8  line 17: `| n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra - 1)` → `| n + 1, q, extra => (if 0 < extra then q - 1 else q) :: deal n q (extra - 1)`  killed
  M9  line 17: `| n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra - 1)` → `| n + 1, q, extra => (if 0 < extra then q + 1 else q) :: deal n q (extra + 1)`  killed
9 mutants: 9 killed, 0 survived; 10 candidates did not elaborate and were discarded
```

Every one-line wrong version of `deal` is rejected. A clean report covers one-line slips only, never a different algorithm, which is why the hand-written wrong implementations are there too. `deal_meets_spec` proves `dealSpec deal` for every input, not only the listed ones, so the statement used for mutation is true of the real function.

### D2: the blueprint

The paper argument, one claim per sentence, is the module comment of each stage file. Stage 1 as the learner first wrote it, `stages/FirstPlan.lean`, with the lemma about `deal` as milestone 4 left it, every node `sorry`, and both results written from the nodes they cite:

```text
capstones/your-theorem/worked/software/stages/FirstPlan.lean: 7 declarations, 3 with `sorry`, 2 blocked (they use one that has)
  deal (def, line 20): defined
  shares (def, line 24): defined; uses deal
  deal_length (theorem, line 26): sorry; uses deal
  deal_sum (theorem, line 28): sorry; uses deal
  deal_fair (theorem, line 30): sorry; uses deal
  shares_sum (theorem, line 32): blocked; uses shares, deal_sum
  shares_fair (theorem, line 36): blocked; uses shares, deal_fair
```

Both results are `blocked`: their own proofs are complete, and each waits for one node. `deal_length`, sentence 1 of the argument, has no arrow into it: no result of the plan cites it. The learner kept it because the paper argument states it, and in `Split.lean` it earns its place: `shares_length` and `deal_meets_spec`, the statement used for mutation, use it.

**Did the plan hold?** Not at first. Proving `deal_sum` with `induction n generalizing extra` settled the `succ` case of milestone 4, and the `zero` case stopped (`./prove goals …/stages/Attempts.lean@zero`):

```text
case zero
q extra : Nat
⊢ 0 = extra
```

Nothing says `extra` is 0, and it need not be: `deal 2 10 5` is `[11, 11]`, whose sum is 22, not 25. The node was false. It had elaborated, because a `sorry` proves anything, and the plan had a second sign of it: the proof of `shares_sum` in `FirstPlan.lean` never uses `0 < n`, yet `shares 7 0` is the empty list, so the result is false without it. A complete proof that ignores a hypothesis the claim needs is resting on a false node. With `extra ≤ n` added, the result supplies the hypothesis, because `total % n < n` when `0 < n`. Stage 1 restated, `stages/Plan.lean`:

```text
capstones/your-theorem/worked/software/stages/Plan.lean: 7 declarations, 3 with `sorry`, 2 blocked (they use one that has)
  deal (def, line 20): defined
  shares (def, line 24): defined; uses deal
  deal_length (theorem, line 26): sorry; uses deal
  deal_sum (theorem, line 28): sorry; uses deal
  deal_fair (theorem, line 31): sorry; uses deal
  shares_sum (theorem, line 33): blocked; uses shares, deal_sum
  shares_fair (theorem, line 38): blocked; uses shares, deal_fair
```

The output reads as before; the change is in the statement of `deal_sum`, which is why the learner kept both files and wrote here which is which. From there the plan held. Stage 2, the two leaves the results need, starting with `deal_sum`, which carries the idea:

```text
capstones/your-theorem/worked/software/stages/Leaves.lean: 7 declarations, 1 with `sorry`, 0 blocked (they use one that has)
  deal (def, line 20): defined
  shares (def, line 24): defined; uses deal
  deal_length (theorem, line 26): sorry; uses deal
  deal_sum (theorem, line 28): proved; uses deal
  deal_fair (theorem, line 37): proved; uses deal
  shares_sum (theorem, line 47): proved; uses shares, deal_sum
  shares_fair (theorem, line 52): proved; uses shares, deal_fair
```

`deal_length` is still `sorry`, and nothing waits for it, so it waited for stage 3. Stage 3 is `Split.lean`, where `./prove deps` reports every declaration `proved` or `defined`.

### D3: the contract, accepted once

`Settle.lean` is an implementation of the contract, written by the learner to show that the contract can be met. `./prove ai-check capstones/your-theorem/worked/software/Settle.lean --against capstones/your-theorem/worked/software/CONTRACT.lean`:

```text
ai-check capstones/your-theorem/worked/software/Settle.lean against capstones/your-theorem/worked/software/CONTRACT.lean
untrusted file: elaborated as a copy in a scratch folder, with code that does IO refused; nothing is edited
the contract's namespace `SettleContract` is `Settle` in the file
contract: 4 theorems to prove, 1 definition to write
elaborated: no errors
  axioms of Settle.step_adds_up: propext, Quot.sound
  axioms of Settle.step_complete: propext
  axioms of Settle.step_sound: none
  axioms of Settle.step_witness: none
  passed: imports, kernel-replay, statement-lock, definition-bodies, hypotheses-used
ai-check: no problems found: every statement of the contract is proved, checked by the kernel against the contract's statements
```

The `passed:` line includes `hypotheses-used`: every proof needed every hypothesis, so `step_adds_up` uses its `AddsUp total l`, and is not true for an empty reason.

**What the contract cannot catch.** The rubric's acceptance row asks what an implementer could hand back that meets every statement and is still wrong. The learner found one: a `noncomputable` `step` that returns `Classical.choose` of "some ledger the rules allow", with a short lemma that the rules allow at most one next ledger. It meets all four statements, and it never computes a ledger: no program can run it. No statement can reject it, because a statement says what `step` returns, never whether it runs. So the contract's rules paragraph says it (`step` must run: no `noncomputable`, no `Classical.choose`), and `./prove ai-check` backs the rule: for a `noncomputable` definition the contract asks for, it prints an advice line and ends "nothing failed, but a definition the contract asks for does not run" instead of "no problems found". `MEMO.md` records the implementation and that line.

### D4: the documents, in excerpts

From `STATEMENTS.md`:

> **`shares_sum`**
> - **In English:** for every total and every positive number of people, the shares add up to the total.
> - **In Lean:** `theorem shares_sum (total n : Nat) (hn : 0 < n) : (shares total n).sum = total`
> - **Wrong version it rejects, or witness:** `sharesFloor`, which loses the remainder (`floor_killed`); and the witness `shares_sum_witness`, at 100 cents and 3 people.
> - **Why that wrong version is plausible:** dividing and rounding down is the first thing anyone writes, and it passes every test whose total is a multiple of the number of people.

From `DECISIONS.md`, two modelling choices and the "Not proved" section:

> | Choice | Why | An alternative, and what it would change |
> |---|---|---|
> | Amounts are `Nat` cents | the app stores whole cents and never a negative share | `Int` would allow refunds in the same list, and every statement would need a sign hypothesis |
> | The first `total % n` people pay the extra cent | the app's code does it, and it is predictable | a rotating or random choice would need its own fairness statement over many bills |
>
> **Not proved:** that the app's code does what `deal` does (it is written in another language, and nothing here compares the two); anything about the order of the people, who is first is the app's choice; that the ledger's `step` is what the server runs; overflow, since the app uses 64-bit integers and `Nat` has no limit; concurrency between two people paying at the same moment.

From `MEMO.md`, the evidence table's first rows:

> | Method | What it covers here | What it leaves |
> |---|---|---|
> | `#guard` tests | 1,600 inputs, totals below 200 for one to eight people | every larger bill, and zero people |
> | a kernel-checked theorem | every total and every positive `n`, for `deal` as written in Lean | the app's own code, and the compiler that runs it |
> | mutation / kills | nine one-line slips of `deal`, and two hand-written wrong splits | algorithms that differ by more than one line |

### D5: the export

```sh
./prove my-proofs export ../bill-split
cd ../bill-split
lake build
cd -
./prove doctor --project ../bill-split
```

The export copies every `.lean` file of the folder, `stages/` included, and the root `MyProofs.lean` imports them all. Each stage file has its own namespace, so they build beside `Split.lean`; with the stage files in the namespace `Split`, the build stopped at the first one ("environment already contains 'Split.shares'"). The build ends with "Build completed successfully", after warnings for the `sorry`s of `CONTRACT.lean` and of the stage files, and the doctor's last line is `Ready.` The learner then created a private repository and pushed the folder.

### The learner's own score

| Skill | Score | Why |
|---|---|---|
| `reading-goals` | 3 | the stuck `succ` case and the false `zero` case, each read and fixed, are in the memo and the blueprint, with both stage-1 outputs |
| `intent` | 3 | every statement has its English twin; the swapped fairness claim is written and refuted |
| `evidence` | 2 | the table is complete, but the memo does not say what `ai-check`'s `kernel-replay` adds over `./prove check` |
| `adversarial-inputs` | 3 | zero people, `total < n`, `extra - 1` at 0, an amount above what is owed |
| `abstraction` | 3 | the blueprint came first and changed once, for a stated reason; the invariant is kept in both places, with the reason |
| `acceptance` | 3 | each statement rejects a wrong implementation the other accepts; the contract's refuse-everything implementation is caught; the `Classical.choose` implementation that meets every statement is named, with the rule and the `ai-check` line that reject it |
| `search` | 2 | `Nat.div_add_mod` and `Nat.mod_lt` are named, but not how they were found |

Total 19 of 21. The caps do not apply: C1 to C8 hold.
