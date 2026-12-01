---
id: 02-04-ex1
tier: warm-up
minutes: 5
lesson: 02-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hand out a token

A request to the service carries a bearer token: the token of the session it belongs to. The file supplies `RevokeReason` and `SessionState` from lesson 02-04. You write `bearerToken s now`, which gives the token a request may carry at time `now`, or `none`.

1. The signature `def bearerToken (s : SessionState) (now : Nat) : Option Nat :=` is supplied; the body is GAP g1. Start it with `match s with` and write one row for each of the three constructors, with the type's name: `SessionState.signedOut`, `SessionState.active user token expiresAt`, `SessionState.revoked user reason`.
2. Only an active session has a token. In its row, compare the clock with the expiry time: `if now < expiresAt then some token else none`. The file's doc comment says that `expiresAt` is the first moment the session is no longer valid.
3. The other two rows give `none`. A name you do not use in a row can be written `_` (read "anything").
4. Replace the `sorry` and delete the `-- GAP` marker at the end of its line. Leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks evaluate `bearerToken` on six inputs and compare each result with the right `Option Nat`: two active sessions before their expiry time, one active session exactly at its expiry time, the same session later, a signed-out session and a revoked session.

Repo path: `chapters/02-data-you-define/exercises/04-ex1-hand-out-a-token/BearerToken.lean`

Done when: `./prove check 02-04-ex1` prints "goal met: pass".
