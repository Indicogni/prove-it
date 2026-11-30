-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorChainForward
The divisor chain on `Nat`: from `a ∣ b`, `b ∣ c` and `c ∣ d`, reach `a ∣ d`. The only library
fact is `Nat.dvd_trans`, which joins two links into one. `dvd_chain` names the middle fact first
and then restates the goal before the last step; `dvd_chain_suffices` and `dvd_chain_from` state
the last step first, one with a tactic block and one with a term.
What does the context hold just before each proof's last line? Nothing here is about `Int`.
-/
namespace DivisorChainForward

theorem dvd_chain (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) : a ∣ d := by
  have hac : a ∣ c := Nat.dvd_trans hab hbc -- @at q1 -- @safe
  show a ∣ d -- @at q2 -- @safe
  exact Nat.dvd_trans hac hcd -- @at q3 -- @safe

theorem dvd_chain_suffices (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) :
    a ∣ d := by
  suffices hac : a ∣ c by -- @at r1 -- @choice
    exact Nat.dvd_trans hac hcd -- @at r2 -- @safe
  exact Nat.dvd_trans hab hbc -- @at r3 -- @safe

theorem dvd_chain_from (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (hcd : c ∣ d) : a ∣ d := by
  suffices hac : a ∣ c from Nat.dvd_trans hac hcd -- @at f1 -- @choice
  exact Nat.dvd_trans hab hbc -- @at f2 -- @safe

end DivisorChainForward
