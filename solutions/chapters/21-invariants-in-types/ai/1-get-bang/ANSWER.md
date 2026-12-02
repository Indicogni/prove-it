<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 21-ai1 · Answer

**Verdict: correct.** Tag: `correct`. Revealed by: `axioms`.

Every part of the message holds. The evidence:

- **It builds.** `./prove check 21-ai1` prints "elaborated: no errors" on the starter, so Lean
  accepted `backendAt` and `route` as delivered.
- **No `!` remains, and every read is proved.** `backendAt` reads `backends[i]` with
  `i : Fin backends.size`; the bound comes from the index itself (`i.isLt`, lesson 21-03). `route`
  builds that index as `⟨n % backends.size, Nat.mod_lt n h⟩`, with `h` named by `if h :` (lesson
  21-01). Neither function writes `!` or `?`.
- **The axioms.** `./prove axioms` lists `propext` and `Quot.sound` for `backendAt` and `route`,
  both within the standard allow-list, and no `sorryAx`. The old `backendFor` lists none. That is
  not a point for the old code: a `!` read proves nothing at all, it checks the index while the
  program runs, and on an empty pool it reports a panic and answers the default value.
- **What `route` answers.** `route_empty` and `route_some` say it answers `none` exactly for an
  empty pool. `route_agrees` says that on every other pool it picks the same backend as the old
  code, so the change removes the panic path and nothing else. Its proof needs
  `getElem!_pos`, which `exact?` finds: a `!` read equals the proved read when the index is in
  range. The witnesses apply `route_agrees` and `route_some` to real pools, so their hypotheses can
  hold.
- **The kills.** `kills_old_default` (`backendFor #[] 0 = ""`) shows what the message called the
  panic path: the old code answered a backend named `""` and carried on. `kills_rotates` pins one
  round-robin answer of the new code (request 4 on three backends goes to `"b"`), so a `route`
  that always picked the first backend would fail it.

The message's last sentence is also right: callers now handle `none`, and the type makes them.
What the message does not claim, and the proofs do not show, is anything about which backends are
healthy; the round robin is only as good as the pool it is given.
