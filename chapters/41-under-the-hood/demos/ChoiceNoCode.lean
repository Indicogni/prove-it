-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ChoiceNoCode
Lesson 41-03's error (misconception M23). `Classical.choice` hands back an element of any type
that has one. Here it is used inside an ordinary `def`. A proof may use choice; can a program?
-/
namespace ChoiceNoCode

def someNat (h : Nonempty Nat) : Nat := Classical.choice h

end ChoiceNoCode
