<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 26 · State machines and inductive invariants

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the proof states, the model checker's runs and the exercises. Each section gives the idea from first principles, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## 26-00 · Distributed systems words from zero

**The idea.** A distributed system is a set of nodes, running programs on separate machines, that share nothing but messages. The network may delay, reorder, duplicate or lose any message. A node may crash, stopping for good, or pause, stopping for a while and then continuing as if no time had passed. The only way one node can judge another is a timeout, and a timeout cannot tell a crash from a pause from a lost message: all three are silence.

A lock service must still be able to replace a leader that stops answering, or one real crash would stall the system forever. So it hands out leases, permissions to lead that expire, and gives the job to another node when a lease runs out. If the old leader was only paused, it wakes still believing it leads. Two nodes then believe they lead, and no lease can prevent it: the holder cannot know reliably that its time is up, because clocks drift and a pause can fall between checking the clock and acting.

Fencing moves the protection to the place where the damage happens. Each lease carries a token larger than every token before it; each write carries its lease's token; the storage remembers the highest token it has accepted, the fence, and refuses a write with a lower one. The data is protected, the leadership is not: two nodes may still believe they lead, but the older one's late writes no longer land after the newer one's.

**A worked example.** A storage starts with fence 0. B holds the lease with token 4 and writes; the fence becomes 4. B's lease ends while a retry of that write is still in the network, and A gets token 5. A writes; the fence becomes 5. Now B's retry, token 4, arrives: 4 is lower than 5, so it is refused. Without fencing, the retry would have replaced A's newer configuration with B's older one, though B never wrote twice on purpose. Duplicates are as dangerous as pauses.

**Mistakes people make.**

- "No reply before the timeout means the node crashed." It may be paused, or its reply may be lost; it may still act.
- "When a lease expires, the holder stops." Nobody tells the holder, and a paused holder could not listen.
- "A lease alone prevents stale writes." Only a storage that checks a token can refuse a write from an older lease.
- "Fencing stops two leaders." It stops the older leader's writes, not its belief.
- "A storage that refuses every write is safe, so safety is enough." It is safe and useless; liveness, something good eventually happening, is the other half, and this chapter proves only safety.

**For programmers.** A timeout is a guess about the other side, never a fact. Fencing is close to a conditional write on a version number, as in optimistic concurrency control, with one difference: the storage asks for "at least the fence", not "equal to it".

**Where to read more.** Cary Gray and David Cheriton, "Leases: an efficient fault-tolerant mechanism for distributed file cache consistency" (SOSP 1989). Martin Kleppmann, *Designing Data-Intensive Applications*, chapter 8, on process pauses, unreliable clocks and fencing tokens. Michael Fischer, Nancy Lynch and Michael Paterson, "Impossibility of distributed consensus with one faulty process" (JACM 1985), on why silence cannot be read. The sibling course [Every Possible Future: Hands-On Mastery of TLA+](https://indicogni.com/learn/tla-plus/) checks both safety and liveness of protocols of this kind.

## 26-01 · Transition systems

**The idea.** A system that changes over time is a **transition system**: a type of **states**, a type of **events**, and a relation `Step s a t`, read "in state `s`, event `a` can happen and leads to `t`". Each constructor of `Step` is a **rule**, and its hypothesis is the rule's **guard**, the condition under which the event can happen. The lease handoff keeps three counts, the copies of the lease at the server, in flight and at leaders, and four events: `grant`, `deliver`, `release`, `drop`. Counting copies, not naming nodes, is the abstraction: it can say whether two nodes lead, not which.

**Reachable.** A **trace** is a list of events, a **run** is a trace that can happen from `start`, and a state is **reachable** when some run ends in it. `Reachable` says so with two rules, as `Ev` did in lesson 08-06: `start` is reachable, and a step from a reachable state reaches a reachable state. A proof of `Reachable t` is a **derivation**, `Reachable.start` and then one `Reachable.step` per event, each step carrying a `Step` proof whose guard `decide` settles on concrete numbers. Most values of `Lease` are not reachable, such as the state with one grant in flight and one leader.

**Taking a step apart.** `cases ha` on `ha : Step s a t` keeps one goal per rule whose conclusion can match. With the event fixed, one rule remains; with the event a variable, every rule remains, whatever the state: a guard is a premise, and a false premise does not remove a rule. `cases` replaces `t` by a structure literal, so the goal shows a projection such as `{ server := s.server, … }.leaders`; `rfl` computes it, `omega` does not, so restate it with `show` first. In `cases ha with | deliver hd`, name only the guard: every rule's conclusion starts `Step s` with the same `s`, so Lean makes the state a parameter of `Step` (`#print Step` says "number of parameters: 1"), and an alternative names every other argument of its rule, in order. A token inside `Act.deliver k` is such an argument, so `| accept _ hk hf` names it `_` (lesson 26-05).

**For programmers.** `Step` specifies an event handler, a reducer from state and event to state. For each event it allows at most one next state, but it is a `Prop`, so Lean cannot run it: a state may have several next states, one per event that can fire (a grant in flight can be delivered or dropped), or none (once the grant is lost, no guard holds; a real service would grant again after a timeout). **For mathematicians.** `Reachable` is the least set that contains `start` and is closed under `Step`, and rule induction is its induction principle.

**Worked example** (`examples/LeaseRules.lean`). `run_reachable` proves, by rule induction on an inductive `Run`, that a run from a reachable state ends in a reachable state. The `cons` case receives `ih : Reachable u → Reachable t`, because `induction` carried the hypothesis `hs` along; `Reachable.step s u a hs h1` feeds it.

**The real mistakes.**

- Asking `decide` for reachability. There is no procedure to run (`generated/out/26-state-machines/demos/ReachableNoDecide.txt`):

```text
error: failed to synthesize
```

- Naming the state in a `cases` alternative. `| deliver s hd` is refused: the message, pinned in `demos/CasesIndexNames.lean`, says the alternative got more names than it takes.
- Starting a derivation from the wrong end: `Step.deliver start …` asks for a grant in flight at `start`, and the guard `0 < start.inFlight` is false.

**More from the lesson.** `run_reachable` is one direction. The converse, `reachable_run` in the same file, says every reachable state has a run from `start`. Its induction is on `Reachable`, which adds events at the end, while `Run.cons` adds them at the front, so it needs the lemma `run_snoc`, which appends one step to a run. Together the two theorems say that `Reachable` and "some run from `start` ends here" describe the same states.

**Read more.** "Inductive Types", section "Inductive Families", in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Inductive-Types/); Leslie Lamport, *Specifying Systems* (2002), chapter 2, on describing a system by its initial state and next-state relation.

## 26-02 · Your own model checker

**The idea.** A model checker answers "can a run reach a bad state?" by looking. It needs moves it can run, so the rules of `Step` become a function `next : S → A → Option S` that answers `none` when an event's guard fails. The search is breadth first: a queue of states still to look at, each with the trace that reached it, and a list of states already seen. Each unit of fuel is one look at one queued state, not one event. It stops in one of three ways, and its answer type, `Report`, has one constructor for each: `complete` (the queue emptied), `violation trace` (a bad state, and how to get there), `outOfFuel` (the budget ran out, and nothing is known past it). An answer of `none` or `true` that also covers "the budget ran out" is the mistake of M66.

A reported trace is a claim made by unproved code. `replay` runs the trace's events one after another, and `replay_reach`, proved once for every model by induction on the trace, says that a replay from a reachable state ends in a reachable state. So `decide` on the replay, plus `replay_reach`, turns the trace into a theorem, and the checker's own code is never trusted: a wrong trace would fail at the `decide`. `complete` gets no such certificate here. It would need proofs that `next` lists every step the rules allow, that the list of events names every event, and that the search keeps every successor.

**Worked example** (`examples/LeaseChecker.lean`). On the lease handoff the checker reports `complete`. With expiry, when the lock service takes the lease back without telling the leader, it reports a trace: grant, deliver, expire, grant, deliver. A gets the lease, pauses, the lease expires, B gets it, and A still believes it leads. `two_leaders_real` names the state with two leaders and certifies the trace:

```lean
theorem two_leaders_real : ∃ s, Reach withExpiry start s ∧ twoLeaders s = true := by
  refine ⟨{ server := 0, inFlight := 0, leaders := 2 }, ?_, by decide⟩ -- @at w1
  exact replay_reach withExpiry start [Act.grant, Act.deliver, Act.expire, Act.grant, Act.deliver] -- @at w2
    start _ Reach.start (by decide)
```

**The real mistakes.**

- Reading "nothing found" as "safe". `demos/CheckerRuns.lean` pins the fuel-blind version with six looks on the expiry model:

```lean
/-- info: none -/
#guard_msgs in
#eval checkBlind withExpiry allActs twoLeaders start 6
```

  The same search with more fuel finds the trace.
- Claiming an answer the checker does not give. `decide` runs the checker inside a proof, and with six looks it refutes the claim of a violation (`generated/out/26-state-machines/demos/CheckerDecideFalse.txt`):

```text
error: Tactic `decide` proved that the proposition
  check withExpiry allActs twoLeaders start 6 =
    Report.violation [Act.grant, Act.deliver, Act.expire, Act.grant, Act.deliver]
is false
```

  `decide` did run the checker; the claim is false.
- Treating `complete` as a proof. It is the word of code that no theorem covers.

**More from the lesson.** *Why breadth first.* The queue holds states in the order they were found, so the first bad state taken from it has the fewest events before it: the trace is a shortest one. *A certificate for `complete`.* The `seen` list of a complete run, checked by `decide` to contain the start, to be closed under `next` and to hold no bad state, is an inductive invariant written out state by state; lesson 26-03 writes one as a formula, which also works when the states never run out, as with the tokens of lesson 26-04. *The Stretch* proves, for every model and budget, that a reported `violation` replays to a bad state. *For mathematicians.* Breadth-first search computes the reachable set, a least fixed point, layer by layer; fuel stops it early. *For programmers.* A `Bool` answer is a test runner that prints "no failures" after a timeout; `Report` says why the search stopped.

**Read more.** "Induction and Recursion" (structural recursion on lists) in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/); Edmund Clarke, Orna Grumberg and Doron Peled, *Model Checking* (MIT Press, 1999), on explicit-state search; chapters 12 and 13 of the sibling course [Every Possible Future: Hands-On Mastery of TLA+](https://indicogni.com/learn/tla-plus/).

## 26-03 · Inductive invariants and counterexamples to induction

**The idea.** A claim is an invariant when it holds in every state a run reaches. Proving it by induction on `Reachable` asks for more: the claim must hold at the start, and every step from *any* state that satisfies it, reached or not, must lead to a state that satisfies it. A claim that passes both is an inductive invariant; one that also implies the safety property proves it. "At most one leader" for the lease handoff is an invariant and not inductive: the state with one leader and one grant in flight satisfies it, and `deliver` makes two leaders. The goal of the stuck case is still true, since the context says the state is reachable, but it does not follow from the claim and the guard by arithmetic. Such a state is a counterexample to induction (CTI): it satisfies the claim and has one step out of it. A CTI need not be a bug: no run reaches this one, so it says the claim is too weak. The fix is to strengthen: prove a claim that rules the CTI out and still survives every step. Counting every copy of the lease, at the server, in flight and at the leaders, gives `copies s ≤ 1`, which no rule increases. Safety follows, since leaders are among the copies.

**A worked example that is not an exercise.** A bag starts with one red ball; a move swaps one red ball for two blue ones, or two blue balls for one red (`examples/BallBag.lean`). "At most one red ball" is true and not inductive: one red and two blue satisfies it, and a merge makes two red. The quantity `2 * red + blue` is two at the start and no move changes it, from any bag; weight two allows at most one red ball. The CTI weighs more than two, so no sequence of moves reaches it. This is the invariant principle of olympiad problems, and the same shape as counting lease copies.

**Mistakes, with Lean's real messages.**

- Inducting on the safety property itself. The `deliver` case stops, and `omega` lists what it has left (`demos/LeaderNotInductive.lean`):

  ```text
  omega could not prove the goal:
  a possible counterexample may satisfy the constraints
    a ≥ 1
  where
   a := ↑s.inFlight
  ```

  The leader count is fixed at one by `ih` and the failed goal. The claim is too weak; `omega` is not at fault.

- Strengthening to `= 1`. The network loses grants, so after a grant and a drop no copy is left. The `drop` case fails (`demos/ExactlyOneCopy.lean`), at a state a run reaches: the claim is false, not only non-inductive.

- Forgetting one place. `inFlight + leaders ≤ 1` ignores the server, and the `grant` case fails (`demos/ForgotTheServer.lean`); bounding each count on its own fails in three cases (`demos/BoundEachField.lean`). Every failing state holds two copies.

- Asking `decide` whether the CTI is reachable. `Reachable` is a set of rules with no procedure behind it; prove `¬ Reachable cti` from the invariant instead (the Warm-up).

**A phase-dependent invariant.** When the rules are guarded by a mode, the invariant often says something different in each mode: `CutoverInv` in `examples/CutoverPhase.lean` is "in the new phase the old version is idle, and the new version has served only in the new phase", two implications on the phase.

**For programmers.** An inductive invariant is a class invariant in the strict sense: every method must keep it from *any* object that satisfies it, not only from the objects your tests build. A CTI is an object your constructors never produce but your invariant does not exclude. **For mathematicians.** This is strengthening the induction hypothesis: the stronger statement is easier to prove because it gives more to work with at each step.

**Read more.** Aaron Bradley and Zohar Manna, "Checking safety by inductive generalization of counterexamples to induction" (FMCAD 2007), the source of the term; Aaron Bradley, "SAT-based model checking without unrolling" (VMCAI 2011), the IC3 algorithm that automates the strengthening loop; Theorem Proving in Lean 4, chapter "Inductive Types", on induction over rules.

## 26-04 · Safety on real data

**The idea.** A lease cannot stop two nodes from believing they lead: a node that was paused cannot know its lease ended. So the safety property moves to the storage, the one place every write passes through. Each lease carries a token, one larger than the last. The storage keeps a fence, the token of the newest write it accepted, and refuses a write whose token is below it. Safety is then stated over what the storage keeps: the fence never goes down from one step to the next, and no token in the log of accepted writes is above the fence. A history variable such as that log turns a property of two moments into a property of one state.

The trap is a statement about a flag that one code path sets about itself, such as "the stale flag stays false". A path that skips the flag, a refactor that forgets it, or a fix that deletes it keeps that theorem true while old writes land. The teammate's storage in `demos/GhostFlag.lean` builds such a theorem and reaches a state with log `[1, 2]`, fence 1 and the flag down.

**A worked example that is not an exercise.** A counter service hands out ticket numbers, and a display shows the highest ticket called so far. The state is the display's number `shown` and the log `called` of every ticket it displayed. Calling ticket `t` is allowed when `shown ≤ t`, and sets `shown := t` and `called := t :: called`. The invariant `∀ c ∈ called, c ≤ shown` holds at the start, where the log is empty, and every call keeps it: the new ticket is at most itself, and every older one was at most the old number, which the guard puts at most `t`. That is the proof of `noStaleWrite_reachable` with other names, and of `seen_le_max` for the running maximum.

**The real mistakes.**

- Stating safety over a flag. Ask which rules set it; if one does, ask what happens on the paths that do not.
- Expecting "the fence is not above the newest token" to go through by direct induction. It does not. The accept case of `demos/FenceCti.lean` stops with the message below, and the constraints that follow it describe a write under a token not yet issued, a counterexample to induction. The fix is the in-flight bound: every token in `sent` is at most `issued`.

```text
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
```

- Forgetting `show` after `cases` on a step: the post-state is still a structure literal, and `omega` treats `{ s with … }.fence` as an unknown number.
- Expecting the model checker to finish. Tokens grow with every lease, so the fenced storage is out of fuel at every budget; only the inductive proof covers every number of leases.

**For programmers.** Assert on the audit log, not on a `didFail` boolean the code under test sets itself. **For mathematicians.** "The fence never goes down" relates two consecutive states; adding the log makes "every accepted token is at most the fence" a property of one state, which induction on runs can carry.

**Read more.** Martin Kleppmann, *Designing Data-Intensive Applications*, chapter 8, on fencing tokens. Cary Gray and David Cheriton, "Leases: an efficient fault-tolerant mechanism for distributed file cache consistency" (SOSP 1989). Martín Abadi and Leslie Lamport, "The existence of refinement mappings" (Theoretical Computer Science, 1991), where history variables come from. The sibling course [Every Possible Future: Hands-On Mastery of TLA+](https://indicogni.com/learn/tla-plus/) models the same kind of protocol with a model checker.

## 26-05 · Spec-first with an agent

**The idea.** When an agent writes code and proofs for you, you write the statements first and lock them. A contract is a Lean file with the definitions, the functions to write with `sorry` as their bodies, and the theorems they must meet with `sorry` as their proofs. The agent may change the bodies and the proofs and nothing else. You run the audit gate, never the agent: `./prove ai-check <reply> --against CONTRACT.lean` compares each statement with the contract's, checks that the definitions are unchanged, lists each proof's axioms and reports banned constructs; the witnesses and kills show the statements have teeth. An agent that makes checks pass by editing a check has failed the task.

A good contract pins the behaviour from both sides. Soundness: whatever the function accepts, the rules allow. Completeness: whatever the rules allow, the function accepts, with the same next state. Two functions that are both sound and complete agree on every input, so together they fix the behaviour and leave only the form of the code to the agent. A witness and extra properties such as "the fence never goes down" are guards that stay if someone weakens the other two.

**A worked example that is not an exercise.** A login service's lockout counter: three failed attempts lock the account, and a success resets the count. The contract's rules are `Step`, the agent writes `next`, and the contract states `next_sound`, `next_complete` and a witness, "the third failure locks". Try three wrong `next`s before you hand it over: one that never locks (killed by completeness at the third failure), one that locks at the second failure (killed by soundness: no rule allows it), and one that refuses every event (killed by completeness and by the witness). If one of your wrong versions passes every statement, the contract is too weak.

**The real mistakes.**

- Taking "it builds" for "it meets the contract". A reply that adds a hypothesis to a theorem builds on its own; the failure appears in the code that uses the contract's statement. In `demos/EditedStatement.lean` the caller breaks with this message, because `h1` now fills the agent's new hypothesis:

```text
error: Application type mismatch: The argument
  h1
has type
  handle s j = some t
but is expected to have type
  s.fence ≤ j
```

- Accepting `native_decide` because the agent says it runs "the same check". It adds an axiom that trusts the compiler; `./prove axioms` names it.
- Dropping the witness or completeness because they look redundant: a contract of soundness alone is met by a function that refuses everything.
- Treating `ai-check` as a sandbox. It compiles a copy with input and output refused, in your own process; read the reply before you compile it.

**For programmers.** A contract is a public interface with property tests the implementer cannot edit, enforced by a check the implementer does not run, like a CI pipeline a pull request cannot change. **For mathematicians.** Soundness and completeness together say that the graph of the function, the set of input and output pairs it produces, is exactly the relation the rules define; two functions with the same graph are equal, which is why the pair fixes the behaviour.

**Read more.** The AI-use policy and the safe-agent checklist of lesson 00-05. Leslie Lamport, *Specifying Systems* (Addison-Wesley, 2002), on TLC and what a model checker covers. The sibling course [Every Possible Future: Hands-On Mastery of TLA+](https://indicogni.com/learn/tla-plus/), which checks the same kind of lock service with TLC.

