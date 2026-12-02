<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 34-04-ex1 · Model answer

I proved that in no finite simple graph do the degrees add up to 7. The handshake lemma, `G.sum_degrees_eq_twice_card_edges`, rewrites the sum of the degrees as `2 * G.edgeFinset.card`, because every edge is counted once at each of its two ends. The goal becomes `2 * G.edgeFinset.card ≠ 7`, which is linear in one atom, the number of edges, and `omega` proves it: twice a natural number is even and 7 is odd. Without `[Fintype V]` the statement would not even elaborate, since neither the degrees nor the sum over every vertex would be defined. The theorem says nothing about multigraphs with loops, where a loop adds 2 to one degree.
