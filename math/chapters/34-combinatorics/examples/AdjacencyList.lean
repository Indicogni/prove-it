-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# AdjacencyList
Lesson 34-04's code example: a small undirected graph stored twice, once as an adjacency list
(position `v` holds the neighbours of vertex `v`) and once as a list of edges. Before you run the
lines, predict the total length of the neighbour lists and the number of edges. Is the agreement
an accident of this graph? The file checks one graph only.
-/
namespace AdjacencyList

/-- Vertex 0 is joined to 1 and 2, vertex 1 to 0, 2 and 3, vertex 2 to 0 and 1, vertex 3 to 1. -/
def adj : List (List ℕ) := [[1, 2], [0, 2, 3], [0, 1], [1]]

/-- The same graph as a list of edges, each written once with its smaller end first. -/
def edges : List (ℕ × ℕ) := [(0, 1), (0, 2), (1, 2), (1, 3)]

/-- info: [2, 3, 2, 1] -/
#guard_msgs in
#eval adj.map List.length

/-- info: 8 -/
#guard_msgs in
#eval (adj.map List.length).sum

/-- info: 4 -/
#guard_msgs in
#eval edges.length

/-- info: true -/
#guard_msgs in
#eval edges.all (fun e => (adj.getD e.1 []).contains e.2 && (adj.getD e.2 []).contains e.1)

-- The same evaluations once more, with anchors, for the lesson.
#eval adj.map List.length -- @at degrees
#eval (adj.map List.length).sum -- @at lengths
#eval edges.length -- @at edgeCount
#eval edges.all (fun e => (adj.getD e.1 []).contains e.2 && (adj.getD e.2 []).contains e.1) -- @at bothEnds

/-- For this one graph, the neighbour lists hold twice as many entries as there are edges. -/
theorem lengths_eq_twice_edges : (adj.map List.length).sum = 2 * edges.length := by
  decide -- @at l1

end AdjacencyList
