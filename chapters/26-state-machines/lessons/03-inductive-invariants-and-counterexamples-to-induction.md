---
id: 26-03
title: Inductive invariants and counterexamples to induction
minutes: 44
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
lab: tactic-predictor
lab_model: 26-state-machines/demos/LeaderNotInductive
figures: [I92, I2605]
recall: [11-05-a, 11-05-b, 26-01-b]
skills: [abstraction, intent]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: why proving a stronger statement can make an induction go through ({{lesson 11-05}}), how to show that what a proof carries is too weak ({{lesson 11-05}} again), and what `cases` leaves on a step whose event is fixed ({{lesson 26-01}}). Today all three meet on one protocol: the lease handoff of the lock service.

## COMMIT

The lease handoff from {{lesson 26-01}}: a state counts the copies of the lease at the server, in flight on the network, and at the leaders. Four rules move them: `grant`, `deliver`, `release` and `drop`. The safety property is "at most one leader", from `demos/LeaderNotInductive.lean`:

```lean
/-- At most one node acts as leader. -/
def AtMostOneLeader (s : Lease) : Prop := s.leaders ≤ 1
```

```commit
id: a
kind: choice
prompt: The checker of {{lesson 26-02}} reports `complete` for the handoff: every reachable state has at most one leader. You prove `AtMostOneLeader` by induction on `Reachable`, one case per rule, with `omega` for the arithmetic. Does the proof go through?
choice: x | Yes: the claim holds in every reachable state, so every step keeps it. | misc=M65
choice: y | No: `omega` sees only the claim and the guard about the state before the step, so the step must work for every state they allow. | correct
choice: z | No: `complete` may have missed states, so the claim may be false. | misc=doubts-the-claim
choice: w | No: an inductive claim must allow exactly the reachable states, and `leaders ≤ 1` allows more. | misc=inv-equals-reachable
feedback: x | The claim is true in every state a run reaches. But in the step case, `omega` sees only the claim about the state before the step and the event's guard. Some state with at most one leader that no run reaches satisfies both, and from it a single delivery makes two leaders.
feedback: y | Right. The context also says that the state before the step is reachable, but that is a derivation, and `omega` reads only arithmetic. A state with one leader and a grant in flight satisfies the claim and the guard, and `deliver` then makes two leaders. No run reaches that state.
feedback: z | That caution is right in general ({{lesson 26-02}}: `complete` is the checker's word), but it is not why this proof stops. The claim is true, as this lesson's stronger claim will prove. The proof stops because the arithmetic in one case cannot rule out a state that no run reaches.
feedback: w | The verdict is right, the reason is not. An inductive claim may allow states no run reaches, as long as no step leads out of the claim from any of them. What stops this proof is one such state with a step out of the claim, not the extra states as such.
```

```commit
id: b
kind: choice
prompt: You replace `leaders ≤ 1` by a stronger claim, prove that claim by the same induction, and get `leaders ≤ 1` from it at the end. Which claim makes the induction go through?
choice: x | `inFlight + leaders ≤ 1` | misc=forgot-a-place
choice: y | `server + inFlight + leaders ≤ 1` | correct
choice: z | `server + inFlight + leaders = 1` | misc=conserved-exactly
choice: w | `server ≤ 1 ∧ inFlight ≤ 1 ∧ leaders ≤ 1` | misc=bound-each-field
choice: v | None of these: a stronger claim asks more of every step, so each fails where `leaders ≤ 1` failed. | misc=stronger-is-harder
feedback: x | `grant` moves a copy from the server onto the network. This claim ignores the server, so it allows a state with a copy at the server and a leader. `grant` from there puts a second copy in play, and the claim breaks.
feedback: y | Right. It counts every copy wherever it is, and no rule adds a copy. It holds at the start, every rule keeps it, and at most one copy in all means at most one leader.
feedback: z | The network can lose a grant. From one grant in flight and nothing else, a state a run reaches, `drop` leaves no copy anywhere. So the count can fall to zero: this claim is false, not only hard to prove.
feedback: w | Each bound allows two copies in different places: one leader and one grant in flight, for instance. `deliver` from there makes two leaders. The bound has to be on the total.
feedback: v | A stronger claim asks more of each step, but it also gives each step a stronger hypothesis to start from. With "at most one copy in all" as the hypothesis, the state that broke `leaders ≤ 1` is excluded before the step begins.
```

## LAB

:::lab tactic-predictor model=26-state-machines/demos/LeaderNotInductive caption="What you're looking at: the deliver case of the induction for leaders ≤ 1, where the proof stops, and five tactics; Lean ran each one on this exact goal."
Predict each tactic before you run it: does it close the goal, leave a goal, or fail? Then ask a harder question. Can any tactic close this goal using only `ih` and `hd`?
:::

:::reveal a
It does not go through. Here is the attempt, from `demos/LeaderNotInductive.lean`:

```lean
theorem at_most_one_leader (t : Lease) (h : Reachable t) : AtMostOneLeader t := by
  induction h with -- @at i1
  | start => unfold AtMostOneLeader; decide -- @at i2
  | step s u a hs ha ih =>
    unfold AtMostOneLeader at ih ⊢ -- @at i3
    cases ha with -- @at i4
    | grant hg => exact ih -- @at i5
    | deliver hd =>
      show s.leaders + 1 ≤ 1 -- @at i6
      omega -- @at i7
    | release hl =>
      show s.leaders - 1 ≤ 1 -- @at i8
      omega -- @at i9
    | drop hd => exact ih -- @at i10
```

| Case | What the proof does there | Result |
|---|---|---|
| `start` | `decide` on `start.leaders ≤ 1` | closes |
| `grant` | `exact ih`: the leaders do not change | closes |
| `deliver` | `omega` on `s.leaders + 1 ≤ 1` | fails |
| `release` | `omega` on `s.leaders - 1 ≤ 1` | closes |
| `drop` | `exact ih`: the leaders do not change | closes |

It stops in the `deliver` case, on the goal {{goals 26-state-machines/demos/LeaderNotInductive@i6}}. Here is what `./prove check` prints for it:

{{output 26-state-machines/demos/LeaderNotInductive}}

Read the case as a state of the lock service. `ih` says the state has at most one leader, and `hd` says at least one grant is in flight. The goal says that after the delivery there is still at most one leader. With one leader and a grant on its way, `deliver` makes two, and that state satisfies `ih` and `hd`. So no tactic can close the goal from `ih` and `hd` alone, and in the lab every tactic failed or left a goal.

Yet the goal itself is true: the context also holds `hs : Reachable s`, and REASON says why that does not help yet.
:::

:::misconception M65 src=chapters/26-state-machines/demos/LeaderNotInductive.lean
A claim that holds in every state you have seen need not be inductive. The step case has the claim and the guard about the state before the step, as numbers, and a derivation that the state is reachable, which gives no arithmetic fact until you prove a lemma about every reachable state. With the claim alone, every state the claim allows must step back inside it, reached or not.
:::

:::reveal b
`server + inFlight + leaders ≤ 1` goes through: `copies_step` in `examples/LeaseInvariant.lean` proves its step case, and REASON walks through it. Each wrong claim has a demo, and `omega` fails in each one.

`inFlight + leaders ≤ 1` fails in the `grant` case (`demos/ForgotTheServer.lean`):

{{output 26-state-machines/demos/ForgotTheServer}}

`omega` lists a copy at the server and at most one leader; the claim fixes the rest. A copy at the server and another one elsewhere is two copies, a state no run reaches.

`server + inFlight + leaders = 1` fails in the `drop` case (`demos/ExactlyOneCopy.lean`):

{{output 26-state-machines/demos/ExactlyOneCopy}}

Here the failing state is one grant in flight and nothing else, and a run reaches it. So this claim is false: a dropped grant leaves no copy.

`server ≤ 1 ∧ inFlight ≤ 1 ∧ leaders ≤ 1` fails in three cases (`demos/BoundEachField.lean`): `grant`, `deliver` and `release`.

{{output 26-state-machines/demos/BoundEachField}}

Every failing state keeps each count within its bound and holds two copies of the lease.
:::

## REASON

### The state the proof got stuck on

If you picked "the claim holds in every reachable state, so every step keeps it", you expected the step case to use the reachability of its state. Here is where the proof stops, after `show` ({{lesson 04-04}}):

:::state 26-state-machines/demos/LeaderNotInductive@i7 before

Read it as a state of the lock service. `ih` says the state before the step has at most one leader; `hd`, the guard of `deliver`, says a grant is in flight. The goal, as arithmetic, is false when `s.leaders` is one. Take no copy at the server: the state the arithmetic cannot rule out is one leader and one grant in flight:

```lean
/-- A state with no copy at the server, one grant in flight and one leader. Does it satisfy
`AtMostOneLeader`? Can a run reach it? -/
def cti : Lease := { server := 0, inFlight := 1, leaders := 1 }
```

`decide` shows, in `examples/LeaseInvariant.lean`, that the state satisfies the claim and that one event takes it out:

```lean
theorem cti_inside : AtMostOneLeader cti := by
  unfold AtMostOneLeader
  decide
```

```lean
theorem cti_steps_out : ∃ t, Step cti Act.deliver t ∧ ¬ AtMostOneLeader t := by
  refine ⟨_, Step.deliver cti (by decide), ?_⟩ -- @at o1
  unfold AtMostOneLeader -- @at o2
  decide
```

`unfold` comes first because a `def … : Prop` of your own supplies no procedure for `decide` until it is opened (`demos/DecideNeedsUnfold.lean`).

Be precise about what failed. The goal is true: `hs : Reachable s` is in the context, and no reachable state has a leader and a grant in flight at once. But it does not follow from `ih` and `hd` by arithmetic, because `cti` satisfies both and breaks it. The step case has three facts: `ih` and `hd`, which are arithmetic, and `hs`, a derivation. `omega` uses the first two. To use the third you need a lemma that turns reachability into arithmetic, and proving that lemma is the strengthening.

A **counterexample to induction**, or **CTI**, for a claim is a state that satisfies the claim and has one step to a state that does not. It satisfies the arithmetic hypotheses of the stuck case, `ih` and `hd`, not the whole context: `cti` is not reachable, so it does not satisfy `hs`. Aaron Bradley and Zohar Manna (FMCAD 2007) made the term standard. In {{lesson 11-05}} you called it a bad state; this chapter keeps "bad" for states that break safety.

A CTI need not be a bug: this one is unreachable. If a run reached a CTI, the claim would be false, and the checker of {{lesson 26-02}} would print a trace. No run reaches `cti`: it holds {{fact 26-state-machines/examples/LeaseInvariant#e1 eval}} copies of the lease, the start holds {{fact 26-state-machines/examples/LeaseInvariant#e2 eval}}, and no event adds a copy. The Warm-up turns that into a proof. An unreachable CTI says the claim is too weak to prove by itself.

:::figure I92 caption="What you're looking at: the states of the lease handoff. The claim leaders ≤ 1 holds the reachable states and the CTI; deliver takes the CTI out. Counting copies leaves the CTI outside." misread="an invariant true on reachable states is inductive"

:::fold Write something before opening: the claim is true in every reachable state. Why does the proof care about a state no run reaches?
Because the step case sees the claim's region, not the reachable region inside it. In figure I92, the region `leaders ≤ 1` holds the four reachable states and `cti`. What the stuck case can compute with is `ih` and the guard, and they describe the whole region, `cti` included. The reachable region is smaller, but the proof can only use it by proving something about it, and that is the stronger claim of the next sections.
:::

### Inductive invariants

A claim is an **invariant** when it holds in every reachable state. It is an **inductive invariant** when two things hold:

1. it holds at the start;
2. every step from any state that satisfies it, reachable or not, leads to a state that satisfies it.

Then induction on `Reachable` goes through with no other lemma. To prove safety you want an inductive invariant that also does a third thing:

3. it implies the safety property.

An inductive invariant with the third property is an **inductive strengthening** of the safety property. "At most one leader" passes the first and the third, and fails the second at `cti`.

:::figure I2605 caption="What you're looking at: three nested regions. The start lies inside the invariant, steps from inside stay inside, and the invariant lies inside the safe states. Two states inside it are never reached." misread="an inductive invariant must be exactly the reachable states"

An inductive invariant may hold states no run reaches, as long as no step leads out of it. It does not have to describe the reachable states exactly. You do not need to know which states are reachable at all.

### Strengthen: count every copy

The fix is to prove more. In {{lesson 26-01}} you counted where the lease can be: at the server, in flight, or at a leader. No rule adds a copy: `grant`, `deliver` and `release` move one, and `drop` removes one. So claim that there is at most one copy anywhere:

```lean
/-- Every copy of the lease, wherever it is: at the server, in flight, or held by a leader. -/
def copies (s : Lease) : Nat := s.server + s.inFlight + s.leaders
```

```lean
/-- The stronger claim: at most one copy of the lease exists anywhere. -/
def AtMostOneCopy (s : Lease) : Prop := copies s ≤ 1
```

It holds at the start, `copies_start` in the worked file:

```lean
/-- The start holds one copy. -/
theorem copies_start : AtMostOneCopy start := by
  unfold AtMostOneCopy copies -- @at c0
  decide
```

`cti` holds two copies, so the stronger claim leaves it out; the reveal of commit b showed why the nearby claims fail.

A stronger claim asks more of each step, but it is also a stronger induction hypothesis, as in {{lesson 11-05}}: the step case now starts from "at most one copy in all". The same shape, in code and in mathematics:

:::two-handed code name="the lease copies"
The step case, for every state with at most one copy:

```lean
/-- From any state with at most one copy, every step leads to a state with at most one copy. The
state `s` need not be reachable. -/
theorem copies_step (s t : Lease) (a : Act) (h : AtMostOneCopy s) (ha : Step s a t) :
    AtMostOneCopy t := by
  unfold AtMostOneCopy copies at h ⊢ -- @at c1
  cases ha with
  | grant hg =>
    show (s.server - 1) + (s.inFlight + 1) + s.leaders ≤ 1 -- @at c2
    omega
  | deliver hd =>
    show s.server + (s.inFlight - 1) + (s.leaders + 1) ≤ 1 -- @at c3
    omega -- @at c4
  | release hl =>
    show (s.server + 1) + s.inFlight + (s.leaders - 1) ≤ 1 -- @at c5
    omega
  | drop hd =>
    show s.server + (s.inFlight - 1) + s.leaders ≤ 1 -- @at c6
    omega
```

It never mentions `Reachable`. One `show` per rule writes the state after the step as arithmetic, so `omega` sees the counts instead of a structure literal ({{lesson 26-01}}). The induction then plugs it in:

```lean
theorem copies_reachable (t : Lease) (h : Reachable t) : AtMostOneCopy t := by
  induction h with
  | start => exact copies_start -- @at r1
  | step s u a hs ha ih => exact copies_step s u a ih ha -- @at r2
```
:::

:::two-handed math name="the bag of balls"
A bag starts with one red ball. A move swaps one red ball for two blue ones, or two blue balls for one red. The state is two counts, and the moves are rules, as in the lease handoff:

```lean
inductive Step : Bag → Move → Bag → Prop where
  | split (b : Bag) (h : 1 ≤ b.red) : Step b Move.split { red := b.red - 1, blue := b.blue + 2 }
  | merge (b : Bag) (h : 2 ≤ b.blue) : Step b Move.merge { red := b.red + 1, blue := b.blue - 2 }
```

Claim: the bag never holds two red balls, `AtMostOneRed b := b.red ≤ 1`. It is true, and not inductive. One red and two blue satisfies it, and `merge` gives two red; `examples/BallBag.lean` proves both halves:

```lean
theorem cti_steps_out : AtMostOneRed cti ∧ ∃ c, Step cti Move.merge c ∧ ¬ AtMostOneRed c := by
  refine ⟨?_, _, Step.merge cti (by decide), ?_⟩
  · unfold AtMostOneRed
    decide
  · unfold AtMostOneRed
    decide
```

The strengthening is a quantity no move changes, two for each red ball and one for each blue:

```lean
/-- The quantity no move changes: two for each red ball, one for each blue ball. -/
def weight (b : Bag) : Nat := 2 * b.red + b.blue
```

```lean
/-- Every move keeps the weight at two, from any bag with weight two. -/
theorem weight_step (b c : Bag) (m : Move) (h : weight b = 2) (hm : Step b m c) :
    weight c = 2 := by
  unfold weight at h ⊢
  cases hm with
  | split hr =>
    show 2 * (b.red - 1) + (b.blue + 2) = 2 -- @at w1
    omega
  | merge hb =>
    show 2 * (b.red + 1) + (b.blue - 2) = 2 -- @at w2
    omega
```

Weight two allows at most one red ball. The CTI has weight {{fact 26-state-machines/examples/BallBag#e1 eval}}, so no sequence of moves reaches it. Olympiad training calls this the invariant principle: find a quantity the moves preserve. Here nothing is lost, so the invariant is an equation.
:::

Here is the `deliver` case of `copies_step` before and after its `show`:

:::state 26-state-machines/examples/LeaseInvariant@c3 both

Compare it with the stuck case. The fact about `s` is now `s.server + s.inFlight + s.leaders ≤ 1`; with a grant in flight, it forces no leader. `omega` closes it. Safety is then one step of arithmetic:

```lean
/-- The safety property, for every reachable state. -/
theorem at_most_one_leader (t : Lease) (h : Reachable t) : AtMostOneLeader t := by
  have hc := copies_reachable t h -- @at l1
  unfold AtMostOneCopy copies at hc -- @at l2
  unfold AtMostOneLeader -- @at l3
  omega
```

### Finding a strengthening

A recipe that works on small protocols:

1. Try the induction with the claim you want. If it goes through, stop.
2. Read the stuck case as a state of the system: the CTI.
3. Ask: is the CTI reachable? If a run reaches it, the claim is false; go back to the checker of {{lesson 26-02}} for a trace.
4. If not, ask what is true of every reachable state and false of the CTI. Add it to the claim.
5. Prove the new claim at the start, in every step, and check that it still implies safety. Repeat from 1.

Counting every place a resource can be, as `copies` does, is the usual answer to the fourth question for protocols that pass one thing around.

### When the invariant depends on a phase

Another common answer says something different in each phase of the protocol. `examples/CutoverPhase.lean` models a blue-green cutover: traffic moves from the old version of a service to the new one, through a draining phase that takes no requests; the switch waits until the old version is idle. Safety, `OneVersion`, says that once the new version has served, the old one serves none. It is not inductive (`mixed_steps_out` gives the CTI). The invariant names the phase:

```lean
/-- The invariant says something different in each phase: in the new phase the old version is
idle, and the new version has served only in the new phase. -/
def CutoverInv (s : Cutover) : Prop :=
  (s.phase = Phase.new → s.oldBusy = 0) ∧ (0 < s.newServed → s.phase = Phase.new)
```

Each half is an implication: "if the phase is this one, then the counts say that". An implication whose premise is false is true, with nothing to show: vacuous truth ({{lesson 05-05}}). Here is the `requestOld` case, a request to the old version, after its `show`:

:::state 26-state-machines/examples/CutoverPhase@p3 after

The guard `hp` says the phase is `Phase.old`, so the first half's premise, `s.phase = Phase.new`, is false (two different constructors are never equal): that half holds vacuously, whatever `s.oldBusy + 1` is. The rule leaves the phase and `newServed` alone, so the second half is `h2` itself. `simp_all` combines the two. Nor can the new version's count rise here: only `requestNew` raises it, and its guard needs the new phase.

| Rule | Phase, before → after | Half at stake | What settles it |
|---|---|---|---|
| `requestOld` | old → old | first: `oldBusy` rises | a false premise: the guard says old |
| `requestNew` | new → new | second: `newServed` rises | the guard: the phase is new |
| `finish` | unchanged | first: `oldBusy` falls | `h1` plus `omega` |
| `drain` | old → draining | both: the phase changed | first: a false premise; second: `h2` and the guard rule out `0 < s.newServed` |
| `switch` | draining → new | first: now the new phase | the guard `hb : s.oldBusy = 0` |

Try this shape when the rules are guarded by a mode; the second part of `26-03-st` has you write one such half.

:::fold Write something before opening: write cutover_step case by case, then compare.
```lean
theorem cutover_step (s t : Cutover) (a : Act) (h : CutoverInv s) (ha : Step s a t) :
    CutoverInv t := by
  obtain ⟨h1, h2⟩ := h
  cases ha with
  | requestOld hp =>
    show (s.phase = Phase.new → s.oldBusy + 1 = 0) ∧ (0 < s.newServed → s.phase = Phase.new) -- @at p3
    simp_all -- @at p4
  | requestNew hp =>
    show (s.phase = Phase.new → s.oldBusy = 0) ∧ (0 < s.newServed + 1 → s.phase = Phase.new)
    exact ⟨h1, fun _ => hp⟩
  | finish hb =>
    show (s.phase = Phase.new → s.oldBusy - 1 = 0) ∧ (0 < s.newServed → s.phase = Phase.new)
    refine ⟨fun hn => ?_, h2⟩
    have h0 := h1 hn
    omega
  | drain hp =>
    show (Phase.draining = Phase.new → s.oldBusy = 0) ∧
      (0 < s.newServed → Phase.draining = Phase.new) -- @at p1
    simp_all -- @at p2
  | switch hp hb =>
    show (Phase.new = Phase.new → s.oldBusy = 0) ∧ (0 < s.newServed → Phase.new = Phase.new)
    exact ⟨fun _ => hb, fun _ => rfl⟩
```
:::

:::fold Write something before opening: the claim True passes both obligations. Why is it no help?
`True` is an inductive invariant: it holds at the start, and every step keeps it. But it implies nothing, so it cannot prove safety. Strength alone does not decide whether a claim survives a step: a stronger claim gives the step case a stronger hypothesis and asks it for a stronger conclusion. `True` and the exact set of reachable states are both closed under steps; `leaders ≤ 1`, which lies between them, is not. What you look for is any set of states closed under steps that contains the start and lies inside the safe states.
:::

### Read the error

:::read-the-error 26-state-machines/demos/LeaderNotInductive
- Lean underlines the `omega` in the `deliver` case, line {{fact 26-state-machines/demos/LeaderNotInductive first_error_line}}. The other three cases passed.
- "omega could not prove the goal" means `omega` could not prove the goal from the hypotheses it understood. "A possible counterexample may satisfy the constraints" lists the constraints it had left, with each count as an opaque atom such as `a := ↑s.inFlight` (`omega` works over the integers, so it casts each count); here only that `s.inFlight` is at least one. The leader count is not listed because `ih` and the failed goal fix it at one. Here the constraints describe a real state, `cti`; they need not always.
- The real cause is not `omega`: the claim is too weak, and allows the CTI.
- The fix is to strengthen the claim, here to "at most one copy", and prove it first.
:::

:::paper
Claim: in every reachable state, the server, the network and the leaders hold at most one copy of the lease between them. By induction on how the state was reached. The start holds one copy. Take a state with at most one copy and one step from it, by cases on the rule. A grant moves a copy from the server to the network; a delivery moves one from the network to a leader; a release moves one from a leader to the server; a drop removes one from the network. None adds a copy, so the next state holds at most one. Since leaders are counted among the copies, every reachable state has at most one leader.
:::

:::not-proved
The model is the handoff without expiry, which {{lesson 26-02}} showed breaks "at most one leader". The counting abstraction cannot state "node A leads". The rules are trusted to match the service's code: a network that duplicates a grant is a rule this model does not have, and with it the copy count could grow. Axioms used: {{fact 26-state-machines/examples/LeaseInvariant axioms}}.
:::

:::deeper
A `complete` run of the checker in {{lesson 26-02}} is an inductive invariant written out state by state: the set of states it saw holds the start, every successor of a seen state was seen, and none of them is bad. That is why `complete` can become a proof, given theorems that the search kept every successor. The search lists its states; an inductive invariant describes them with a formula, so it can cover a set too large to list, such as the lock service of the Core exercise, whose request count has no bound.

Finding the formula is the hard part, and the recipe in REASON is the loop that tools automate. Bradley and Manna's paper, and Bradley's later IC3 algorithm (VMCAI 2011, also known as property-directed reachability), run it with a SAT solver: try the induction step, take a CTI from the failed check, generalize it into a clause that rules out a whole family of unreachable states, add the clause, and repeat until the claim is inductive or a real trace appears. Each clause they add is a small piece of what you add by hand when you write `copies`.
:::

:::from-code
An inductive invariant is an assertion you would check on every transition of the state machine, from any state that passes the assertion, not only from the states your tests reach. Randomized and integration tests visit reachable states; the induction step is a unit test over the whole input type of the handler. If a state that passes the assertion breaks it in one step, the assertion is too weak, even if no test ever builds that state.
:::

:::from-math
An inductive invariant is a set of states that contains the initial states and is closed under the transition relation; one that also lies inside the safe set is an inductive strengthening and proves safety. The reachable set is the least set that contains the start and is closed under the transitions, so it lies inside every such set: that is rule induction ({{lesson 08-06}}). This least closed set is the same as the union of the iterates in the from-math note of {{lesson 26-02}}, by the Knaster–Tarski and Kleene fixed-point theorems. The safe set itself is often not closed, which is why it has to be strengthened, as in a classical exercise: the sum of `1/k²` for `k` from 1 to `n` is below 2, and induction on that bound fails, while the stronger bound `2 - 1/n` goes through.
:::

## IN YOUR EDITOR

Open `chapters/26-state-machines/examples/LeaseInvariant.lean` and put the cursor at the end of the `show` line in the `grant` case of `copies_step`, line {{fact 26-state-machines/examples/LeaseInvariant#c2 line}}. The Infoview shows the case before the `show`, with the structure literal Lean builds for the state after the step:

:::state 26-state-machines/examples/LeaseInvariant@c2 before

Move to the next line and the goal is plain arithmetic. Then check this lesson's exercises from the repository root:

```sh
./prove check 26-03
```

Each exercise reports "starter state" until you fill its GAPs. The worked file itself checks clean:

:::expected 26-state-machines/examples/LeaseInvariant

## PRACTICE

**Warm-up** (`26-03-ex1`): prove that no run reaches `cti`. The model and `copies_reachable` are supplied; the statement is locked, and the proof is yours.

**Core** (`26-03-ex2`): a lock service for a job scheduler, with requests, grants, holders and release messages. "At most one holder" is true and not inductive. Write the invariant, prove that it is inductive, and prove that it implies safety. Requests have no bound, so no search can list the reachable states; the induction covers them all.

**Read the proof state** (`26-03-st`, off the clock): a teammate's induction on the same lock service stops in one case. Name the rule, describe the states that break it, and prove that one of them is a CTI. Then, for a job runner with a paused mode, write the half of an invariant that depends on the mode, and prove that it is inductive.

:::exercises

## EXPLAIN IT

Open `chapters/26-state-machines/NOTES.md` (run `./prove notes 26` first if it does not exist yet) and answer the three prompts under 26-03, about the Core exercise `26-03-ex2`.

Compare your answers with "26-03 check your explanation" in `chapters/26-state-machines/HINTS.md`.

## CARDS

```card
id: 26-03-a
q: What is a counterexample to induction (CTI), and is it a bug?
a: A state that satisfies the claim and has one step to a state that does not. It need not be a bug: when no run reaches it, the claim is too weak to prove by induction, and you strengthen it. When a run reaches it, the claim is false.
```

```card
id: 26-03-b
q: What makes a claim an inductive invariant, and what more does it need to prove safety?
a: It holds at the start, and every step from any state that satisfies it, reachable or not, keeps it. To prove safety it must also imply the safety property. It may hold states no run reaches.
```
