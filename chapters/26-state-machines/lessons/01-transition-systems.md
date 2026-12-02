---
id: 26-01
title: Transition systems
minutes: 45
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 26-state-machines/examples/LeaseRules
figures: [I91, I2603]
recall: [08-06-a, 08-06-b, 03-01-a]
skills: [abstraction, intent]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back first: two from {{lesson 08-06}}, on what `cases` does with a proof built from rules and why `decide` cannot prove `Ev 4`, and one from {{lesson 03-01}} on `isEven 4` and `IsEven 4`. This lesson uses rules that build proofs again, this time to describe a system that changes over time.

## COMMIT

A service that two machines run must have one of them in charge of its shared configuration. If both act as the one in charge at once, a **split brain**, each can overwrite the other's changes, and the service runs with a configuration nobody chose. Real systems prevent it with a lock service that hands out a lease, and still get it wrong when a machine pauses at the wrong moment. This chapter models such a service and proves what it can and cannot promise. If lease, garbage-collection pause or fencing token are unfamiliar words, do {{lesson 26-00}} first, even if your path takes you past it (it has no Lean).

A lock service hands one lease from node to node. The lease is permission to act as leader: only the node that holds it may write to the shared configuration store. The service starts with the lease at its server. Four things can happen. The server **grants** the lease, which puts a grant message on the network. The network **delivers** the grant, and the receiving node becomes leader. The leader **releases** the lease, which returns it to the server. The network **drops** a grant, which loses it.

The model in this lesson keeps only counts: how many copies of the lease sit at the server, how many are in flight on the network, and how many nodes hold one as leader. The service starts with one copy at the server and none anywhere else. The model only counts, and nothing in the type stops a count from being 2 or 0; which counts can really happen is the question of this lesson.

The server can grant only while it holds the copy. Delivering and dropping need a grant in flight, and releasing needs a leader.

```commit
id: a
kind: choice
prompt: Is the state "no copy at the server, one grant in flight, one leader" one that some sequence of grants, deliveries, releases and drops reaches from the start?
choice: x | Yes: it has at most one leader, so it is an ordinary state of the service. | misc=reachable-is-all-states
choice: y | No: the lease would be in two places at once, and no event creates a second copy. | correct
choice: z | Yes: a grant, its delivery, then a second grant from the server. | misc=ignores-guards
choice: w | Yes: the server grants again once it sees that the first grant was delivered. | misc=guard-reads-other-nodes
feedback: x | Having at most one leader does not make a state reachable. A state is reachable when some sequence of events leads to it from the start. Count the copies: this state has two, and the service started with one.
feedback: y | Right. This state holds two copies, the start holds one, and each event moves or removes a copy.
feedback: z | After the first grant the server holds no copy, so it cannot grant again until a release returns the copy. Each event comes with a condition on the state it starts from, and in some states an event cannot happen at all.
feedback: w | The server cannot see the delivery: it happens at another node, and the server sees only its own copy. A rule may check only what the node taking the step can observe. Here the copy left the server with the first grant, so the server cannot grant again until a release brings it back.
```

```commit
id: b
kind: choice
prompt: The states a run can reach are defined by two rules, `Reachable`, as `Ev` was in {{lesson 08-06}}: the start state is reachable, and a state one allowed event away from a reachable state is reachable. What does `decide` do with the goal "the state with one leader and nothing else is reachable"?
choice: x | Proves it: it runs the system from the start until it finds the state. | misc=step-is-a-function
choice: y | Refuses it: nothing attached to `Reachable` tells Lean how to compute yes or no; rules say how to build a proof. | correct
choice: z | Proves it, because there are only finitely many states to look at. | misc=decide-searches-states
feedback: x | `decide` runs a procedure that some definition supplies. Rules like these supply none, as with `Ev 4`. Running the system from the start is a program somebody has to write.
feedback: y | Right. `decide` needs a procedure that answers yes or no, and two rules that build proofs are not one. You build the proof yourself, rule by rule.
feedback: z | Finitely many reachable states does not give `decide` a way to find them. It looks for a procedure attached to the statement, and there is none; a search over the states is a program, and {{lesson 26-02}} writes one.
```

## LAB

:::lab proof-theater model=26-state-machines/examples/LeaseRules caption="What you're looking at: the proofs of LeaseRules step by step, with Lean's goals after each step. Watch what each apply leaves and how many goals each cases keeps."
Step through `grant_reachable` first. Before the `apply Reachable.step` line, say what it will leave to prove. Then step through `deliver_adds_leader` and `step_needs_a_copy`. Before each `cases ha`, say how many goals you expect after it, and why the two answers differ.
:::

:::reveal a
No run reaches it. It holds two copies of the lease, one in flight and one at a leader, and the start holds one. Look at what each event does to the copies: a grant moves one from the server to the network, a delivery moves it from the network to a leader, a release moves it back to the server, and a drop removes it. That argument is informal here; {{lesson 26-03}} asks what it takes to turn it into a proof.
:::

:::reveal b
`decide` refuses. Here is what `./prove check` prints for the demo `demos/ReachableNoDecide.lean`, generated on the Lean version this course uses:

{{output 26-state-machines/demos/ReachableNoDecide}}

The theorem asks `decide` for a proof that the one-leader state is reachable. Lean looks for a procedure that answers yes or no for that statement and finds none. Reachability here is decidable in principle: few states are reachable, and {{lesson 26-02}} writes the search. But `decide` runs only procedures that the definitions supply, and `Reachable` supplies none. REASON builds the proof instead.
:::

## REASON

If you picked "it has at most one leader", you read "reachable" as "allowed by the safety rule"; this chapter is about the gap between the two. If you picked "it runs the system", you read the rules as a program. This lesson writes the system down so that both can be asked precisely.

### A system as data

A **state** is everything the model remembers at one moment. For the lease, it is three counts:

```lean
/-- Where the one lease is. Each field counts the copies of the lease in one place. -/
structure Lease where
  server : Nat
  inFlight : Nat
  leaders : Nat
  deriving Repr, DecidableEq
```

```lean
/-- The lock service starts with the lease at the server. -/
def start : Lease := { server := 1, inFlight := 0, leaders := 0 }
```

The model leaves out on purpose which node leads, which node a grant is addressed to, and when anything happens. That is the **counting abstraction**: for the question "can two nodes lead at once?", it is enough to know how many copies of the lease are in each place, since two leaders means two copies held at once. The price is that the model cannot say "node A leads"; a property about one named node needs a richer state.

:::familiar code
A `structure` is a record type with named fields, as in {{lesson 02-01}}. `deriving DecidableEq` lets Lean compare two states by computing, and `deriving Repr` lets `#eval` print one.
:::

### Events and the rules of `Step`

An **event** is one constructor of `Act`:

```lean
/-- What can happen next. -/
inductive Act where
  | grant
  | deliver
  | release
  | drop
  deriving Repr, DecidableEq
```

A **step** says which events can happen where:

```lean
/-- One step: in state `s`, the event `a` can happen and leads to the third state. -/
inductive Step : Lease → Act → Lease → Prop where
  | grant (s : Lease) (h : 0 < s.server) :
      Step s Act.grant { s with server := s.server - 1, inFlight := s.inFlight + 1 }
  | deliver (s : Lease) (h : 0 < s.inFlight) :
      Step s Act.deliver { s with inFlight := s.inFlight - 1, leaders := s.leaders + 1 }
  | release (s : Lease) (h : 0 < s.leaders) :
      Step s Act.release { s with server := s.server + 1, leaders := s.leaders - 1 }
  | drop (s : Lease) (h : 0 < s.inFlight) :
      Step s Act.drop { s with inFlight := s.inFlight - 1 }
```

Read `Step s a t` as "in state `s`, event `a` can happen and leads to `t`". Each constructor is a **rule**, and its hypothesis `h` is the rule's **guard**: the condition under which the event can happen. `{ s with server := … }` is read "`s` with `server` replaced by …"; the other fields stay as they were. A state, a set of events and a step relation together are a **transition system**.

| Rule | Guard | Effect | In the service |
|---|---|---|---|
| `grant` | a copy at the server | server down one, in flight up one | the server sends the lease |
| `deliver` | a copy in flight | in flight down one, leaders up one | a node receives it and leads |
| `release` | a leader | leaders down one, server up one | the leader hands it back |
| `drop` | a copy in flight | in flight down one | the network loses the grant |

**Who checks each guard.** The node that takes a step checks its guard. `grant`: the server, which sees its own copy. `deliver`: the node the grant reaches, which sees the message arrive. `release`: the leader, which knows that it leads. `drop` is the network's doing. The rule: **a guard reads only what the acting node can observe.** A guard that reads another node's state, such as a server that grants only once it sees that no node leads, is a modelling bug: no real server can check it, and it can hide the problem a real node would hit.

For each event, `Step` allows at most one next state, and sometimes none. The choice is in which event fires. In the state with one grant in flight, two rules apply, `deliver` and `drop`, so that state has two next states. In the state where the grant was lost, no guard holds, so it has none: the service is stuck, a modelling choice ({{lesson 26-02}} adds an expiry). What `Step` lacks is computability: it is a `Prop`, a statement that a move is allowed, and Lean cannot run it. A function `next : Lease → Act → Option Lease` can be run; {{lesson 26-02}} writes one and proves it agrees with these rules.

### Reachable: rules that build proofs, again

A **trace** is a list of events. A **run** is a trace that can happen from `start`, each event allowed by `Step`. A state is **reachable** when some run ends in it. Lean says it with two rules, exactly as `Ev` said "even" in {{lesson 08-06}}:

```lean
/-- The states some run can reach from `start`. -/
inductive Reachable : Lease → Prop where
  | start : Reachable start
  | step (s t : Lease) (a : Act) (hs : Reachable s) (ha : Step s a t) : Reachable t
```

Mind the order of the arguments: `Reachable.step s t a hs ha` takes the two states first and the event third, while `Step s a t` puts the event between the states. To prove a state reachable, you build a **derivation**: `Reachable.start` at the top, and one `Reachable.step` per event. The grant on its way is one event from `start`:

```lean
theorem grant_reachable : Reachable { server := 0, inFlight := 1, leaders := 0 } := by
  apply Reachable.step start _ Act.grant -- @at b1
  · exact Reachable.start -- @at b2
  · exact Step.grant start (by decide) -- @at b3
```

`apply Reachable.step start _ Act.grant` says "the last event was a grant, taken from `start`" and leaves the rule's two premises, {{fact 26-state-machines/examples/LeaseRules#b1 goals_after}} goals:

:::state 26-state-machines/examples/LeaseRules@b1 after

`Reachable.start` closes the first. `Step.grant start (by decide)`, the rule `grant` applied to `start` with its guard settled by `decide`, closes the second. Lean checks that `{ start with server := start.server - 1, … }` computes to the state in the goal, written as a **structure literal**, `{ server := 0, inFlight := 1, leaders := 0 }`: a value of `Lease` given field by field. The same proof as one term reads from the inside out, as `Ev.add_two 2 (…)` did:

```lean
theorem grant_reachable_term : Reachable { server := 0, inFlight := 1, leaders := 0 } :=
  Reachable.step start _ Act.grant Reachable.start (Step.grant start (by decide))
```

:::figure I2603 caption="What you're looking at: a derivation that the lost-grant state is reachable, one bar per rule use from start; a tactic proof builds it upward from the goal, as the left arrow shows. Below, a derivation against a search." misread="a proof of Reachable runs the system"

`Reachable` is a statement about every value of `Lease`, and most values are never reached:

:::figure I91 caption="What you're looking at: the reachable lease states inside the dashed fence, joined by the events that lead between them, and three values of Lease outside it that no run reaches." misread="reachable states are all states"

### Taking a step apart

The other direction: you hold `ha : Step s a t` and want to know what `t` is. `cases ha` asks which rule built `ha`, as it asked of a proof of `Ev n`. When the event is fixed, only one rule can conclude it:

```lean
theorem deliver_adds_leader (s t : Lease) (ha : Step s Act.deliver t) :
    t.leaders = s.leaders + 1 := by
  cases ha -- @at c1
  rfl -- @at c2
```

:::state 26-state-machines/examples/LeaseRules@c1 both

{{fact 26-state-machines/examples/LeaseRules#c1 goals_after}} goal remains. `t` is gone: `cases` replaced it by the state the rule `deliver` builds, written out as a structure literal, and the goal asks for its `.leaders`. Writing `.leaders` after a structure is a **projection**: it reads one field. The projection computes to `s.leaders + 1`, so `rfl` closes the goal. The guard is in the context as `h✝`, a name you cannot type.

:::fold Write something before opening: in a later proof, the goal after cases is `{ … }.leaders ≤ 1` and you want omega. What goes wrong, and what do you write first?
`omega` reads `{ server := s.server, … }.leaders` as one unknown number; it does not compute the projection. `demos/OmegaStructLiteral.lean` pins what it says when the state before the step had no leader:

```lean
/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  b ≥ 2
  a ≥ 1
where
 a := ↑s.inFlight
 b := ↑{ server := s.server, inFlight := s.inFlight - 1, leaders := s.leaders + 1 }.leaders
-/
#guard_msgs in
theorem no_leader_then_one (s t : Lease) (h : s.leaders = 0) (ha : Step s Act.deliver t) :
    t.leaders ≤ 1 := by
  cases ha
  omega
```

The whole projection is the unknown `b`, so `h : s.leaders = 0` does not reach it. Write the goal the way you mean it first: `show s.leaders + 1 ≤ 1` ({{lesson 04-04}}) restates it, and Lean accepts the `show` because both forms compute to the same thing. Then `omega` sees `s.leaders` and closes it, as the second theorem of the demo shows. `simp only` with your definitions ({{lesson 10-01}}) also works, but may rewrite the arithmetic into a form you did not choose.
:::

To name the guard, write `cases ha with | deliver hd => …`, and name only the guard.

:::fold Write something before opening: why does `| deliver hd` name only the guard, and not the state `s` too?
Ask Lean about `Step` itself:

```lean
/--
info: inductive CasesIndexNames.Step : Lease → Act → Lease → Prop
number of parameters: 1
constructors:
CasesIndexNames.Step.grant : ∀ (s : Lease),
  0 < s.server →
    Step s Act.grant { server := s.server - 1, inFlight := s.inFlight + 1, leaders := s.leaders }
CasesIndexNames.Step.deliver : ∀ (s : Lease),
  0 < s.inFlight →
    Step s Act.deliver
      { server := s.server, inFlight := s.inFlight - 1, leaders := s.leaders + 1 }
CasesIndexNames.Step.release : ∀ (s : Lease),
  0 < s.leaders →
    Step s Act.release
      { server := s.server + 1, inFlight := s.inFlight, leaders := s.leaders - 1 }
CasesIndexNames.Step.drop : ∀ (s : Lease),
  0 < s.inFlight →
    Step s Act.drop { server := s.server, inFlight := s.inFlight - 1, leaders := s.leaders }
-/
#guard_msgs (whitespace := lax) in
#print Step
```

"number of parameters: 1". Every rule's conclusion starts `Step s …` with the same `s` it takes as its first argument, so Lean treats `s` as fixed for the whole type: a **parameter**, not something a rule chooses. A `cases` alternative names every other argument of its rule, in order, and never the parameter. `deliver` has one other argument, the guard, so `| deliver hd` names it, and a second name is refused. The demo `demos/CasesIndexNames.lean` pins the message:

```lean
/--
error: Too many variable names provided at alternative `deliver`: 2 provided, but 1 expected
-/
#guard_msgs in
theorem deliver_adds_leader (s t : Lease) (ha : Step s Act.deliver t) :
    t.leaders = s.leaders + 1 := by
  cases ha with
  | deliver s hd => rfl
```
:::

When the event is a variable, every rule can conclude `Step s a t`, and `cases` keeps them all:

```lean
theorem step_needs_a_copy (s t : Lease) (a : Act) (ha : Step s a t) :
    0 < s.server + s.inFlight + s.leaders := by
  cases ha -- @at v1
  case grant hg => omega -- @at v2
  case deliver hd => omega
  case release hl => omega
  case drop hd => omega
```

After `cases ha` there are {{fact 26-state-machines/examples/LeaseRules#v1 goals_after}} goals, one per rule, each holding that rule's guard; `omega` closes each from its guard. `case grant hg =>` picks the goal of the rule `grant` and names its arguments, the same work as the alternative `| grant hg =>` of `cases ha with`; the two forms are interchangeable. The theorem says that no event can happen once no copy is left. `cases` drops a rule only when its conclusion cannot match, never for a false guard.

### Traces and runs

`Reachable` hides the events inside the derivation. A run relation names them. It is written as rules here; a `Prop` can also be written by recursion on a list, one case per pattern, as this small one is:

```lean
/-- Every number in the list is positive: a `Prop` written by recursion on the list, not as rules. -/
def AllPos : List Nat → Prop
  | [] => True
  | x :: rest => 0 < x ∧ AllPos rest
```

`AllPos [3, 1, 2]` computes to `0 < 3 ∧ 0 < 1 ∧ 0 < 2 ∧ True`. The Core asks you to write `Run` in that form. Here is the form with rules:

```lean
inductive Run : Lease → List Act → Lease → Prop where
  | nil (s : Lease) : Run s [] s
  | cons (s u t : Lease) (a : Act) (rest : List Act) (h1 : Step s a u) (h2 : Run u rest t) :
      Run s (a :: rest) t
```

`Run s acts t` says the events of `acts` happen in turn from `s` and end in `t`. Is that the same idea as `Reachable`? One direction is a theorem, proved by rule induction on the run ({{lesson 08-06}}):

```lean
theorem run_reachable (s t : Lease) (acts : List Act) (h : Run s acts t) (hs : Reachable s) :
    Reachable t := by
  induction h with
  | nil s =>
    exact hs -- @at r1
  | cons s u t a rest h1 h2 ih =>
    exact ih (Reachable.step s u a hs h1) -- @at r2
```

An **index** of `Run` is an argument that its rules choose, as `Ev` chose `n + 2` in {{lesson 08-06}}: here all three. Induction on `h` makes one goal per rule, each index replaced by what that rule puts there. In the `nil` case the end state is the start state:

:::state 26-state-machines/examples/LeaseRules@r1 before

`exact hs` closes it. Here is the `cons` case as it starts:

:::state 26-state-machines/examples/LeaseRules@r2 before

The theorem's own states stay in the context as `s✝ t✝`, unused. Because `hs` mentions the index `s`, `induction` carried it along, and the induction hypothesis became a function: `ih : Reachable u → Reachable t`. Give it a proof that `u`, the state after the first event, is reachable, and it returns a proof for `t`. `Reachable.step s u a hs h1` is that proof, so `ih (Reachable.step s u a hs h1)` closes the goal.

The converse, every reachable state has a run from `start`, is true too; `CONCEPTS.md` ("More from the lesson") sketches it.

### Same shape, two worlds

:::two-handed math name="the counter that moves by four or six"
A counter starts at 0 and moves up by four or by six. Its numbers form a transition system with `Nat` as the state:

```lean
inductive Jump : Nat → Nat → Prop where
  | four (n : Nat) : Jump n (n + 4)
  | six (n : Nat) : Jump n (n + 6)
```

```lean
inductive Hit : Nat → Prop where
  | start : Hit 0
  | step (m n : Nat) (hm : Hit m) (hj : Jump m n) : Hit n
```

```lean
theorem hit_ten : Hit 10 :=
  Hit.step 4 10 (Hit.step 0 4 Hit.start (Jump.four 0)) (Jump.six 4)
```

The numbers hit are all the sums of fours and sixes. Is 7 hit? No derivation exists, but "I could not find one" is not a proof. An invariant is: every number hit is even. Rule induction, then `cases` on the jump; in the `four` case the goal is {{goals 26-state-machines/examples/LeaseRules@e1}}, and `omega` closes it from `ih`:

```lean
theorem hit_even (n : Nat) (h : Hit n) : n % 2 = 0 := by
  induction h with
  | start => rfl
  | step m k hm hj ih =>
    cases hj with
    | four =>
      omega -- @at e1
    | six =>
      omega -- @at e2
```

In algebra's words, the numbers hit are the submonoid of `Nat` generated by 4 and 6: the smallest set that contains 0 and is closed under adding 4 or 6. It is the postage you can pay with two kinds of stamp, as in {{lesson 08-05}}. Both generators are even, so it misses every odd number:

```lean
/-- Seven is never hit. -/
theorem not_hit_seven : ¬ Hit 7 := by
  intro h
  have h7 := hit_even 7 h
  omega
```

`hit_even 7 h` gives `7 % 2 = 0`, which `omega` refutes. {{lesson 26-03}} asks when such an invariant proof goes through.
:::

:::two-handed code name="the lease handoff"
The grant is lost: a grant, then a drop. The derivation stacks two rule uses on `start`, as the derivation figure draws it:

```lean
theorem lost_reachable : Reachable { server := 0, inFlight := 0, leaders := 0 } :=
  Reachable.step _ _ Act.drop grant_reachable (Step.drop _ (by decide))
```

The same state from the trace `[Act.grant, Act.drop]`, through `run_reachable`:

```lean
theorem lost_by_run : Reachable { server := 0, inFlight := 0, leaders := 0 } :=
  run_reachable start _ [Act.grant, Act.drop]
    (Run.cons _ _ _ Act.grant _ (Step.grant start (by decide))
      (Run.cons _ _ _ Act.drop _ (Step.drop _ (by decide)) (Run.nil _)))
    Reachable.start
```

A test that replays a log of events against a model does the same work; here the replay is a proof.
:::

### Read the error

The COMMIT's second question, annotated:

:::read-the-error 26-state-machines/demos/ReachableNoDecide
- Lean underlines `decide` in `one_leader_reachable`, line {{fact 26-state-machines/demos/ReachableNoDecide first_error_line}} of the file.
- "failed to synthesize" means Lean searched for an instance, a value it finds by its type alone, and found none: here a `Decidable` procedure that answers yes or no for the reachability statement.
- The real cause is the definition. `Reachable` is two rules that build proofs, as `Ev` was in {{lesson 08-06}}; rules say how to build a proof, not how to compute an answer.
- The fix is to build the derivation: a `deliver` step on top of `grant_reachable`, which is the Warm-up. Or write a search and prove it agrees with the rules, which is {{lesson 26-02}}.
:::

:::paper
Claim: if a run of events leads from `s` to `t` and `s` is reachable, then `t` is reachable. We use induction on the run. If the run is empty, then `t` is `s`, which is reachable. If the run starts with an event `a` from `s` to `u` and continues with a run from `u` to `t`, then `u` is reachable by the rule `step`, from `s` and the step to `u`. The induction hypothesis for the shorter run from `u` then gives that `t` is reachable.
:::

:::not-proved
`run_reachable` says that runs built from these four rules end in states that `Reachable` accepts. The rules are the model, not the lock service: nothing here says that these are all its events, or that its code follows these guards. A network that duplicates messages, or a lease that expires, is a rule this file does not have. The axioms of the example file are {{fact 26-state-machines/examples/LeaseRules axioms}}.
:::

:::from-code
`Step` looks like the transition function of a reducer or a state-machine library, `(state, event) → state`, with two differences: for an event whose guard fails it gives no next state (a reducer would have to return something), and it is a `Prop` that runs nothing. In general a relation may also allow several next states for one event; this one does not. That is how a protocol is specified before anyone writes the handler. A model checker or a test then needs an executable version, and a theorem that the two agree.
:::

:::from-math
A transition system is a directed graph on the state type, with an edge from `s` to `t` labelled `a` when `Step s a t`. For each event `a`, this `Step` is the graph of a partial function: a set of input and output pairs with at most one output for each input, and none for some. `Reachable` is the least set of states that contains `start` and is closed under the edges: an inductive definition is the smallest closed set, and rule induction says that a property closed under the edges and true at `start` holds on that set.
:::

## IN YOUR EDITOR

Open `chapters/26-state-machines/examples/LeaseRules.lean` and find `deliver_adds_leader'`, the version that names the guard. Put the cursor at the end of the `show` line inside the `deliver` alternative, line {{fact 26-state-machines/examples/LeaseRules#c3 line}}. The Infoview shows the goal before the `show`, with the structure literal, and the guard under the name you gave it:

:::state 26-state-machines/examples/LeaseRules@c3 before

Check this lesson's exercises from the repository root:

```sh
./prove check 26-01
```

Each exercise reports "starter state" until you fill its GAPs. The worked file itself checks clean:

:::expected 26-state-machines/examples/LeaseRules

## PRACTICE

The Warm-up proves that the one-leader state is reachable, a derivation of two steps from `start`. The Core gives you the description of a run in words; you write `Run` as a definition by recursion on the list, not as rules, as `AllPos` is written, and prove that it accepts real runs and refuses wrong ones. The read-the-state item counts the goals that `cases` leaves on a step with a fixed event and with a variable one.

:::exercises

## EXPLAIN IT

Open `chapters/26-state-machines/NOTES.md` (run `./prove notes 26` first if it does not exist yet) and answer the three prompts under 26-01, about the Core exercise `26-01-ex2`.

Compare your answers with "26-01 check your explanation" in `chapters/26-state-machines/HINTS.md`.

## CARDS

```card
id: 26-01-a
q: What is the difference between `Step` and a function `next : Lease → Act → Option Lease`?
a: `Step` is a set of rules saying which moves are allowed; a state may have several next states or none, and it computes nothing. A function runs and returns one answer per event, so it can be evaluated, and a theorem is needed to show it agrees with the rules.
```

```card
id: 26-01-b
q: Why does `cases ha` with `ha : Step s Act.deliver t` leave one goal, and why does `| deliver hd` name only the guard?
a: The event is fixed, so only the rule `deliver` can conclude `Step s Act.deliver _`. `cases` replaces `t` by the state that rule builds and adds the guard. Every rule's conclusion starts `Step s` with the same `s`, so Lean makes `s` a parameter of the type (`#print Step` says "number of parameters: 1"), and an alternative names every other argument of the rule, in order: here only the guard.
```
