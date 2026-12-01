-- SPDX-License-Identifier: MIT
/-! A learner's own file for `./prove mutate`: an implementation, a statement and inputs. -/
namespace CapDemo

def capAt10 (n : Nat) : Nat := Nat.min n 10

/-- A weak statement: it says nothing about values below the cap. -/
def weak (f : Nat → Nat) : Prop := ∀ n : Nat, f n ≤ 10

def inputs : List Nat := [0, 3, 9, 10, 11, 25]

end CapDemo
