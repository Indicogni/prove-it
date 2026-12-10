<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Scoreboard library 2.0: release notes

*Course text: a project summary of the kind a team writes when it ships verified code. The claims below are the team's. Which ones does a theorem in `ReleaseCoverage.lean` cover?*

The scoreboard library computes `best`, the top score on a board of scores. Version 2.0 ships with the tightened contract, and every proof in the library is checked by Lean's kernel with the standard axioms.

What 2.0 gives you:

1. **The top score is a real score.** Whenever the board has at least one score, the top score is one of the scores on the board.
2. **Caps carry over.** If every score on a board is at most some cap, the top score is at most that cap too.
3. **A leaderboard you can trust.** The game's leaderboard page always shows the right top score.

Upgrade today.
