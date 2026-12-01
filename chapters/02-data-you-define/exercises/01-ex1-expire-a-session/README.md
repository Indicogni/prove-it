---
id: 02-01-ex1
tier: warm-up
minutes: 5
lesson: 02-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Expire a session

A session runs out of time. The file supplies `Session`, the structure of three `Bool` flags from lesson 02-01, and the value `current` (signed in, in time, not revoked). You write `expire`, which takes a session `s` and returns it with its `expired` flag set to `true` and its other two flags as they are in `s`. You write a function body, not a proof.

1. Decide which of the three ways to write a value fits best when only one field changes: field names, angle brackets, or a structure update `{ s with … }`.
2. In GAP g1, replace `sorry` with one value of type `Session` built from `s`.
3. Delete the `-- GAP` marker at the end of the `sorry` line when you replace it. Leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks evaluate `expire` on four sessions and read flags of the result:

- on `current`: `expired` must be `true`, `loggedIn` `true` and `revoked` `false`;
- on a revoked session `⟨true, false, true⟩`: `revoked` must still be `true`;
- on a signed-out session `⟨false, false, false⟩`: `loggedIn` must still be `false`, and `expired` must be `true`;
- on a session that has already expired, `⟨true, true, false⟩`: `expired` must still be `true`, so "flip the flag" is not the same as "set the flag".

One more check reads `current.expired` after all that, which must still be `false`.

Repo path: `chapters/02-data-you-define/exercises/01-ex1-expire-a-session/ExpireSession.lean`

Done when: `./prove check 02-01-ex1` prints "goal met: pass".
