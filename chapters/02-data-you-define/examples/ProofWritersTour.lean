-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ProofWritersTour
Chapter 02 in one file, for readers who write proofs: two structures (fractions and login
sessions), three inductive types (the phases of a session, Peano's natural numbers, binary
trees), and functions defined by cases and by structural recursion. Each `#eval` line asks a
question: predict the answer before you read Lean's.
-/
namespace ProofWritersTour

/-! ## Structures: one value for each choice of every field -/

/-- A fraction `num / den` with natural-number parts. Nothing stops `den` from being 0. -/
structure Frac where
  num : Nat
  den : Nat

/-- One half, written with the anonymous constructor. -/
def half : Frac := ⟨1, 2⟩

/-- Two quarters, written with field names. -/
def alsoHalf : Frac := { num := 2, den := 4 }

/-- Do `f` and `g` name the same number? Cross-multiply: a/b = c/d when a ⋅ d = c ⋅ b. -/
def Frac.sameValue (f g : Frac) : Bool := f.num * g.den == g.num * f.den

#eval half.sameValue alsoHalf -- @at halves
#eval half.den == alsoHalf.den -- @at sameDen
#eval (⟨0, 0⟩ : Frac).sameValue half -- @at zeroHalf

/-- A login session as three independent flags: is someone signed in, has the session run out of
time, and has an administrator cancelled it. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool

/-- Signed in, still in time, not cancelled. -/
def current : Session := { loggedIn := true, expired := false, revoked := false }

/-- `current`, with one field replaced. -/
def afterRevoke : Session := { current with revoked := true }

/-- Revoked, though nobody is signed in: the type allows it, and no situation matches it. -/
def zombie : Session := { loggedIn := false, expired := false, revoked := true }

/-- May this session act right now? Signed in, in time, and not cancelled. -/
def Session.mayAct (s : Session) : Bool := s.loggedIn && !s.expired && !s.revoked

#eval current.mayAct -- @at currentMayAct
#eval afterRevoke.mayAct -- @at afterRevokeMayAct
#eval current.revoked -- @at currentRevoked
#eval zombie.mayAct -- @at zombieMayAct

/-! ## Inductive types: every value is a tree of constructors -/

/-- The phase a login session is in. Each constructor is one situation; there is no other value. -/
inductive Phase where
  | signedOut
  | active
  | expired
  | revoked

/-- Can a session in this phase act? One row per constructor, and no wildcard. -/
def Phase.canAct (p : Phase) : Bool :=
  match p with
  | Phase.signedOut => false
  | Phase.active => true
  | Phase.expired => false
  | Phase.revoked => false

#eval Phase.active.canAct -- @at activeCanAct
#eval Phase.revoked.canAct -- @at revokedCanAct

/-- Peano's natural numbers: `zero`, or the successor `succ n` of a natural number `n`. -/
inductive MyNat where
  | zero
  | succ (n : MyNat)

/-- The number two, built from constructors. -/
def two : MyNat := MyNat.succ (MyNat.succ MyNat.zero)

/-- The number three. -/
def three : MyNat := MyNat.succ two

/-- Addition by recursion on the second argument: `m + 0 = m` and `m + succ k = succ (m + k)`. -/
def MyNat.add (m n : MyNat) : MyNat :=
  match n with
  | MyNat.zero => m
  | MyNat.succ k => MyNat.succ (MyNat.add m k)

/-- The same number as a `Nat`, to read an answer at a glance. -/
def MyNat.toNat (n : MyNat) : Nat :=
  match n with
  | MyNat.zero => 0
  | MyNat.succ k => MyNat.toNat k + 1

#eval two -- @at twoTree
#eval (MyNat.add two three).toNat -- @at twoPlusThree

/-- A binary tree: a leaf, or a node with a left and a right subtree. Read it as a knockout
tournament: each leaf is a player, each node a match. -/
inductive BinTree where
  | leaf
  | node (l r : BinTree)

/-- The number of leaves (players). -/
def BinTree.leaves (t : BinTree) : Nat :=
  match t with
  | BinTree.leaf => 1
  | BinTree.node l r => l.leaves + r.leaves

/-- The number of nodes (matches). -/
def BinTree.nodes (t : BinTree) : Nat :=
  match t with
  | BinTree.leaf => 0
  | BinTree.node l r => l.nodes + r.nodes + 1

/-- Two players, one match. -/
def final : BinTree := BinTree.node BinTree.leaf BinTree.leaf

/-- Three players: one waits for the final. -/
def threePlayers : BinTree := BinTree.node final BinTree.leaf

/-- Five players, unbalanced. -/
def five : BinTree := BinTree.node (BinTree.node final BinTree.leaf) final

#eval five.leaves -- @at fiveLeaves
#eval five.nodes -- @at fiveNodes

-- One more leaf than nodes, on three trees.
#guard final.leaves == final.nodes + 1
#guard threePlayers.leaves == threePlayers.nodes + 1
#guard five.leaves == five.nodes + 1

end ProofWritersTour
