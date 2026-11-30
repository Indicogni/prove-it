-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SwappedNamesShare
Lesson 04-06, the share service. The share rule takes its two conditions in one order; the
statement lists them in the other order. A teammate introduces the conditions, applies the rule
and closes its two goals. Lean underlines both `exact` lines. Which line holds the mistake?
-/
namespace SwappedNamesShare

theorem may_share (signedIn canComment canShare : Prop)
    (shareRule : canComment → signedIn → canShare) :
    signedIn → canComment → canShare := by
  intro hComment hSigned -- @at n1 -- @safe
  apply shareRule -- @at n2 -- @choice
  · exact hComment -- @at n3 -- @safe
  · exact hSigned -- @at n4 -- @safe

end SwappedNamesShare
