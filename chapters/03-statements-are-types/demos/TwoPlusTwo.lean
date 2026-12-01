-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoPlusTwo
The chapter 03 hook: a theorem that says two plus two is five, with `sorry` where the proof
should be. Check the file and read every message. What did Lean accept, and what does the last
command say the theorem rests on?
-/
namespace TwoPlusTwo

theorem two_plus_two : 2 + 2 = 5 := sorry

/-- info: 'TwoPlusTwo.two_plus_two' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms two_plus_two

end TwoPlusTwo
