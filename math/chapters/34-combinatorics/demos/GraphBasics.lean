-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# GraphBasics
What a graph is in Mathlib, as Lean prints it: a relation `Adj` on the vertices with two
properties. Then the `#check` cards of lesson 34-04 for a vertex's degree, the finite set of
edges, and the unordered pair `s(v, w)`. Last, one small graph evaluated: the complete graph on
the four pairs of booleans, with the degree of every vertex. Before you run those lines, predict
each number.
-/
namespace GraphBasics

/--
info: structure SimpleGraph.{u} (V : Type u) : Type u
number of parameters: 1
fields:
  SimpleGraph.Adj : V → V → Prop
  SimpleGraph.symm : Std.Symm self.Adj := by
    aesop_graph
  SimpleGraph.loopless : Std.Irrefl self.Adj := by
    aesop_graph
constructor:
  SimpleGraph.mk.{u} {V : Type u} (Adj : V → V → Prop) (symm : Std.Symm Adj := by aesop_graph)
    (loopless : Std.Irrefl Adj := by aesop_graph) : SimpleGraph V
-/
#guard_msgs (whitespace := lax) in
#print SimpleGraph

/--
info: @SimpleGraph.degree : {V : Type u_1} → (G : SimpleGraph V) → (v : V) → [Fintype ↑(G.neighborSet v)] → ℕ
-/
#guard_msgs (whitespace := lax) in
#check @SimpleGraph.degree

/--
info: @SimpleGraph.edgeFinset : {V : Type u_1} → (G : SimpleGraph V) → [Fintype ↑G.edgeSet] → Finset (Sym2 V)
-/
#guard_msgs (whitespace := lax) in
#check @SimpleGraph.edgeFinset

/--
info: @SimpleGraph.mem_edgeSet : ∀ {V : Type u_1} (G : SimpleGraph V) {v w : V}, s(v, w) ∈ G.edgeSet ↔ G.Adj v w
-/
#guard_msgs (whitespace := lax) in
#check @SimpleGraph.mem_edgeSet

/-- info: @Sym2.eq_swap : ∀ {α : Type u_1} {a b : α}, s(a, b) = s(b, a) -/
#guard_msgs in
#check @Sym2.eq_swap

/-- info: Fintype.card : (α : Type u_1) → [Fintype α] → ℕ -/
#guard_msgs in
#check @Fintype.card

/-- The pair written in either order is the same edge. -/
theorem pair_order_forgotten : (s(1, 2) : Sym2 ℕ) = s(2, 1) := Sym2.eq_swap

/-- info: 4 -/
#guard_msgs in
#eval Fintype.card (Bool × Bool)

/-- info: 3 -/
#guard_msgs in
#eval (⊤ : SimpleGraph (Bool × Bool)).degree (true, true)

/-- info: 6 -/
#guard_msgs in
#eval (⊤ : SimpleGraph (Bool × Bool)).edgeFinset.card

/-- info: [3, 3, 3, 3] -/
#guard_msgs in
#eval [(false, false), (false, true), (true, false), (true, true)].map
  (fun v => (⊤ : SimpleGraph (Bool × Bool)).degree v)

/-- Every vertex of the complete graph on `Bool × Bool`, not only one, has three neighbours. -/
theorem k4_every_degree : ∀ v : Bool × Bool, (⊤ : SimpleGraph (Bool × Bool)).degree v = 3 := by
  decide

-- The same evaluations once more, with anchors, for the lesson.
#eval Fintype.card (Bool × Bool) -- @at k4Vertices
#eval (⊤ : SimpleGraph (Bool × Bool)).degree (true, true) -- @at k4Degree
#eval (⊤ : SimpleGraph (Bool × Bool)).edgeFinset.card -- @at k4Edges
#eval [(false, false), (false, true), (true, false), (true, true)].map (fun v => (⊤ : SimpleGraph (Bool × Bool)).degree v) -- @at k4Degrees

end GraphBasics
