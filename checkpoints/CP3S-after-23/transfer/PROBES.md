---
id: CP3S-transfer
tier: checkpoint
minutes: 10
lesson: 23-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 3, Software: transfer probes

Do these two first, before anything else in the checkpoint, and without running Lean. Each one is a prediction you made in an earlier lesson, asked again about a different piece of code. Write down your choice and how sure you are (50 %, 70 % or 90 %), then open `solutions/checkpoints/CP3S-after-23/transfer/ANSWERS.md`.

Nothing here is recorded. The probes measure whether an idea moved with you from the lesson where you met it to a new place, which is the only kind of learning that helps on your own work. If you miss one, that is the most useful thing the checkpoint can tell you, and the answer file names the lesson to reread.

## Probe 1

A DNS resolver, the service that turns a name such as `example.com` into a network address, keeps a cache of answers: a list of entries, each a key and a value, newest first. A *cache* keeps recent answers so that the resolver need not look them up again. A teammate wrote `get cache k`, which returns `some v` or `none`, and proved it **sound**:

```lean
theorem get_sound (c : Cache) (k v : Nat) (h : get c k = some v) : (k, v) ∈ c
```

"If `get` answers `some v` for key `k`, then the cache holds the entry `(k, v)`." On one cache, `get cache 7` returns `some 70`, and `get cache 9` returns `none`. What does `get_sound` let you conclude from these two runs?

- A. The cache holds `(7, 70)`, and it holds no entry for key 9: a proved lookup answers correctly.
- B. The cache holds `(7, 70)`; about key 9 it lets you conclude nothing.
- C. Nothing at all: the theorem is about every cache, and says nothing about this one.
- D. The cache holds `(7, 70)`, and no entry for 9, as long as the cache is not full.

## Probe 2

A rate limiter caps how many requests each tenant may send per second; a *tenant* is one customer of a service that many customers share, and a *burst* is a number of requests sent at once. The limiter keeps per-tenant limits in a structure whose last field is a proof: a tenant may send a burst of at most one minute's worth of its rate.

```lean
structure Limits where
  rate : Nat                   -- requests per second
  burst : Nat                  -- requests allowed at once
  fits : burst ≤ rate * 60
```

A teammate adds a tenant to the course's Lean model of the configuration:

```lean
def tenantA : Limits := { rate := 10, burst := 900, fits := by decide }
```

What happens?

- A. It builds; the limiter finds the bad burst when it loads the configuration and starts.
- B. Lean refuses the definition: `decide` finds that `900 ≤ 10 * 60` is false.
- C. It builds: proofs are erased from the compiled program, so nothing checks the field.
- D. It builds, and the burst is capped at 600 so that the field holds.
