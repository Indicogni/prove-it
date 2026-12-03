<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: the policy-engine capstone

Four hints for each part. Open one at a time, and try again after each.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the move or the check the part turns on.
- **Hint 3** gives the first lines, the key lemma or the command whose output is the evidence.
- **Hint 4** says where the full solution is. It never pastes it here.

`./prove hint capstone-policy-engine-engine 2` prints a hint and records the level on your machine (and `-optimizer`, `-sessions`, `-handoff`). Opening hint 3 or 4 means the part is "passed with help". The hints are also in plain view in this file, and nothing records what you read here: name the hints you opened in your `MEMO.md`. It is an honour system, as in every part of the course.

### capstone-policy-engine-engine hint 1
Prove that the engine denies by default, that a forbid that applies always denies, that a permit nothing forbids allows, and that two packs with the same members decide alike. Then show that three other engines each break one of those rules. Start with `anyMatch_iff`: every other proof in the file goes through it.

### capstone-policy-engine-engine hint 2
Every rule is a fact about the two `Bool` answers `authorize` asks for, `anyMatch Effect.forbid r ps` and `anyMatch Effect.permit r ps`. Find each answer from the hypotheses (`anyMatch_iff` in one direction, a helper lemma "no policy applies, so `anyMatch` is `false`" in the other), then `simp [authorize, …]` with those answers. `authorize_perm` is an induction on the proof of `ps ~ qs`, after reducing to `authorize_congr`. Each kill is `intro h`, one pack and request from the file, and `False`.

### capstone-policy-engine-engine hint 3
`anyMatch_iff`: `induction ps with`, and `simp [anyMatch, ih]` in the step. The helper is `anyMatch e r ps = false` from `∀ p ∈ ps, p.effect = e → p.applies r = false`. The kill of `permitWins` uses `pack`, `rootDeletesBilling` and `keepProtected`; the kill of `openByDefault` uses the empty pack; the kill of `firstMatch` uses `[adminAll, keepProtected]` in both orders.

### capstone-policy-engine-engine hint 4
The reference is `solutions/capstones/policy-engine/engine/Authz.lean`. Reading it before you pass marks the part "passed with help".

### capstone-policy-engine-optimizer hint 1
Prove that the simplifier keeps every condition's value and that the whole pass keeps every decision. Then write the test a simplifier must pass to be accepted, and prove that this simplifier passes it.

### capstone-policy-engine-optimizer hint 2
Never induct through the inside of `simplify c`: prove one lemma per helper (`mkNot`, `mkAnd`, `mkOr`, `foldEq`, `foldLe`) by cases on its arguments, and let the induction on `c` cite them. For `spec`, start from soundness and read which wrong simplifiers survive: one of them does nothing at all, and one makes conditions bigger. `Cond.folded` and `Cond.size` are there for you to use.

### capstone-policy-engine-optimizer hint 3
`mkAnd_eval`: `cases c <;> cases d <;> simp [mkAnd, Cond.eval]`. The statement has three clauses joined by `∧`: the value of `opt x.1` on `x.2` equals that of `x.1`; `opt x.1` is folded; it is no bigger than `x.1`. `optimize_equiv` chains `dedup`, `prune` and the map, each as a statement about `anyMatch`.

### capstone-policy-engine-optimizer hint 4
The reference is `solutions/capstones/policy-engine/optimizer/Optimizer.lean`; the wrong simplifiers are in its `mutants/` folder. Reading either before you pass marks the part "passed with help".

### capstone-policy-engine-sessions hint 1
Show that "no revoked session is active" is not kept by every step from every safe state, write the stronger statement that is, prove that the gateway starts in it, that every step keeps it and that it gives safety, and conclude that a call on a revoked session is always denied. Then show a run of the older console that ends unsafe.

### capstone-policy-engine-sessions hint 2
The counterexample to induction is a state where a token is revoked but was never handed out: a login of that token is then allowed, and the session is both active and revoked. No run reaches that state, because `revoke` needs the token to be issued. So the invariant is `Safe g` together with what every reachable state has and that state lacks. In `inv_step`, `cases he` gives the three kinds of step, and the `login` case needs the new half: the fresh token is not on the revoked list. `safety` is an induction on `hg` that carries `Inv`.

### capstone-policy-engine-sessions hint 3
`Inv g` is `Safe g ∧ ∀ s, s ∈ g.revoked → s ∈ g.issued`. `inv_step` starts `obtain ⟨hsafe, hknown⟩ := hi`, then `cases he with`; in each case, `constructor`, `intro t ht hact`, `simp at ht hact`, then `rcases hact with rfl | hact` (or `ht`). The counterexample uses `{ issued := [], active := [], revoked := ["t"] }` and `Event.login "t"`; the sloppy run is `Event.revoke "t"` from the start, then `Event.login "t"`. `safety` starts `apply inv_safe`, then `induction hg with`.

### capstone-policy-engine-sessions hint 4
The reference is `solutions/capstones/policy-engine/sessions/Sessions.lean`. Reading it before you pass marks the part "passed with help".

### capstone-policy-engine-handoff hint 1
Write what a slice must do so that the engine can use it in place of the whole pack, prove it for the team's slice, and show that the agent's slice, which meets the first draft of the contract, gets a real request wrong. Then decide whether the reply ships, and say why with a command.

### capstone-policy-engine-handoff hint 2
The draft says only that what the slice keeps is acceptable: it is sound, in lesson 22-04's word. It never says that the slice keeps everything the decision needs. A slice that drops a forbid turns a deny into an allow. For the verdict, the reply meets the draft, so the command that shows a "no" is the one that checks the reply against the contract you would sign.

### capstone-policy-engine-handoff hint 3
The missing clause is `authorize (sl x.1 x.2.action) x.2 = authorize x.1 x.2`. The agent's index has no key for a wildcard: look at what `ActionScope.names` returns for `ActionScope.any`, and at which of the pack's forbids has that scope. The evidence is `./prove ai-check capstones/policy-engine/impl/agent-handoff/PolicySlice.lean --against` your copy of the contract.

### capstone-policy-engine-handoff hint 4
The protected answers are `solutions/capstones/policy-engine/handoff/VERDICTS.toml` and `ANSWERS.toml`, and the proofs are in `solutions/capstones/policy-engine/handoff/SliceSpec.lean`. Reading them before you pass marks the part "passed with help".
