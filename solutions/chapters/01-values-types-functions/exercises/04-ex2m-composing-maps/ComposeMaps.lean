-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ComposeMaps
Composition of maps, written once for all types: `compose g f` is the map a mathematician writes
g ∘ f, "first f, then g". `thrice f` applies `f` three times. Each signature is supplied; you
write the body after `:=`.
-/
namespace ComposeMaps

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

/-- `square n` is `n * n`. -/
def square (n : Nat) : Nat := n * n

/-- Add an exclamation mark to the end of a piece of text. -/
def exclaim (s : String) : String := s ++ "!"

/-- `compose g f` is g ∘ f: the map that sends `x` to `g (f x)`. `f` goes from `α` to `β`, `g`
from `β` to `γ` (`β` is read "beta", `γ` "gamma"). -/
def compose {α β γ : Type} (g : β → γ) (f : α → β) : α → γ :=
  -- >>> GAP g1 (core): the map that sends x to g (f x)
  fun x => g (f x)
  -- <<< GAP g1

/-- `thrice f` applies `f` three times: it sends `x` to `f (f (f x))`. -/
def thrice {α : Type} (f : α → α) : α → α :=
  -- >>> GAP g2 (core): the map that applies f three times
  fun x => f (f (f x))
  -- <<< GAP g2

end ComposeMaps
