---
id: capstone-policy-engine-sessions
tier: capstone
minutes: 120
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Part 3: sessions and revocation

Parts 1 and 2 are about one call: a pack, a request, a decision. A real service also has state. The engine sits behind a **gateway** that keeps track of sessions: a caller logs in and gets a session **token**, a string the caller sends with every call; the caller logs out; or an administrator **revokes** the token, because a laptop was stolen or an employee left. The gateway asks the engine only about calls on an active session.

The property the security team cares about is about every state the gateway can ever be in: **a revoked session is never active**, so a call on it is denied, whatever the pack says. This part states the gateway as a transition system (lesson 26-01), finds out that the safety property is not inductive (lesson 26-03), and proves it with an invariant you write. Then it shows that an older admin console, which let a team revoke a token before it was handed out, breaks the property.

File: `capstones/policy-engine/sessions/Sessions.lean`. It repeats the language of part 1, but only `authorize` is used here.

## Step 1: read the gateway

1. Read the supplied code after the language. `Gate` holds three lists: every token the gateway has handed out (`issued`), the sessions that may make calls (`active`), and the revoked tokens (`revoked`). `Step g e h` says that the event `e` can happen in state `g` and leads to `h`, as `Step` did in lesson 26-01:
   - `login s` hands out the token `s`, which must be **fresh**: never handed out before;
   - `logout s` ends the session `s`;
   - `revoke s` ends the session and puts `s` on the revoked list, for a token the gateway has handed out.
2. `Reach next g` says that some run of the steps `next` reaches `g` from `Gate.start`, where every list is empty; `Reachable` is `Reach Step`. `Safe g` is the safety property. `serve` is the gateway's answer to a call: deny when the session is not active, otherwise what the engine decides.
3. Run a few steps by hand on paper: log in `"t1"`, revoke it, then try to log in `"t1"` again. Which guard stops the second login?

## Step 2: safety is not inductive

4. **`safe_not_inductive`**. The natural proof of "every reachable state is safe" is induction on the run: the start is safe, and every step from a safe state leads to a safe state. The second half is false. Find a **counterexample to induction** (lesson 26-03): a state that is safe, and one step from it that leads to a state that is not. The state you find is not reachable; that is why safety still holds. Write the state as a literal, `{ issued := …, active := …, revoked := … }`, apply the assumption to it and to one step, and show that the result is not safe.

   Ask yourself what is true of every reachable state and false of yours. That is what the invariant has to add.

## Step 3: the invariant

5. **`Inv g`** (region `s1`): a statement about the three lists that every step keeps and that gives `Safe g`. It may use the three lists of the gateway, `Safe`, `∈`, `∀`, `∧` and the other logic connectives: not `Step`, `Reach` or `Reachable`, so the invariant cannot be "the state is reachable". The three theorems that follow decide whether your `Inv` is right, and none of them can be proved for a wrong one: `True` fails `inv_safe`, `False` fails `inv_start`, and `Safe` alone fails `inv_step`, as step 4 showed.
6. **`inv_start`**: the gateway starts in a state that satisfies `Inv`.
7. **`inv_step`**: every step keeps `Inv`. Take the invariant apart with `obtain`, then `cases he` gives one case for each kind of step. A login adds the fresh token to two lists; a revocation moves a token. In each case, `simp at` turns membership in `s :: l` into `s = … ∨ …` and membership in a `filter` into `… ∧ t ≠ s`, and `rcases` with an `rfl` pattern substitutes an equation you split out.
8. **`inv_safe`**: `Inv` gives `Safe`.

Each of these with a hypothesis has a witness after it, on the run "log in `"t1"`": the line that applies the theorem is supplied, and you prove its hypotheses.

## Step 4: safety, and what it means for a call

9. **`safety`**: every reachable state is safe. Induction on the proof `hg` that the state is reachable (lesson 26-01), with `Inv` as the statement carried from step to step, then `inv_safe`.
10. **`safety_witness`**: the state after a login and a revocation is reachable. Build the run, one `Reach.step` per event, each with its `Step`.
11. **`revoked_denied`**: in every reachable state, a call on a revoked session is denied, for every pack and every request. This is the property the security team asked for, stated about the gateway's answer, not about its lists.
12. **`revoked_denied_witness`**: Alice's read on her revoked session is denied, although the pack allows her to read. The hidden checks also prove it on a longer run, from your theorems.

## Step 5: the console that revoked too early

13. **`sloppy_unsafe`**. `SloppyStep` is the same gateway, except that `revoke` has no guard: an administrator can revoke a token the gateway has never handed out. That looked harmless, "block it before anyone gets it". Show that it breaks safety: a run of two events from the start that reaches an unsafe state. Compare the state the run reaches with your counterexample of step 4.

## What the grader checks

The statement lock, the axioms, every witness applies its theorem, every hypothesis used, the vocabulary of `Inv`, and the tactic policy of the software path at the capstone. The hidden checks build a run of four events with two sessions, apply `safety` and `revoked_denied` to it, and apply `inv_step` to a logout.

Not checked here, and not proved: that the gateway in production is this transition system; tokens that expire with time; two gateways that share the revoked list over a network, where a revocation reaches one before the other (lesson 26-04's fencing tokens are the tool there). `DECISIONS.md` asks which of these matter.

## Then write it up

Fill in the part-3 blocks of `templates/STATEMENTS.md`, with your `Inv` in English first, and the rows of `templates/DECISIONS.md` about the gateway. Then go on to `handoff/README.md`.

Done when: `./prove check capstones/policy-engine/sessions` prints "goal met: pass" for `Sessions.lean`.
