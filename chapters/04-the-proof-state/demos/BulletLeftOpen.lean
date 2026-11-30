-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BulletLeftOpen
Lesson 04-02. The share check needs a user who is signed in, verified and a member. The second
bullet splits its goal again and closes only one of the two pieces. Where does Lean report the
piece that is left?
-/
namespace BulletLeftOpen

theorem all_three (signedIn verified member : Prop) (hSigned : signedIn) (hVerified : verified)
    (hMember : member) : signedIn ∧ verified ∧ member := by
  constructor
  · exact hSigned
  · constructor
    · exact hVerified

end BulletLeftOpen
