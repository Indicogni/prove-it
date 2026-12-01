---
id: 02-04-ex2
tier: core
minutes: 8
lesson: 02-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Keep the first reason

The service revokes `svc-api` because its key leaked. Later, the user also logs out. An investigation needs the first reason, the leaked key, still on record. The file supplies `RevokeReason` and `SessionState` from lesson 02-04. You write `revoke s reason`, which ends a session and records why.

1. The signature `def revoke (s : SessionState) (reason : RevokeReason) : SessionState :=` is supplied; the body is GAP g1. Start it with `match s with` and write one row for each of the three constructors, with the type's name.
2. A signed-out session has nothing to revoke: it stays `SessionState.signedOut`.
3. An active session becomes revoked, for the same user and for the `reason` given. Its token and expiry time are not needed any more.
4. A session that is already revoked stays exactly as it is, with the reason it was first revoked for. The `reason` argument is not used in this row.
5. Replace the `sorry`, delete the `-- GAP` marker, and run the check.

The hidden checks evaluate `revoke` on five inputs and compare each result with the right session: a signed-out session, two active sessions, and two revoked sessions revoked a second time for a different reason.

Repo path: `chapters/02-data-you-define/exercises/04-ex2-keep-the-first-reason/RevokeKeepsReason.lean`

Done when: `./prove check 02-04-ex2` prints "goal met: pass".
