<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 26-04-ex1 · Model answer

`fence_monotone` says one step never lowers the fence. `cases ha` leaves two cases. After a `lease` the fence is untouched, so the goal is `s.fence ≤ s.fence` and `Nat.le_refl` closes it. After an `accept` of token `k` the fence becomes `k`, so the goal is `s.fence ≤ k`, which is exactly the rule's guard `hf`. The guard is the whole proof: delete `hf` from the `accept` rule and the theorem is false (the teammate's storage in `demos/GhostFlag.lean` lowers the fence from 2 to 1). The theorem is about one step from any state, reachable or not, and says nothing about values, about the order in which writes arrive at other replicas, or about the storage restarting with an older fence.
