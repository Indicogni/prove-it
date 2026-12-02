<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 3, Software, transfer probes: answers

Both answers below rest on checks in `TransferEvidence.lean`, next to this file, which builds on the course's Lean version.

## Probe 1: B

Soundness is a promise about the answers `get` gives: every `some v` is backed by an entry. It makes no promise about the answers `get` does not give. `none` is not covered, so it may be a miss on a key the cache holds. `TransferEvidence.lean` has such a lookup: it reads only the newest entry, it is proved sound, and on the cache `[(7, 70), (9, 90)]` it returns `none` for 9, which the cache holds. To conclude "9 is not in the cache" from `none`, you need **completeness**: if the cache holds an entry for `k`, then `get` does not answer `none`.

- A is the belief that a proved search answers correctly in both directions. A proof covers its statement, and this statement covers `some` only.
- C confuses "about every cache" with "about no cache in particular". A theorem for every `c` applies to this `c`: that is how the conclusion about 7 follows.
- D adds a condition the theorem does not mention. Nothing in `get_sound` depends on the size of the cache.

Revisit: 22-04 (sound and complete; the binary search that answered `none` for a key it held). Earlier form of this probe: 22-04, the first COMMIT, about `bsearchFast`.

## Probe 2: B

The field `fits` needs a proof of `900 ≤ 10 * 60`, and `by decide` evaluates that closed statement when Lean checks the file. It is false, 900 against 600, so `decide` reports it false and the definition does not build. `TransferEvidence.lean` has the message. A structure that carries its invariant moves the check to the moment the value is built: a configuration that breaks it never becomes a value at all.

- A puts the check at run time. Nothing about this value waits for the limiter: the file does not build, so there is no configuration to load.
- C has the order wrong. Lean checks every proof first, when it checks the file; only a program whose proofs all checked is compiled, and then the proofs are dropped.
- D is the belief that Lean repairs a value to fit its type. A structure's fields are what you wrote; `decide` only answers yes or no about them.

Revisit: 21-04 (structures that carry invariants; a proof field checked when the value is built), 21-02 (a bound checked once, then carried). Earlier form of this probe: 21-04, the first COMMIT, about a canary release split whose shares must add up to 10000.
