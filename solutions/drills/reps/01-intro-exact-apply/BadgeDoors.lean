-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BadgeDoors
Rep 01: `intro`, `exact` and `apply`. A building's doors open on badges and codes. Each theorem
says what follows from the rules; prove each one backward, from the goal, one step at a time.
-/
namespace BadgeDoors

/-- A badge that opens the lobby, and a lobby that leads to the lab, give lab access. -/
theorem lab_access (badge lobby lab : Prop) (h1 : badge → lobby) (h2 : lobby → lab) :
    badge → lab := by
  -- >>> GAP g1 (rep): introduce the badge, then work backward from `lab`.
  intro hb
  apply h2
  apply h1
  exact hb
  -- <<< GAP g1

/-- A door that needs a card and a code opens when both checks pass. -/
theorem two_checks (card code opens : Prop) (h : card → code → opens) (hc : card) (hk : code) :
    opens := by
  -- >>> GAP g2 (rep): apply the rule, then close each goal it leaves.
  apply h
  · exact hc
  · exact hk
  -- <<< GAP g2

/-- A rule for every floor applies to one floor. -/
theorem every_floor (Floor : Type) (badged opens : Floor → Prop) (h : ∀ f, badged f → opens f)
    (f : Floor) (hb : badged f) : opens f := by
  -- >>> GAP g3 (rep): apply the rule for every floor to this one.
  apply h
  exact hb
  -- <<< GAP g3

/-- `lab_access` applies: its two rules can both hold. -/
theorem lab_access_witness : True → True := lab_access True True True (fun h => h) (fun h => h)

/-- `two_checks` applies: its rule and both checks can hold at once. -/
theorem two_checks_witness : True := two_checks True True True (fun _ _ => trivial) trivial trivial

/-- `every_floor` applies to a building with one floor. -/
theorem every_floor_witness : True :=
  every_floor Unit (fun _ => True) (fun _ => True) (fun _ h => h) () trivial

end BadgeDoors
