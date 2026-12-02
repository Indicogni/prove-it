-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TakeAccTrace
Lesson 24-05's shipped reader on one small input. `takeAcc n acc xs` reads `n` bytes from `xs`,
keeping the bytes read so far in `acc`, newest first, and reverses `acc` once at the end. Which
list has it built right before the end, and what does the reverse make of it?
-/
namespace TakeAccTrace

/-- The shipped reader: read `n` bytes, keeping the bytes read so far in `acc`, newest first, and
reverse them once at the end. Each call does a fixed amount of work and calls itself last. -/
def takeAcc : Nat → List UInt8 → List UInt8 → Option (List UInt8 × List UInt8)
  | 0, acc, xs => some (acc.reverse, xs)
  | _ + 1, _, [] => none
  | n + 1, acc, x :: xs => takeAcc n (x :: acc) xs

#eval takeAcc 2 [] [7, 8, 9] -- @at start

#eval takeAcc 1 [7] [8, 9] -- @at afterOne

#eval takeAcc 0 [8, 7] [9] -- @at afterTwo

#eval ([8, 7] : List UInt8).reverse -- @at reversed

end TakeAccTrace
