---
id: 26-05-ex2
tier: core
minutes: 12
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A contract with teeth

Before an agent writes the storage's write handler, you write the statement it must meet. A handler is a function `f : Store → Nat → Option Store`: given the storage's state and the token of a delivered write, it returns `some t`, the next state, when it accepts the write, and `none` when it refuses it. The file supplies `Store`, `Act` and `Step` from lesson 26-04, and, after your statement, five handlers and a state:

- `fencedHandle`: the handler the team wants.
- `unfencedHandle`: no fence check.
- `strictHandle`: accepts only tokens above the fence, so a second write under the newest token is refused.
- `forgetLog`: moves the fence and does not record the write in `accepted`.
- `fencedNested`: the handler the team wants, written with the two checks in the other order.
- `afterTwo`: the timeline of lesson 26-00 after B's write: two leases, token 2 accepted, A's write under token 1 still in the network.

1. Write `HandlerOk f` in GAP `s1`: "the handler `f` does what the storage's rules say when a write arrives". You may use `Step`, `Act.deliver`, `some`, `none`, `=`, `↔` (read "if and only if", typed `\iff`), `∧`, `∀` and `∃`. The handlers come after your statement, as in a contract written before any code exists, so your statement cannot name them.
2. Prove the locked theorems. `holds_ref` and `holds_nested` say your statement accepts the fenced handler, written either way. Each `kills_…` theorem says it rejects a wrong one: `kills_unfenced`, `kills_strict`, `kills_forget_log`, and three families: `kills_refuse_all` (every handler that refuses every write), `kills_incomplete` (every handler that refuses some delivery the rules allow) and `kills_unsound` (every handler that accepts some delivery the rules refuse). The families hold at every state, so a statement that only looks at some states cannot prove them.

For a kill, assume `HandlerOk` of the wrong handler and find one state and one token where it disagrees with the rules: `afterTwo` with token 1, or with token 2. `rfl` confirms what a handler returns on a concrete state, and `decide` refutes a false guard such as `afterTwo.fence ≤ 1`. If a kill will not go through, your statement accepts that wrong handler: change the statement, not the kill.

File: `chapters/26-state-machines/exercises/05-ex2-a-contract-with-teeth/HandlerSpec.lean`

Done when: `./prove check 26-05-ex2` prints "goal met: pass".
