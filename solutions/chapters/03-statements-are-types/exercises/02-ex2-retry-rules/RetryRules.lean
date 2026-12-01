-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RetryRules
Core 03-02-ex2 (code variant). The retry policy of an HTTP client, written as rules between
statements. `serverBusy`: the server answered "503 Service Unavailable". `idempotent`: the request
can be sent twice with the same effect as once (a GET, say). `mayRetry`: the client may send it
again. `scheduled`: a retry is on the client's schedule. Each rule is a hypothesis whose type is an
arrow, so each rule is a function from proofs to proofs. The atoms are bare statements; nothing
here is about the code of a real client.
-/
namespace RetryRules

/-- The server is busy. The retry rule turns that into "may retry", and the schedule rule turns
"may retry" into "scheduled". Prove `scheduled`. -/
theorem scheduled_now (serverBusy mayRetry scheduled : Prop)
    (retryRule : serverBusy → mayRetry) (scheduleRule : mayRetry → scheduled)
    (hBusy : serverBusy) : scheduled :=
  -- >>> GAP g1 (core): one term: feed hBusy to one rule, and the result to the other.
  scheduleRule (retryRule hBusy)
  -- <<< GAP g1

/-- The server is busy and the request is idempotent. Prove both "may retry" and "idempotent". -/
theorem retry_and_idempotent (serverBusy idempotent mayRetry : Prop)
    (retryRule : serverBusy → mayRetry) (hBusy : serverBusy) (hIdem : idempotent) :
    mayRetry ∧ idempotent :=
  -- >>> GAP g2 (core): build the pair; its first half comes out of a rule.
  ⟨retryRule hBusy, hIdem⟩
  -- <<< GAP g2

/-- No fact about the server this time: only the two rules. Prove the rule they make together. -/
theorem busy_then_scheduled (serverBusy mayRetry scheduled : Prop)
    (retryRule : serverBusy → mayRetry) (scheduleRule : mayRetry → scheduled) :
    serverBusy → scheduled :=
  -- >>> GAP g3 (core): write a function from proofs of serverBusy to proofs of scheduled.
  fun h => scheduleRule (retryRule h)
  -- <<< GAP g3

/-- Witness for `scheduled_now`: the theorem itself with every statement set to `True`. Each rule
becomes `True → True`, proved by `fun h => h`; `hBusy` becomes `True`, proved by `trivial`. -/
theorem scheduled_now_witness : True :=
  scheduled_now True True True (fun h => h) (fun h => h) trivial

/-- Witness for `retry_and_idempotent`: the theorem at the same values. -/
theorem retry_and_idempotent_witness : True ∧ True :=
  retry_and_idempotent True True True (fun h => h) trivial trivial

/-- Witness for `busy_then_scheduled`: the theorem at the same values. -/
theorem busy_then_scheduled_witness : True → True :=
  busy_then_scheduled True True True (fun h => h) (fun h => h)

end RetryRules
