<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 22 · Loops, contracts and Hoare triples

Four hints for every exercise, the Stretch, the Mixed item, the review, the AI item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the rule that fits the program's shape (`triple_of_wp` for straight-line code, `seq_rule` to split at a sequence, `loop_rule` with an invariant for a loop) or the shape of the statement, and the move that opens it.
- **Hint 3** gives the first line, the middle condition, or the invariant (in a gate, only its first conjunct).
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 22-01 · A tiny language and what its programs mean

### 22-01-ex1 hint 1
Write `checkout`, a program in the tiny language: it sets `shipping` to 0 when the subtotal is at least 5000 cents and to 499 below that, then sets `total` to the subtotal plus shipping. Then prove the two locked runs: a cart of 6000 cents ends with shipping 0 and total 6000, a cart of 1200 ends with shipping 499 and total 1699. The hidden checks also try 5000 and 4999 cents.

### 22-01-ex1 hint 2
The program is a sequence of two statements, so its root is `Cmd.seq`. The first statement chooses between two assignments, so it is a `Cmd.ite` whose test is a function of the state, `fun s => …`, written as a proposition. Each assignment is `Cmd.assign fun s => { s with … := … }`. Each run is a closed claim with no variable left in it, so `decide` can evaluate it: the tactic that ran `exec 4 charge big` in lesson 22-01.

### 22-01-ex1 hint 3
The test is `fun s => s.subtotal ≥ 5000`; the second statement is `Cmd.assign fun s => { s with total := s.subtotal + s.shipping }`. Each run's proof is the single line `decide`. If `decide` reports that a run is false, run the program with `#eval` in a scratch file of your own and compare the state it prints with the one in the statement.

### 22-01-ex1 hint 4
The full solution is `solutions/chapters/22-hoare-triples/exercises/01-ex1-free-shipping/FreeShipping.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 22-01-ex2 hint 1
Write `countSlow`: set `i` and `count` to 0, then walk through the batch once and count the latencies strictly above `limit`. Then prove four runs: three that finish with a budget of 20, and one claiming that a budget of 5 gives `none`.

### 22-01-ex2 hint 2
The shape is the shape of `search` in lesson 22-01: a `Cmd.seq` whose first part is one assignment of both counters and whose second part is a `Cmd.loop`. The loop's test is `fun s => s.i < s.arr.length`. Its body is itself a sequence: a `Cmd.ite` that adds to `count` or does nothing (`Cmd.skip`), then the assignment that moves `i` on. Every run is a closed claim, so `decide` proves it by running the program.

### 22-01-ex2 hint 3
The first statement is `Cmd.assign fun s => { s with i := 0, count := 0 }`. The test of the `ite` is `fun s => readAt s.arr s.i > s.limit`. If `run_batch` fails, look at the cell holding 500: it is not above the limit. If `run_strict` or `run_empty` fails, check that the program sets both counters before the loop. If `run_short` fails, the program finished within a budget of 5, which five passes of a loop cannot do: check that the loop is there and runs once per cell.

### 22-01-ex2 hint 4
The full solution is `solutions/chapters/22-hoare-triples/exercises/01-ex2-count-the-slow-requests/SlowCount.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 22-01-ex2m hint 1
Write `doubling`: set `i` to 0 and `p` to 1, then double `p` once for each `i` below `n`. Then prove four runs: `n = 0` gives `p = 1`, `n = 3` from a leftover state gives 8, `n = 10` gives 1024, and a budget of 5 is too small for `n = 10`.

### 22-01-ex2m hint 2
A `Cmd.seq`: one assignment that sets both `i` and `p`, then a `Cmd.loop` with the test `fun s => s.i < s.n`. The body can be a single parallel assignment that changes `i` and `p` together; both right-hand sides read the state before the pass. Every run is a closed claim, so `decide` proves it by running the program.

### 22-01-ex2m hint 3
The loop's body is `Cmd.assign fun s => { s with i := s.i + 1, p := s.p * 2 }`. If `run_three` fails, the program does not reset `i` and `p` before the loop. If `run_short` fails, the program finished within a budget of 5, which ten passes of a loop cannot do: check that the loop is there.

### 22-01-ex2m hint 4
The full solution is `solutions/chapters/22-hoare-triples/exercises/01-ex2m-doubling-loop/Doubling.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 22-01-st hint 1
Two tasks. First, answer three questions in `ANSWERS.toml`, each with a number, by reading the `#eval` lines in the Infoview: the fee `charge` leaves on a payment of 17000 cents, the index where `search` stops on the key 23, and the smallest budget that finishes that search. Then prove `small_three`: a budget of 3 does not finish the payment of 2000 cents. The checker compares each answer with the protected one, ignoring extra spaces.

### 22-01-st hint 2
The last `#eval` line prints four results in parentheses, one per budget, in the order 6, 7, 8, 9. A budget is enough when its result is a state rather than `none`. Cells of `batch` are counted from 0, and the leftover values in `find23` do not matter: the program sets `i` and `found` first. `small_three` is a closed claim, like the runs in the lesson's `:::lean` callout.

### 22-01-st hint 3
`fee_mid` is 3 percent of 17000, then capped if it is above 500. For `budget_23`, find the first entry of the four that is not `none`. `small_three` is proved by the single line `decide`.

### 22-01-st hint 4
The protected answers are `solutions/chapters/22-hoare-triples/exercises/01-st-the-smallest-budget/ANSWERS.toml`, the solution of the GAP is `SmallestBudget.lean` beside it, and `EXPLAIN.md` says why.

### 22-01 check your explanation
**A good answer, about `countSlow` from `22-01-ex2`:**

- *What I proved, and why the statement says what I meant:* "I proved four closed runs: on `latencies` with the limit 500 the run ends with `count = 3` and `i = 5`, and so on. Each statement names the whole final state, so it pins the count, and also that the loop stopped at the end of the batch. That is what I meant by 'counts the slow requests', for these four inputs. `decide` ran `exec` on each closed input and compared the result with the state I wrote."
- *Which hypothesis or definition, if changed, breaks it:* "The budget: with 5 instead of 20, `run_batch` is `none`, as `run_short` shows, because every pass of the loop sits one level deeper. The test `>`: with `≥`, the latency equal to the limit would be counted and `run_batch` would fail. The first assignment: without it, the leftover `count := 8` in `run_strict` would survive."
- *What this proof does not establish:* "That the count is right for every batch, or that a large enough budget always finishes: each theorem is about one closed input. `exec` is a model of running the program; the budget bounds nesting depth, not time. And `countSlow` is a Lean value, not the monitoring code a service runs."

**A good answer, about `doubling` from `22-01-ex2m`:** "I proved four runs: `n = 0` gives 1, `n = 3` from a leftover state gives 8, `n = 10` gives 1024, and a budget of 5 is too small for ten passes. The set-up statement breaks it if removed (`run_three` starts from `p := 7`), and so does a smaller budget. The proof does not show that `p` is two to the power `n` for every `n`: that is an invariant, still to be proved."

**A weak answer:** "I proved the loop counts the slow ones. It could fail on big arrays. The tests show it works."

**Why it is weak:** it claims more than four closed runs prove; "fail" hides the real behaviour, `none` when the budget runs out, which is not a crash; and "big arrays" names neither an input nor the budget, the definition that actually breaks the runs.

## 22-02 · Hoare triples and weakest preconditions

### 22-02-ex1 hint 1
After the two supplied lines, the goal is the weakest precondition of `refundCmd` for the promise "the refund is at most what was paid", at an arbitrary request `s`. Compute it before you try to prove anything.

### 22-02-ex1 hint 2
`refundCmd` is one `Cmd.ite`, and the weakest precondition of a branch splits into one case per branch (lesson 22-02, "Carry the promise backward"). Unfold the program and `wp` together with `simp only`, then split the `if`. In the branch where the request fits, the goal needs the condition, and the hypothesis carries `decide (…) = true`, which `omega` cannot read; `charge_capped` shows the step that removes it.

### 22-02-ex1 hint 3
The proof starts `simp only [refundCmd, wp]`, then `split`. The first branch starts `next h =>`, then `simp at h`, then `omega`. The second closes with `omega`. A single `simp [refundCmd, wp]` also passes the grader: plain `simp` unfolds, splits the `if` and does the arithmetic in one step. It is accepted, but it hides the step this exercise is about, so write the split out once to see the two cases.

### 22-02-ex1 hint 4
The full solution is `solutions/chapters/22-hoare-triples/exercises/02-ex1-refund-cap/RefundCap.lean`.

### 22-02-ex2 hint 1
`checkout_bound`: for every order whose coupon is at most its subtotal, the finished checkout has `total + coupon ≤ subtotal + 499`. `checkout_bound_witness`: after the supplied `apply` line, one goal is left for each hypothesis of the triple's field that the line does not fill, and each is a closed statement about one order.

### 22-02-ex2 hint 2
The program has no loop, so `triple_of_wp` is the rule, as for `charge_capped`; `seq_rule` is not needed. Name the precondition when you introduce the state: the bound fails without it, because `subtotal - coupon` stops at zero. After `simp only` the goal is one `if`, and each branch is linear arithmetic. For the witness, `decide` evaluates closed statements, a run of `exec` included (lesson 22-01).

### 22-02-ex2 hint 3
The proof starts `apply triple_of_wp`, `intro s h`, `simp only [checkout, wp]`, `split`, and each branch is `omega`. Each witness GAP is one line, `decide`.

### 22-02-ex2 hint 4
The full solution is `solutions/chapters/22-hoare-triples/exercises/02-ex2-shipping-total/ShippingTotal.lean`.

### 22-02-ex2m hint 1
`wp_assign_weakest`: you hold a triple about one assignment and a state that meets its precondition. The goal `wp (Cmd.assign f) Q s` is, by the definition of `wp`, the statement `Q (f s)`. `wp_assign_weakest_witness`: after the supplied `apply` line, the goals left are the hypotheses the line does not fill: the triple, and the precondition at the start.

### 22-02-ex2m hint 2
`h.holds` takes a budget, a start state, an end state, a proof that the start meets P and a proof that the run ends in that end state, and returns a proof that the end state meets Q. Pick the smallest budget with which `exec` finishes an assignment; with it, the run computes to `some (f s)`, and `rfl` proves the equation. For the witness triple, follow `charge_capped`: `omega` knows `%`.

### 22-02-ex2m hint 3
`wp_assign_weakest` is one line, `exact h.holds 1 s (f s) hP rfl`. The witness triple is `apply triple_of_wp`, `intro s hodd`, `simp only [wp]`, `omega`. The last GAP is `decide`.

### 22-02-ex2m hint 4
The full solution is `solutions/chapters/22-hoare-triples/exercises/02-ex2m-the-preimage/Preimage.lean`.

### 22-02-st hint 1
Put the cursor at the end of the `simp only [nextDelay, wp]` line. The goal compares an `if` with 30000. Read the condition of that `if` and compare it with the condition written in `nextDelay`.

### 22-02-st hint 2
`wp (Cmd.seq c₁ c₂) Q` is `wp c₁ (wp c₂ Q)`: the postcondition goes through the second statement before the first. In the program the condition reads `s.attempt > 5`; in the state it reads something else. Which assignment changed it, and did that assignment act on a formula that already held the `if`? For the count, `split` makes one goal per branch of an `if`.

### 22-02-st hint 3
The `if` in the state tests `s.attempt + 1`, not `s.attempt`: the count after the first assignment. So the first assignment's expression was put in last, after the `if` from the second assignment was already in the formula, and `wp` took the `delay` assignment first. The proof is `split`, then `omega` in each branch; the second branch needs the precondition `h`.

### 22-02-st hint 4
The full solution is `solutions/chapters/22-hoare-triples/exercises/02-st-what-wp-substitutes/Backoff.lean`, and the model answer for the questions is `EXPLAIN.md` in the same folder.

### 22-02 check your explanation
**A good answer, for 22-02-ex2 (the shipping total):**

- *What I proved, and why the statement says what I meant:* "For every order whose coupon is at most the subtotal, a finished checkout has `total + coupon ≤ subtotal + 499`. That is two promises in one line: the coupon comes off in full, and shipping adds at most 499 cents. The witness shows that a real order, 2000 cents with a 500-cent coupon, meets the precondition and that the run really ends in its receipt."
- *Which hypothesis or definition, if changed, breaks it:* "The precondition. With a coupon larger than the subtotal, `subtotal - coupon` stops at zero, the total is the shipping alone, and the inequality fails: a 3000-cent coupon on a 2000-cent order ends with 499 + 3000 on the left."
- *What this proof does not establish:* "That the shop's real checkout code behaves like this model, that 499 and 5000 are the right numbers, or anything about taxes and currencies. It is partial correctness, but the program has no loop."

**A good answer, for 22-02-ex2m (the preimage):**

- *What I proved:* "Every precondition that makes an assignment's triple hold is contained in its weakest precondition, the preimage of Q under `f`; and, as a witness, the odd Collatz step sends odd numbers to even ones, from a start of 7."
- *What breaks it:* "The budget. With a budget of 0 the run returns `none`, and the triple's field says nothing; a budget of 1 is the smallest that runs an assignment."
- *What it does not establish:* "The same containment for sequences, branches and loops. The theorem is about one assignment."

**A weak answer:** "Lean checked the triple, so the checkout is correct."

**Why it is weak:** it names no statement. A triple is true for an empty precondition or a postcondition every state meets; the answer gives no witness and no wrong program the postcondition rejects, so it cannot tell a useful triple from a vacuous one.

## 22-03 · Loop invariants

### 22-03-ex1 hint 1
Every job is either pending or done, and one pass of the worker moves one job from pending to done. You prove that the sum `pending + done` is still `total` after that pass, starting from a state where it was `total` and at least one job was pending.

### 22-03-ex1 hint 2
The goal of the step is a `wp`: the condition the state must meet before the body so that the invariant holds after it. Push the two assignments through it first, as lesson 22-03 does in the retry loop's step; the goal then talks about `s.pending - 1` and `s.done + 1`. It is linear arithmetic over `Nat`, with a subtraction that needs `ht`.

### 22-03-ex1 hint 3
Two lines: `simp only [wp]`, then `omega`.

### 22-03-ex1 hint 4
The full solution is `solutions/chapters/22-hoare-triples/exercises/03-ex1-drain-the-queue/DrainQueue.lean`.

### 22-03-ex2 hint 1
Whatever the latencies and the limit, a run that finishes has counted at most one slow request per cell of the batch. Nothing here says the count is right, only that it is not too large.

### 22-03-ex2 hint 2
Use the shape of the request-ID search: `unfold countSlow`, then `apply seq_rule _ INV _` with your invariant as `INV`, `apply triple_of_wp` for the first assignment, and `apply loop_rule _ INV _` for the loop, with three bullets. The postcondition alone fails the step: after a pass that counts, nothing ties `count` to anything that stays below the length. Ask what `count` is bounded by halfway through the batch. Then ask what the exit gives you: only `¬(i < arr.length)`, so the invariant must also stop `i` from running past the end.

### 22-03-ex2 hint 3
The invariant is `fun s => s.count ≤ s.i ∧ s.i ≤ s.arr.length`. The first assignment is `apply triple_of_wp`, `intro s h`, `simp only [wp]`, `omega`. In the loop, the start is `exact h`; in the step, `simp only [wp]` leaves an `if` in the goal, so `split` and close each branch with `omega`; the finish is `omega`.

### 22-03-ex2 hint 4
The full solution is `solutions/chapters/22-hoare-triples/exercises/03-ex2-count-sla-breaches/SlaBreaches.lean`.

### 22-03-ex2m hint 1
Twice the sum `1 + 2 + … + n` is `n * (n + 1)`. The loop builds the sum one term at a time, so after `i` passes `t` should be `1 + 2 + … + i`.

### 22-03-ex2m hint 2
Use the shape of the odd squares in lesson 22-03: `seq_rule` with your invariant as the middle condition, `triple_of_wp` for the first assignment, `loop_rule` for the loop. The invariant has two halves: the closed form for `i` in place of `n`, and a bound that keeps `i` from passing `n`, which the finish needs to turn `¬(i < n)` into `i = n`. The step multiplies two variables, so it is a job for `grind`, not `omega`.

### 22-03-ex2m hint 3
The invariant is `fun s => s.i ≤ s.n ∧ 2 * s.t = s.i * (s.i + 1)`. After the first assignment, `simp only [wp]` leaves a goal about zeros, and `simp` closes it. The step is `simp only [wp]` then `grind`; the finish is `grind`.

### 22-03-ex2m hint 4
The full solution is `solutions/chapters/22-hoare-triples/exercises/03-ex2m-triangular-numbers/Triangular.lean`.

### 22-03-st hint 1
Open `demos/UploadNoBound.lean` and find the line Lean underlines. Put the cursor at the end of the line marked `-- @at u1`, just before it. Read the case tag at the top of the goal: it names the obligation. Then read the hypotheses under it: `ht` is the loop condition as it stands at that point of the run.

### 22-03-st hint 2
The invariant says the acknowledgements keep pace with the offset, and the failed condition says the offset is not below the size. Together they allow an offset past the size, and there the goal `acks = size` is false. No run gets there, because the offset starts at 0 and stops at the size; but the finish sees only the invariant and the failed condition, so the invariant has to carry the bound. Compare the odd squares in lesson 22-03 and its `i ≤ n`.

### 22-03-st hint 3
The invariant is `fun s => s.acks = s.offset ∧ s.offset ≤ s.size`. The proof is `apply loop_rule _ (fun s => s.acks = s.offset ∧ s.offset ≤ s.size) _`, then three bullets: `intro s h` then `omega`; `intro s hinv ht`, `simp only [wp]` then `omega`; `intro s hinv ht` then `omega`.

### 22-03-st hint 4
The protected answers are in `solutions/chapters/22-hoare-triples/exercises/03-st-which-obligation-fails/ANSWERS.toml`, and the full proof in `UploadRepair.lean` beside it.

### 22-03 check your explanation
**A good answer, for 22-03-ex2 (count the SLA breaches):**

- *What I proved, and why the statement says what I meant:* "`count_le_length`: from any state, every run of `countSlow` that finishes ends with `count ≤ arr.length`. The precondition is `True`, so it covers every batch and every limit. It is the bound the dashboard needs before it divides by the batch size, and nothing more: it does not say the count is right."
- *Which hypothesis or definition, if changed, breaks it:* "The invariant `count ≤ i ∧ i ≤ arr.length`. With `count ≤ arr.length` alone the step fails, and with `count ≤ i` alone the finish fails. If the program added to `count` twice in a pass, or reset `i` to 0 inside the loop, the step would fail. If the first assignment did not set `count` to 0, the start would fail for a leftover count."
- *What this proof does not establish:* "That the run finishes: the triple is partial correctness, about runs that finish. That `count` is the number of slow cells: a program that never counts meets the same triple. Anything about the real monitoring job, in another language, or about a batch that changes during the scan."

**A good answer, for 22-03-ex2m (the triangular numbers):**

- *What I proved:* "`triangle_closed`: from any state, a finished run of `triangle` ends with `2 * t = n * (n + 1)`: twice the sum `1 + 2 + … + n`, in closed form, by Gauss's formula."
- *What breaks it:* "The invariant needs both halves. Without `i ≤ n` the finish has only `¬(i < n)`, which does not give `i = n`. Starting `t` at 1 instead of 0 breaks the start: `2 * 1` is not `0 * 1`."
- *What it does not establish:* "That the loop stops, and anything about fixed-width integers, where `n * (n + 1)` can overflow."

**A weak answer:** "I proved the counting loop is correct with a loop invariant."

**Why it is weak:** "correct" names no statement. The answer does not say that the result is only a bound, which invariant carried it, or that runs that never finish are not covered.

## 22-04 · Sound and complete

### 22-04-ex1 hint 1
`case1` is the branch that found the target in the middle cell. `hFound` says that the search returned the middle index, and the goal asks for three facts about `idx`: its cell holds the target, its index is at least `lo`, and its index is below `hi`.

### 22-04-ex1 hint 2
`hFound` is an equation between two `some` values. `cases hFound` matches them and puts `⟨mid, hMid⟩` in place of `idx`, as in the soundness proof of lesson 22-04. `refine ⟨?_, ?_, ?_⟩` then gives one goal per fact. `hEq` is a Boolean test, `(arr[mid] == target) = true`; `simpa using hEq` turns it into the equation the first goal asks for. Each bound's goal is about the index packed with its range proof, `⟨mid, hMid⟩` (a `Fin`), and `omega` does not unpack it: it treats that index as a number it knows nothing about. Restate each bound about the plain `mid` with `show` first; `omega` then uses the value of `mid`.

### 22-04-ex1 hint 3
The case starts `cases hFound`, then `refine ⟨?_, ?_, ?_⟩`. The three bullets are `simpa using hEq`; `show lo ≤ mid` followed by `omega`; and the same shape for `mid < hi`.

### 22-04-ex1 hint 4
The full solution is `solutions/chapters/22-hoare-triples/exercises/04-ex1-bounds-of-the-answer/BsearchBounds.lean`.

### 22-04-ex2 hint 1
`lowerBound_bounds`: the index the search returns is at least `lo` and at most `hi`. `lowerBound_below`: when the array is sorted, every cell from `lo` up to the returned index, not including it, holds a value below `target`.

### 22-04-ex2 hint 2
Both proofs follow the search, as in lesson 22-04: `fun_induction lowerBound arr target lo hi hHi with`, then one case per branch. `case1` is the branch where the middle cell is late enough and the search keeps the left part; `case2` keeps the right part; `case3` is the empty window, where the answer is `lo`. In `lowerBound_bounds`, `ih` first asks for `lo ≤ hi` of the smaller window. In `lowerBound_below`, only `case2` needs order: split with `by_cases` on whether `k` is at most `mid`, and use `hSorted` at the cells `k` and `mid` in the branch where it is.

### 22-04-ex2 hint 3
`lowerBound_bounds`, in each recursive case: `have h := ih (by omega)`, then `omega`. `lowerBound_below`: `case1` is `exact ih hlo hr`; `case3` is `omega`; `case2` starts `by_cases hkm : k ≤ mid`, and its first branch starts `have := hSorted k mid hk hMid hkm`.

### 22-04-ex2 hint 4
The full solution is `solutions/chapters/22-hoare-triples/exercises/04-ex2-the-first-late-timestamp/LowerBound.lean`.

### 22-04-st hint 1
The three answers are read off two states of the supplied proof: one in `case2`, one in `case4`. The proof you write is one line that uses `bsearch_complete`.

### 22-04-st hint 2
Put the cursor at the start of the line anchored `c8`: the Infoview shows the second branch of `by_cases`, and `hjm` is the last hypothesis in the list. Do the same at `c7`, and compare `hLo`, `hlo` and `hhi`: which one says the window is empty? For `bsearch_finds`, the window from `0` to `arr.size` holds every cell. `bsearch_complete` takes the array, the target, `lo`, `hi`, `hHi`, `hSorted`, then `j`, `hj`, `hlo`, `hhi` and `hval`. Write `_` for the target: Lean reads it off the goal.

### 22-04-st hint 3
The proof starts `exact bsearch_complete arr _ 0 arr.size (Nat.le_refl arr.size) hSorted j hj`. The last three arguments prove `0 ≤ j`, `j < arr.size` and that cell `j` holds the target.

### 22-04-st hint 4
The full solution, with the protected answers, is in `solutions/chapters/22-hoare-triples/exercises/04-st-where-sortedness-is-used/`.

### 22-04 check your explanation
**A good answer, for 22-04-ex2 (the first late timestamp):**

- *What I proved, and why the statement says what I meant:* "When `lo ≤ hi`, `lowerBound` returns an index between `lo` and `hi`; and when the array is sorted, every cell from `lo` up to that index holds a value below `target`. The second statement is the 'nothing earlier is missed' half of 'the first timestamp at or after `target`': no earlier cell qualifies."
- *Which hypothesis or definition, if changed, breaks it:* "Dropping `hSorted` breaks `lowerBound_below`. In the case that moves right, the search trusts the middle cell to speak for the cells left of it; on an unsorted array one of those cells can be late enough, and the search skips it."
- *What this proof does not establish:* "The other half: that the cell at the returned index, when it is inside the window, is at least `target`. Also that the real log is sorted, or anything about the service's own code, which is not this Lean function."

**A weak answer:** "I proved that `lowerBound` is correct."

**Why it is weak:** it names no statement, it does not say which half of "first late timestamp" was proved, and it hides the sortedness hypothesis that the second theorem depends on.

## 22-05 · Lean's shipped tools

### 22-05-st hint 1
Two jobs. First, read what `vcgen` hands back in `demos/VcgenLoop.lean`: the goals that are open right after the `vcgen invariants` line of `totalLatency_spec` and of `totalLatency_weak`, before `all_goals grind`. Second, prove three small facts about sums of lists, one for each obligation of `loop_rule`, without `vcgen`.

### 22-05-st hint 2
Match each goal to an obligation by its shape, as the lesson's table does: a target about the empty list is the start; a hypothesis about `pref` and a target about `pref ++ [cur]` is a pass. Then ask what the invariant says once `pref` is the whole batch, and compare it with the postcondition. For the proofs, `simp` knows how `List.sum` treats the empty list and `++`; `omega` does not, because it treats each sum as an unknown number.

### 22-05-st hint 3
`inv_start` closes with `simp`; `inv_step` with `simp` given `h`. Look hard at the statement of `inv_finish` before you reach for a tactic.

### 22-05-st hint 4
The full solution and the answers are in `solutions/chapters/22-hoare-triples/exercises/05-st-the-conditions-vcgen-wrote/` (`LatencyConditions.lean`, `ANSWERS.toml`). The model explanation is `EXPLAIN.md` in the same folder.

### 22-05-ex3 hint 1
Two promises about the same function. `peak_upper`: every latency in the batch is at most the result. `peak_attained`: if the batch is not empty, the result is one of its latencies. Together they say the result is the largest latency.

### 22-05-ex3 hint 2
Each proof has the shape of `examples/BackoffConditions.lean`: unfold `peak`, run `vcgen invariants` with your invariant in a `·` bullet, then `all_goals grind`. The invariant takes the prefix already read, the part still to read and the current `m`. Write what is true of `m` after reading `pref`. For the second triple, the invariant must also hold before the first pass, when nothing has been read and `m` is 0.

### 22-05-ex3 hint 3
For `peak_upper`: `fun pref _ m => ∀ x ∈ pref, x ≤ m`. For `peak_attained`, start from "`m` is one of the latencies read so far" and add a case for the empty prefix with `∨`. If `grind` fails, read its counterexample: a failure with `0 ∈ []` among the facts is the start condition; a failure that knows nothing about `m` is an invariant too weak to give the postcondition at the exit.

### 22-05-ex3 hint 4
The full solution is `solutions/chapters/22-hoare-triples/exercises/05-ex3-peak-with-vcgen/PeakWithVcgen.lean`, and the model explanation is `EXPLAIN.md` in the same folder.

### 22-05 check your explanation
**A good answer, for 22-05-ex3 (the peak, with vcgen):**

- *What I proved, and why the statement says what I meant:* "Two triples about the Lean function `peak`: no latency in the batch exceeds the result, and on a non-empty batch the result is one of the latencies. Together they pin the result to the largest latency; each alone admits a wrong function (a huge constant meets the first, the first element meets the second)."
- *Which hypothesis or definition, if changed, breaks it:* "Dropping the precondition `xs ≠ []` breaks `peak_attained`: on the empty batch the result is 0, which is not in the list. Dropping the empty-prefix case from its invariant breaks the start condition, because before the first pass `m` is 0 and nothing has been read."
- *What this proof does not establish:* "Anything about the `Cmd` program of Gate 22, about compiled code or about running time. The kernel checked both theorems as usual; what may change in a later release is `vcgen`, the triple notation and the `invariants` clause, so the script may need edits."

**A good answer, for 22-05-st (the conditions vcgen wrote):**

- *What I proved:* "The three obligations of `loop_rule` for the invariant 'the running total is the sum of the prefix read so far', as plain theorems about `List.sum`, without `vcgen`."
- *What breaks it:* "Starting the total at anything but 0 breaks `inv_start`; adding anything but `cur` in a pass breaks `inv_step`."
- *What it does not establish:* "That these three theorems are the ones `vcgen` produced, word for word; I matched them by shape. They also say nothing about the loop until a proof connects them to it, as `demos/VcgenLoop.lean` does."

**A weak answer:** "vcgen proved the loop correct, but it is experimental, so the proof might be wrong."

**Why it is weak:** it puts the doubt in the wrong place. The kernel checks a `vcgen` proof like any other; what is experimental is the tool, which may behave differently in a later release. It also says "correct" without naming the statement: a triple says only what its postcondition says.

## 22-mx · Mixed

### 22-mx hint 1
`batchTotal_correct`: whatever the batch, a run of `batchTotal` that finishes leaves the batch's total in `acc`. `sumFirst_length`: adding up the first `a.length` cells of `a`, one at a time from the front, gives the same number as `total a`, which takes the list apart at its head. The two theorems describe one sum in two ways; the second connects them.

### 22-mx hint 2
The program is an assignment, then a loop. `unfold batchTotal`, then `apply seq_rule _ INV _` with your invariant: `triple_of_wp` proves the assignment part, and `loop_rule` the loop, with its three cases (lesson 22-03). The invariant says how much of the batch `acc` holds after `i` passes. For `sumFirst_length`, induct on the list (lesson 08-02); in the `cons` case you need `sumFirst (x :: xs)` in terms of `sumFirst xs`, and that fact must hold for every index, so prove it first as a lemma of its own, by induction on the index.

### 22-mx hint 3
The invariant's first conjunct is `s.i ≤ s.arr.length`: at the exit it turns "not `i < length`" into `i = length`. The helper: `theorem sumFirst_cons (x : Nat) (xs : List Nat) (i : Nat) : sumFirst (x :: xs) (i + 1) = x + sumFirst xs i`, proved by `induction i with`; in each case `simp only [sumFirst, readAt]` opens the definitions (in the step, `simp only [sumFirst] at ih` first), and `omega` finishes.

### 22-mx hint 4
The full solution is `solutions/chapters/22-hoare-triples/exercises/mx-batch-total/BatchTotal.lean`, with an explanation in `EXPLAIN.md` beside it.

## 22-review · The proof about last week's loop

### 22-review hint 1
The PR says the new loop, `spendLoop`, is proved to stay within budget. Before you read the proof, read the statement: which program does the teammate's theorem mention? Then read the proposition in the failing acceptance run, and compare.

### 22-review hint 2
A proof about the wrong function is still a correct proof, so the theorem builds; the acceptance run is the first place that uses it on the program that ships. When fuel runs out, `exec` returns `none` (lesson 22-01); the failing proposition shows something else. For the fix, change the statement to the program the PR ships, and prove it with the loop rule (lesson 22-03); the new body has a branch, and the weakest precondition of a branch is an `if`.

### 22-review hint 3
The teammate's invariant, `fun s => s.spent ≤ s.budget`, still works for `spendLoop`. In the `step` case, after `simp only [wp]`, write `split`; in the branch that adds the charge, `next h => simpa using h`; in the branch that skips it, `next _ => exact hinv`.

### 22-review hint 4
The fix and a model review comment are in `solutions/chapters/22-hoare-triples/review/REVIEW-ANSWER.md`; the fixed file is `BudgetGuard.lean` beside it.

## 22-ai1 · A contract that verifies everything

### 22-ai1 hint 1
Read the assistant's precondition as a sentence about refunds, with both definitions unfolded: "the customer asked back more than they paid, and asked back no more than they paid". Which refunds does the theorem talk about? Then look at the proof: does it ever mention `refundCmd`?

### 22-ai1 hint 2
A triple whose precondition no state meets holds for every program and every postcondition (lesson 22-02, the empty precondition). For `g1`, take the `∃` apart with `intro h` and `obtain ⟨s, hover, hvalid⟩ := h`, unfold the two checks in those hypotheses, and let `omega` see that they contradict each other. For `g2`, the proof has to look at the program: unfold it, reduce the triple to its weakest precondition, and split on the condition of the `ite`. The postcondition is a pair, so each branch ends with `⟨…, …⟩`.

### 22-ai1 hint 3
`g1`: `intro h`, `obtain ⟨s, hover, hvalid⟩ := h`, `unfold Overdraw at hover`, `unfold Validated at hvalid`, `omega`. `g2` starts `unfold refundCmd`, `apply triple_of_wp`, `intro s _`, `simp only [wp]`, `split`. In the branch where the request fits, `next h =>`, turn `h` into `s.requested ≤ s.paid` with `have h' : s.requested ≤ s.paid := by simpa using h`, then `exact ⟨h', Nat.le_refl _⟩`. In the other branch the same `have` with `¬`, then `exact ⟨Nat.le_refl _, by omega⟩`.

### 22-ai1 hint 4
The answer, with the evidence and what the honest contract still leaves out, is `solutions/chapters/22-hoare-triples/ai/1-false-precondition/ANSWER.md`; the solved file is `RefundContract.lean` beside it.

## 22-gate · The peak of a batch

### 22-gate hint 1
`IsMaxOf a m` has two halves, as in lesson 22-04: no cell of `a` is above `m`, and some cell of `a` equals `m`. Each half alone accepts a wrong peak, and one of the kills says which. `peak_correct`: after the loop, `m` is the largest cell of the batch, whenever the batch has a cell and the run finishes.

### 22-gate hint 2
The tests on concrete lists: `unfold IsMaxOf`, then `decide`, which works when every quantifier in your definition is bounded by a length. The families: `intro n`; the list `[n]` has length 1 (`have hlen : [n].length = 1 := rfl`), so the only index below it is 0, and `omega` says so. The contract: `unfold peak`, then `apply seq_rule _ INV _` with your invariant, `triple_of_wp` for the first assignment and `loop_rule` for the loop. Ask what is true of `m` after the loop has looked at the cells before `i`, in a form that gives `IsMaxOf` once `i` is the length.

### 22-gate hint 3
The invariant's first conjunct is `s.i ≤ s.arr.length`: at the exit it turns "not `i < length`" into `i = length`. The rest says, about the cells before `i`, what `IsMaxOf` says about the whole batch. In the `step` case, `simp only [wp]` then `split` on the branch, and for a cell `j` below `i + 1`, `by_cases hji : j < s.i`.

### 22-gate hint 4
The reference solution is `solutions/chapters/22-hoare-triples/gate/Peak.lean`. Before you open it, run `./prove check --gate 22` and read which theorem and which check the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

## 22-gate-twin · The first match in a log

### 22-gate-twin hint 1
`IsFirstMatch a key i` has three parts: `i` is at most the length; when `i` is inside the log, its cell is `key`; and no cell before `i` is `key`. Without the last part, a later match passes; without the second, any index before the first match passes; without the first, an index past the end passes. `findIdx_correct`: whatever the start state, a run that finishes leaves the first match in `i`.

### 22-gate-twin hint 2
The tests: `unfold IsFirstMatch`, then `decide`; the families, as in the primary gate, with `have hlen : [n].length = 1 := rfl`. The contract: `unfold findIdx`, `apply seq_rule _ INV _`, `triple_of_wp` for `i := 0`, `loop_rule` for the loop. In the `step` case, the loop condition is an "and": `obtain` gives you both halves. In the `finish` case, the condition failed, and you need "if `i` is inside the log, its cell is the ID": assume `i` is inside, and show that the cell being anything else contradicts the failed condition (`Classical.byContradiction`).

### 22-gate-twin hint 3
The invariant's first conjunct is `s.i ≤ s.arr.length`. The second says what has been checked so far: something about every cell before `i`. The `finish` case ends `exact Classical.byContradiction (fun hne => ht ⟨hlt, hne⟩)`, where `hlt` says `i` is inside the log and `ht` is the failed condition.

### 22-gate-twin hint 4
The reference solution is `solutions/chapters/22-hoare-triples/gate/twin/FirstMatch.lean`. Opening this hint marks the twin "passed with help".

### 22-gate paper rubric
**A complete answer contains these four parts.** If one is missing, reread lesson 22-03 (the three obligations of an invariant) and lesson 22-04 (the two halves of a specification), then rewrite that part.

1. The invariant: `i` is at most the length of the batch; every cell before `i` is at most `m`; and some cell before `i` equals `m`. On `batch`, after the start `i` is 1 and `m` is 120; after two passes `i` is 3 and `m` is 340, the largest of 120, 340 and 95. (An equivalent wording is fine; an invariant with a fourth conjunct, such as "`i` is at least 1", is fine too.)
2. `start` and `step`. At the start, `i` is 1 and `m` is cell 0: the precondition says the batch has a cell, so 1 is at most the length; the only cell before 1 is cell 0, which equals `m`, so it is at most `m` and it is the cell that equals `m`. In a step, `i` is inside the batch, so `i + 1` is at most the length. If cell `i` is above `m`, the new `m` is cell `i`: the old cells were at most the old `m`, which is below the new one, cell `i` is the new `m`, and it is the cell that equals it. Otherwise `m` stays: the old cells are still at most `m`, cell `i` is at most `m` because the branch's condition failed, and the cell that equalled `m` is still before `i + 1`.
3. `finish`. `i` is at most the length and not below it, so `i` is the length, and "before `i`" means "in the whole batch": the invariant's last two parts are the two halves of `IsMaxOf`. The fact `i ≤ length` came from the invariant, kept by every step; the loop condition alone could not give it.
4. The precondition. On the empty batch, `m` becomes `readAt [] 0`, which is 0, the value `readAt` returns past the end; the loop does not run, and the run ends with `m` at 0. `kills_empty` says 0 is not the peak of the empty batch, so without the precondition the triple would be false (and the `start` case cannot be proved: 1 is not at most 0). With the precondition `fun _ => False`, the triple holds for every program and says nothing, because no state meets it (lesson 22-02).

**A weak answer:** "The invariant is that `m` is the maximum so far. At the start it is the first element, each step updates it if needed, and at the end the loop has seen every element, so `m` is the maximum. The precondition avoids the empty list."

**Why it is weak:** "the maximum so far" hides both halves and the bound on `i`, so none of the three obligations can be checked against it; "updates it if needed" skips the branch where `m` stays and the reason cell `i` is then at most `m`; "has seen every element" is the step from `i ≤ length` and the failed condition to `i = length`, unstated; and "avoids the empty list" does not say what goes wrong there (the junk 0) or which theorem rejects it.

### 22-gate-twin paper rubric
**A complete answer contains these four parts.** If one is missing, reread lessons 22-03 and 22-04, then rewrite that part.

1. The invariant: `i` is at most the length of the log, and no cell before `i` is the ID. On `requestLog` and 3: before the loop `i` is 0 and there is no cell before it; after the one pass `i` is 1, and cell 0, the 7, is not 3.
2. `start` and `step`. At the start, `i` is 0: 0 is at most every length, and no cell lies before 0, so nothing about the log is needed (the precondition is `True`). In a step, the condition gives both halves: `i` is inside the log, so `i + 1` is at most the length; and cell `i` is not the ID, so with the cells before `i`, no cell before `i + 1` is the ID.
3. `finish`. The condition failed, so it is not the case that `i` is inside the log and its cell is not the ID. If `i` is inside the log and its cell were not the ID, both parts of the condition would hold, which contradicts its failure; so the cell is the ID. That step assumes the opposite of what it proves and derives a contradiction: a proof by contradiction, `Classical.byContradiction`. The invariant gives the other two parts of `IsFirstMatch` unchanged.
4. Sound is not enough. The soundness-only definition accepts "absent" for 3 in `[7, 3]`, rejected by `kills_sound_only` (it also accepts the second 3 of `requestLog`, rejected by `kills_later`). The one-line program `Cmd.assign fun s => { s with i := s.arr.length }` meets the soundness-only contract on every log: `i` is never inside the log, so the soundness clause never applies, and it never finds anything.

**A weak answer:** "The invariant is that we have not found the key yet. Each step moves to the next cell. When the loop stops, we either found the key or reached the end, so `i` is correct. Soundness-only would allow wrong answers."

**Why it is weak:** "not found yet" is about the program's history, not a statement about `i` and the cells before it that each obligation can check, and it drops the bound on `i`; "found the key or reached the end" skips the step that turns a failed "and" into "the cell is the ID", which is where the proof by contradiction is; and the last sentence names neither a wrong answer nor the theorem that rejects it.
