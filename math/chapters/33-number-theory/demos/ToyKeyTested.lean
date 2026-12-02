-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ToyKeyTested
The toy key of lesson 33-05, tested. A `#guard` runs the round trip on every message below 2000.
What does that test cover, and what happens to a message that is not below the modulus?
-/
namespace ToyKeyTested

/-- Encryption with the toy key: the remainder of `m ^ 5` on division by `30031`. -/
def encrypt (m : ℕ) : ℕ := m ^ 5 % 30031

/-- Decryption with the toy key: the remainder of `c ^ 5893` on division by `30031`. -/
def decrypt (c : ℕ) : ℕ := c ^ 5893 % 30031

-- The round trip, tested on the messages 0 to 1999 and nothing else.
#guard (List.range 2000).all (fun m => decrypt (encrypt m) == m)

-- The modulus itself does not come back as itself: decryption returns a remainder.
#guard decrypt (encrypt 30031) != 30031

#eval decrypt (encrypt 30031) -- @at decN

end ToyKeyTested
