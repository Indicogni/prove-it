<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 20 · Programs that do things

Four hints for every exercise, the Stretch, the review, the AI item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the shape of the program or of the goal (a loop to read as a fold, an `==` to trace to its instance, a list to induct on, an `if` to split) and the move that does it. The shapes and their moves are the rows of the table at the top of `CONCEPTS.md`.
- **Hint 3** gives the first line, or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 20-01 · `mut` and `for` are notation

### 20-01-ex1 hint 1
Write the one line that each pass of `peakLoad`'s loop runs, so that `best` is the largest sample seen so far when the pass ends. After the last pass, `return best` hands that value back; for an empty array no pass runs and the answer is the starting 0. You write no proof. The hidden checks run `peakLoad` on five arrays and compare each answer with `==`. If one fails, its message quotes the check and says that it is false for your answer.

### 20-01-ex1 hint 2
`best` is the loop's state: each pass receives it and hands on the next one. A pass should hand on `x` when `x` is greater than `best`, and `best` unchanged otherwise. Inside `do`, an `if` with no `else` runs its step only when the test holds, and `best := …` (read "best becomes …") names the next state.

### 20-01-ex1 hint 3
The line starts `if x > best then`. One step is left after `then`: the reassignment that makes `x` the new `best`.

### 20-01-ex1 hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/exercises/01-ex1-peak-load/PeakLoad.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 20-01-ex2 hint 1
Write `parsePorts fields`: read each field as a port number from 1 to 65535. When every field is a port, the result is `Except.ok` with the ports in an array, in order. When some are not, it is `Except.error` with an array of messages, one per bad field, in the order of the fields: `"not a number: "` followed by the field, or `"port out of range: "` followed by the field for a number that is 0 or at least 65536. You write no proof. The hidden checks turn each result into a line of text, `ok [<ports>]` or `error [<messages>]`, and compare it on eight lists, two of which have bad fields of both kinds in different orders. If one fails, its message quotes the check and says that it is false for your answer.

### 20-01-ex2 hint 2
A loop in `Except (Array String)` with two `let mut` arrays: the ports found so far and the messages found so far. Each pass reads its field with `s.toNat?` and takes the result apart with `match`, one row for `some n` and one for `none`. No row throws: a `throw` inside the loop ends the whole block at the first bad field, because the bind of `Except` stops at it, and the bad fields after it would go unreported. Each row pushes onto one of the two arrays instead. The test for out of range is `n = 0 ∨ n ≥ 65536`: 65535 is a port, 65536 is not. The one `throw` comes after the loop.

### 20-01-ex2 hint 3
The block starts `do`, then `let mut ports := #[]` and `let mut bad := #[]`, then `for s in fields do`, each line indented under the one before. Inside the loop comes `match s.toNat? with`. The row `| none => bad := bad.push ("not a number: " ++ s)` is one line. The row `| some n =>` holds an `if … then … else`: its `then` branch pushes the out-of-range message onto `bad`, its `else` branch pushes `n` onto `ports`. After the loop, at the indentation of `for`, `if bad.size > 0 then throw bad`, then `return ports`.

### 20-01-ex2 hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/exercises/01-ex2-parse-ports/ParsePorts.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 20-01-st hint 1
Two tasks. First, answer three questions in `ANSWERS.toml` by reading what `#print firstClientError` shows in the Infoview: which `ForInStep` constructor the body returns for a client error, the starting state of `forIn`, and the result on one array. Then write `lastClientError`, which returns the last code from 400 to 499 in the array, or `none`. The checker compares each answer with the protected one, ignoring extra spaces; the hidden checks run `lastClientError` on six arrays.

### 20-01-st hint 2
In the printout, `forIn` takes three arguments: the array, the starting state, and the body, `fun c __s => …`. The body is an `if`: one branch says the loop stops, the other says it goes on. The `match` after the loop reads the first part of the state. For `lastClientError`, an early `return` would stop at the first client error, so carry the last one seen in the loop's state instead.

### 20-01-st hint 3
For `lastClientError`: `Id.run do`, then `let mut last := none`, then a loop over `codes` whose body is one `if` on `400 ≤ c ∧ c < 500`. After the loop, `return last`.

### 20-01-st hint 4
The protected answers are `solutions/chapters/20-programs-that-do-things/exercises/01-st-read-a-desugared-loop/ANSWERS.toml`, the solution of the GAP is `ClientErrors.lean` beside it, and `EXPLAIN.md` says why.

### 20-01 check your explanation
**A good answer, about `parsePorts` from `20-01-ex2`:**

- *What this code computes, in my own words:* "`parsePorts` reads every field, one at a time. The loop's state is two arrays: the valid ports so far, and a message for each field that is not a number or is 0 or at least 65536. Each pass hands on one of them one element longer. After the last field, any message makes the whole result an error that lists all of them, in the order of the fields; with none, the result is the ports, in order. Nothing is overwritten: each `ports := ports.push n` names a new array for the next pass."
- *On which inputs it might surprise me:* "`" 80"` is refused as not a number, because the space is part of the field, while `"080"` and even `"8_0"` are read as 80 (`demos/PortFieldEdges.lean`). A list with the same port twice keeps both copies. An empty list gives an empty array, not an error, so a config with no ports passes this check."
- *What a test of it can and cannot tell me:* "Each hidden check shows the answer for one list and nothing about others. The checks with two bad fields show that both are reported, in order, for those lists. No test tells me whether a config with no ports or with repeated ports should be accepted; that is a decision the service has to make."

**A weak answer:** "It loops over the fields, updates the arrays, and throws on bad input. It might fail on strange strings. The tests prove it works."

**Why it is weak:** "updates the arrays" describes a mutation the code does not perform, "bad input" and "strange strings" name no input, and tests prove nothing beyond the lists they try: `[" 80"]` and `[]` pass or fail by decisions nobody wrote down.

## 20-02 · `==` versus `=` in proofs: `BEq`, `LawfulBEq`, `DecidableEq`

### 20-02-ex1 hint 1
`isAllowed allow u` is a `Bool` computed with `contains`; `u ∈ allow` is a statement about the list. The two theorems say the check and membership agree, one direction each.

### 20-02-ex1 hint 2
`UserId` derives `DecidableEq`, so its `==` comes with `LawfulBEq`, and the library lemmas that move between `contains` and `∈` apply. For the first theorem, the lemma that takes a yes from `List.elem` fits `h` as it is, because `isAllowed allow u` unfolds to `List.elem u allow`. For the second, unfold the check first, so that the goal says `contains`, then use the lemma that states both directions as an `↔`.

### 20-02-ex1 hint 3
`allowed_mem` is `exact List.mem_of_elem_eq_true h`. `mem_allowed` is `unfold isAllowed`, then `exact` with the right-to-left half (`.mpr`) of `List.contains_iff_mem` applied to `h`.

### 20-02-ex1 hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/exercises/02-ex1-allowed-means-listed/AllowList.lean`.

### 20-02-ex2 hint 1
The `==` of `Version` ignores the patch number, so 1.4.2 and 1.4.7 are `==`. They are still different values. The three theorems turn that into facts: they differ, this `==` can have no `LawfulBEq` instance, and `contains` can say yes for a release that is not in the list. A `==` that compared all three numbers would be lawful.

### 20-02-ex2 hint 2
A `≠` goal is an arrow into `False` (lesson 05-03): assume the equation and split it; the fields 2 and 7 cannot match. A `¬ LawfulBEq Version` goal is an arrow too: assume an instance `h`, and use its field `h.eq_of_beq`, which needs a proof that two releases are `==`; `decide` computes one for closed releases. `decide` cannot prove the `≠` itself: `Version` has no `DecidableEq`. For the `∃`, give the list, the release and the `contains` proof in one `refine`, and leave the `∉` part as `?_` for `simp`.

### 20-02-ex2 hint 3
`compat_ne` is `intro h` then `cases h`. `version_not_lawful` starts `intro h` and finishes with `exact compat_ne (h.eq_of_beq (by decide))`. `contains_not_mem` starts `refine ⟨[⟨1, 4, 2⟩], ⟨1, 4, 7⟩, by decide, ?_⟩`.

### 20-02-ex2 hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/exercises/02-ex2-compatible-versions/CompatibleVersions.lean`.

### 20-02-ex2m hint 1
Two day counts are `==` when they fall on the same weekday, that is, leave the same remainder after division by 7. Show that every day is `==` to itself, that `==` can be read in either order, that `==` is not `=`, and that therefore `contains` can say yes for a day that is not in the list.

### 20-02-ex2m hint 2
`simp` cannot see inside `d == d` while it is written with the instance: `simp` alone makes no progress. Restate the goal as the test on remainders with `show`, exactly as `day_trans` does (for `day_refl`, `show (d.n % 7 == d.n % 7) = true`, then `simp`), and restate the hypothesis with `have … := h`. Then `simp` turns each `== … = true` into an equation of remainders, and `omega` finishes. For `day_not_lawful`, follow lesson 20-02's `hour_not_lawful`: assume an instance `h`; its field `h.eq_of_beq` turns a proof, `by decide`, that two different days a week apart are `==` into an equation, and `cases` takes the equation apart, since two `Day`s are equal only if their counts are. For `day_contains_not_mem`, a one-day list and a day a week later will do: `refine ⟨list, day, by decide, ?_⟩` leaves the `∉` part for `simp`.

### 20-02-ex2m hint 3
`day_refl` is `show (d.n % 7 == d.n % 7) = true` then `simp`. `day_symm` starts `have h1 : (a.n % 7 == b.n % 7) = true := h`. `day_not_lawful` starts `intro h`, then `have heq : (⟨8⟩ : Day) = ⟨1⟩ := h.eq_of_beq (by decide)`. `day_contains_not_mem` starts `refine ⟨[⟨1⟩], ⟨8⟩, by decide, ?_⟩`.

### 20-02-ex2m hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/exercises/02-ex2m-days-of-the-week/DayMod7.lean`.

### 20-02-ex3 hint 1
`applyEntry` does nothing for an id it has seen, and otherwise records the id and moves the money if it can. Prove four things: the id is recorded afterwards; a seen id changes nothing; so applying twice is applying once; and the two balances keep their sum.

### 20-02-ex3 hint 2
Unfold `applyEntry` and `split` its `if`s (lesson 09-01). In the branch where the id was seen, the goal is the condition the context already holds. In the other branches the new `applied` list starts with the entry's id, and `simp` knows that a list starting with `x` contains `x`, because `TxId`'s `==` is lawful. For a seen id, a rewrite with `ite_eq_left` picks the `then` branch (lesson 11-01). Idempotence needs no unfolding: combine the two theorems before it. For the sum, `omega` needs `e.amount ≤ s.vault`, which `split` puts in the context.

### 20-02-ex3 hint 3
`applyEntry_marks`: `unfold applyEntry`, `split`, `· assumption`, `· split <;> simp`. `applyEntry_of_seen`: `unfold applyEntry`, then `rw [ite_eq_left h]`. `applyEntry_idem`: `exact applyEntry_of_seen (applyEntry s e) e (applyEntry_marks s e)`. `applyEntry_conserves`: unfold and split twice; in the branch that moves money, `simp only []` then `omega`.

### 20-02-ex3 hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/exercises/02-ex3-replay-is-idempotent/LedgerReplay.lean`.

### 20-02-st hint 1
`#synth` runs instance search on its own and prints the instance it found, or a message that it found none (lesson 02-05). Ask it about `ApiKey` and `FixedKey` and write down what it prints. The proof is about `FixedKey` only.

### 20-02-st hint 2
`ApiKey` derives two ways to compare, but `==` uses one instance. Compare its name with the one `FixedKey` gets, and ask whether the promise `LawfulBEq` exists for it. For the proof: the goal `k ∉ revoked` is an arrow into `False`. Assume the key is on the list; the `↔` lemma between `contains` and `∈` turns that into `revoked.contains k = true`, which clashes with `h` once `isRevoked` is unfolded.

### 20-02-st hint 3
The proof starts `intro hk`, `unfold isRevoked at h`, then `rw [List.contains_iff_mem.mpr hk] at h`; one more tactic closes the clash `true = false`.

### 20-02-st hint 4
The protected answers are in `solutions/chapters/20-programs-that-do-things/exercises/02-st-two-ways-to-compare/ANSWERS.toml`, and the full proof in `TwoWaysToCompare.lean` beside it.

### 20-02 check your explanation
**A good answer, for 20-02-ex2 (compatible versions):**

- *What I proved, and why the statement says what I meant:* "Releases 1.4.2 and 1.4.7 are different values, although the resolver's `==` says they are compatible; therefore this `==` can have no `LawfulBEq Version` instance (one that compared every field could); and a list can `contain` a release, by `==`, that is not one of its elements. The last statement is exactly the gap between `contains` and `∈` that `List.contains_iff_mem` closes for lawful types."
- *Which hypothesis or definition, if changed, breaks it:* "If the instance compared every field, `==` would agree with `=`: `compat_ne` would still hold, but `version_not_lawful` and `contains_not_mem` would become false, and their proofs would fail at `decide`, because 1.4.2 and 1.4.7 would no longer be `==`."
- *What this proof does not establish:* "That ignoring patch numbers is safe for real packages, anything about pre-releases or version ranges, or anything about the resolver that uses this `==`."

**A weak answer:** "I proved that `==` and `=` are different in Lean."

**Why it is weak:** for most types they agree: `deriving DecidableEq` gives an `==` with a proof that it does. The theorems are about one hand-written `==` that ignores a field. The answer names no statement, no definition that the result depends on, and nothing that is left out.

**For 20-02-ex2m (days of the week)**, a good answer names the three properties proved (reflexive, symmetric, and with the supplied `day_trans`, an equivalence relation) and the refutation of `LawfulBEq Day` by days 8 and 1; says that changing `% 7` to a full comparison of `n` makes `day_not_lawful` false; and says that nothing here is about calendars, time zones or which weekday day 0 was.

## 20-03 · Arrays, hash maps and the cost model

### 20-03-ex1 hint 1
Two facts about the histogram's size: counting a response, `bumpBucket hist i`, keeps the number of buckets, and `addBucket hist` has one bucket more. Both are facts the library already proves about `Array`, stated for every array. You find their names and use them.

### 20-03-ex1 hint 2
This is the search ladder of lesson 11-03. `exact?` fails while the goal says `bumpBucket`: the goal is folded behind a definition of this file, the first reason for a failed search. Open it with `unfold bumpBucket`, then search again. For the second fact, guess the name first: the conclusion reads "the size of a push".

### 20-03-ex1 hint 3
After `unfold bumpBucket`, the search prints a line with `Array.size_modify`, whose arguments are all implicit. The second fact is `Array.size_push`; its value argument is explicit, and the bucket `addBucket` adds is `0`.

### 20-03-ex1 hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/exercises/03-ex1-find-the-size-lemma/BucketSizes.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 20-03-ex2 hint 1
`bump_count`: after a bump for client `c`, the count stored for `c` is the old count plus one. `bump_other`: a bump for `c` does not touch the count of a different client `d`. `bump_other_witness`: clients 1 and 2 are different, so `bump_other` says something about a real pair.

### 20-03-ex2 hint 2
Both theorems are about a `getD` right after an `insert`. When the two keys are the same, the lemma the lesson used for `bump_count` applies, and `simp` uses it once `bump` is unfolded. When they differ, the library has a lemma for a lookup at any key after an `insert`; its right side is an `if` on `k == a`, and your hypothesis `h` is what decides it. The witness's goal, `⟨1⟩ ≠ ⟨2⟩`, is a closed statement about a type with `DecidableEq`.

### 20-03-ex2 hint 3
`bump_count` is `simp [bump]`. For `bump_other`, give `simp` the definition, the lemma `Std.HashMap.getD_insert`, and `h`. The witness is `decide`.

### 20-03-ex2 hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/exercises/03-ex2-count-per-client/RateCounter.lean`, and `EXPLAIN.md` beside it says why the answer is right.

### 20-03-st hint 1
Three answers and one proof. Question 1 is about the demo where `ClientId` derives `BEq` and `Hashable`; question 2 about your own copy of it with a different deriving clause; question 3 about the first line of your proof in `TwoBumps.lean`. Each answer is read in the editor, at the line the README names.

### 20-03-st hint 2
`#synth C T` asks Lean for an instance of class `C` for type `T` and prints the instance's name; put it on its own line inside the namespace, after the structure. The leftover goal of the demo reads "`getD` at `c`, after `insert` at `c`", and the lemma for that shape asks for `[EquivBEq α] [LawfulHashable α]`, both of which a `LawfulBEq` instance provides, whichever way it was obtained. For question 3, unfold `bump` with `simp only [bump]` and count on the left of the `=` only.

### 20-03-st hint 3
The lemma's name ends in `getD_insert_self`. With `DecidableEq` derived, `simp [bump]` uses it twice in `bump_twice` and finishes the arithmetic.

### 20-03-st hint 4
The protected answers are `solutions/chapters/20-programs-that-do-things/exercises/03-st-the-insert-simp-kept/ANSWERS.toml`, the solution of the GAP is `TwoBumps.lean` beside it, and `EXPLAIN.md` says why.

### 20-03 check your explanation
**A good answer, about `20-03-ex2` (count per client):**

- *What I proved, and why the statement says what I meant:* "For every map and every client `c`, a bump adds one to the count stored for `c`; and for every client `d` different from `c`, a bump for `c` leaves the count of `d` as it was. Together they say a bump changes exactly one count, by one. Both proofs rest on two library lemmas about a `getD` after an `insert`, `Std.HashMap.getD_insert_self` and `Std.HashMap.getD_insert`."
- *Which hypothesis or definition, if changed, breaks it:* "Dropping `h : c ≠ d` breaks `bump_other`: for `d = c` the count does change. Deriving `BEq, Hashable` instead of `DecidableEq, Hashable` breaks both proofs: the lemmas need `EquivBEq` and `LawfulHashable`, which only a lawful `==` provides here."
- *What this proof does not establish:* "Anything about the running program: how long a lookup takes, how well the hash spreads client ids over the buckets, or whether the update was made in place. The theorems are about the map's logical model."

**A weak answer:** "I proved the hash map counter is correct and efficient, using simp."

**Why it is weak:** "correct" names no statement, so the reader cannot tell which property was proved; "efficient" is not in any statement at all; and "using simp" hides the two lemmas and the instances they need, which is where the proof can break.

## 20-04 · IO and executables

### 20-04-ex1 hint 1
For every log, the server-error count of its summary is at most its request count. The worked theorem `requests_eq_length` above it is about the same `summarize`, for every log too.

### 20-04-ex1 hint 2
The statement is about every list, so induct on the list, as the worked theorem does. In each case, unfold the definitions the goal mentions (`summarize`, `Summary.zero`, `Summary.merge`, `Summary.ofEntry`). In the step, the new entry's error count is an `if`: `omega` cannot see inside an `if`, so split it first. The induction hypothesis is the fact about the rest of the log.

### 20-04-ex1 hint 3
`induction es`, then `case nil => simp only [summarize, Summary.zero, Nat.le_refl]`. For `case cons e es ih =>`: `simp only [summarize, Summary.merge, Summary.ofEntry]`, then `split`, and `omega` in each of the two cases.

### 20-04-ex1 hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/exercises/04-ex1-errors-never-exceed-requests/LogCounts.lean`.

### 20-04-ex2 hint 1
Summarizing the whole log `xs ++ ys` gives the same summary as summarizing `xs` and `ys` apart and merging the two. It is the statement lesson 20-04 proves for `logstat`, for a summary with one more field, `largest`, which `merge` combines with `max`.

### 20-04-ex2 hint 2
Copy the shape of `summarize_append` in `examples/LogStat.lean`: induction on `xs`; the empty case needs "merging with the zero summary changes nothing", and the step needs "merging is associative". Those two lemmas are about this file's `Summary`, so you state them yourself in `helpers`: `zero_merge (s : Summary) : Summary.zero.merge s = s` and `merge_assoc (a b c : Summary) : (a.merge b).merge c = a.merge (b.merge c)`. Each unfolds `Summary.merge` and needs one fact about `+` and one about `max`; ask `exact?` for the `max` facts with a goal such as `max 0 n = n` in front of it.

### 20-04-ex2 hint 3
`zero_merge`: `simp only [Summary.zero, Summary.merge, Nat.zero_add, Nat.zero_max]`. `merge_assoc`: `simp only [Summary.merge, Nat.add_assoc, Nat.max_assoc]`. Then `summarize_append` is the lesson's proof, word for word: `induction xs`, `case nil => simp only [List.nil_append, summarize, zero_merge]`, `case cons x xs ih =>` with `simp only [List.cons_append, summarize, ih]` and `rw [merge_assoc]`.

### 20-04-ex2 hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/exercises/04-ex2-merge-shard-summaries/ShardSummary.lean`.

### 20-04-st hint 1
Three readings: how far down `#print` can follow `IO.eprintln`, what `main_wiring` says about which text goes where, and what an axiom list shows about the printing.

### 20-04-st hint 2
Lesson 20-04 followed `IO.println` down to an opaque constant; `IO.eprintln` has the same shape, one letter apart. For question 2, `runWith out err` prints `out lines` with `IO.println` and `err lines` with `IO.eprintln`: match the arguments in `main_wiring` to those names. The GAP is an equation between two programs that unfolding definitions makes equal.

### 20-04-st hint 3
The proof is `rfl`. For question 1, `#print IO.eprint` after `#print IO.eprintln`, then `#print` the action `IO.eprint` runs first. For question 3, copy the list for `main_wiring` from `./prove axioms`; any order is accepted.

### 20-04-st hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/exercises/04-st-what-main-is-made-of/ShellReading.lean`, the answers are in `ANSWERS.toml` beside it, and the model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 20-04 check your explanation
**A good answer, for 20-04-ex2 (merge shard summaries):**

- *What I proved, and why the statement says what I meant:* "For every two lists of entries, summarizing their append equals merging their summaries. That is the promise a merge job relies on: whichever way the log was split between the two servers, the merged summary is the one a single pass over the whole log would give, `largest` included."
- *Which hypothesis or definition, if changed, breaks it:* "`Summary.merge`. If it kept the first shard's `largest`, merging with the zero summary would no longer change nothing, and the theorem fails for an empty first shard. A merge that added the two `largest` values would keep the theorem true while making `largest` mean every byte: the theorem pins the merge to `summarize`, not the meaning of the field."
- *What this proof does not establish:* "How the log is split and shipped, which lines parse, or what is printed: those are the shell, outside every statement here, and `IO` ends in opaque primitives no proof can unfold. `Nat` counters never overflow, a 64-bit counter can. The compiler and runtime are trusted."

**A weak answer:** "`logstat` is proved correct, because `summarize_append` holds for every input."

**Why it is weak:** "every input" is every input of the statement, two lists of entries, not every log file the program can read; the answer names no part of the program the theorem leaves out, and "correct" names no statement.

## 20-05 · Proving loops by equivalence

### 20-05-ex1 hint 1
`sumArr_fold` already says the loop is a fold of `+` from 0. `fold_add` says the same fold, started from any total `acc`, ends at `acc` plus the sum of the list. `sumArr_eq_sum` puts the two together.

### 20-05-ex1 hint 2
Induct on the list. In the step, `List.foldl_cons` turns the fold over `x :: xs` from `acc` into the fold over `xs` from `acc + x`, so the hypothesis must be about every starting total: write `generalizing acc` (lesson 08-04). Then `ih` rewrites the fold of the rest, `List.sum_cons` opens the sum, and the two sides add the same numbers in a different grouping. The empty case is a fold that returns `acc` and an empty sum; `simp` closes it. For the chain, rewrite with `sumArr_fold`, then with `fold_add`; a `0 +` is left.

### 20-05-ex1 hint 3
`fold_add` starts `induction xs generalizing acc with`; its `cons` case is `rw [List.foldl_cons, ih, List.sum_cons]`, then `omega`. `sumArr_eq_sum` is `rw [sumArr_fold, fold_add]`, then `omega`.

### 20-05-ex1 hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/exercises/05-ex1-bytes-are-a-sum/SumBytes.lean`.

### 20-05-ex2 hint 1
Three steps, as in lesson 20-05, but here you write the first two statements yourself: the loop equals a fold; the fold equals the specification, `clientErrorBytesIn`, in some form; and the loop equals `clientErrorBytesIn`, the supplied statement. Why can the supplied statement not be proved by induction on its own? Look at what the fold starts from after the first client error.

### 20-05-ex2 hint 2
The fold's step is the loop body read as a function of the total and the response: `fun t r => if 400 ≤ r.status ∧ r.status < 500 then t + r.bytes else t`. The loop body is an `if` around two `pure`s, so `simp [clientErrorBytes]` alone stops with `forIn` in the goal; give `simp` the fact that moves the `if` inside the `pure`, used from right to left. State the fold lemma for every starting total `acc`, not only 0: the fold from `acc` ends at `acc` plus `clientErrorBytesIn`. Follow `clientErrorBytesIn` with `fun_induction`, generalizing the accumulator: in the client-error case the rest is folded from `acc + r.bytes`.

### 20-05-ex2 hint 3
The first helper is `theorem clientErrorBytes_eq_foldl (rs : Array Response) : clientErrorBytes rs = rs.toList.foldl step 0`, with the step above written out, proved by `simp [clientErrorBytes, ← apply_ite]`. The fold lemma is `theorem foldl_clientErrorBytes (rs : List Response) (acc : Nat) : rs.foldl step acc = acc + clientErrorBytesIn rs`, starting `fun_induction clientErrorBytesIn rs generalizing acc with`; the client-error case is `simp only [List.foldl_cons, ite_eq_left h, ih]` then `omega`. The chain is `rw [clientErrorBytes_eq_foldl, foldl_clientErrorBytes]` then `omega`.

### 20-05-ex2 hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/exercises/05-ex2-count-client-errors/CountClientErrors.lean`.

### 20-05-ex2m hint 1
Three steps: the loop equals a fold over `List.range n`; twice that fold is `n * (n + 1)`; and so twice `triangle n` is `n * (n + 1)`.

### 20-05-ex2m hint 2
The loop body ends in `pure (ForInStep.yield …)`, so `simp` turns the loop into the fold once it may unfold `triangle`. For the fold, induct on `n`, not on a list. In the step, rewrite `List.range (k + 1)` as `List.range k ++ [k]`, fold over the join as a fold over the first part followed by a fold over the second, and open the one-element fold with the equations for `::` and `[]`. The fold of the first part starts from 0, so the hypothesis fits it with no generalizing. The arithmetic left has products; `grind` handles them with the hypothesis in the context.

### 20-05-ex2m hint 3
`triangle_eq_foldl` is `simp [triangle]`. The step of `two_mul_foldl` is `rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil]`, then `grind`. The chain is `rw [triangle_eq_foldl, two_mul_foldl]`.

### 20-05-ex2m hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/exercises/05-ex2m-triangular-numbers/Triangle.lean`.

### 20-05-st hint 1
Run `./prove goals` on the teammate's file, or step through it in the editor, one tactic line at a time. Read the state right after the `induction` line: what are the cases named, and what is each hypothesis of the `cons` case called? Then compare the goal in the `cons` case before and after `rw [ih]`.

### 20-05-st hint 2
`induction cs` makes one case per constructor of `List`, so the `cons` case knows nothing about the test `c < 400`. After `simp only`, the test appears in the goal as an `if`, and `rw [ih]` does not remove it. `omega` reads each `if` as an unknown number. For the proof, either take the test apart yourself, or use the induction that follows `okIn`'s own branches (lesson 20-05, step 2).

### 20-05-st hint 3
Two routes. Keep the teammate's lines and replace `omega` by `split <;> omega`. Or start `fun_induction okIn cs generalizing acc with`; its three cases have the shape of `foldl_errors` in `examples/CountErrors.lean`.

### 20-05-st hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/exercises/05-st-the-fixed-accumulator/OkCount.lean`. The answers are graded against the protected `ANSWERS.toml` beside it.

### 20-05 check your explanation
**A good answer, for 20-05-ex2 (bytes on client errors):**

- *What I proved, and why the statement says what I meant:* "`clientErrorBytes rs = clientErrorBytesIn rs.toList` for every array of responses: the loop adds up the bytes of exactly the responses with a status from 400 to 499, as the recursive specification does. I stated two lemmas on the way: the loop is a fold (with `apply_ite`, because the body is an `if`), and the fold from any total `acc` is `acc` plus the specification (by `fun_induction` with `acc` generalized). Then the two chain."
- *Which hypothesis or definition, if changed, breaks it:* "If the loop's test and the specification's test differed, say `r.status ≤ 500` in one, the fold lemma would fail in the case where they disagree. If I had stated the fold lemma from 0 only, its proof would fail in the client-error case, where the rest is folded from `0 + r.bytes`."
- *What this proof does not establish:* "That `clientErrorBytesIn` is the right definition for the dashboard; anything about responses outside the array; overflow, since `Nat` has none; and that the compiled loop runs as `forIn` does in the logic, which is trusted."

**A weak answer:** "I proved the loop is correct."

**Why it is weak:** "correct" names no statement. The theorem says the loop agrees with `clientErrorBytesIn`, and only as far as `clientErrorBytesIn` says what you meant; a wrong specification gives a proof of a wrong claim.

**For 20-05-ex2m (triangular numbers)**, a good answer states `2 * triangle n = n * (n + 1)` for every `n`, names the three steps and why the fold lemma needed no generalizing (the new number joins at the end of `List.range`), says that changing the step to `s + i` would make the formula false and the proof fail at `grind`, and says that nothing here is about the time the loop takes.

## 20-mx · Mixed

### 20-mx hint 1
"The slowest" means two things: no sample is above the report, and some sample reaches it. The first holds for every batch. The second needs a sample to exist, which is what `h` says; an empty batch reports 0.

### 20-mx hint 2
Turn the loop into a fold first: the body ends in `pure (ForInStep.yield (max best x))`, so `simp` does it once it may unfold `maxLatency`. Then state facts about `List.foldl max` in the `helpers` region, each for every starting value `acc`, and prove them by induction on the list with `acc` generalized: the fold never ends below its start; every element is at most the fold; and the fold ends at its start or at an element. `List.mem_cons` splits membership in `y :: ys`, and `omega` knows `max`. For the attained half with start 0: if the fold ends at 0, any sample reaches it, and `h` gives one.

### 20-mx hint 3
The first helper is `theorem maxLatency_eq_foldl (samples : Array Nat) : maxLatency samples = samples.toList.foldl max 0 := by simp [maxLatency]`. For a sample, `List.exists_mem_of_ne_nil` turns `h` into an element. The witness needs `simp`.

### 20-mx hint 4
The full solution, with its helpers, is `solutions/chapters/20-programs-that-do-things/exercises/mx-slowest-response/MaxLatency.lean`.

## 20-review · Review

### 20-review hint 1
The theorem says that every job in the queue is still in the queue after `dedupe`. The pull request says it builds with no `sorry` and no axioms; that is true. The question is whether the theorem can be used: the course check under the region tries it on a queue with two jobs that share id 7, and fails. Read that message before you read the proof.

### 20-review hint 2
Lean looks for an instance of `LawfulBEq Job`: a promise that `==` on `Job` agrees with `=`. The theorem takes that promise as an argument in square brackets, so it builds, but nobody can supply it: `==` compares ids only, and `demos/JobById.lean` proves `¬ LawfulBEq Job` (lesson 20-02). A theorem whose hypothesis can never hold is vacuous (12-02). Then look at `dedupe [⟨7, 0⟩, ⟨7, 3⟩]`: the job `⟨7, 0⟩` is gone, so "every job is still there" is false for this `dedupe`. What does stay true for every job in the queue, if you compare by id?

### 20-review hint 3
The fixed statement: `theorem dedupe_complete (js : List Job) (j : Job) (h : j ∈ js) : ∃ k ∈ dedupe js, k.id = j.id`. Prove it by `induction js generalizing j`: in the branch where `j` is dropped, you use the hypothesis at the later job with the same id. The key lemma is `List.contains_iff_exists_mem_beq`, which turns `ks.contains j = true` into "some `k'` in `ks` with `(j == k') = true`" and needs no `LawfulBEq`.

### 20-review hint 4
The fixed theorem is `solutions/chapters/20-programs-that-do-things/review/DedupeJobs.lean`, and a model review comment is `solutions/chapters/20-programs-that-do-things/review/REVIEW-ANSWER.md`. Write your own comment before you open the second one.

## 20-ai1 · AI item

### 20-ai1 hint 1
The assistant's theorem is proved and true. Two questions: which function is it about, and what does it say about that function? Then: which function computes the number the program prints?

### 20-ai1 hint 2
`report` calls `servedBytesFast`, the loop; `servedBytes_correct` is about `servedBytesSpec`, the function over a list, and it says only that the count adds up across a split of the log. Nothing connects the two, so the theorem says nothing about the printed number. The missing theorem is the bridge `servedBytesFast_eq`: the loop equals the specification. Lesson 20-05 proves such a bridge in two steps: the loop is a fold, and the fold meets the specification by induction on the list.

### 20-ai1 hint 3
The first line of `g1` is `simp [servedBytesFast, ← apply_ite]`: reading `apply_ite` backwards puts the `if` inside one `pure (ForInStep.yield …)`, so the loop lemma applies (`demos/LoopShapeFixed.lean`). What is left is a fold of the array starting at 0. In the `helpers` region, state the fold for every starting total `acc`: `es.foldl (fun n e => if 200 ≤ e.status ∧ e.status < 300 then n + e.bytes else n) acc = acc + servedBytesSpec es`, and prove it by `induction es generalizing acc`. `Array.foldl_toList`, used from right to left, turns the array fold into the list fold.

### 20-ai1 hint 4
The full solution is `solutions/chapters/20-programs-that-do-things/ai/1-io-in-proof/LogStatBytes.lean`, and the verdict with its evidence, including what "IO-verified" still leaves out, is `ANSWER.md` in the same folder.

## 20-gate · Gate 20 and its twin

### 20-gate hint 1
Six proofs about the supplied core. `collect_fold`: the `for` loop in `collect` computes the same fields as a left fold of `Fields.record` from `Fields.start`. `collect_append_single`: reading one more entry at the end is the same as recording it last (or skipping it, for a `retries=0` line). `parse_render`: a valid config with at least one retry, written out by `render` and read back by `parse`, comes back unchanged. `parse_ok_valid`: whatever `parse` accepts is valid. `parse_render_bad_port`: a rendered config whose port is 0 or at least 65536 is refused with "port out of range". `collect_port`: the port `collect` records is the one `lastPort` names, the last port line's. Start with `collect_fold`: the other proofs are shorter once the loop is a fold.

### 20-gate hint 2
- `collect_fold`: the loop body is an `if` whose two branches each end in `pure (ForInStep.yield …)`, so `simp [collect]` alone stops with the `forIn` still in the goal. Bring the body into the shape the loop lemma wants first, as 20-05 does for `countErrors`. What is left is a fold whose step is `Fields.record` written out.
- `collect_append_single`: both sides are folds once you rewrite with `collect_fold`, and the library has a lemma for a fold over `xs ++ ys` (find it with the 11-03 ladder).
- `parse_render`: `render c` is a list of three entries, so the fold over it computes, except for the `if` of `Fields.record` at the `retries` entry, which asks whether `c.retries = 0`. The hypothesis `h0` answers it: hand `simp` the fact `c.retries ≠ 0`. Then `check` meets a port `c.port` and the test `c.port = 0 ∨ 65536 ≤ c.port`. Take each `if` apart with `split`, and use the three parts of `c.Valid` with `omega` in the branches that cannot happen.
- `parse_ok_valid`: you know nothing about `es`, and you need nothing: unfold `parse` and `check` in `h` and follow the branches of `check` with `split at h`. In an error branch, `h` says `Except.error … = Except.ok c`, which `cases h` refutes. In the last branch, `cases h` replaces `c` by the config `check` built.
- `parse_render_bad_port`: as in `parse_render`, but nothing tells you whether `c.retries = 0`, so take both cases; in each, the hypothesis sends `check` into its second branch.
- `collect_port`: an induction on `es` from `Fields.start` gets stuck, because after the first entry the fold starts from other fields (20-05). State a helper in the `helpers` region for a fold from any fields `f`: what is its port when `es` has a port line, and what when it has none? `Option.or` says both at once. In its step case, `Fields.record` is an `if`: take it apart too.

### 20-gate hint 3
First lines: `collect_fold` is `simp [collect, ← apply_ite]`, then `rfl`, because `Fields.record` unfolds to the step that `simp` leaves. `collect_append_single` starts `rw [collect_fold, collect_fold, List.foldl_append]`. `parse_render` starts `obtain ⟨h1, h2, h3⟩ := h` and `have h4 : c.retries ≠ 0 := by omega`, then `simp [parse, render, collect_fold, Fields.record, Fields.set, check, h4]`. `parse_ok_valid` starts `unfold parse check at h`, then `split at h`. In its last branch, after `cases h`, `unfold Config.Valid` leaves the projections of a structure that `omega` cannot see into; `simp only [Config.Valid]` reduces them first. `parse_render_bad_port` starts `by_cases h4 : c.retries = 0`; each case is the `simp` of `parse_render` with `h4`, then `intro h1 h2` and `omega`. The helper for `collect_port` is `(es.foldl Fields.record f).port = (lastPort es).or f.port`, by `induction es generalizing f`; in the step case rewrite with `List.foldl_cons`, `ih` and `lastPort`, then take `lastPort es` apart with `cases`, and in its `none` case take the entry apart (`obtain ⟨k, v⟩ := e`, `unfold Fields.record`, then `cases k <;> split <;> simp_all [Fields.set]`). `collect_port` is then `rw [collect_fold, <helper>]` and a `cases` on `lastPort es`.

### 20-gate hint 4
The reference solution is `solutions/chapters/20-programs-that-do-things/gate/ConfigCheck.lean`. Before you open it, run `./prove check --gate 20` and read which theorem and which check the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

### 20-gate paper rubric
**A complete answer contains these six parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. Where the result comes from: `parse es` is `check (collect es)` by definition, so the proof needs only what `check` does with some fields `f`; the loop in `collect` and the order of the entries play no part, because every branch of `check` is decided by `f.port` and `f.retries` alone. [20-04]
2. The branches of `check`, in order: no port gives the error "missing port"; a port `p` with `p = 0` or `65536 ≤ p` gives "port out of range"; otherwise more than 10 retries gives "too many retries"; otherwise `ok` of the config with port `p`, retries `f.retries` and timeout `f.timeoutMs`. [02-06]
3. The three error branches: in each, `parse es` is `Except.error` of a message, and `Except.error m = Except.ok c` cannot hold, because two different constructors of `Except` never build the same value ("no confusion"); so the hypothesis rules each branch out. [02-02]
4. The `ok` branch: `Except.ok` is injective ("no confusion" again), so `c` is the config `check` built: `c.port = p` and `c.retries = f.retries`. [02-02]
5. The three parts of `c.Valid` and the tests that give them: the branch is reached only when `¬(p = 0 ∨ 65536 ≤ p)`, which gives `0 < p` and `p < 65536`; and only when `¬(10 < f.retries)`, which gives `f.retries ≤ 10`. [09-03]
6. Section 2: `parse_ok_valid` is soundness only. It does not say that every valid file is accepted (no theorem of the gate says that for every file; `parse_render` says it for the files `render` writes from a config with at least one retry), and it does not say which port line won (`collect_port` does: the last one). Section 3: reading the file, splitting it into lines, splitting each line at `=`, turning the key into a `Key` and the text into a `Nat`: none of these is in `ConfigCheck.lean`, so they are tested, not proved. [20-04]

**A weak answer:** "parse calls check, check only returns ok when the config is valid, so the config is valid. The error cases are impossible. The shell is not proved."

**Why it is weak:** "check only returns ok when the config is valid" is the theorem itself, restated; the answer never names the tests of `check`, so it cannot say which test gives which part of `Valid`. "The error cases are impossible" gives no reason (an `error` is never an `ok`), the `ok` case never says that `c` is the config `check` built, and "the shell is not proved" names no step of it.

### 20-gate-twin hint 1
Six proofs about the supplied core of the log-line validator. `collect_fold`: the `for` loop in `collect` computes the same draft as a left fold of `Draft.record` from `Draft.start`. `collect_append_single`: one more token at the end is recorded last (or skipped, for `latency_ms=0`). `parse_render`: a valid log line, rendered and parsed, comes back unchanged. `parse_ok_valid`: whatever `parse` accepts is valid. `parse_render_bad_status`: a rendered line whose status is below 100 or at least 600 is refused with "status out of range". `collect_status`: the status `collect` records is the one `lastStatus` names. Start with `collect_fold`.

### 20-gate-twin hint 2
- `collect_fold`: the loop body is an `if` whose two branches each end in `pure (ForInStep.yield …)`; `simp [collect]` alone leaves the `forIn`. Bring the body into the loop lemma's shape first (20-05).
- `collect_append_single`: rewrite both sides with `collect_fold`, then use the library's lemma for a fold over `xs ++ ys`.
- `parse_render`: the fold over the three tokens of `render l` computes, except for the `if` of `Draft.record` at the latency token, which asks whether `l.latencyMs = 0`. Take both cases: when it is 0 the token is skipped, and the draft keeps the latency of `Draft.start`. Then take each `if` of `check` apart with `split`, and use the parts of `l.Valid` with `omega` in the branches that cannot happen.
- `parse_ok_valid`: unfold `parse` and `check` in `h` and follow the branches with `split at h`; `cases h` refutes each error branch and, in the last one, replaces `l` by the line `check` built.
- `parse_render_bad_status`: as in `parse_render`, with both cases for `l.latencyMs = 0`; in each, the hypothesis sends `check` into its second branch.
- `collect_status`: an induction from `Draft.start` gets stuck after the first token (20-05). State a helper for a fold from any draft `d` in the `helpers` region; in its step case, `Draft.record` is an `if` to take apart.

### 20-gate-twin hint 3
First lines: `collect_fold` is `simp [collect, ← apply_ite]`, then `rfl`. `collect_append_single` starts `rw [collect_fold, collect_fold, List.foldl_append]`. `parse_render` starts `obtain ⟨h1, h2, h3⟩ := h` and `by_cases h4 : l.latencyMs = 0`; each case starts `simp [parse, render, collect_fold, Draft.record, Draft.set, check, h4]`, and in the first, after the `split` on the status test, `cases l` and `simp_all [Draft.start]` finish. `parse_ok_valid` starts `unfold parse check at h`, then `split at h`; in its last branch, after `cases h`, use `simp only [LogLine.Valid]` before `omega`. `parse_render_bad_status` starts with the same `by_cases`, and each case ends with `intro h1 h2` and `omega`. The helper for `collect_status` is `(ts.foldl Draft.record d).status = (lastStatus ts).or d.status`, by `induction ts generalizing d`.

### 20-gate-twin hint 4
The reference solution is `solutions/chapters/20-programs-that-do-things/gate/twin/LogLineCheck.lean`. Before you open it, run `./prove check --gate 20 --twin` and read which theorem and which check the report names.

### 20-gate-twin paper rubric
**A complete answer contains these six parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. Where the result comes from: `parse ts` is `check (collect ts)` by definition, so the proof needs only what `check` does with some draft `d`; the loop plays no part, because every branch of `check` is decided by `d.status` and `d.latencyMs` alone. [20-04]
2. The branches of `check`, in order: no status gives "missing status"; a status `s` with `s < 100` or `600 ≤ s` gives "status out of range"; otherwise a latency above 60000 gives "latency out of range"; otherwise `ok` of the line with status `s`, bytes `d.bytes` and latency `d.latencyMs`. [02-06]
3. The three error branches: in each, `parse ts` is `Except.error` of a message, and an `error` is never an `ok` ("no confusion"), so the hypothesis rules each branch out. [02-02]
4. The `ok` branch: `Except.ok` is injective, so `l` is the line `check` built: `l.status = s` and `l.latencyMs = d.latencyMs`. [02-02]
5. The three parts of `l.Valid` and the tests that give them: `¬(s < 100 ∨ 600 ≤ s)` gives `100 ≤ s` and `s < 600`; `¬(60000 < d.latencyMs)` gives `d.latencyMs ≤ 60000`. [09-03]
6. Section 2: soundness only; it does not say every valid line is accepted (`parse_render` says it for rendered lines) or which status token won (`collect_status` does: the last one). Section 3: reading the log, splitting a line into tokens, splitting each token at `=`, turning the name into a `Field` and the text into a `Nat`: none is in `LogLineCheck.lean`. [20-04]

**A weak answer:** "parse calls check, which checks the status and latency, so the line is valid. Errors can't be ok."

**Why it is weak:** it restates the theorem, names no branch or test, never says that `l` is the line `check` built, and does not say which test gives which of the three parts of `Valid`.
