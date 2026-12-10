<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-04 Policy check reads a supplied statement as learner text after inserted lines

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine owner). Recorded 2026-11-30 by the chapter 04 gate builder. Not blocking: Gate 04 and its twin work around it.

## Evidence

On a scratch copy of the course, the twin reference `solutions/chapters/04-the-proof-state/gate/twin/DivisorFacts.lean` was changed in one way: a GAP region that enclosed the whole theorem (open marker above `theorem dvd_sum_now …`, as chapter 05's gate does) got one honest helper line above the statement, `theorem link_helper (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ c := Nat.dvd_trans hab hbc`. `./prove --root <scratch> check --gate 04 --twin` then reported

```
policy: `c + d` is not part of the course yet, so it cannot be used here (construct `«term_+_»`) (line 51, DivisorFacts.dvd_sum_now)
```

Line 51 is the supplied statement `… (hb : b ∣ c + d) : a ∣ c + d := by`, unchanged, one line lower. Without the inserted line the same statement passes the policy. The policed ranges seem to follow line positions of the starter, so any line inserted above a supplied statement inside the region makes the statement count as learner text, and an unregistered construct in it (`+` today) fails check 12.

## What the chapter does now

Gate 04 and its twin put every GAP region inside the proof body (the open marker after `:= by` or `:=`, as the reviews do), so the statements sit outside the regions, are locked by the overlay rule as text, and no learner line can be inserted above them.

## Request

Police only the lines the learner wrote (a line-level diff against the starter, not positions), or exempt text that equals a supplied line of the challenge. Chapter 05's gate encloses statements in its regions; its statements contain no unregistered construct, so it is not affected today.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved.** Check 12 polices the lines of a GAP region that are not equal to a header line the challenge keeps for that region, wherever learner lines moved them (`Grade.learnerRanges`), so an inserted helper above a supplied statement no longer makes the statement learner text.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
