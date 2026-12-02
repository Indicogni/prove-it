-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LoopBodyScope
`lastTotal` keeps a running total of response sizes. Inside the loop it names the new total `t`
with `let`, then copies it into `s`. After the loop it returns `t`. In most languages with block
scope this is an error too; in a language without it, `t` would hold the last total. What does
Lean say, and why can the line after the loop not see `t`?
-/
namespace LoopBodyScope

def lastTotal (a : Array Nat) : Nat := Id.run do
  let mut s := 0
  for x in a do
    let t := s + x
    s := t
  return t

end LoopBodyScope
