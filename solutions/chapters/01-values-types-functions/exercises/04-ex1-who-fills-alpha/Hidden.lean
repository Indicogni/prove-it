-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FillAlpha.Hidden
open FillAlpha

-- fiveForText takes a text: its type is String → Nat, and it returns 5.
-- @lesson 01-04
#guard (fiveForText : String → Nat) "x" == 5

-- It returns 5 for every text, the empty one included.
-- @lesson 01-04
#guard fiveForText "" == always 5 ""

-- fiveForBool takes a Bool: its type is Bool → Nat, and it returns 5.
-- @lesson 01-04
#guard (fiveForBool : Bool → Nat) true == 5

-- It returns 5 for the other Bool too.
-- @lesson 01-04
#guard fiveForBool false == 5

-- shout adds two exclamation marks.
-- @lesson 01-04
#guard shout "hi" == "hi!!"

-- shout is exclaim applied twice, on any text.
-- @lesson 01-04
#guard shout "ok" == exclaim (exclaim "ok")

-- quadrupleInt multiplies by four.
-- @lesson 01-04
#guard quadrupleInt 3 == 12

-- It works on negative integers too.
-- @lesson 01-04
#guard quadrupleInt (-5) == doubleInt (doubleInt (-5))

end FillAlpha.Hidden
