-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Garage.Hidden
open Garage

/-- The (cars, capacity) pairs every statement in the role of `spaceSpec` is decided on: empty
garages, full ones, one with a space left, over-full ones, and a garage with no spaces. -/
def inputs : List (Nat × Nat) :=
  [(0, 0), (0, 1), (0, 5), (1, 2), (3, 5), (4, 5), (5, 5), (6, 5), (9, 5), (2, 0), (7, 7), (10, 3)]

-- @lesson 11-01
#guard admitCar 4 5 == 5

-- @lesson 11-01
#guard admitCar 5 5 == 5

-- @lesson 11-01
#guard admitCar 0 0 == 0

-- @lesson 11-01
#guard admitCar 6 5 == 6

-- @lesson 11-01
#guard admitCar 0 3 == 1

-- @lesson 11-01
#guard admitMany 3 5 == 3

-- @lesson 11-01
#guard admitMany 5 2 == 2

/-- Witness: `admitCar_le` applied to a garage with 3 of 5 spaces taken. -/
-- @lesson 11-01
theorem admitCar_le_witness : admitCar 3 5 ≤ 5 :=
  admitCar_le 3 5 (by decide)

/-- Witness: `admitCar_room` applied to a garage with 4 of 5 spaces taken. -/
-- @lesson 11-01
theorem admitCar_room_witness : admitCar 4 5 = 4 + 1 :=
  admitCar_room 4 5 (by decide)

end Garage.Hidden
