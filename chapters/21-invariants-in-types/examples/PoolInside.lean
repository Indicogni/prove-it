-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PoolInside
Lesson 21-05, the invariant inside the type. The edge service's database pool keeps the fact "at
most `cap` connections are in use" as a field of every pool value. What does each operation owe
when it builds a new pool, and who checks it? Nothing here models which connections are handed
out, timeouts, or two requests asking at once.
-/
namespace PoolInside

/-- The edge service's pool of database connections, with room for `cap` of them. `inUse` counts
the connections handed out, and `fits` is the proof that there are at most `cap`. It models the
count only. -/
structure Pool (cap : Nat) where
  inUse : Nat
  fits : inUse ≤ cap
  deriving Repr

/-- Hand out one more connection, if there is room: a pool with one more in use, or `none` when
every connection is taken. The new pool needs a proof of its own `fits`; where does it come from? -/
def Pool.acquire {cap : Nat} (p : Pool cap) : Option (Pool cap) :=
  if h : p.inUse < cap then some ⟨p.inUse + 1, h⟩ else none

/-- Take back one connection. The new pool owes a proof that `p.inUse - 1` still fits. -/
def Pool.release {cap : Nat} (p : Pool cap) : Pool cap :=
  ⟨p.inUse - 1, by
    have hp := p.fits -- @at o1
    omega⟩

/-- A fresh pool when the service starts: no connection in use. `cap` is whatever number the
configuration gives at startup; Lean checks this body once, for every `cap`. -/
def startPool (cap : Nat) : Pool cap := ⟨0, by omega⟩

/-- A pool of three connections, two of them in use. -/
def busy : Pool 3 := ⟨2, by decide⟩

/-- The same pool with every connection in use. -/
def full : Pool 3 := ⟨3, by decide⟩

#eval busy.acquire -- @at e1

#eval full.acquire -- @at e2

#eval busy.release -- @at e3

#eval startPool 8 -- @at e4

end PoolInside
