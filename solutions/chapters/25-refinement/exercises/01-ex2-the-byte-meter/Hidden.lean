-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ByteMeter.Hidden

/-- The (meter, size) pairs every statement is decided on: empty and non-empty meters, a zero-byte
response and responses of a few sizes. -/
def inputs : List (Meter × Nat) :=
  [(⟨[]⟩, 0), (⟨[]⟩, 1), (⟨[]⟩, 512), (⟨[0]⟩, 0), (⟨[0]⟩, 7), (⟨[200, 1500]⟩, 0),
   (⟨[200, 1500]⟩, 40), (⟨[4096, 0, 13]⟩, 1500)]

end ByteMeter.Hidden
