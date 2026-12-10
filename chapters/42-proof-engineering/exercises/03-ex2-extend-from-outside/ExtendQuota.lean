-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import QuotaKit
/-!
# ExtendQuota
Core item (code) for lesson 42-03. Two facts about the end of a quota's history, proved from
outside the library `QuotaKit`. The API says what `replay` does to one event at the front of a
history, not what it does to two histories in a row; state that lemma here and prove it through
the API. The grader runs this file against two versions of the library. Nothing here models
events that arrive out of order.
-/
namespace ExtendQuota

open QuotaKit

-- >>> GAP helpers (core): the API lemmas you add, stated and proved through the API.
-- <<< GAP helpers

/-- A charge at the end of a history takes its size off what that history left. -/
theorem remaining_after_charge (es : List Event) (n : Nat) (q : Quota) :
    (replay (es ++ [Event.charge n]) q).remaining = (replay es q).remaining - n := by
  -- >>> GAP g1 (core): replay the history, then the charge.
  sorry -- GAP
  -- <<< GAP g1

/-- Whatever happened before, a final reset clears what is used. -/
theorem used_after_reset (es : List Event) (q : Quota) :
    (replay (es ++ [Event.reset]) q).used = 0 := by
  -- >>> GAP g2 (core): replay the history, then the reset.
  sorry -- GAP
  -- <<< GAP g2

end ExtendQuota
