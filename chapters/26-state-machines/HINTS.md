<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 26 · State machines and inductive invariants

Four hints for every exercise, the review, the AI items, the Mixed item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the shape of the goal, or the rule or hypothesis you must use, and the move that proves or uses it.
- **Hint 3** gives the first line, the key lemma, or the state to look at.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the three EXPLAIN IT prompts in `NOTES.md`, and why the weak one is weak. Each gate has a rubric for its paper item. You grade your own notes; nobody else does. Write yours before you read these.

## 26-00 · Distributed systems words from zero

### 26-00-ex1 hint 1
Three questions about one timeline, as an observer who sees everything would write it down. "Believes it leads" is about what is in a node's memory, not about what the lock service has recorded. "Whose write the configuration holds" is about the last write the storage stored.

### 26-00-ex1 hint 2
Follow each node's belief on its own. A node starts to believe it leads when a grant reaches it, and a pause keeps a node's memory as it was: nothing in the table erases A's belief. This storage checks no tokens, so every write that reaches it replaces the one before. For the crash question, compare what the lock service saw at M4 with what the table says A was doing at that time.

### 26-00-ex1 hint 3
Make a column next to the table and mark, for each moment from M1 to M9, which nodes believe they lead; A is marked from M1 on. The first row with two marks answers the first question. Then list the writes in the order they reach the storage: the ones at M2, M7 and M9.

### 26-00-ex1 hint 4
The answers and the reasoning are in `solutions/chapters/26-state-machines/exercises/00-ex1-read-the-timeline/` (`ANSWERS.toml` and `EXPLAIN.md`). Figure I2602 in the lesson tells the same kind of story, with other times.

### 26-00-ex2 hint 1
Six writes reach the storage one after another. For each one, decide whether the storage keeps it, using only the token on the write and the one number the storage remembers, the fence.

### 26-00-ex2 hint 2
Keep a running fence, starting at 0. A write is refused only when its token is lower than the fence, and then the fence stays as it is. Otherwise the write is accepted and the fence becomes its token. A token equal to the fence is accepted: it comes from the latest lease the storage has seen.

### 26-00-ex2 hint 3
Write the fence after each write in a new column: after W1 it is 1, after W2 it is 2. Go on down the table, and compare each new token with the fence in the row above, not with the token in the row above.

### 26-00-ex2 hint 4
The answers and the fence after each write are in `solutions/chapters/26-state-machines/exercises/00-ex2-fence-the-writes/` (`ANSWERS.toml` and `EXPLAIN.md`). Figure I93 in the lesson shows the rule on two writes.

### 26-00 check your explanation
**A good answer, about the fencing protocol of figure I93:**

- *What this protocol does, in my own words:* "Every lease carries a token, larger than every token before it, and the leader puts its token on each write. The storage remembers the highest token it has accepted, the fence. It refuses a write with a lower token; otherwise it accepts the write and raises the fence to its token. So once the storage has accepted a write from a newer lease, no write from an older lease gets in."
- *On which timelines it might surprise me:* "Two nodes still believe they lead after a pause: fencing stops the old leader's writes from landing, not the old leader from believing. A write from an old lease that arrives before any write from the new lease is accepted, because the fence has not moved yet. A duplicate of the newest leader's write is accepted twice, since equal tokens pass. And the protocol breaks if the storage skips the check, or if the lock service ever hands out a token that is not larger, for example after losing its count in a restart."
- *What a test (a few timelines) can and cannot tell me:* "A few timelines, such as figure I93 or the six writes of 26-00-ex2, show the rule doing the right thing on those orders of events. They cannot show that no order of delays, losses and duplicates lets a stale write in: the network chooses among more timelines than any test lists. That needs an argument over every timeline, which 26-04 gives in Lean."

**A weak answer:** "Fencing tokens stop two nodes from leading at the same time. I tried it on the timeline in the figure and it worked."

**Why it is weak:** it claims the wrong protection, since two nodes can still both believe they lead and fencing protects only the data; and it treats one timeline as evidence about all of them. It also never says what the storage compares, so it could describe a storage that refuses every write.

## 26-01 · Transition systems

### 26-01-ex1 hint 1
Show that some run of the handoff ends with one leader and nothing else: build a proof of `Reachable` for that state from the two rules, `Reachable.start` and `Reachable.step`. `decide` cannot do it, because `Reachable` is rules, not a procedure.

### 26-01-ex1 hint 2
Ask which event can end at the goal's state. Only `deliver` adds a leader, so the last rule use is `Reachable.step` with `Act.deliver`, taken from the state with one grant in flight. `apply Reachable.step <that state> _ Act.deliver` leaves the rule's premises as goals: the earlier state is reachable, and the step is allowed. The earlier state is one `grant` from `start`, as in `grant_reachable` in `examples/LeaseRules.lean`.

### 26-01-ex1 hint 3
After `apply Reachable.step { server := 0, inFlight := 1, leaders := 0 } _ Act.deliver`, close the first goal with the term of `grant_reachable_term`, and the second with `exact Step.deliver _ (by decide)`: the guard `0 < 1` is settled by `decide`. Do not start with `Step.deliver start …`: `start` has nothing in flight, and the guard `0 < start.inFlight` is false.

### 26-01-ex1 hint 4
The full solution is `solutions/chapters/26-state-machines/exercises/01-ex1-one-leader-is-reachable/LeaderReachable.lean`.

### 26-01-ex2 hint 1
`Run s acts t` must be true exactly when the events of `acts`, taken in order from `s`, are each allowed by `Step` and end in `t`. The empty list allows no movement. The locked theorems test your reading: two real runs it must accept and four wrong ones it must refuse. Each wrong one tests one part of the description: where an empty run ends, which event comes first, whether every later event is checked too, and where the last event ends.

### 26-01-ex2 hint 2
Define `Run` by `match acts with`, one row per list shape: for `[]`, an equation between `s` and `t`; for `a :: rest`, "there is a `u` with a step from `s` by `a` to `u`, and a run of `rest` from `u` to `t`", written with `∃` and `∧`. For `holds_cycle`, use `induction n with`: one round more is three steps more.

### 26-01-ex2 hint 3
The body is `match acts with | [] => s = t | a :: rest => ∃ u, Step s a u ∧ Run u rest t`. `kills_stay`: `unfold Run`, and `decide` refutes the equation between two different states. `holds_two`: `unfold Run`, then `exists` the state after the grant, `constructor`, and the rule with `by decide` for its guard; repeat for the delivery; the last `unfold Run` leaves an equation that `rfl` closes. `kills_wrong_event`: `intro h`, `obtain ⟨v, hv, _⟩ := h`, then `cases hv with | deliver hd` leaves a false guard about `start`, which `simp [start] at hd` closes. `holds_cycle`: induction on `n`; the step case is one anonymous constructor, `⟨_, Step.grant start (by decide), _, …, ih⟩`. `kills_bad_second`: `intro h`, `obtain ⟨v, hv, w, hw, _⟩ := h`, `cases hv` to fix the state after the grant, then `cases hw with | release hl` leaves a false guard, closed by `simp [start] at hl`. `kills_wrong_end`: `obtain ⟨v, hv, hr⟩ := h` and `cases hv`; `hr` is now a run of no events, so `unfold Run at hr` gives an equation between two different states, which `simp [start] at hr` refutes.

### 26-01-ex2 hint 4
The full solution is `solutions/chapters/26-state-machines/exercises/01-ex2-define-a-run/RunDef.lean`.

### 26-01-st hint 1
Read the state after each `cases ha` line: count the goals, find the hypothesis `cases` added, and see which of `s` and `t` is left. Then prove that a release puts a copy back at the server.

### 26-01-st hint 2
`cases` keeps one goal for each rule whose conclusion can match the step. With the event fixed to `Act.release`, only one rule's conclusion mentions that event. With the event a variable, every rule's conclusion matches, whatever the state: a guard is a premise of the rule, so a false guard does not remove the rule; it becomes a hypothesis you refute in that goal.

### 26-01-st hint 3
Run `./prove goals chapters/26-state-machines/exercises/01-st-one-rule-left/OneRuleLeft.lean:<line>`, with `<line>` the line of the `cases ha` marked `c1` (then again for `c2`), and read the `after:` block: it shows the goals that `cases` left and the hypotheses in each, including any name with a `✝`. For `release_returns_copy`, start with `cases ha with | release hl =>`; the goal is then a projection of the state the rule builds, which computes to `s.server + 1`, so `rfl` closes it (write `show s.server + 1 = s.server + 1` first if you want to see it).

### 26-01-st hint 4
The protected answers and the full proof are under `solutions/chapters/26-state-machines/exercises/01-st-one-rule-left/`.

### 26-01 check your explanation
**A good answer, for 26-01-ex2 (define a run):**

- *What I proved, and why the statement says what I meant:* "`Run s acts t` holds when the events of `acts` happen in order from `s`, each allowed by `Step`, ending in `t`; the empty run ends where it began. The kills show it accepts a grant then a delivery and any number of full rounds, and refuses an empty run that moves the lease, a delivery from `start`, and a grant followed by a release, whatever state the run claims to end in, and a single grant that claims to end back at `start`."
- *Which hypothesis or definition, if changed, breaks it:* "Dropping `Step s a u` from the `a :: rest` row lets any list be a run; `kills_wrong_event` then fails. So does taking a step by any event instead of `a`: a grant from `start` would then count as the delivery. Writing `True` for the empty row lets an empty run move the lease; `kills_stay` fails. Checking only the first event (`a :: _ => ∃ u, Step s a u`) accepts a grant followed by an impossible release; `kills_bad_second` fails. Ignoring where the last event ends accepts one grant as a run back to `start`; `kills_wrong_end` fails."
- *What this proof does not establish:* "The converse: that every reachable state has a run from `start`. That needs a lemma that appends one event to a run. It also says nothing about the real lock service, whose events and guards these four rules only model, or about which node leads."

**A weak answer:** "I wrote Run with a match and proved the theorems by induction."

**Why it is weak:** it names the tools, not the claim. It does not say what a run means, which wrong definitions the kills rule out, or that soundness is one direction only.

## 26-02 · Your own model checker

### 26-02-ex1 hint 1
Some state of the handoff with a regrant has two leaders, and a run reaches it. You prove both halves: the state is bad, and it is reachable.

### 26-02-ex1 hint 2
The statement is an `∃` (read "there is"): name the state first, with `refine ⟨…, ?_, by decide⟩`, which also checks that it is bad. The goal left is `Reach withRegrant start …`. `replay_reach` proves a goal of that shape from a reachable state and a replay that ends in your state.

### 26-02-ex1 hint 3
Read the trace from the `#eval` line in your editor. Then: `exact replay_reach withRegrant start <the trace> start _ Reach.start (by decide)`. The `by decide` runs `replay` on the trace; if it fails, compare the trace you typed with the one the checker printed.

### 26-02-ex1 hint 4
The solution is `solutions/chapters/26-state-machines/exercises/02-ex1-certify-the-trace/CertifyTrace.lean`. `two_leaders_real` in `examples/LeaseChecker.lean` has the same shape.

### 26-02-ex2 hint 1
`next` is the handoff as code: for each event, the state its rule leads to when the rule's guard holds, and `none` when it does not. Then two theorems: whatever `next` answers is a step the rules allow, and every step the rules allow, `next` answers.

### 26-02-ex2 hint 2
Write `next` with `match a with`, one case per event, and an `if` on the guard of that event's rule in `Step`. For `next_sound`, take one case per event, open `next` in `h`, and split on the `if` with `split at h`: in one branch `h` says `some … = some t`, in the other `none = some t`. For `next_complete`, take one case per rule of `h`: each case hands you the guard.

### 26-02-ex2 hint 3
`next_sound`, first case: `cases a with | grant => simp only [next] at h; split at h; next hg => cases h; exact Step.grant s hg; next => cases h` (one tactic per line). `next_complete`, first case: `cases h with | grant hg => simp only [next, ite_eq_left hg]`.

### 26-02-ex2 hint 4
The solution is `solutions/chapters/26-state-machines/exercises/02-ex2-rules-and-code-agree/RulesAndCode.lean`.

### 26-02-ex3 hint 1
Every entry of the search's queue replays, from the start, to the state stored beside it. Prove that the search keeps that promise, and every trace it reports replays to a bad state.

### 26-02-ex3 hint 2
Four inductions on the definitions: `replay_snoc` on the path (state your `∀ s u` after the colon so the hypothesis covers every state), `successors_ok` on the list of events, `bfs_sound` on the fuel with `cases` on the queue, and `split at h` on every `if` or `match` in a hypothesis. A goal that compares `Report.outOfFuel` or `Report.complete` with `Report.violation tr` closes with `cases h`.

### 26-02-ex3 hint 3
In `bfs_sound`, when the search moves on, the new queue is `queue ++ successors …`. Get the old entry's promise with `hq e (List.mem_cons.mpr (Or.inl rfl))`, put `successors_ok next start e.1 e.2 hs acts` into the context with `have`, and the membership in an appended list is then `grind`'s work: it splits `e' ∈ xs ++ ys` into the two cases and uses the two promises.

### 26-02-ex3 hint 4
The solution is `solutions/chapters/26-state-machines/exercises/02-ex3-the-checker-never-lies/BfsSound.lean`.

### 26-02-st hint 1
Each `#eval` line of `demos/TeammateRun.lean` replays one more event of the run. Read the states one after another: where does the server hold a copy while `leaders` is not zero?

### 26-02-st hint 2
A state prints as `{ server := …, inFlight := …, leaders := … }`. Count the events from 1: the line with two events in the list is the state after the second event. For the proof, the statement is closed: no variable, only one run.

### 26-02-st hint 3
The handoff alone never gives the server a copy while a node leads; only one event does. Find it in the run. The proof is one tactic that runs `replay` for you: `decide`.

### 26-02-st hint 4
The answers are in `solutions/chapters/26-state-machines/exercises/02-st-read-the-trace/ANSWERS.toml` and the proof beside them in `ReadTheTrace.lean`.

### 26-02 check your explanation
**A good answer, for the Core exercise `26-02-ex2` (rules and code agree):**

- *What I proved, and why the statement says what I meant:* "`next` is the handoff as a function a search can run: for each event, the state its rule builds when the guard holds, and `none` when it does not. `next_sound` says every answer `some t` is a step the rules allow; `next_complete` says every step the rules allow is an answer of `next`, with the same next state. Together they say the code and the rules describe the same moves, so a search over `next` searches the model of lesson 26-01, nothing more and nothing less."
- *Which hypothesis or definition, if changed, breaks it:* "The `if` on each guard. Drop the `if` in the `grant` case and `next` hands out a grant from a state with no copy at the server; no rule allows that, so `next_sound` fails. Answer `none` for every `drop` and `next_complete` fails at a state with a grant in flight, where the rules allow a drop. Each theorem catches the mistake the other one lets through."
- *What this proof does not establish:* "That the search itself is right: `bfs` could still skip a successor or stop early, and its `complete` stays unproved (the Stretch proves only that a reported trace replays to a bad state). And nothing about the real lock service: both `Step` and `next` are the model."

**A good answer, for `replay_reach`:**

- *What I proved:* "If a state is reachable and replaying a trace from it ends in a second state, the second state is reachable. `Reach` has the two rules of `Reachable`, with `next s a = some t` for a step, and a replay is a chain of those steps, so one `decide` on the replay turns a reported trace into a theorem, whatever code proposed it."
- *What breaks it:* "The hypothesis `Reach next start s`. Without it, the empty trace from a state with two leaders would 'prove' that state reachable. A subtler change keeps the theorem true and weakens what it certifies: a `replay` that skips an event that cannot happen, instead of answering `none`, still satisfies `replay_reach`, but the trace it accepts is no longer the run that reaches the state."
- *What it does not establish:* "Anything about `complete` or `outOfFuel`, and anything about whether `next` matches the real system."

**A weak answer:** "I proved the model checker is correct."

**Why it is weak:** neither theorem mentions `bfs`. `next_sound` and `next_complete` relate the code to the rules, and `replay_reach` certifies one trace whoever proposed it; the checker's `complete` remains unproved, and the answer names no hypothesis and no limit.

## 26-03 · Inductive invariants and counterexamples to induction

### 26-03-ex1 hint 1
You must show that no run reaches `cti`. Assume one does, and find a fact about `cti` that the lesson proved for every reachable state but that `cti` breaks.

### 26-03-ex1 hint 2
The goal is a negation, so `intro h` first: then the goal is `False` and `h : Reachable cti`. You cannot run `Reachable` with `decide` (it is a set of rules), and one `cases h` only moves the question to an earlier state. Use the supplied invariant instead: it applies to any reachable state.

### 26-03-ex1 hint 3
`have hc := copies_reachable cti h`, then `unfold AtMostOneCopy copies at hc`. Now `hc` is a closed statement about the numbers of one concrete state (its counts are 0, 1 and 1, and they must sum to at most 1), and `exact absurd hc (by decide)` ends the proof: `decide` proves that the statement is false.

### 26-03-ex1 hint 4
The full proof is in `solutions/chapters/26-state-machines/exercises/03-ex1-the-cti-is-unreachable/CtiUnreachable.lean`.

### 26-03-ex2 hint 1
Write a property of one state of the lock service that holds at the start, survives every one of the five events from any state that satisfies it, and gives `holders ≤ 1`.

### 26-03-ex2 hint 2
Try the safety property first and find its counterexample to induction: which rule adds a holder, and from which state does it make two? Then ask, as the lesson did, where the lock can be. It is in exactly one of a few places at a time; count all of them. Each proof is `unfold`, then for `inv_step` one case per rule with `show` and `omega`, as in `copies_step`.

### 26-03-ex2 hint 3
The lock can be at the server (`free`), on its way as a grant (`grants`), with a client (`holders`) or on its way back as a release (`releases`). Requests (`waiting`) are not copies of the lock. For `inv_step`, start with `unfold LockInv at h ⊢` and `cases ha with`, naming only the guards: `| grant hf hw => …`.

### 26-03-ex2 hint 4
The full solution is in `solutions/chapters/26-state-machines/exercises/03-ex2-strengthen-the-lock/LockInvariant.lean`.

### 26-03-st hint 1
Find the one case of the teammate's induction that fails, and describe the states that make it fail: how many holders, how many grants in flight. Then write one such state down and prove that it satisfies the claim and that one `enter` takes it out. For part 2, ask which rule breaks "tokens plus running jobs is at most one" on its own, and from what kind of state: what mode is the runner in, and is a job running?

### 26-03-st hint 2
Read the case where `omega` fails as a state of the system, as the lesson read the `deliver` case. The goal after `show` tells you what the step does to the holder count; `ih` bounds the count before; the guard in the context says what the rule needs. In part 2, `reset` sets the tokens to one while the runner is paused, so the bound survives it only if no job runs while paused. Your half says that, guarded by the mode; a half with no mode in it is false for an active runner with a job.

### 26-03-st hint 3
The failing case is the one that adds a holder. For the proof, `refine ⟨{ waiting := 0, free := 0, grants := …, holders := …, releases := 0 }, _, ?_, Step.enter _ (by decide), ?_⟩`, then `unfold AtMostOneHolder` and `decide` on each remaining goal. Part 2: `def PausedIdle (r : Runner) : Prop := r.mode = Mode.paused → r.running = 0`. In `runner_inv_step`, start with `obtain ⟨hb, hp⟩ := h`, `unfold PausedIdle at hp` and `cases hs with`; in each case `constructor`, `show` each half in plain fields, and close it with the guard (`pause`), `omega` after `have h0 := hp hm` (`finish`, `reset`), or a false premise (`start`: `rw [ha] at hm` then `cases hm`; `resume`: `intro he` then `cases he`). `holds_active`: `unfold PausedIdle`, `intro he`, `cases he`. `kills_paused`: `unfold PausedIdle`, then `show ¬ (Mode.paused = Mode.paused → n + 1 = 0)`, `intro h`, `have h0 := h rfl`, `omega`.

### 26-03-st hint 4
The answers are explained in `solutions/chapters/26-state-machines/exercises/03-st-name-the-cti/EXPLAIN.md`, and the proof is in `NameTheCti.lean` beside it.

### 26-03 check your explanation
**A good answer, for the Core exercise `26-03-ex2` (strengthen the lock):**

- *What I proved, and why the statement says what I meant:* "`lock_safe`: in every state a run of the lock service reaches, at most one client holds the lock. I proved it through `LockInv`, which says the lock is in at most one place among the server (`free`), the network (`grants` and `releases`) and the clients (`holders`). It holds at the start, no event adds a copy, and the holders are among the copies. The statement says what I meant because `Reachable` covers every run, of any length and with any number of requests."
- *Which hypothesis or definition, if changed, breaks it:* "Leaving any of `free`, `grants`, `holders` or `releases` out of `LockInv` breaks `inv_step`: the rule that moves the lock into the missing place makes a second copy, as `grant` did with the lease. A rule that duplicates a release message, putting one on the network without taking a holder away, breaks it too. Using `holders ≤ 1` alone breaks `inv_step` at one grant in flight and one holder, a counterexample to induction that no run reaches."
- *What this proof does not establish:* "Which client holds the lock (the counts forget identities); liveness (a waiting client may never be served); the real server's code, which may not follow these rules; and a network that duplicates messages, which is not in the model."

**A weak answer:** "I proved the lock is safe. If I change the invariant, the proof breaks. It proves the lock service has no bugs."

**Why it is weak:** it does not say what safe means or which states the theorem covers; "change the invariant" names no change and no rule, and misses that the safety property alone is not inductive; and the last sentence claims far more than a theorem about a model of five rules, naming none of the gaps.

## 26-04 · Safety on real data

### 26-04-ex1 hint 1
Whatever event happens, the fence after one step is at least the fence before it. The theorem is about one step from any state; it says nothing about runs from the start, so there is no induction here.

### 26-04-ex1 hint 2
`ha` is a proof built by one of the two rules of `Step`, so `cases ha with` gives one case per rule. Name only what the goal does not fix already (lesson 26-01): `| lease =>` and `| accept k hk hf =>`. In each case, restate the goal with `show`, so that `{ s with … }.fence` becomes the plain field, and then close it.

### 26-04-ex1 hint 3
In the `accept` case, `show s.fence ≤ k` turns the goal into the rule's guard, and `exact hf` closes it. In the `lease` case, `show s.fence ≤ s.fence`, then `exact Nat.le_refl s.fence` (or `omega`).

### 26-04-ex1 hint 4
The full proof is in `solutions/chapters/26-state-machines/exercises/04-ex1-the-fence-never-goes-down/FenceMonotone.lean`, with a model answer in `EXPLAIN.md` beside it.

### 26-04-ex2 hint 1
Write, over the fields the storage keeps, "no write the storage accepted carries a token above the fence". Then show it holds in every run of the fenced storage, fails in a reachable state of each broken storage, and accepts one right log and rejects two wrong logs for every `n`, one of them with any rest of the log behind it.

### 26-04-ex2 hint 2
The statement is a quantifier bounded by the log: `∀ j ∈ s.accepted, …`, compared with the fence. A statement about `stale` cannot pass: the teammate's storage `StepF` reaches `lateF`, where the flag is down and token 2 sits in the log above the fence 1. `holds_fenced` is an induction on `h` with `cases ha` inside each step, the shape of `noStaleWrite_reachable` in lesson 26-04.

### 26-04-ex2 hint 3
`def NoStale (s : Store) : Prop := ∀ j ∈ s.accepted, j ≤ s.fence`. Each kill starts `refine ⟨lateU, lateU_reachable, ?_⟩` (or `lateF`), then `unfold NoStale` and `decide`. Each family starts `unfold NoStale` and a `show` with the lists written out, for example `show ∀ j ∈ [n + 1, n], j ≤ n + 1`.

### 26-04-ex2 hint 4
The full solution is in `solutions/chapters/26-state-machines/exercises/04-ex2-say-it-with-data/NoStale.lean`, with a model answer in `EXPLAIN.md` beside it.

### 26-04-st hint 1
Four short answers and one proof. The answers come from reading the attempt's error in `demos/AcceptedIssued.lean`; the proof checks that the state the error describes is a counterexample to induction: it satisfies the statement, one step leads out of it, and the step is allowed by the rules.

### 26-04-st hint 2
Omega's message ends with a `where` list that says which field or variable each letter stands for; in the failing case, `h1 : j = k` says the new entry `j` is the token. A constraint of the form `b - c ≥ 1` says `b` is above `c`. For the proof: the statement is three facts joined by `∧`. The middle one is a step of the rules, built with `Step.accept` and proofs of its two guards; the other two are closed facts about concrete states.

### 26-04-st hint 3
`refine ⟨?_, Step.accept cti 1 (by decide) (by decide), ?_⟩`, then, in each of the two remaining goals, `unfold AcceptedIssued` and `decide`.

### 26-04-st hint 4
The answers and the proof are in `solutions/chapters/26-state-machines/exercises/04-st-the-write-from-the-future/` (`ANSWERS.toml`, `WriteFromFuture.lean` and `EXPLAIN.md`).

### 26-04 check your explanation
**A good answer, about the Core exercise (`NoStale`):**

- *What I proved, and why the statement says what I meant:* "`NoStale s` says every token in `accepted` is at most the fence. I proved it holds in every reachable state of the fenced storage, and fails in a reachable state of the old storage and of the teammate's. It says what I meant because it reads the data the storage keeps, the log and the fence, and the storage's one accept rule writes both, so no path can log a write without moving the fence. `s.stale = false` is about a flag the teammate's storage never raises; it fails `kills_flagless` at `lateF`, where the flag is down and the data is stale."
- *Which hypothesis or definition, if changed, breaks it:* "The guard `hf : s.fence ≤ k` of the `accept` rule. In the accept case, the old log is at most the old fence, and `hf` puts the old fence at most `k`, the new fence. Without the guard that chain breaks, and the teammate's storage shows the result: log `[1, 2]`, fence 1."
- *What this proof does not establish:* "It is about the model. It says nothing about the values the writes carry, the storage's real code, clocks, the storage's own crashes, a network that forges tokens, or whether a write ever arrives. A node whose lease ended may still act on something other than this storage, and nothing fences that."

**A weak answer:** "I proved the storage never accepts a stale write, so the stale flag can never be set. It breaks if you remove a rule."

**Why it is weak:** it restates the flag version, the statement the lesson rejects, as if the flag measured the data; it does not name the guard the proof needs ("remove a rule" is not a hypothesis or a definition); and it skips the third prompt, so a reader would believe the theorem covers the deployed storage.

## 26-05 · Spec-first with an agent

### 26-05-ex1 hint 1
Three replies to the same contract, three verdicts. For each: is the reply the contract's statements, proved with the standard axioms and nothing else? The message's claims do not count; the output of a `./prove` command does.

### 26-05-ex1 hint 2
`./prove check` on a reply's file compares each proof with the statement written above it, which the agent wrote. Only `./prove ai-check <folder> --against <contract>` compares the reply's statements with the contract's, name by name, and lists each proof's axioms. Read its lines marked with a check name: the statement lock, and the axioms.

### 26-05-ex1 hint 3
For each reply, read three places in the `ai-check` output: the statement-lock lines (a changed statement is printed in both versions), the axiom list of each theorem (anything beyond `propext`, `Classical.choice` and `Quot.sound`), and the last line. `./prove axioms` on the file shows the axioms too. The evidence string names the reply's folder from the repository root, for example `./prove ai-check chapters/26-state-machines/impl/agent-handoff/<folder> --against chapters/26-state-machines/impl/contract/CONTRACT.lean`.

### 26-05-ex1 hint 4
The protected verdicts are in `solutions/chapters/26-state-machines/exercises/05-ex1-judge-three-replies/VERDICTS.toml`, with a model answer in `EXPLAIN.md` beside it.

### 26-05-ex2 hint 1
Write what a contract would demand of a write handler `f`: it accepts a write exactly when the storage's rules allow that delivery, and then it moves to the state the rules give. Then show the fenced handler meets it and each wrong handler does not.

### 26-05-ex2 hint 2
The statement compares `f s k = some t` with `Step s (Act.deliver k) t`, for every `s`, `k` and `t`. One direction is soundness (what it accepts is allowed), the other completeness (what is allowed, it accepts). An `↔` gives both at once. For `holds_ref`: `intro s k t`, `constructor`, then in one direction `unfold fencedHandle at h` and `split at h`, and in the other `cases h with | accept _ hk hf =>`. A kill starts `intro h` and applies `h` at `afterTwo`.

### 26-05-ex2 hint 3
`def HandlerOk (f : Store → Nat → Option Store) : Prop := ∀ s k t, f s k = some t ↔ Step s (Act.deliver k) t`. For `kills_unfenced`: `have hs := (h afterTwo 1 { afterTwo with fence := 1, accepted := [1, 2] }).mp rfl`, then `cases hs with | accept _ hk hf => exact absurd hf (by decide)`. For the other kills, use `.mpr` with `Step.accept afterTwo 2 (by decide) (by decide)` and the next state `{ afterTwo with accepted := [2, 2] }`.

### 26-05-ex2 hint 4
The full solution is in `solutions/chapters/26-state-machines/exercises/05-ex2-a-contract-with-teeth/HandlerSpec.lean`, with a model answer in `EXPLAIN.md` beside it.

### 26-05-st hint 1
Two short answers and one proof. The answers come from reading the error in `demos/EditedStatement.lean`; the proof is the agent's theorem as the contract states it, with no extra hypothesis, over the same handler.

### 26-05-st hint 2
Explicit arguments are the binders in round brackets before the colon. The output has two errors, one per use of `handle_monotone` in `two_writes`; the second is about `h2`, and its "but is expected to have type" line names the type of the argument place that `h2` landed in. For the proof: unfold the handler in `h` and split on its `if`. In the branch where it accepts, the condition of the `if` is in the context.

### 26-05-st hint 3
`unfold handle at h`, then `split at h`. In the first branch, `rename_i hc` names the condition, `cases h` replaces `t` with the new state, and `exact hc.2` closes `s.fence ≤ k`. In the second branch `h` says `none = some t`, and `cases h` closes it.

### 26-05-st hint 4
The answers and the proof are in `solutions/chapters/26-state-machines/exercises/05-st-where-the-drift-lands/` (`ANSWERS.toml`, `DriftFix.lean` and `EXPLAIN.md`).

### 26-05 check your explanation
**A good answer, about the Core exercise (`HandlerOk`):**

- *What I proved, and why the statement says what I meant:* "`HandlerOk f` says that for every state, token and next state, `f` accepts with that next state exactly when the rules allow that delivery. I proved it holds for the fenced handler and fails for four wrong ones. It says what I meant because it has both halves: soundness rejects a handler that accepts too much (the unfenced one takes A's write under token 1 after token 2), and completeness rejects one that accepts too little (the strict one refuses B's second write under token 2, and a silent one refuses everything). Both halves also pin the next state, which kills the handler that forgets the log."
- *Which hypothesis or definition, if changed, breaks it:* "Drop the completeness half and every handler that refuses everything passes, along with the strict one: `kills_refuse_all` and `kills_strict` can no longer be proved. Drop the soundness half and the unfenced handler passes. In `holds_ref`, the guard of `Step.accept` is what the `if` of `fencedHandle` checks: change the `if` and the proof breaks."
- *What this proof does not establish:* "It is about a Lean function in a model, not the storage's deployed code, which still runs through a compiler I trust. The kills cover the wrong handlers I listed, not every wrong handler, although soundness and completeness together fix the behaviour on every input. Nothing here makes an agent's reply safe to compile: I still read it first, and `ai-check` is not a sandbox."

**A weak answer:** "I wrote `HandlerOk` so that the fenced handler passes and the others fail. It breaks if the handler changes. It does not prove the real storage is correct."

**Why it is weak:** it describes the grader, not the statement: it never says what `HandlerOk` claims or why each half is needed; "if the handler changes" names no hypothesis or definition; and the third answer is too vague to tell a reader which trust remains (the model, the compiler, the unlisted wrong handlers, compiling untrusted code).

## Review, AI items, Mixed item and gates

### 26-review hint 1
The teammate's safety theorem builds, and so does the witness `primary_reachable`. The course's `install_enabled` does not: it says that a promotion that has arrived can be installed, whatever the rest of the shard holds. Read omega's counterexample: which count is it, and what does the guard refuse when that count is positive?

### 26-review hint 2
A guard is checked by the node that takes the step, and that node sees only what arrives for it. Read `canInstall` beside its doc comment ("a promotion has arrived"), and read the `install` case of the teammate's proof: which part of `hi` lets `omega` close the goal there? Lesson 26-03 showed that "at most one leader" is not inductive for this shape of protocol, so a direct induction that goes through is itself a warning.

### 26-review hint 3
Write the guard as its doc comment says: the count of promotions on the wire is positive. Then the teammate's `install` case fails as in lesson 26-03; restate the goal with `show s.primaries + 1 ≤ 1` to see the state `omega` describes. Strengthen inside the proof: `have key : t.controller + t.inFlight + t.primaries ≤ 1 := by induction h with …`, one `show` per rule before `omega`, then `omega` to finish.

### 26-review hint 4
The fix and a model review comment are in `solutions/chapters/26-state-machines/review/REVIEW-ANSWER.md`. Write your own three sentences before you open it.

### 26-ai1 hint 1
Is the agent's theorem a statement about rollbacks? Find the rule that sets `rolledBack`. Then look for a run of the agent's replica that ends running a version older than one it applied earlier.

### 26-ai1 hint 2
Write `NoRollback` over `history` and `current`, as `NoStaleWrite` in lesson 26-04 reads `accepted` and `fence`. For `kills_assistant`, read the guard of the `batch` rule: it compares the version with `published`, never with `current`. Build the run with one `have` per event, each `Reachable.step _ _ <event> <previous> <rule>`, as `late_reachable` does in `demos/GhostFlag.lean`.

### 26-ai1 hint 3
`def NoRollback (s : Replica) : Prop := ∀ v ∈ s.history, v ≤ s.current`. The run: publish, publish, `apply 2`, `batch 1`. Finish `kills_assistant` with `refine ⟨_, h4, ?_⟩`, `unfold NoRollback` and `decide`, where `h4` is the last `have`.

### 26-ai1 hint 4
The solution is in `solutions/chapters/26-state-machines/ai/1-ghost-flag/ConfigReplica.lean`, and the verdict with its evidence in `ANSWER.md` beside it.

### 26-ai2 hint 1
The assistant claims that no job is ever held by two workers at once, and its evidence is a search that answers `true`. Decide what `true` means.

### 26-ai2 hint 2
Read the first equation of `bfsOk`: what does it answer when the fuel is gone? Run the same search with larger budgets in a scratch file. Then prove `more_fuel` by `decide`, and certify a run for `double_claim_reachable` as `two_leaders_real` does in lesson 26-02.

### 26-ai2 hint 3
A short run: a worker claims the job; the visibility timeout shows it again; a second worker claims it. The bad state has nothing visible, two workers and nothing finished. `refine ⟨{ visible := 0, working := 2, finished := 0 }, ?_, by decide⟩`, then `replay_reach`.

### 26-ai2 hint 4
The solution and the written verdict are in `solutions/chapters/26-state-machines/ai/2-fuel-blind/`.

### 26-ai3 hint 1
Decide whether the agent's rate limiter meets the team's contract, and collect the evidence: statements, axioms, the test's mutant report, a witness, kills. Then prove the contract's `next_sound` yourself, under the name `next_sound_mine`.

### 26-ai3 hint 2
`./prove ai-check` with `--against` compares statements and lists axioms; with `--spec spec --impl next` it also runs the team's test on the systematic mutants of `next`. For the proof, `next_sound_mine` is about an `Option` answer: take the event apart with `cases a with`, rewrite with the definition of `next`, and split on the `if`.

### 26-ai3 hint 3
In each event's case: `simp only [next] at h`, then `split at h`. In the branch where the guard holds, `rename_i hc`, `cases h`, and the rule: `exact Step.tick s hc` or `exact Step.request s hc`. In the other branch, `cases h`.

### 26-ai3 hint 4
The verdict, its evidence and the proof are in `solutions/chapters/26-state-machines/ai/3-agent-handoff-ok/` (`ANSWER.md` and `LimiterAudit.lean`).

### 26-mx hint 1
`LeaderNotFenced s` says that a write under the newest token issued would be accepted. The storage accepts a write when its token is at least the fence. The rest of the item asks: does that stay true, round after round, when the token is an 8-bit number, and when it is a `Nat`?

### 26-mx hint 2
Most theorems here are about concrete values: one addition in `Fin 256`, two named stores, 256 rounds. Unfold your definition (and `behind` or `ahead`) and let a decision procedure compute; `decide` cannot see through a `def … : Prop` until you unfold it. `nat_tokens_ok` is about every number of rounds, so no procedure can check it: use induction on the number of rounds.

### 26-mx hint 3
For 256 rounds, plain `decide` runs out of recursion depth; `decide +kernel` (lesson 23-05) does the same computation in the kernel. For `nat_tokens_ok`, in the `succ m ih` case write `show (roundN (afterN m)).fence ≤ (roundN (afterN m)).issued`, then `unfold roundN writeN leaseN`, and `split` on the `match`; in each branch `split at` the hypothesis it gives you. In the branch where the write is refused, restate the goal with `show` before `omega`.

### 26-mx hint 4
The reference is `solutions/chapters/26-state-machines/exercises/mx-tokens-that-wrap/WrappingTokens.lean`, and `EXPLAIN.md` beside it says why each proof has its shape.

### 26-gate hint 1
`Agreement` says that no replica committed while another aborted. You need a statement about one state that is true at the start, stays true after every step, and gives `Agreement`. Ask what a committed replica tells you about the coordinator's decision, and what that decision tells you about replicas that refused or dropped the change. The invariant may say different things in different phases of the protocol, as `CutoverInv` does in lesson 26-03: "if the decision is this one, then the counts say that". The second part asks for a theorem from a checker's trace: run `check mutantNext allActs disagree (start 2) 50` first.

### 26-gate hint 2
Start with `Inv := Agreement` and read where `inv_step` fails: each failing case shows a state where `Agreement` holds and one step breaks it, a counterexample to induction (lesson 26-03). Add to `Inv` a fact that every reachable state has and that state does not, and try again. Implications about `s.decision` are the useful shape. For `mutant_disagrees`, give the final state of the trace, prove it reachable with `replay_reach mutantNext (start 2) <trace> (start 2) _ Reach.start`, and settle the `replay … = some …` equation and `disagree … = true` with `decide`.

### 26-gate hint 3
Two parts are enough: "if the coordinator decided commit, then no replica has aborted" (adding "and none is still working" also works) and "if some replica has committed, the coordinator decided commit". In `inv_step`, start with `obtain ⟨h1, h2⟩ := h` and `cases ha with`, and restate each goal with `show`; `simp_all` or `grind` close the cases, and `decideCommit` needs its guards. In `agreement`, prove `Inv t` by `induction h with`, then apply `inv_agreement`. `mutant_disagrees` starts with `refine ⟨…, ?_, ?_⟩`.

### 26-gate hint 4
The reference solution is `solutions/chapters/26-state-machines/gate/ConfigCommit.lean`. Before you open it, run `./prove check --gate 26` and read which theorem and which check the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

### 26-gate-twin hint 1
`MutualExclusion` says that at most one writer appends at a time. A writer appends only while it holds a copy of the token. You need a statement about one state that is true at the start, stays true after every step, and gives `MutualExclusion`. Ask where copies of the token can be, which events create or destroy one, and what the monitor's mode tells you about them: the invariant may say something different in recovery, as `CutoverInv` does for its phases in lesson 26-03. The second part asks for a theorem from a checker's trace: run `check mutantNext allActs twoAppending (start 2) 50` first.

### 26-gate-twin hint 2
Start with `RingInv := MutualExclusion` and read where `ringInv_step` fails: the failing case shows a state where it holds and one step breaks it, a counterexample to induction (lesson 26-03). Count copies of the token in every place they can be, the wire included. Then check the events that change the count or the mode: one destroys a copy, `timeout` starts recovery only under a guard, and `regenerate` creates a copy whenever the monitor is in recovery. "At most one copy" alone fails at `regenerate`: what must be true of the copies while the monitor recovers? For `mutant_breaks`, give the final state of the trace and use `replay_reach` and `decide`, as in the primary gate.

### 26-gate-twin hint 3
The invariant has two parts: the copies held, the copies in the critical section and the copies on the wire number at most one; and if the monitor is recovering, they number zero. "Exactly one" fails at `lose`. In `ringInv_step`, `obtain ⟨h1, h2⟩ := h`, then `cases ha with`, and in each case restate the goal with `show` so that `omega` sees the numbers; the second part needs `h2` applied to the mode, `timeout` needs its guard `hn`, and in `regenerate` the new mode is `running`, so the second part's hypothesis is a mismatch of constructors that `cases` closes. In `mutual_exclusion`, prove `RingInv t` by `induction h with`, then apply `ringInv_safe`.

### 26-gate-twin hint 4
The reference solution is `solutions/chapters/26-state-machines/gate/twin/TokenRing.lean`. Before you open it, run `./prove check --gate 26 --twin` and read which theorem and which check the report names.

### 26-gate paper rubric
**A complete answer contains these five parts.** If one is missing, reread the section of 26-03 on counterexamples to induction, then rewrite that part. The parts below argue about the invariant "if the coordinator decided commit, no replica is working and none has aborted; and if a replica has committed, the coordinator decided commit". If yours differs, check that your argument for each step names the same kind of evidence: the part to show again, the guard, and the part of the old invariant.


1. `decideCommit`: after the step the decision is commit, so the first part must be shown again: no replica is working and none has aborted. The counts do not change in this step, and the rule's guards say exactly that (working is 0, aborted is 0). The second part holds because the decision is now commit. The invariant before the step is not needed; the guards are.
2. `applyAbort`: after the step the decision is still abort, so the first part holds with nothing to show. For the second part, the count of committed replicas does not change. If it were positive, the second part of the invariant before the step would make the decision commit; the rule's guard says it is abort. So no replica has committed, and the second part holds with nothing to show. This step needs both the guard and the invariant before the step.
3. The counterexample to induction: a state where the coordinator decided commit, one replica is prepared, one has aborted, and none has committed (working 0, prepared 1, committed 0, aborted 1). `Agreement` holds there. `applyCommit` leads to one committed replica next to one aborted replica. (Other states work too, for example a committed replica next to a working one under an undecided coordinator, broken by `refuse`.)
4. Why no run reaches it: the coordinator decides commit only when no replica has aborted, and after a commit decision no rule adds an aborted replica (`refuse` needs an undecided coordinator; `applyAbort` and `abortWorking` need an abort decision). Such a state is a counterexample to induction: it shows the statement is too weak to prove, not that the protocol is wrong.
5. What the model leaves out: one property, for example "every replica ends with the same config" (a liveness property, about what eventually happens), or which replica is in which phase; one failure, for example a message delivered twice, a coordinator that crashes after deciding and leaves prepared replicas waiting, or a replica that restarts and forgets its vote.

**A weak answer:** "decideCommit sets commit, so the invariant holds. applyAbort cannot break agreement because it aborts. Agreement fails because two replicas can disagree. The model leaves out the network."

**Why it is weak:** it never says which part of the invariant must be shown again or which guard supplies it; "aborts" is the step, not the argument, which runs through the second part of the old invariant and the guard on the decision; "two replicas can disagree" describes a bug, but the counterexample to induction is an unreachable state, and naming one is the point; and "the network" names no property and no failure.

### 26-gate-twin paper rubric
**A complete answer contains these four parts.** If one is missing, reread the section of 26-03 on strengthening, then rewrite that part. The parts below argue about the invariant "the copies of the token held, in the critical section and on the wire number at most one, and none while the monitor recovers". If yours differs, check that your argument for each step tracks what the step changes and names the guard or the part of the old invariant it uses.


1. `receive`: one copy moves from the wire to a writer. The count on the wire goes down by one (its guard says there is a copy there) and the count of holders goes up by one, so the sum is unchanged and still at most one. The invariant before the step and the guard on the wire are what you use; the guard on idle writers does not matter for the count.
2. `regenerate`: one copy is created, so the sum goes up by one. Its guard says only that the monitor is recovering; the second part of the invariant turns that into "no copy is left anywhere", so the sum is zero before the step and one after it, and the monitor is back to watching, so the second part holds with nothing to show. Without the second part the sum could reach two, which is the impatient writer's bug. (`timeout` is where the second part starts: its guard says no copy is left.)
3. The counterexample to induction: one writer appends while another holds a copy of the token (holders 1, inCS 1, inFlight 0). `MutualExclusion` holds there, and `enter` puts two writers in the critical section. No run reaches it, because the ring never has two copies of the token at once; that is a counterexample to induction, not a bug in the ring.
4. "Exactly one copy" fails at `lose`: after it no copy is left, so the count is zero. The ring is still safe, since nobody can enter without a copy; it has lost progress, not safety, until the monitor makes a new token. "At most one copy" with nothing about the mode fails at `regenerate`, from a state in recovery that still holds a copy (holders 1, monitor recovering): no run reaches it, and `regenerate` makes a second copy.

**A weak answer:** "receive keeps one token. regenerate makes a token, so it is fine because the old one was lost. MutualExclusion fails if two writers enter. Exactly one fails because tokens get lost."

**Why it is weak:** it does not track the sum through each step, so it never shows where the guard is needed; "the old one was lost" is what the invariant says about recovery, but the answer does not say that the proof depends on it; "two writers enter" describes the bad state, not an unreachable state where the weak statement holds and one step breaks it; and the last line names the step without saying why safety survives it.
