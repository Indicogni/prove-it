-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). Gate 42 runs the learner file against `StockLib.v2` and
-- `StockLib.v3` (check 19); this fragment is appended to a copy of the learner file in each run,
-- so it names only declarations both variants share (`ship_add`, never `ship_ship`; no `release`
-- or `sell` move). The witnesses apply each theorem with hypotheses at a concrete stock where the
-- hypotheses hold and the conclusion needs the theorem's work: the two reservations differ, the
-- shipments are covered with units to spare, the move is a shipment, and the replayed list mixes
-- three kinds of move.
namespace StockClient.Hidden
open StockLib StockClient

/-- Witness: reserving 1 and reserving 3 units of a stock with 10 on hand and 2 reserved. -/
-- @lesson 42-01
theorem reserve_more_witness :
    (Stock.reserve 3 ⟨10, 2⟩).available ≤ (Stock.reserve 1 ⟨10, 2⟩).available :=
  reserve_more_leaves_less ⟨10, 2⟩ 1 3 (by decide)

/-- Witness: shipping 2 and then 3 units when 6 are reserved. -/
-- @lesson 42-04
theorem two_shipments_witness :
    ((Stock.ship 2 ⟨10, 6⟩).ship 3).available = (⟨10, 6⟩ : Stock).available :=
  two_shipments ⟨10, 6⟩ 2 3 (by decide)

/-- Witness: a shipment from a covered stock. -/
-- @lesson 42-01
theorem covered_apply_witness : (apply (Move.ship 2) ⟨10, 6⟩).Covered :=
  covered_apply (Move.ship 2) ⟨10, 6⟩ (show 6 ≤ 10 by decide)

/-- Witness: a receipt, a reservation and a shipment, replayed from a covered stock. -/
-- @lesson 42-01
theorem covered_replay_witness :
    (replay [Move.receive 4, Move.reserve 3, Move.ship 5] ⟨10, 6⟩).Covered :=
  covered_replay [Move.receive 4, Move.reserve 3, Move.ship 5] ⟨10, 6⟩ (show 6 ≤ 10 by decide)

/-- Used the way a client would: 4 units received and shipped again leave 10 on the shelf. -/
-- @lesson 42-02
theorem receive_then_ship_at : ((Stock.receive 4 ⟨10, 6⟩).ship 4).onHand = 10 :=
  receive_then_ship ⟨10, 6⟩ 4

end StockClient.Hidden
