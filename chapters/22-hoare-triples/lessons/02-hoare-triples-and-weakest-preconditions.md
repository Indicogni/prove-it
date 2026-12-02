---
id: 22-02
title: Hoare triples and weakest preconditions
minutes: 40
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
lab_model: 22-hoare-triples/examples/ChargeCapped
figures: [I35, I77, I2204]
recall: [22-01-a, 05-05-a, 09-02-a]
skills: [intent, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `exec` returns and what `none` means ({{lesson 22-01}}), what a theorem with clashing hypotheses tells you ({{lesson 05-05}}), and the two halves of a sort's specification ({{lesson 09-02}}). The last two matter most today. This lesson meets both again, as contracts on programs.

## COMMIT

In {{lesson 22-01}} you ran `charge`, the payment program, on one payment at a time. This lesson makes promises about every payment. A **Hoare triple** is such a promise. It has three parts: a **precondition** P, a condition on the state before the program; a program c; and a **postcondition** Q, a condition on the state after it. Read it "the triple P, c, Q". It says: every run of c that starts in a state meeting P, and finishes, ends in a state meeting Q. The chapter writes it `Triple P c Q`. The name honours Tony Hoare, who introduced such triples in 1969. <!-- lint-allow: number reason=a publication year -->

Here is a triple about `charge` that Lean accepts. Its precondition asks for an amount below zero; its postcondition says the total is one million cents. `fun s => s.amount < 0` is the condition "the amount of the state `s` is below zero", written as a function from states to propositions.

```lean
theorem charge_million :
    Triple (fun s => s.amount < 0) charge (fun s => s.total = 1000000) := by
```

```commit
id: a
kind: choice
prompt: Lean accepts `charge_million`. What does it tell you about the payment program?
choice: x | Nothing: the promise covers no payment at all. | correct
choice: y | That a payment with a negative amount ends with a total of one million. | misc=M60
choice: z | That `charge` follows the fee rule: Lean checked it against the contract. | misc=M75
choice: w | That Lean ran `charge` on some payments, and each one met the promise. | misc=triple-runs-program
feedback: x | Right. `amount` is a `Nat`, a natural number, so no state meets `s.amount < 0`, and the promise covers no run at all. LAB shows the build and REASON the habit that catches it.
feedback: y | The postcondition is promised only for states that meet the precondition. No payment does, so the promise is about no payment, and it would hold for any total you wrote.
feedback: z | A contract checks the program against what it says, not against the rule you had in mind. This one says something only about payments with a negative amount, and there are none.
feedback: w | A triple is a statement about every run; its proof never runs the program. Lean checked a proof that covers all start states at once, and here "all" turns out to be none.
```

The second question is about the backward step this lesson is named for. The last statement of `charge` is `total := amount + fee`. After it, you want `total ≤ amount + 500`.

```commit
id: b
kind: choice
prompt: What must hold just before `total := amount + fee`, so that `total ≤ amount + 500` holds just after it?
choice: x | `amount + fee ≤ amount + 500`: the new total, put where the bound says total. | correct
choice: y | `total = amount + fee`: the fact that the assignment makes true. | misc=wp-forward
choice: z | `fee = 0`: the safest fee, with the most room under the bound. | misc=wp-strongest
choice: w | `total ≤ amount + 500`: the assignment passes the condition through. | misc=wp-unchanged
feedback: x | Right. After the assignment, `total` is whatever `amount + fee` was before it, so the bound holds after exactly when `amount + fee ≤ amount + 500` holds before. That is `fee ≤ 500`.
feedback: y | That is true after the assignment, not a condition before it: it runs the statement forward. The question goes the other way, from the promise at the end back to what the start must satisfy.
feedback: z | `fee = 0` is enough, but it is not what must hold: a fee of 300 also ends under the bound. The condition asked for lets in every state that works, not only the safest one.
feedback: w | The old `total` is about to be overwritten, so a condition on it says nothing about the new one. A start with `total` at 0 and a fee of 900 meets it and ends above the bound.
```

## LAB

:::lab proof-theater model=22-hoare-triples/examples/ChargeCapped caption="What you're looking at: ChargeCapped.lean stepped by Lean. The chapter's own definitions come first, with their proofs; this lesson's proof, charge_capped, is the last one in the declaration menu."
Watch Lean prove a triple that does say something: no customer pays more than the amount plus 500 cents. Pick `ChargeCapped.charge_capped` in the declaration menu, the last entry. Its first line, `apply triple_of_wp`, turns the triple into one condition on the start state, `wp charge Q s`, where `wp` is the "what must hold before" of commit b, computed for the whole program. Step through, and before each step predict which part of the goal changes. At `simp only [charge, wp]`, find the place where `total` used to be.
:::

Commit a first. `demos/EmptyPrecondition.lean` holds `charge_million` with its proof.

:::reveal a
Nothing. `amount` is a `Nat`, so `s.amount < 0` is false for every payment, and the triple talks about no run of `charge`. Lean accepted it because it is true: there is no counterexample, since there is no payment to try.
:::

:::built-but 22-hoare-triples/demos/EmptyPrecondition prompt="The file builds green. What did Lean check, and is there a payment the triple talks about?"
Lean checked that every finished run from a state meeting the precondition ends in a state meeting the postcondition. There is no such state. The demo's proof ends with `omega`, which had the hypothesis `s.amount < 0` to work from, and that hypothesis is impossible for a `Nat`; the postcondition never mattered. A green build tells you the triple is true. It does not tell you the triple is about any payment.
:::

:::misconception M60 src=chapters/22-hoare-triples/demos/EmptyPrecondition.lean
A triple promises something only for the start states that meet its precondition. When no state meets it, the triple holds for every program and every postcondition. The defence is the witness from {{lesson 05-05}}: one concrete state that meets the precondition.
:::

:::reveal b
`amount + fee ≤ amount + 500`, which is `fee ≤ 500`. In the lab, the state after `simp only [charge, wp]` has `s.amount + …` where the postcondition had `s.total`: every assignment put its expression in for the variable it sets. REASON proves the one-statement version as `wp_totalStep`.
:::

## REASON

### From one run to every run

If you picked "a total of one million" in commit a, you read a triple as a fact about payments. It is a promise about runs, and the promise is only as large as the set of start states it covers.

An `#eval` checks one start state with one budget: `exec 4` on a payment of 2000 cents returns {{fact 22-hoare-triples/examples/ChargeCapped#run4 eval}}. A triple covers every start state that meets P and every budget. Here is the chapter's definition:

```lean
/-- `Triple P c Q`: every run of `c` that starts in a state meeting `P` and finishes within some
budget ends in a state meeting `Q`. It says nothing about runs that never finish. -/
structure Triple {σ : Type} (P : σ → Prop) (c : Cmd σ) (Q : σ → Prop) : Prop where
  holds : ∀ fuel s s', P s → exec fuel c s = some s' → Q s'
```

`σ` is the type of states, here `Payment`. The structure has a single field, `holds`, and that field is a proof. Read it aloud: for every budget `fuel`, every start state `s` and every end state `s'`, if `s` meets P and the run of `c` from `s` with a budget of `fuel` ends in `s'`, then `s'` meets Q. Wrapping the statement in a one-field structure gives it a name of its own: goals show `Triple P c Q` instead of the long `∀`, a proof starts with `constructor`, and given `h : Triple P c Q`, `h.holds` takes the promise back out.

The words "and finishes" matter: a run that never ends produces no `s'`, so the triple says nothing about it. This reading is called **partial correctness**: if the program finishes, the result is right. **Total correctness** adds that it does finish; {{lesson 22-03}} shows the difference at a loop.

:::figure I35 caption="What you're looking at: a triple drawn as start states, the program and end states. A region marks P, another marks Q; frames 2 and 3 empty P and fill Q; frame 4 is the weakest precondition." misread="a verified triple is always a strong result"

### Two ways to prove a triple

You could prove a triple straight from that definition, following every run through `exec`. The budget makes that long: every budget too small to finish needs its own lines, as the deeper section "The fee cap, proved from the definition" shows.

:::deeper The fee cap, proved from the definition
`examples/ChargeCappedByRuns.lean` proves the same triple as the lab with no help: `constructor` opens the record, `rcases` takes the budget apart, and `split at` follows each `match` and `if` inside `exec`.

```lean
theorem charge_capped_by_runs :
    Triple (fun _ => True) charge (fun s => s.total ≤ s.amount + 500) := by
  constructor
  intro fuel s s' _ hexec
  rcases fuel with _ | _ | _ | _ | fuel
  all_goals simp only [charge, exec] at hexec
  · cases hexec
  · cases hexec
  · cases hexec
  · split at hexec
    · next s₁ hs₁ =>
      split at hs₁ <;> cases hs₁
    · cases hexec
  · split at hexec
    · next s₁ hs₁ =>
      cases hexec
      split at hs₁
      · cases hs₁
        simp only
        omega
      · next h =>
        cases hs₁
        simp only
        simp at h
        omega
    · cases hexec
```

Most of these lines deal with the budget, not with fees. A program with a loop would need an induction on the budget as well. The weakest precondition moves that work into one theorem, proved once for every program.
:::

The other way never looks at a run. Ask instead: which start states are safe? Carry the promise backward, from the end of the program to its start, one statement at a time.

### Carry the promise backward

A condition A is **weaker** than a condition B when every state that meets B also meets A: `amount ≤ 100000` is weaker than `amount ≤ 2000`, because it lets in more states. The **weakest precondition** of a program c and a postcondition Q is the weakest condition that still makes the promise hold: the set of all start states from which every finished run ends in Q, the largest set of safe start states. Weakest means largest; frame 4 of figure I35 draws it.

The chapter computes that set with a Lean function, `wp c Q`, read "weakest precondition", one line per kind of statement:

```lean
def wp {σ : Type} : Cmd σ → (σ → Prop) → σ → Prop
  | Cmd.skip, Q => Q
  | Cmd.assign f, Q => fun s => Q (f s)
  | Cmd.seq c₁ c₂, Q => wp c₁ (wp c₂ Q)
  | Cmd.ite t c₁ c₂, Q => fun s => if t s then wp c₁ Q s else wp c₂ Q s
  | Cmd.loop t c, Q => fun s => ∀ fuel s', exec fuel (Cmd.loop t c) s = some s' → Q s'
```

- **An assignment substitutes.** After `assign f`, the state is `f s`, so Q holds afterwards exactly when `Q (f s)` holds before. Before `total := amount + fee`, the promise `total ≤ amount + 500` becomes `amount + fee ≤ amount + 500`.
- **A sequence composes, backward.** For `c₁` then `c₂`, first carry Q back through `c₂`, then carry the result back through `c₁`.
- **A branch splits.** Before an `if`, the condition is one case per branch.
- **A loop restates the question.** Its line gives you nothing to compute; {{lesson 22-03}} handles loops with an invariant.

:::fold Write something before opening: why does wp run backward, when the program runs forward?
The promise is about the end. Going forward, you would have to track every state each statement could produce. Going backward, each statement turns one condition into another condition, and an assignment does it by a single substitution. At the start you have one condition on the start state, and no run to follow.
:::

Here is that computation for `charge`, a statement at a time:

:::figure I77 caption="What you're looking at: the fee bound carried backward through the three statements of charge, one frame per statement, ending at a condition on the amount alone." misread="Hoare logic runs the program"

Why is computing backward legitimate? `wp_sound` says the computed condition is safe: a state meeting `wp c Q` ends, after any finished run, in a state meeting Q.

```lean
theorem wp_sound {σ : Type} (c : Cmd σ) (Q : σ → Prop) (fuel : Nat) (s s' : σ)
    (hwp : wp c Q s) (hexec : exec fuel c s = some s') : Q s' := by
```

:::deeper Why wp_sound holds
An induction on the budget. With a budget of 0 there is no finished run, so there is nothing to show. With a budget of `fuel + 1`, take the statement apart. `skip` and an assignment: the run ends in `s` or `f s`, and `wp` was defined as Q of exactly that state. A sequence: the run of `c₁` ends in a middle state `s₁`, and the hypothesis for the smaller budget, used once for `c₁` with the postcondition `wp c₂ Q`, says `s₁` meets `wp c₂ Q`; used again for `c₂` from `s₁`, it gives Q. A branch: split on the test, and the `wp` of the branch taken is the one the hypothesis needs. A loop: its line of `wp` says "every finished run ends in Q", which is the claim itself. The proof in `demos/TinyLang.lean` follows these cases line by line.
:::

:::deeper The other half: wp is the largest
"Weakest" means largest, and `wp_sound` is only half of it: the computed condition is safe. The other half says it contains every safe start state: a state from which every finished run ends in Q meets `wp c Q`. `wp_complete` in `demos/TinyLang.lean` proves it, and together the two give `Triple P c Q ↔ ∀ s, P s → wp c Q s` (`triple_iff_wp`). This half needs one more fact. In a sequence, the runs of `c₁` and `c₂` may finish with different budgets, and gluing them into one run of the sequence needs `exec_mono` from {{lesson 22-01}}: more budget never hurts. For a single assignment no gluing is needed, and `22-02-ex2m` asks you to prove that case yourself.
:::

The exercises need only the first half, packaged as `triple_of_wp`: to prove `Triple P c Q`, show that every state meeting P meets `wp c Q`.

```lean
theorem triple_of_wp {σ : Type} (P Q : σ → Prop) (c : Cmd σ) (h : ∀ s, P s → wp c Q s) :
    Triple P c Q := by
  constructor
  intro fuel s s' hP hexec
  exact wp_sound c Q fuel s s' (h s hP) hexec
```

### Cutting a program in two

`wp` of a sequence carries Q through both statements at once. To cut a program in two instead, prove each half on its own and choose the condition in the middle, use `seq_rule`, also in `demos/TinyLang.lean`:

```lean
theorem seq_rule {σ : Type} (P R Q : σ → Prop) (c₁ c₂ : Cmd σ)
    (h₁ : Triple P c₁ R) (h₂ : Triple R c₂ Q) : Triple P (Cmd.seq c₁ c₂) Q := by
```

Read it aloud: P before `c₁`, R in the middle, Q after `c₂`. If `c₁` takes P to R and `c₂` takes R to Q, then `c₁` followed by `c₂` takes P to Q. The triples chain because they share R.

:::figure I2204 caption="What you're looking at: three panels, before, middle and after, with P, R and Q; c₁ runs from P into R and c₂ from R into Q, so the sequence runs from P into Q." misread="any two triples about c₁ and c₂ chain, whatever their middle conditions"

In a proof you write `apply seq_rule _ R _`, with your middle condition in place of R. Lean reads P, Q, `c₁` and `c₂` off the goal; the hypotheses `h₁` and `h₂` become two goals, `Triple P c₁ R` and `Triple R c₂ Q`. {{lesson 22-03}} cuts the request-ID search this way, with the loop's invariant as R.

### The fee cap, proved

This is the proof from the lab:

```lean
theorem charge_capped :
    Triple (fun _ => True) charge (fun s => s.total ≤ s.amount + 500) := by
  apply triple_of_wp -- @at c1
  intro s _ -- @at c2
  simp only [charge, wp] -- @at c3
  split -- @at c4
  · omega -- @at c5
  · next hfee =>
    simp at hfee -- @at c6
    omega -- @at c7
```

After `apply triple_of_wp`, the goal is the hypothesis `h` of `triple_of_wp`, a condition on every start state:

:::state 22-hoare-triples/examples/ChargeCapped@c1 after

After `intro s _`, the goal is `wp charge Q s`. `simp only [charge, wp]` unfolds the program and the function `wp` together, and Lean does the substitutions of the figure:

:::state 22-hoare-triples/examples/ChargeCapped@c3 after

Every `fee` is gone; the first statement's expression stands in its place. The condition carries `decide (…) = true`, the `Bool` form of the test ({{lesson 22-01}}). `split` makes one goal per branch, {{fact 22-hoare-triples/examples/ChargeCapped#c4 goals_after}} in all. In the capped branch the goal no longer mentions the fee, and `omega` closes it. In the other branch the hypothesis still carries the wrapper, which `omega` cannot read; `simp at hfee` removes it:

:::state 22-hoare-triples/examples/ChargeCapped@c6 after

Now `omega` closes it.

:::fold Write something before opening: `simp at hfee` removed `decide (…) = true`. Which fact did it use?
The library states it as a lemma, `decide_eq_true_eq`: `decide p = true` is `p` (its `#check` card is in `demos/CheckCards.lean`). The course has not introduced it yet, so your exercises unwrap the hypothesis with `simp at h`, as here. `demos/FeeBoundWrong.lean`, below, names it in its `simp only` list instead.
:::

### When the promise is wrong

A teammate writes the bound as 400 cents. `demos/FeeBoundWrong.lean` puts `decide_eq_true_eq` in the `simp only` list, so its conditions arrive without the wrapper:

:::state 22-hoare-triples/demos/FeeBoundWrong@w1 after

:::read-the-error 22-hoare-triples/demos/FeeBoundWrong
- Lean underlines the first `omega`, on line {{fact 22-hoare-triples/demos/FeeBoundWrong first_error_line}}: the capped branch. The second `omega`, in the other branch, fails as well.
- "a possible counterexample may satisfy the constraints" lists facts about two names omega made up. `b` is the amount and `a` is `↑(s.amount * 3) / 100`, the uncapped fee (`↑` is read "cast": omega works over the integers). `-99 ≤ 100*a - 3*b ≤ 0` says that `a` is 3 percent of `b`, rounded down: `a = ⌊3b/100⌋` means `100a ≤ 3b < 100a + 100`, and subtracting `3b` throughout gives `-99 ≤ 100a - 3b ≤ 0`. `a ≥ 501` is the branch's own condition.
- The cause is the bound, not the program: in the capped branch the fee is 500, and 500 cents never fits under 400. The second message describes fees from 401 to 500, which break it too. One concrete payment: the demo runs 20000 cents, and gets {{fact 22-hoare-triples/demos/FeeBoundWrong#w2 eval}}, a total more than 400 above the amount.
- The fix is the bound 500, as in `charge_capped`. If the business rule really is 400, the cap in the program is what changes. Lean cannot tell you which one you meant.
:::

### The witness and the kill

Commit a's triple was true and said nothing. The habit from {{lesson 05-05}} catches it: before you trust a triple, find one state that meets its precondition. For `charge_million` there is none, and the demo proves that:

```lean
theorem charge_million_no_witness : ¬ ∃ s : Payment, s.amount < 0 := by
  rintro ⟨s, h⟩
  omega
```

For a triple that does say something, the witness uses the triple on one start state. That takes two proofs: that this state meets P, and that the run from it finishes. Where no state meets P, the first proof cannot exist, so no witness can be written. Here is one for `charge_capped`, from `examples/ChargeCappedWitness.lean`, on the large payment of {{lesson 22-01}}:

```lean
theorem charge_capped_witness :
    ({ amount := 50000, fee := 500, total := 50500 } : Payment).total
      ≤ ({ amount := 50000, fee := 500, total := 50500 } : Payment).amount + 500 := by
  apply charge_capped.holds 4 { amount := 50000, fee := 0, total := 0 } -- @at w1
  · trivial
  · decide
```

The `apply` line names the budget and the start state of `charge_capped.holds`; Lean reads the end state off the goal. The two proofs are the goals left: {{goals 22-hoare-triples/examples/ChargeCappedWitness@w1}}. `trivial` proves `True`, and `decide` runs the program. The Core exercise ends with a witness of the same shape.

A contract can also fail the other way: true, and rejecting nothing. `Triple (fun _ => True) c (fun s => s.total ≥ 0)` holds for every program `c` over `Payment`, since every `Nat` is at least zero. `demos/WeakPostcondition.lean` proves it for `charge` and for `chargeNothing`, which sets the total to zero and stops, and proves this lesson's fee bound for `chargeNothing` too:

:::expected 22-hoare-triples/demos/WeakPostcondition

:::misconception M75 src=chapters/22-hoare-triples/demos/WeakPostcondition.lean
A triple checks the program against the postcondition you wrote, not against what you meant. A postcondition that every state meets passes every program, and the fee bound passes a program that charges nothing. The test from {{lesson 12-04}} applies to contracts: name a wrong program, and check that the postcondition rejects it.
:::

That test is the second half of the habit, the kill. A promise about what the customer pays does reject `chargeNothing`: `examples/ChargeNothingKilled.lean` proves that `charge` keeps it and that `chargeNothing` breaks it:

```lean
theorem chargeNothing_killed :
    ¬ Triple (fun _ => True) chargeNothing (fun s => s.amount ≤ s.total) := by
  intro h -- @at k1
  have hrun : 2000 ≤ 0 :=
    h.holds 1 { amount := 2000, fee := 0, total := 0 } { amount := 2000, fee := 0, total := 0 }
      trivial rfl
  omega
```

Read `h.holds` argument by argument: the budget `1`; the start, a 2000-cent payment; the end, the same payment with the total still 0; `trivial`, a proof of the precondition `True`; and `rfl`, a proof that this run ends in that end. Out comes the postcondition at the end, `2000 ≤ 0`, which `omega` refutes. One finished run refutes a triple.

### Substitution is a preimage

The same backward step, once on the payment and once on numbers.

:::two-handed math name="the preimage"
`collatzOdd` is the odd step of the Collatz map, `x := 3 * x + 1`. Before it, "x is even" is a condition on the old `x`:

```lean
theorem wp_collatzOdd (s : Reg) :
    wp collatzOdd (fun s => s.x % 2 = 0) s ↔ s.x % 2 = 1 := by
  simp only [collatzOdd, wp] -- @at q1
  omega
```

For an assignment `f`, `wp` is the preimage f⁻¹(Q), the set of states that `f` sends into Q. Here the preimage of the even numbers under x ↦ 3x + 1 is the odd numbers.
:::

:::two-handed code name="the fee cap"
`totalStep` is the last statement of `charge`. Before it, the promise about the total is a condition on the fee alone:

```lean
theorem wp_totalStep (s : Payment) :
    wp totalStep (fun s => s.total ≤ s.amount + 500) s ↔ s.fee ≤ 500 := by
  simp only [totalStep, wp] -- @at p1
  omega
```

So the statements before `totalStep` have one job for this promise: leave the fee at most 500. That is the cap's job.
:::

:::paper
The fee cap, as you would write it. Let a payment have amount a. The program sets the fee to f = ⌊3a/100⌋, then caps it, then sets the total to a plus the fee. Case 1: f > 500. The cap sets the fee to 500, and the total is a + 500, which is at most a + 500. Case 2: f ≤ 500. The fee stays f, and the total is a + f ≤ a + 500. In both cases the total is at most a + 500, for every amount a.
:::

:::not-proved
`charge_capped` is about `charge`, a model of the fee rule written in the chapter's tiny language, and about the meaning `exec` gives it. Amounts are `Nat` cents: no negative amounts, no overflow, and division rounds down. The payment service you deploy is other code, in another language; nothing here connects the two. As a partial-correctness triple, it says nothing about a run that never finishes (`charge` has no loop). Axioms of the worked file: {{fact 22-hoare-triples/examples/ChargeCapped axioms}}.
:::

:::from-code
`wp` is symbolic execution run backward. Where a symbolic executor pushes a formula for the state forward and collects path conditions, `wp` pulls the property back and gets one condition per path. Preconditions and postconditions are the contracts of design by contract (`requires` and `ensures`), stated for every input instead of checked at run time.
:::

:::from-math
`wp c` is a predicate transformer: it sends a postcondition Q to a precondition, by preimage for an assignment, a case split for a branch and composition in reverse order for a sequence, `wp (c₁ ; c₂) = wp c₁ ∘ wp c₂`. `triple_iff_wp` reads as an inclusion: the triple holds exactly when P ⊆ wp c Q. `seq_rule` is Hoare's rule of composition, {P} c₁ {R}, {R} c₂ {Q} ⟹ {P} c₁; c₂ {Q}.
:::

:::deeper Weakest liberal precondition
Hoare's paper (1969, after Floyd 1967) gave proof rules for triples. Dijkstra (1975) computed with predicate transformers instead, and named two: wp(c, Q), the states from which c is sure to stop in Q, and wlp(c, Q), the weakest liberal precondition, the states from which c, if it stops, stops in Q. The chapter's `wp` ignores runs that never finish, so it is Dijkstra's wlp. On loop-free code the two agree, because every run finishes. They differ at a loop: `spin`, which loops forever, has wlp equal to every state and wp equal to no state. {{lesson 22-03}} returns to this.
:::

## IN YOUR EDITOR

Open `chapters/22-hoare-triples/examples/ChargeCapped.lean` and put the cursor at the end of the `simp only [charge, wp]` line, line {{fact 22-hoare-triples/examples/ChargeCapped#c3 line}}. The Infoview shows:

:::state 22-hoare-triples/examples/ChargeCapped@c3 after

Move the cursor to the line before and compare: the goal `wp charge (…) s` turns into the `if` with every `fee` and `total` substituted. Then check this lesson's exercises from the repository root:

```sh
./prove check 22-02
```

To check the worked file on its own, run `./prove check chapters/22-hoare-triples/examples/ChargeCapped.lean`. You should see:

:::expected 22-hoare-triples/examples/ChargeCapped

## PRACTICE

**Warm-up** (`22-02-ex1`): a refund handler grants what was asked, but never more than what was paid. Prove it never refunds more than the payment. The first two lines are supplied; the rest follows the shape of `charge_capped`.

**Core, code** (`22-02-ex2`): a checkout takes a coupon off the subtotal, picks a shipping fee and adds it. Prove its promise for every order whose coupon is at most the subtotal, then finish its witness: one real order the promise speaks about.

**Core, math** (`22-02-ex2m`): prove the half of "weakest" that holds for every assignment, then finish its witness, where the triple is the odd step of the Collatz map.

Do either Core variant; both count.

**Read the proof state** (`22-02-st`, off the clock): a retry policy counts an attempt, then sets its wait. Read the state after `simp only`, say which assignment `wp` processed first, working backward, then finish the proof.

**AI** (`22-ai1`, off the clock): an assistant verified a contract for the refund rule of the Warm-up, with a precondition built from two of the service's checks, and the file builds. Decide whether the contract says anything, with a witness hunt as your evidence, then prove an honest contract.

:::exercises

## EXPLAIN IT

Open `chapters/22-hoare-triples/NOTES.md` (run `./prove notes 22` first if it does not exist yet) and answer the three prompts under 22-02, about the Core exercise you did (`22-02-ex2` or `22-02-ex2m`).

Compare your answers with "22-02 check your explanation" in `chapters/22-hoare-triples/HINTS.md`.

## CARDS

```card
id: 22-02-a
q: Which direction does `wp` flow through a program, and what does an assignment do to the postcondition?
a: Backward, from the end of the program to its start. An assignment `x := e` substitutes: the condition before it is the postcondition with `e` put in for `x` (`wp (Cmd.assign f) Q` is `fun s => Q (f s)`).
```

```card
id: 22-02-b
q: A triple has the precondition `n < 0`, where `n` is a `Nat`. What does it prove?
a: Nothing about any run. No state meets the precondition, so the triple holds for every program and every postcondition. Look for a witness, a state that meets the precondition, before you trust a triple.
```
