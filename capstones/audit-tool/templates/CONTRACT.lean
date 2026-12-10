-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT (template): the time window
The contract of the audit-tool capstone's hand-off: the definition and the statements the team
handed to a coding agent, with `sorry` in place of every proof. Anyone who fills it in may write
any proof they like, so every property the team wants must be in a statement.

The request in words: a rate limiter counts the requests of one client inside a window of time.
The window opens at tick `start` and lasts `len` ticks, so it holds the ticks `t` with
`start ≤ t` and `t < start + len`. Prove the four facts below about `inWindow`, which the limiter
relies on.

This template holds the **first draft**, written in a hurry. The course handed this draft to a
coding agent when the course was built (a canned reply can answer only a contract that exists by
then), and the reply is in `capstones/audit-tool/impl/agent-handoff/`.

How to use it:
1. Copy it next to your other documents, to `my-proofs/capstone-audit-tool/CONTRACT.lean`.
2. Run your `#audit` on the agent's reply first (`handoff/README.md`). What it reports about the
   reply can also be a fact about this draft. Change your copy where the draft asks for less than
   the team needs, and keep the names `inWindow`, `inWindow_start`, `inWindow_shift`,
   `before_not_inWindow` and `inWindow_mono`, so that the reply can still be checked against it.
3. Check that it elaborates: `./prove axioms <your copy>` lists every declaration of the file;
   each theorem is marked "uses sorry" (its axioms hold `sorryAx`).
4. Check the reply against the draft and against your copy (`handoff/README.md`, step 5).

Not allowed in a reply: `sorry`, a declared `axiom`, `native_decide` or `decide +native`, and any
axiom beyond `propext`, `Classical.choice` and `Quot.sound`.
-/
namespace WindowContract

/-- Time `t` falls in the window that opens at tick `start` and lasts `len` ticks:
`start ≤ t` and `t < start + len`. -/
def inWindow (start len t : Nat) : Bool :=
  decide (start ≤ t) && decide (t < start + len)

/-- A window that lasts at least one tick holds the tick it opens at. -/
theorem inWindow_start (start len : Nat) (h : 0 < len) : inWindow start len start = true := by
  sorry

/-- Moving the window and the time by the same number of ticks changes nothing. -/
theorem inWindow_shift (start len t k : Nat) :
    inWindow (start + k) len (t + k) = inWindow start len t := by
  sorry

/-- A tick before the window opens is not in it. -/
theorem before_not_inWindow (start len t : Nat) (h : t < start) (hlen : 0 < len) :
    inWindow start len t = false := by
  sorry

/-- A longer window with the same start holds every tick the shorter one holds. -/
theorem inWindow_mono (start len len' t : Nat) (hl : len ≤ len')
    (h : inWindow start len t = true) : inWindow start len' t = true := by
  sorry

end WindowContract
