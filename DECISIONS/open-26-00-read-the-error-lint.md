<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-26-00 The read-the-error lint on a first-time lesson with no Lean (site owner, integrator)

Status: resolved 2026-12-02 by the site owner (the second shape: a `lint-allow: read-the-error` kind). Before: open request (site owner: the lint; integrator and owner: the ruling). **Blocking for §16.2** ("0 lint errors in chapter 26"), escalated by the round-1 fixer on 2026-12-02; every other check of 26-00 passes. The round-1 review ruled out adding Lean to 26-00 (CURRICULUM §4.5). Recorded 2026-12-01 by the 26-00 builder. Extends `DECISIONS/open-26-requests.md` §4 (the chapter lead's request for the waiver) with the lint evidence.

## Evidence

`node site/build.mjs` reports, for the 26-00 lesson:

```text
error    chapters/26-state-machines/lessons/00-distributed-systems-words-from-zero.md:1  every lesson from chapter 04 on needs a :::read-the-error block (§3.2)
```

The rule is `site/lib/lint.mjs` (`if (chNum >= 4 && chNum < 50 && !has('read-the-error'))`); it has no exception for `lane: first-time` and no `lint-allow` kind. CURRICULUM §4.5 says 26-00 has "no Lean", and the builder's brief says "NO LEAN anywhere", "No `:::read-the-error`". A `:::read-the-error` renders a Lean message from `generated/out/`, so the two rules cannot both hold.

## What the chapter does now

26-00 ships without a `:::read-the-error`, without a read-the-state item, and with `explain: program` (the prompts' "code" read as "this protocol"). The build reports the one error above for the lesson; nothing else in 26-00 fails. The deviation is recorded in `AUDIT-LOG/26.md` (26-00 entry).

## Request

Exempt from the read-the-error rule a lesson with `lane: first-time` whose files hold no Lean (23-00 has a demo and keeps its block; 26-00, and possibly 35-00 and 36-00, have none). Two shapes would do: skip the rule when `fm.lane === 'first-time'` and the lesson has no `lean` fence and no `:::state`; or add a `lint-allow: read-the-error reason=…` kind, which 26-00 would then carry with the reason "first-time lesson without Lean (CURRICULUM §4.5)". When the exemption lands, 26-00 needs no change for the first shape, or one marker line for the second.

## Site owner, 2026-12-02 (branch round): resolution

Landed: `site/lib/lint.mjs` accepts `<!-- lint-allow: read-the-error reason=… -->` on a `lane: first-time` lesson only, and refuses it (an error) on any other lesson; a marker on a lesson that has the block is a warning. 26-00 carries the marker in RECALL, after "This lesson has no Lean." AUTHORING §3.2 (the `:::read-the-error` row) and §7.10 (the read-the-state item) record the waiver. CURRICULUM's 23-00 line now reads "no proofs; `#eval` and small definitions checked by `#guard`". `node site/build.mjs` ends `lint: 0 errors`. Test: `site/test/branch.test.mjs` (read-the-error).
