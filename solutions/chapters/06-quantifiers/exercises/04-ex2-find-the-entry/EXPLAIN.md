<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-04-ex2 · model answer

Each statement asks for a position, so each proof names one. `has_redirect` uses position 1, where `codes` holds 301. `has_server_error` has two `∃`s, so it needs two witnesses, the position 3 and the code 500 stored there, and then the facts `entryAt codes 3 = some 500` and `500 ≥ 500`. In `head_is_an_entry` the codes are unknown, so no position can be found by looking; position 0 works for every non-empty log, because `entryAt` returns the first entry at 0. None of this says anything about a log a real service writes: the theorems are about `entryAt` as defined in the file and, for the first two, about the one list `codes`.
