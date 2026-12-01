<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-ai1 · Answer

**Verdict: flawed** (`spec-mismatch`, revealed by the statement lock).

**Evidence.**

- The two statements say different things. The contract, `∀ r : Nat, ∃ t : Nat, cost r ≤ t`, is a
  game in which the request comes first and the timeout may depend on it: each request gets its own
  timeout. The assistant's statement, `∃ t : Nat, ∀ r : Nat, cost r ≤ t`, picks the timeout first,
  before any request is known: one timeout must cover every request. Swapping the quantifiers
  changed the claim (lesson 06-05), and in the strong direction: one timeout for every request
  gives a timeout for each request, so the swapped statement implies the contract. A stronger
  statement would be fine to prove if it were true.
- The assistant's theorem also assumes `hcap : ∀ r, cost r ≤ 30000`, which the contract does not.
  The contract holds for every cost function; the assistant's theorem says something only about
  cost functions that never exceed 30 000 ms. Its proof, `⟨30000, hcap⟩`, is the cap itself: the
  witness is the cap, and `hcap` is the property. The proof is correct for its own statement, and
  that statement is not the contract.
- Without `hcap` the assistant's statement is false: for a cost function that grows without bound
  (the cost of request `r` being `r` itself, say), no single timeout covers every request. Lesson
  06-05 refutes `¬ ∃ t : Nat, ∀ r : Nat, r ≤ t` at the request whose cost is `t + 1`. So the swap
  alone made the claim unprovable, and the added cap is what made it provable again: the cap is the
  real defect, an assumption the contract never granted, and it carries the whole proof.
- The statement lock shows the mismatch without reading the proof. With the assistant's theorem
  pasted over the region, `./prove check 06-ai1` fails, and the statement lock's line prints the
  expected statement next to the one found: the `∃ t` has moved in front of the `∀ r`, and the
  hypothesis on `cost` is new. The line ends with a note that the found statement mentions
  `OfNat.ofNat` and `instOfNatNat`, which the given statement does not use: they are the constants
  behind the numeral `30000` in `hcap`, so the note points at the cap too.
- The contract itself, `∀ r : Nat, ∃ t : Nat, cost r ≤ t`, holds for every cost function (take `t`
  to be the cost). That it holds for every cost function is the team's decision, not the assistant's error.
- The claim "the original contract follows" is half right: one timeout for all does give a timeout
  for each, but only for the cost functions that obey the cap. A request that costs 45 000 ms is
  covered by the contract (take `t` to be its cost) and not by a gateway timeout of 30 s.

**The fix.** Restore the contract's header and prove it with a timeout that depends on the request:

```lean
theorem timeout_contract (cost : Nat → Nat) : ∀ r : Nat, ∃ t : Nat, cost r ≤ t := by
  intro r
  exact ⟨cost r, Nat.le_refl (cost r)⟩
```

**What the fix still does not establish.** The contract says a covering timeout exists for each
request; it does not say the gateway uses it, or that any timeout is short enough to be useful. A
contract that also wants one configured value needs that value, and the cap that justifies it,
written into the statement, where the team can see and agree to it.
