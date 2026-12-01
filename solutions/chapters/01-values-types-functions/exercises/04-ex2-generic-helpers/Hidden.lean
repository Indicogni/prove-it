-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace GenericHelpers.Hidden
open GenericHelpers

-- With true, pickIf returns its first value (here α is Nat).
-- @lesson 01-04
#guard pickIf true 1 2 == 1

-- With false, pickIf returns its second value (here α is String).
-- @lesson 01-04
#guard pickIf false "a" "b" == "b"

-- With false on numbers, the second value again.
-- @lesson 01-04
#guard pickIf false 1 2 == 2

-- flipArgs swaps the arguments: flipArgs sub 3 10 is sub 10 3, which is 7 on Nat.
-- @lesson 01-04
#guard flipArgs (fun (a b : Nat) => a - b) 3 10 == 7

-- On text: flipArgs join "a" "b" is join "b" "a".
-- @lesson 01-04
#guard flipArgs (fun (s t : String) => s ++ t) "a" "b" == "ba"

-- With three different types: the result is f applied to the Nat first, then the String.
-- @lesson 01-04
#guard flipArgs (fun (n : Nat) (s : String) => s.length + n) "abc" 10 == 13

end GenericHelpers.Hidden
