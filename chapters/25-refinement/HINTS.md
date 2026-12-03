<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 25 · Refinement: fast code, simple model

Four hints for every exercise, the review, the two AI items, the mixed item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the square, the invariant or the trace the item is about, and the move that settles it.
- **Hint 3** gives the first line, the key lemma or the input that shows the difference.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 25-01 · Abstraction functions and the commuting square

### 25-01-ex1 hint 1
Prove four statements about the write log with the tombstone `delete`: deleting, then viewing, gives the model's delete of the view; `get` answers what the view holds; modifying, then viewing, gives the model's modify of the view; and a `put` followed by a `delete`, viewed, gives the model's `put` followed by its `delete`.

### 25-01-ex1 hint 2
The first two are squares whose two sides compute to the same function, so the tactic that checks "both sides compute to the same term" closes each one. `modify` reads the key before it acts, with `get` on the left and with the model itself on the right: the read square makes the two reads one term, and then a split on the `match` leaves one case per answer. The last statement composes two squares: rewrite with the square of the outer operation first, which moves `view` inside it, then with the square of the inner operation.

### 25-01-ex1 hint 3
`view_delete` and `get_eq_view` are each `rfl`. `view_modify`: `unfold LogStore.modify Model.modify`, `rw [get_eq_view]`, `split`, and `rfl` in each case. `view_put_delete` is `rw [view_delete]`, then `rw [view_put]`. In the other order, `rw [view_put]` finds no `(s.put k v).view` to rewrite, because the delete is still around it.

### 25-01-ex1 hint 4
The full solution is `solutions/chapters/25-refinement/exercises/01-ex1-the-tombstone-square/TombstoneSquare.lean`.

### 25-01-ex2 hint 1
Write `spec f`: for every meter and every size, recording the size with `f`, then reading the total, gives the old total plus the size. It must hold for `record` and be false for each wrong `record` the check tries.

### 25-01-ex2 hint 2
It is a commuting square: the operation, then the abstraction function (`(f m n).total`) on one side; the abstraction function, then the model's operation (`m.total + n`) on the other. The check feeds one input at a time, so quantify over a pair `p : Meter × Nat` and write `p.1` and `p.2`. A one-sided bound such as `≥` lets a `record` that drops the sample through: say exactly what the total becomes. The proof introduces `p`, unfolds the three definitions, and finishes with arithmetic.

### 25-01-ex2 hint 3
The statement is `∀ p : Meter × Nat, (f p.1 p.2).total = p.1.total + p.2`. The proof is `intro p`, then `simp only [record, Meter.total, sumSizes]`, then `omega`.

### 25-01-ex2 hint 4
The full solution is `solutions/chapters/25-refinement/exercises/01-ex2-the-byte-meter/ByteMeter.lean`.

### 25-01-st hint 1
Four answers about the proof states of `view_run`: how many goals the induction leaves, the right side of the goal for the empty list, the name `ih` quantifies over, and where the left side of the goal starts after the first rewrite.

### 25-01-st hint 2
Run `./prove goals chapters/25-refinement/examples/LogStoreSquare.lean:<line>` at the lines of the anchors `r1`, `r0` and `r3` (`grep -n '@at r1'` finds a line). An induction on a list leaves one goal for each way a list can be built. After `r3`, the left side has the shape `X.run ops` for a model state `X`.

### 25-01-st hint 3
After `r1` the goals are tagged `nil` and `cons`. The `nil` goal is about running the empty list. `ih` begins `∀ (s : LogStore)`. `rw [ih]` turns `((s.apply op).run ops).view` into a model run that starts from the view of `s.apply op`.

### 25-01-st hint 4
The protected answers are in `solutions/chapters/25-refinement/exercises/01-st-the-glued-squares/ANSWERS.toml`, with the reasoning in `EXPLAIN.md` beside it.

### 25-01 check your explanation
**A good answer, for 25-01-ex2 (the byte meter):**

- *What I proved, and why the statement says what I meant:* "`spec f` says that for every meter `m` and size `n`, recording `n` with `f`, then reading the total, gives `m.total + n`. That is the commuting square for `record`, with the total as the abstraction function and adding `n` as the model's operation. I proved it for `record`, and the check found it false for every wrong version it tried."
- *Which hypothesis or definition, if changed, breaks it:* "If `record` kept only the newest sample, the total after recording would be `n` instead of `m.total + n`, and the statement fails for every meter whose total is not zero. If I weaken `=` to `≥`, a `record` that drops the sample passes."
- *What this proof does not establish:* "That the total is what a dashboard needs: it says nothing about the newest response or an average. Nothing about a fixed-width counter that wraps around, two requests recorded at once, or memory. And the wrong versions were the listed ones, decided on a list of inputs, not every possible one."

**A weak answer:** "I proved `record` is correct, because the total goes up when you record." "The total goes up" is the `≥` statement, which accepts a `record` that counts a byte too many or records each response twice. The answer names no wrong version the statement rejects, and "correct" claims more than the square says: one operation, seen through the total.

## 25-02 · Ring buffer refines `List`

### 25-02-ex1 hint 1
Three facts: one slot past the head, then `t` more, is `t + 1` past the head; a new buffer stands for the empty queue; one push into a buffer with no items stands for the one-item queue. Each statement is supplied; write its proof.

### 25-02-ex1 hint 2
`wrapAdd` is an `if` on one comparison, and `wrapAdd_succ` has three of them once unfolded: two on the left (the inner one inside the outer one's comparison) and one on the right. Split until no `if` is left; each case is linear arithmetic over `Nat`. A new buffer has no items, so its `view` maps over an empty range. For `view_push_empty`, the square for `push` does the work: rewrite with it, then show the old view is `[]` from `h0`, and use `h` for a positive capacity.

### 25-02-ex1 hint 3
`wrapAdd_succ`: `unfold wrapAdd`, then `split <;> split <;> split <;> omega`. `view_new`: `rfl`. `view_push_empty`: `rw [view_push rb x h]`, then `have hv : rb.view = [] := by simp [RingBuf.view, h0]` and `rw [hv]`; then `unfold RingBuf.Inv at h`, `simp [Model.push]` and `omega`.

### 25-02-ex1 hint 4
The full solution is `solutions/chapters/25-refinement/exercises/02-ex1-slots-in-range/SlotsInRange.lean`.

### 25-02-ex2 hint 1
Write `spec push`: for every pair `p` of a buffer `p.1` and an item `p.2`, if the buffer satisfies `Inv`, then the buffer `push` returns satisfies `Inv`, and reading it through `view` gives the model's push of the old view. Then prove it for `RingBuf.push`.

### 25-02-ex2 hint 2
The statement is the commuting square for one operation plus the invariant theorem, under the hypothesis `p.1.Inv`. The model's push takes the old capacity, `p.1.cap`, and the old view. Write the `Inv` half first and join the halves with `∧`. If the check names a surviving version, ask what that version does to the queue, not to the array. If `spec_ref` cannot be proved, check that the hypothesis `p.1.Inv` is there: without it the square is false on junk buffers.

### 25-02-ex2 hint 3
The statement is `∀ p : RingBuf × Nat, p.1.Inv → (push p.1 p.2).Inv ∧ (push p.1 p.2).view = Model.push p.1.cap p.1.view p.2`. The proof starts `intro p h`, then `constructor`; the second goal is `exact view_push p.1 p.2 h`. For the first, `unfold RingBuf.push`, then `split`: the first case, a buffer with room, closes with `grind [RingBuf.Inv, RingBuf.cap]`; the second, a full buffer returned unchanged, is `exact h`.

### 25-02-ex2 hint 4
The full solution is `solutions/chapters/25-refinement/exercises/02-ex2-the-push-contract/PushContract.lean`.

### 25-02-st hint 1
After the step at `i2`, count the goals the Infoview lists. Then, for each case, read the two comparisons and `h` together: which bound on `a` or `b` do they clash with, if any?

### 25-02-st hint 2
`split at h` makes one goal per branch of the first `if` in `h`, and `<;> split at h` does the same in each of those goals. A case name records the branch each side took. In a mixed case, one side is `i + a` and the other `i + b - cap`: write down what `h` then says about `a` and `b`.

### 25-02-st hint 3
In `isTrue.isFalse`, `h` is `i + a = i + b - cap`, which forces `b = a + cap`. Which hypothesis says that is impossible? In the cases whose name repeats one word, `cap` appears on both sides of `h` or on neither.

### 25-02-st hint 4
The protected answers are in `solutions/chapters/25-refinement/exercises/02-st-four-cases/ANSWERS.toml`, with the reasoning in `EXPLAIN.md` beside it.

### 25-02 check your explanation
**A good answer, for 25-02-ex2 (the push contract):**

- *What I proved, and why the statement says what I meant:* "`spec push` says that for every buffer that satisfies `Inv` and every item, `push` returns a buffer that still satisfies `Inv`, and its view is the list queue's push of the old view. That is the square for push plus the invariant theorem. I proved it for `RingBuf.push`, and the check found it false for every wrong version it tried: the unwrapped write, the full push that still counts, the off-by-one slot, the lossy ring, the empty-buffer push that moves `head` a whole lap and the full-buffer refusal that does the same when `head` is 0 (only the `Inv` half catches these two), the empty-buffer push into slot 0, and the fast path that appends to the array when `head` is 0."
- *Which hypothesis or definition, if changed, breaks it:* "Drop `p.1.Inv` and the statement is false: on a buffer whose `head` is past the end of the array, the push computes a slot outside it, `set!` ignores the write, and the item is lost, so the view shows a default value where the model has `x`. `Inv` is used through `wrapAdd_lt`, with `head < cap`; `wrapAdd_inj` needs only offsets below `cap`, which push's room check supplies. Replace `wrapAdd` by `%` in `slot` and the statement stays true, but `omega` can no longer prove the slot bounds without a lemma about remainders."
- *What this proof does not establish:* "Anything about `pop`, which has its own square; that callers never build a junk `RingBuf` by hand, since its fields are public; memory, time and copying (`Array.set!` copies a shared array); threads."

**A weak answer:** "I proved that the ring buffer is correct." It names no statement and no model, so it cannot be checked, and it skips the hypothesis that carries the proof: the square holds only on buffers that satisfy `Inv`. The second prompt asks exactly where that hypothesis is used.

## 25-03 · Stuttering steps

### 25-03-ex1 hint 1
Two facts about compaction. The compacted log has at most as many entries as the log, whatever keys are already kept. And a compacted store answers every read as the store did.

### 25-03-ex1 hint 2
The length fact is an induction on the log. `compactLog` calls itself with a longer `seen` in the branch that keeps an entry, so the induction hypothesis must hold for every `seen`: that is `generalizing`, as in lesson 08-04. In each case, unfold `compactLog`, split on its `if`, and finish the arithmetic with `omega` once the hypothesis for the right `seen` is in the context. The square is an equation between functions: `funext` turns it into one equation per key.

### 25-03-ex1 hint 3
`compactLog_length` starts `induction log generalizing seen with`; the kept branch needs `have h := ih (e.key :: seen)`, and `simp only [List.length_cons]` exposes the `+ 1`. `view_compact` is `funext k`, then `exact replay_compactLog [] s.log k (by simp)`.

### 25-03-ex1 hint 4
The full solution is `solutions/chapters/25-refinement/exercises/03-ex1-the-log-never-grows/LogNeverGrows.lean`.

### 25-03-ex2 hint 1
Say what every safe compaction does to one store and one key, so that the check can try your statement on sample stores. Then prove that the store's own compaction does it.

### 25-03-ex2 hint 2
A safe compaction is a stuttering step: reading any key after it gives what reading it before gave. That alone accepts a compaction that copies an entry twice, because reads cannot see the copy; compaction also exists to keep the log from growing. Two clauses joined by `∧`, each about `p.1` and `p.2`. For the proof, `intro p` and `constructor` give one goal per clause, and each clause follows from a lemma about `compactLog` at `seen = []`.

### 25-03-ex2 hint 3
The statement is `∀ p : LogStore × String, (compact p.1).view p.2 = p.1.view p.2 ∧ (compact p.1).log.length ≤ p.1.log.length`. The first clause is `replay_compactLog [] p.1.log p.2 (by simp)`. The second needs `compactLog_length` from the Warm-up, stated and proved in the `helpers` region.

### 25-03-ex2 hint 4
The full solution is `solutions/chapters/25-refinement/exercises/03-ex2-safe-compaction/SafeCompaction.lean`.

### 25-03-ex3 hint 1
Show that one compaction which also drops delete markers changes no read, and find one store where the other order changes a read of `"b"`.

### 25-03-ex3 hint 2
After `compactLog`, behind the entry kept for a key, no other entry for that key is left: a key in `seen` reads `none` in the compacted tail. So a tombstone in a compacted log is the only entry for its key, and dropping it turns a reading of `none` into a reading of `none`. Both helper lemmas are inductions on the log with `seen` generalized. For the other order, a delete over an older write is the store to try.

### 25-03-ex3 hint 3
State `replay_compactLog_seen : k ∈ seen → replay (compactLog seen log) k = none` and `replay (dropTombstones (compactLog seen log)) k = replay (compactLog seen log) k`. In the second, split the entry into its key and value with `obtain ⟨key, val⟩ := e` and do `cases val`. `view_compactFull` is `funext k` and a chain of the second helper with `replay_compactLog`. The refutation starts `intro h`, applies `h` to `(LogStore.empty.put "b" "2").delete "b"`, then `revert` that fact and `decide`.

### 25-03-ex3 hint 4
The full solution is `solutions/chapters/25-refinement/exercises/03-ex3-dropping-tombstones/DropTombstones.lean`.

### 25-03-st hint 1
Read `ih` in the state at the anchor `stuck`, then the `where` block of `omega`'s error: it names each unknown. One unknown is the length of a stamped log; compare it with the stamped log in `ih`.

### 25-03-st hint 2
`ih` was made by the `induction` line. Whatever was fixed in the context when `induction` ran stays fixed in `ih`. `omega` uses `ih` for one stamped log and is asked about another; compare their starting numbers.

### 25-03-st hint 3
`ih` is about `stamp next rest`; the goal is about `stamp (next + 1) rest`, because the step numbers the first entry and goes on from the next number. The option that frees a variable in the induction hypothesis is the one lesson 08-04 taught, the same one the key lemma of lesson 25-03 needs.

### 25-03-st hint 4
The protected answers are in `solutions/chapters/25-refinement/exercises/03-st-the-stuck-hypothesis/ANSWERS.toml`, with the reasoning in `EXPLAIN.md` beside it.

### 25-03 check your explanation
**A good answer, for 25-03-ex2 (safe compaction):**

- *What I proved, and why the statement says what I meant:* "`spec compact` says that for every store and key, the compacted store reads the key as the store did, and the compacted log is no longer than the log. The first clause is the square for a stuttering step, one key at a time; the second is what compaction is for. I proved both for `LogStore.compact`, and the check found the statement false for every wrong compaction it tried."
- *Which hypothesis or definition, if changed, breaks it:* "Without the length clause, the compaction that writes the newest entry twice passes: every read is right. Without the read clause, keeping the oldest entry per key passes: it never grows the log. Dropping tombstones before deduplicating breaks the read clause at a deleted key."
- *What this proof does not establish:* "That compaction makes the log shorter in any case: returning the store unchanged meets the statement. Nothing about a compaction running while clients write, a crash half-way through, or time. The wrong versions were the listed ones, decided on sample stores."

**A weak answer:** "I proved compaction is correct because it does not change the data." "Does not change the data" is ambiguous between the log and the view: the log must change, the view must not. The answer names no wrong compaction the statement rejects and says nothing about the length clause, so it cannot explain why the duplicating compaction fails.


## 25-04 · Fast code, slow spec

### 25-04-ex1 hint 1
Prove two things. The loop started from any count `acc` ends at `acc` plus the number of server errors the spec counts. And the spec and the loop started at `0` are the same function.

### 25-04-ex1 hint 2
The loop calls itself with a new count, `acc + 1` or `acc`, so the induction hypothesis must hold for every count, not only the one you started with: induct on `codes` with `acc` left free, as lesson 08-04 did. For the second theorem, `funext` turns an equation between two functions into an equation about one log.

### 25-04-ex1 hint 3
`g1` starts `induction codes generalizing acc with`. In each case, `simp only [countErrorsAcc, countErrors]` unfolds both sides; the `nil` case then closes with `omega`; in the `cons` case, `rw [ih]`, then `split` on the `if` and finish each branch with `omega`. `g2` is `funext codes`, then `rw [countErrorsTR, countErrorsAcc_eq]`, then `omega`.

### 25-04-ex1 hint 4
The full solution is `solutions/chapters/25-refinement/exercises/04-ex1-count-the-errors/CountErrors.lean`.

### 25-04-ex2 hint 1
For each pair, decide whether the fast function returns the same value as the spec on every list. Prove the slot that is true, and leave the other slot exactly as shipped.

### 25-04-ex2 hint 2
Compute each fast function by hand on small lists: `[]`, one element, two elements. `take k` returns the first `k` entries, and `head?` reads the first entry. A refutation is `intro h`, then `h` applied to one input, then `decide` on that one closed equation to show it is false. A proof about a fold needs a lemma that holds for any starting value of the fold, proved by induction with that value left free; state it in the `helpers` region.

### 25-04-ex2 hint 3
Pair 1 fails at page size `1` and the log `[200]`, and pair 3 at `[200, 503]`: each refutation is `intro h`, `have hBad := h 1 [200]` (or `h [200, 503]`), `exact absurd hBad (by decide)`. Pair 2 is true. The helper is `ts.foldl max best = max best (maxLatency ts)`; in both cases of its induction, `simp only [List.foldl, maxLatency]`, then in the `cons` case `rw [ih]`, and `omega` closes each case. Then `eq2` is `intro ts`, `rw [maxLatencyFast, foldl_max_eq]`, `omega`.

### 25-04-ex2 hint 4
The full solution is `solutions/chapters/25-refinement/exercises/04-ex2-audit-three-swaps/SwapAudit.lean`.

### 25-04-st hint 1
Five short answers: a number a theorem states, two numbers the program printed, `yes` or `no`, and an axiom list.

### 25-04-st hint 2
`#eval` runs compiled code. `decide` evaluates the definition itself, and the kernel checks that evaluation. `@[implemented_by]` tells only the compiler what to run.

### 25-04-st hint 3
The outputs of the two `#eval` lines and of `#print axioms` are pinned in the `/-- info: … -/` comments above them. For the `[]` question, compare the second `#eval` with `checksum_empty`.

### 25-04-st hint 4
The protected answers are in `solutions/chapters/25-refinement/exercises/04-st-two-readers/ANSWERS.toml`, with the reasoning in `EXPLAIN.md` beside it.

### 25-04 check your explanation
**A good answer, for 25-04-ex2 (audit three swaps):**

- *What I proved, and why the statement says what I meant:* "Pair 2: `maxLatencyFast` and `maxLatency` agree on every batch. The fold keeps the largest latency so far, and my helper says the fold from any starting value is the larger of that value and the spec's answer. Pairs 1 and 3 are false, each refuted at one input: a page of size 1 over `[200]` comes back empty, and `[200, 503]` is read from the wrong end. Each slot says 'for every input', which is what 'same function' claims. The teammate should attach pair 2 with `@[csimp]` on `@maxLatency = @maxLatencyFast`, proved from `eq2`, not with `@[implemented_by]`."
- *Which hypothesis or definition, if changed, breaks it:* "Start the fold at `1` instead of `0` and pair 2 fails at the empty batch. Leaving the fold's starting value free in the helper is what made the induction go through; with it fixed, the hypothesis was about the wrong value."
- *What this proof does not establish:* "That the compiler runs the fold faithfully. And if the teammate keeps `@[implemented_by]`, no theorem in the file is consulted when the program runs. Nothing says the maximum is the right latency to report."

**A weak answer:** "I tested the three swaps; two failed, so the third one is fine to attach with `implemented_by`." It treats a proof as one more test, and it misses the point of the lesson: `implemented_by` would ignore the proof. The true pair belongs under `@[csimp]`, where the proof is what licenses the swap.

## 25-05 · Lean as an oracle

### 25-05-ex1 hint 1
Show what the model replies, three times: to the four shrunk requests, to a write followed by a read of the same key, and to the shrunk sequence's shape with any key and any value.

### 25-05-ex1 hint 2
`model_shrunk` mentions only fixed values, so Lean can compute both sides: that is the territory of `decide`. In the other two, `k` and `v` are unknown, and `decide` refuses a statement with free variables. There, unfold the model's definitions and let `simp` decide each `if k = k`.

### 25-05-ex1 hint 3
`decide` for `g1`. For `g2` and `g3`: `simp [Model.replies, Model.handle, Model.empty, reply]`.

### 25-05-ex1 hint 4
The full solution is `solutions/chapters/25-refinement/exercises/05-ex1-pin-the-counterexample/PinCounterexample.lean`.

### 25-05-ex2 hint 1
Write a compaction for `Imp` after which each key has at most one entry in the log, and every `get` answers what it answered before.

### 25-05-ex2 hint 2
This is the stuttering step of lesson 25-03: the log changes, the model it stands for must not. Two jobs are mixed up in the teammate's version: removing writes that a newer entry for the same key shadows, and removing tombstones. A tombstone hides every older write to its key, so it may go only after those writes are gone. Do the jobs in that order.

### 25-05-ex2 hint 3
First keep the newest entry per key, tombstones included: `s.log.toList.reverse.foldl (fun acc e => if acc.any (fun o => o.1 = e.1) then acc else acc ++ [e]) []`. That list is newest first. Then drop the entries whose value is `none`, reverse it back, and turn it into an array with `.toArray`. With `for` loops, the same two passes are the teammate's two loops in the other order: first keep the newest entry per key, walking `s.log.reverse`, then drop the tombstones.

### 25-05-ex2 hint 4
The full solution is `solutions/chapters/25-refinement/exercises/05-ex2-fix-the-compaction/FixCompaction.lean`.

### 25-05-st hint 1
Follow the model and `Imp` side by side from empty through the eight requests, and after each one write down what `get b` would answer in each, and how many entries `Imp`'s log holds.

### 25-05-st hint 2
For the model, a `del` sets the key to `none` and `compact` changes nothing. For `Imp`, write the log as a list of pairs, oldest first; `get` takes the last pair for the key, a `put` or `del` appends a pair, and `compact` runs two loops, in the order the code has them.

### 25-05-st hint 3
After request 3 the log is `(b, some "2")`, then `(b, none)`, and both programs answer `missing`. Run `Imp.compact`'s first loop on that log, then its second loop. The requests on key `a` never change what `get b` answers.

### 25-05-st hint 4
The protected answers are in `solutions/chapters/25-refinement/exercises/05-st-read-the-shrunk-run/ANSWERS.toml`, with a model answer in `EXPLAIN.md` beside them.

### 25-05 check your explanation
**A good answer, for 25-05-ex1 (pin the counterexample):**

- *What I proved, and why the statement says what I meant:* "Three theorems about the spec, none about `Imp`. `model_shrunk` says the spec's replies to the shrunk sequence are the four lines the oracle printed for the spec; it is a closed statement, so `decide` evaluated it, the same as a test. `model_put_get` and `model_forgets` hold for every key and every value: a write then a read finds the value, and the shrunk sequence's shape ends in `missing` whatever key and value it uses. Those two are what a test cannot give: they make the spec a trustworthy oracle for sequences of that shape with keys and values the generator never draws."
- *Which hypothesis or definition, if changed, breaks it:* "Change `Model.handle`'s `compact` case to anything that changes the model, or its `del` case to leave the old value, and `model_forgets` fails: the spec would then agree with the buggy `Imp`. The statements fix the order of the requests, so a different order is a different theorem."
- *What this proof does not establish:* "Anything about `Imp`: the theorems pin the spec's side of the disagreement, and only a run of `Imp` (or a proof about it) shows its side. Nothing about sequences of other shapes, and nothing about whether the spec is what users need."

**A weak answer:** "I proved the oracle is right, so `Imp` is wrong." The theorems are about the spec only; `Imp`'s reply comes from running it, and "the spec is what users need" is not proved by anything here.

## 25-review

### 25-review hint 1
The pull request says cached reads match the model. Find which theorem that rests on and whether it is proved, then make it true: change `put` and prove `put_cacheOk`.

### 25-review hint 2
This is the axioms rung of chapter 12 applied to a refinement: `get_eq_view` is a square that holds only under the invariant `CacheOk`, so every operation must keep `CacheOk` (lesson 25-02), and a `sorry` in one of those proofs reaches every theorem that uses it. `./prove axioms` lists `sorryAx` for each of them. Before you try to prove the unproved one, ask whether it is true for this `put`.

### 25-review hint 3
Try a store whose cache holds "a": write "a" as "1", `warm` it, then write "a" as "2". What does `get` say, and what does `view` say? The fix is in `put`: keep the cache from holding an old value for the key it writes, either by writing the new entry to the cache too or by emptying it. Then `put_cacheOk` starts `intro k' e he`, `simp only [CachedStore.put, lookupCache] at he`, then `split at he`.

### 25-review hint 4
The fixed file is `solutions/chapters/25-refinement/review/CachedStore.lean`, and a model review comment is `solutions/chapters/25-refinement/review/REVIEW-ANSWER.md`.

## 25-ai1

### 25-ai1 hint 1
The assistant claims `checksum` got faster and that the proofs show nothing changed. Decide whether compiled code still computes the spec, find one packet that shows it, and write a replacement whose equality with the spec is proved.

### 25-ai1 hint 2
This is the trust gap of lesson 25-04: `@[implemented_by]` attaches code that no proof mentions, and it adds no axiom, so neither the proofs nor `#print axioms` can see it. The evidence is a comparison of the two functions. A function that walks two bytes per step has to say what happens when one byte is left.

### 25-ai1 hint 3
Use `[1, 2, 3]`: `pairs_differs` is `decide`. For the replacement, write `checksumLoop : List Nat → Nat → Nat` in `helpers` with `| [], acc => acc` and `| b :: bs, acc => checksumLoop bs ((acc + b) % 256)`, and `checksumFixed bytes := checksumLoop bytes 0`. Prove `checksumLoop bytes acc = (acc + checksum bytes) % 256` for `acc < 256` by `induction bytes generalizing acc`, then use it at `acc = 0` together with `checksum_lt`.

### 25-ai1 hint 4
The full solution is `solutions/chapters/25-refinement/ai/1-implemented-by-swap/ChecksumSwap.lean`, and the verdict with its evidence is `solutions/chapters/25-refinement/ai/1-implemented-by-swap/ANSWER.md`.

## 25-ai2

### 25-ai2 hint 1
The assistant claims a million passing cases verify the service. Say what the cases show, find the kind of request sequence its generator never produces, and write one such sequence on which the model and the implementation disagree.

### 25-ai2 hint 2
This is the oracle of lesson 25-05 seen from the other side: differential testing checks the inputs it generates, so the generator decides what can be found. Read the generator as a statement about which sequences matter. The lesson's bug is in compaction, a step that changes state, so it shows only after the steps that build that state.

### 25-ai2 hint 3
In `genReq`, puts and deletes both use the key `k{i}`, named after the request itself. So no key is ever written and then deleted. Write a key, delete the same key, compact, then read it: four requests, with a key such as `"k1"`.

### 25-ai2 hint 4
The reference is `solutions/chapters/25-refinement/ai/2-oracle-overclaim/OracleOverclaim.lean`, and the verdict with its evidence is `solutions/chapters/25-refinement/ai/2-oracle-overclaim/ANSWER.md`.

## 25-mx

### 25-mx hint 1
Recording an event on the log of runs must change the events it stands for exactly as appending that event does, for one event and for a batch, and it must keep a well-formed log well formed.

### 25-mx hint 2
`expand_push` is a commuting square: the operation on the runs, then `expand`, equals `expand`, then append. `Rle.push` only looks at the newest run, so `cases` on the log and a split on whether the code repeats are enough, plus one fact about `run` that its definition does not give directly. `expand_pushAll` is a statement about every batch: an induction on the batch, in which the log changes at every step.

### 25-mx hint 3
The fact about `run` is `run v (n + 1) = run v n ++ [v]`, by induction on `n`. `push_inv` splits the log three ways (empty, one run, two runs and the rest): the empty case is `simp [Rle.push, Rle.Inv]`, and in the other two `unfold Rle.push`, then `split <;> grind [Rle.Inv]`. `expand_pushAll` starts `induction xs generalizing r with`.

### 25-mx hint 4
The full solution is `solutions/chapters/25-refinement/exercises/mx-run-length-log/RunLengthLog.lean`, and why it works is in `solutions/chapters/25-refinement/exercises/mx-run-length-log/EXPLAIN.md`.

## 25-gate

### 25-gate hint 1
Write what the memo stands for (for each weight, the price it has on hand), when a memo is well formed (every stored price is the real price), and what one quote must do: answer the real price, keep the memo well formed, and leave the price of that weight on hand. Then prove that the empty memo is well formed and that `Memo.quote` does all three.

### 25-gate hint 2
This is the refinement shape of the chapter: an abstraction function, a representation invariant, and a square that holds on every state that satisfies the invariant (25-01, 25-02). The proof of `spec_ref` follows `Memo.quote`: a hit and a miss. A hit returns a stored price, so it needs a fact about `lookup` on a list of right prices, by induction on the list. A miss stores a new pair and may drop the oldest one, and dropping pairs from a list of right prices leaves right prices. A property of every pair in a list is easiest to state as membership, `∀ e ∈ es, …`: `grind` knows how membership behaves under `::` and under the list functions of the supplied code, so a helper in that form closes the miss case without your naming `List.take`. A one-line example: from `h : ∀ e ∈ es, e.2 = shippingCost e.1`, `grind` proves `∀ e ∈ (g, shippingCost g) :: es, e.2 = shippingCost e.1`.

### 25-gate hint 3
`Memo.view m := lookup m.entries`. `pricesOk` matches on the list: `true` for `[]`, and for `(w, p) :: rest`, `p == shippingCost w && pricesOk rest`. The statement starts `∀ p : Memo × Nat, p.1.Inv → (quote p.1 p.2).1 = shippingCost p.2 ∧ …`. The proof starts `intro p hv`, `unfold Memo.quote`, `split`. A helper `pricesOk es = true ↔ ∀ e ∈ es, e.2 = shippingCost e.1`, by induction on `es` with `grind [pricesOk]`, turns the miss case into a statement about membership that `grind` closes.

### 25-gate hint 4
The reference is `solutions/chapters/25-refinement/gate/QuoteCache.lean`. Reading it before you pass marks the gate "passed with help".

### 25-gate paper rubric
**1. The square.** The first clause, `(quote m g).1 = shippingCost g` for every memo that satisfies the invariant, is the square for reads: one path asks the memo table, the other asks the model, the price function itself, and the two answers are equal. `Memo.view` stands for the prices the memo has on hand; it appears in the third clause, which says the quote leaves the price of `g` on hand. A weak answer calls the first clause "the cache is correct" without naming the two sides.

**2. The proof.** Name the memos of the run: `m0` is the empty memo, and the quote of the `k`-th weight `gk` on `m(k-1)` returns a price `rk` and the next memo `mk`. A full answer proves by induction on `k` that every `mk` satisfies the invariant: for `k = 0` that is `empty_inv`; if `m(k-1)` satisfies it, the second clause of `spec`, applied to `m(k-1)` and `gk`, says `mk` does. Then each price is right: `rk` is the first component of the quote of `gk` on `m(k-1)`, which satisfies the invariant, so the first clause of `spec` gives `rk = shippingCost gk`. The induction is on a statement about memos, not prices: the price clause has the invariant as a hypothesis, so a statement about prices alone would not carry from one quote to the next. The invariant is needed for hits: a hit returns a stored price, and only the invariant says the stored price is real. Full marks need the statement proved by induction, the base case from `empty_inv`, the step from the second clause, and the use of the first clause on a memo already known to satisfy the invariant. A weak answer checks a few runs by hand (a test, not a proof), or does the induction on "every price so far is right", which gives no handle on the next hit.

**3. What the statement leaves out.** (1) Yes, a `quote` that drops the newest stored pair of a full memo still meets the statement. Every pair it keeps is a stored pair, so every stored price is still real, and the new pair is at the front, so the new memo has the price of that weight on hand. The protected evidence `solutions/chapters/25-refinement/gate/residue/EvictionEvidence.lean` proves the reference statement for it. A user can still tell the two apart by which quotes hit: after five different weights, asking for the first one again is a miss for the reference (its pair fell off the end) and a hit for the other version (it kept that pair and dropped a newer one), so the two give the same prices at different speeds. (2) A `quote` that never stores: on a miss it returns `shippingCost g` and the old memo. It meets the first two clauses (the same evidence file proves them) and fails the third on the empty memo at any weight. A user notices that the service is as slow as it was before the cache: every quote of a new weight is a miss forever. A weak answer says the third clause "is implied by the first".

## 25-gate-twin

### 25-gate-twin hint 1
Write what the list stands for (for each id, whether it is in the set), when a list is well formed (strictly increasing), and what one insert must do: keep the list well formed and add exactly the new id to the set. Then prove the three locked theorems, the last of which says that the early exit of `contains` gives the set's answer on a well-formed list.

### 25-gate-twin hint 2
This is the refinement shape of the chapter: an abstraction function, a representation invariant, and squares that hold on every state that satisfies the invariant (25-01, 25-02). `contains_eq_view` is the observation square, and it needs the invariant because the early exit assumes that everything after a larger id is larger too. Each proof is an induction on the list; when the invariant of `z :: zs` is in a hypothesis, `cases` on it gives the two facts it is made of: `z` is below every element of `zs`, and `zs` is strictly increasing.

### 25-gate-twin hint 3
`SortedSet.view s := fun y => decide (y ∈ s.xs)` and `increasing xs := decide (List.Pairwise (· < ·) xs)`. The statement starts `∀ p : SortedSet × Nat × Nat, p.1.Inv → (insert p.1 p.2.1).Inv ∧ (insert p.1 p.2.1).view p.2.2 = (p.2.2 == p.2.1 || p.1.view p.2.2)`. Two helpers do the work: `y ∈ insertList x xs ↔ y = x ∨ y ∈ xs`, and that `insertList x` keeps `List.Pairwise (· < ·)`, each by induction on the list (`unfold insertList`, `split`, and `constructor` to build a `List.Pairwise` of a cons).

### 25-gate-twin hint 4
The reference is `solutions/chapters/25-refinement/gate/twin/SortedSet.lean`. Reading it before you pass marks the twin "passed with help".

### 25-gate-twin paper rubric
**1. The proof.** Name the sets of the run: `s0` is the empty set and `sk` is `s(k-1)` after inserting `xk`. A full answer proves by induction on `k` the pair of facts "`sk` satisfies the invariant, and its view at `y` is `true` exactly when `y` is one of `x1, …, xk`". For `k = 0`: `empty_inv`, and the view of the empty list is `false` everywhere, matching the empty collection of ids. For the step: `spec` applied to `s(k-1)`, which satisfies the invariant, gives both the invariant for `sk` and the view `y == xk || view s(k-1) y`, which by the induction hypothesis is "`y` is `xk` or one of the earlier ids". At the end, `contains_eq_view` on `sn`, which satisfies the invariant, turns the view into what `contains` answers. The invariant is needed twice: as the hypothesis of the next insert's `spec`, and for `contains_eq_view`, because the early exit is wrong on an unsorted list. Full marks need both facts carried in one induction. A weak answer proves only the view part and then uses `contains_eq_view` without having shown the invariant for `sn`.

**2. The erase that stops early.** (1) Under the invariant the list is strictly increasing, so an id appears at most once, and removing its first copy removes it; and every id after the first larger one is larger still, so stopping there misses nothing. (2) The list `[5, 5]` breaks the invariant. `erase 5` removes one copy and leaves `[5]`, so afterwards `contains 5` answers `true` although the user removed 5; the abstraction function agrees with `contains` here, so the wrong answer comes from the broken invariant, not from the early exit. The protected evidence `solutions/chapters/25-refinement/gate/twin/residue/EraseEvidence.lean` pins both values. A weak answer gives a list that satisfies the invariant.
