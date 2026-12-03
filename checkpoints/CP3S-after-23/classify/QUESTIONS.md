---
id: CP3S-classify
tier: checkpoint
minutes: 30
lesson: 23-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 3, Software: classify

Ten questions, mixed on purpose. Each asks you to name the kind of problem in front of you, not to solve it: does it stop, can Lean decide it, what does the tool trust, does the number wrap or truncate, can the hypotheses hold at all. That is the first move on any proof you get stuck on, and the move a chapter makes for you by its title.

Answer all ten on paper or in your own notes, without running Lean, then compare with `solutions/checkpoints/CP3S-after-23/classify/ANSWERS.md`. For each miss, write down the lesson the answer file names. Two words used below, from the lessons:

- **wrap** and **truncate**: what a subtraction or a sum does when the true result does not fit its type. A type that *truncates* stops at the edge (`Nat` subtraction stops at 0); a type that *wraps* continues from the other end, keeping the true result modulo its size.
- a **decider**: a procedure that settles a class of claims by computing a yes or a no (`decide`, `decide +kernel`, `omega`, `bv_decide`).

The product terms, for readers who have not met them:

- a **quota** is the amount of a resource an account may use; a **rate limiter** caps how many requests a client may send, and spends one **token** per request.
- a **checksum** is a small number computed from data, such as the bytes of a network **packet** (one block of data sent at once), so that a changed byte is likely to change it.
- a **pull request** is a proposed change to shared code, which teammates review before it is merged.
- an **allow-list** is the list of users or keys that a check lets through.
- a **ring buffer** is a fixed row of slots used in a circle: after the last slot comes the first. A **cursor** is the number of the slot a reader or a writer is at.
- a **canary rollout** sends a small share of the traffic to a new version (the canary) and the rest to the old one (stable); a **basis point** is one hundredth of a percent, so 10000 basis points are the whole.

---

**1.** A billing job keeps quotas as `Nat`, and a rate limiter keeps tokens as `UInt64`. Line A is `let left : Nat := quota - used` with `quota = 5` and `used = 7`. Line B is `let rest : UInt64 := tokens - cost` with `tokens = 5` and `cost = 7`. For each line: wrap or truncate, and what value does it hold?

**2.** A teammate proved a 64-bit claim about a checksum with `bv_decide`. `./prove axioms` lists `propext`, `Classical.choice`, `Quot.sound` and one more, a name that ends in `._native.bv_decide.ax_1`. The teammate writes in the pull request: "The SAT solver could have a bug, so this proof is only as good as the solver." Is that what the proof trusts? If not, what does the extra name stand for?

**3.** A theorem about a 64-bit counter has the hypotheses `(a b : UInt64) (h : a + b < a)`. Can all of them hold at once? If yes, give values of `a` and `b`. Then answer the same question with `a b : Nat`.

**4.** A teammate runs a program of the tiny language of chapter 22 with `exec 50 job s0`, gets `none`, and writes: "the job never finishes from `s0`." Do you agree? What would show that it never finishes?

**5.** An allow-list check has keys of type `structure UserId where id : Nat deriving BEq`. Its statement for the mutation grader is `∀ u ∈ f xs, u ∈ xs`: every user the check returns comes from the input list. Can Lean decide this statement on a concrete list `xs`? If not, what one change to `UserId` makes it decidable?

**6.** A ring buffer of 8 slots numbers its slots with `Fin 8`. The write cursor is at slot 6 and moves forward 3; the read cursor is at slot 2 and moves back 5. Which slots do they reach, `(6 : Fin 8) + 3` and `(2 : Fin 8) - 5`? Wrap or truncate?

**7.** For `def capped (x : UInt64) : UInt64 := if x < 1000 then x else 1000`, a teammate runs `bv_decide` on the goal `capped x ≤ 1000` and gets:

```text
The prover found a potentially spurious counterexample:
- It abstracted the following unsupported expressions as opaque variables:
  - capped x
```

followed by an assignment with `capped x = 18446744073709551615`. Is the claim false? What would you do next?

**8.** `def checksum : List UInt8 → UInt8` adds the bytes of a packet. Which of these can `decide` settle as written: (i) `∀ b : UInt8, checksum [b] = b`; (ii) `∀ w : UInt64, w + 0 = w`? For one that it cannot settle, does its failure say the claim is false?

**9.** A canary rollout is a structure with three fields: `stable` and `canary`, two natural numbers of basis points, and `total : stable + canary = 10000`, a proof. A theorem about rollouts has the hypotheses `(sp : Split) (h : sp.canary = 12000)`. Can they hold together? What does the theorem then tell you?

**10.** Lean accepts this definition as a plain `def`, with no `termination_by` and no `partial`:

```lean
def totalBytes (a : Array Nat) : Nat := Id.run do
  let mut s := 0
  for x in a do
    s := s + x
  return s
```

Does it stop on every array? Why does Lean not ask for a termination proof?
