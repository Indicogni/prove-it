-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SoundnessOnly
Two withdrawal functions and one theorem shape: "if it returns `some r`, then `r` plus the amount
is the old balance". Both theorems build. Would you ship `stonewall`? What does the theorem leave
unsaid?
-/
namespace SoundnessOnly

/-- Take `amt` from `bal` if there is enough; otherwise refuse with `none`. -/
def tryWithdraw (bal amt : Nat) : Option Nat :=
  if amt ≤ bal then some (bal - amt) else none

/-- Refuse every request. -/
def stonewall (_bal _amt : Nat) : Option Nat := none

#eval tryWithdraw 20 5 -- @at tryOut

#eval stonewall 20 5 -- @at stonewallOut

theorem tryWithdraw_sound (bal amt r : Nat) (h : tryWithdraw bal amt = some r) :
    r + amt = bal := by
  unfold tryWithdraw at h
  by_cases hle : amt ≤ bal
  · simp [hle] at h
    omega
  · simp [hle] at h

theorem stonewall_sound (bal amt r : Nat) (h : stonewall bal amt = some r) :
    r + amt = bal := by
  cases h

end SoundnessOnly
