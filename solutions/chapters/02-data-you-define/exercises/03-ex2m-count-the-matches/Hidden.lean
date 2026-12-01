-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace TournamentCount.Hidden

/-- One player and no match at all. -/
def walkover : BinTree := BinTree.leaf

/-- Six players, unbalanced: a three-player side against a three-player side. -/
def six : BinTree := BinTree.node (BinTree.node BinTree.leaf final) (BinTree.node final BinTree.leaf)

/-- Eight players, balanced: quarter-finals, semi-finals, final. -/
def eight : BinTree := BinTree.node semis semis

-- A single leaf is one player.
-- @lesson 02-03
#guard walkover.leaves == 1

-- A single leaf holds no match.
-- @lesson 02-03
#guard walkover.nodes == 0

-- The six-player bracket has six players.
-- @lesson 02-03
#guard six.leaves == 6

-- The six-player bracket has five matches.
-- @lesson 02-03
#guard six.nodes == 5

-- The eight-player bracket has eight players.
-- @lesson 02-03
#guard eight.leaves == 8

-- The eight-player bracket has seven matches.
-- @lesson 02-03
#guard eight.nodes == 7

-- On each hidden bracket there is one more player than there are matches.
-- @lesson 02-03
#guard walkover.leaves == walkover.nodes + 1
-- @lesson 02-03
#guard six.leaves == six.nodes + 1
-- @lesson 02-03
#guard eight.leaves == eight.nodes + 1

end TournamentCount.Hidden
