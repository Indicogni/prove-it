---
id: 20-03-ex2
tier: core
minutes: 8
lesson: 20-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Count per client

A rate limiter refuses a client that sends too many requests. To know who is sending what, it counts the requests of each **client** (a program that sends requests to the server, told apart by the id number it sends with each request) in a `Std.HashMap ClientId Nat`:

```lean
def bump (m : Std.HashMap ClientId Nat) (c : ClientId) : Std.HashMap ClientId Nat :=
  m.insert c (m.getD c 0 + 1)
```

`ClientId` derives `DecidableEq` and `Hashable`, as lesson 20-03 recommends. Two promises are left to prove.

1. `bump_count`: after `bump m c`, the count for `c` is one more than before. Lesson 20-03 proved this statement in `examples/ClientCounts.lean`; here one `simp` call with the right definition to unfold is enough.
2. `bump_other`: with `h : c ≠ d` (read "c is not equal to d", typed `\ne`), a bump for `c` leaves the count for `d` as it was. `simp [bump]` alone stops with an `insert` still in the goal: the lookup is at a different key from the one inserted. Find the lemma for a `getD` after an `insert` at any key (the lesson's `#check` cards have it), read its right side, and give `simp` what it needs to decide the `if`.
3. `bump_other_witness`: show that client 1 is not client 2, so that `bump_other` applies to a real pair.

The file is `chapters/20-programs-that-do-things/exercises/03-ex2-count-per-client/RateCounter.lean`.

Done when: `./prove check 20-03-ex2` prints "goal met: pass".
