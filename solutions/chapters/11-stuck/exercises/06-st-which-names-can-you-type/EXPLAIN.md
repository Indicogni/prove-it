<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-06-st · Model answer

Only `ys` keeps its own name: it was a variable of the theorem, and the induction did not touch it. `head✝`, `tail✝` and `tail_ih✝` were made by `induction xs` and are inaccessible, so `rename_i x rest ih` names all three, in the order the state lists them. `rename_i` names the last inaccessible hypotheses, so `rename_i ih` named `tail_ih✝` alone, and `rename_i rest ih` would name `tail✝` and `tail_ih✝` and leave `head✝`. Writing `induction xs with | nil => … | cons x rest ih => …` avoids the daggers from the start.
