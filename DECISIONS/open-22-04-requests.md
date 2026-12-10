<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-22-04 Requests from lesson 22-04 (Sound and complete)

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (§1 applied by the integrator on 2026-12-02, see the end of this file; engine owner: §2 is already tracked by `DECISIONS/open-21-registry.md`). §2 is not blocking. Recorded 2026-12-02 by the 22-04 lesson builder.

## 1. Misconception placements for the two COMMIT distractors

### Evidence

`node site/build.mjs`:

```text
error    chapters/22-hoare-triples/lessons/04-sound-and-complete.md:52  misc=M2 is tested here, but site/misconceptions/M2.json has no placement for 22-04; add { "lesson": "22-04", "note": "revisit" } (or "preview") there and in chapter.json
error    chapters/22-hoare-triples/lessons/04-sound-and-complete.md:67  misc=M75 is tested here, but site/misconceptions/M75.json has no placement for 22-04; add { "lesson": "22-04", "note": "revisit" } (or "preview") there and in chapter.json
```

The brief for 22-04 assigns both tags: commit a, distractor "run the search on more keys before deciding" (`misc=M2`, tests are almost a proof); commit b, distractor "the result is either `none` or `some idx`" (`misc=M75`, a contract that every program meets).

### What the lesson does now

Keeps both tags as the brief asks. The lesson's own callout is `:::misconception M71` (revisit), already placed for 22-04.

### Request

- Integrator: add `{ "lesson": "22-04", "note": "revisit" }` to `site/misconceptions/M2.json` and to `site/misconceptions/M75.json`.
- Lead: add `{ "id": "M2", "note": "revisit" }` and `{ "id": "M75", "note": "revisit" }` to the `misconceptions` of 22-04 in `chapters/22-hoare-triples/chapter.json`, in the same change.
- If either is refused, the fallback is to retag the two distractors: M2 to a new local tag `more-runs-settle-none` (lesson 22-04, belief "running a search on more keys tells you what one `none` meant", truth "only a completeness theorem says what `none` means; more runs sample inputs"), and M75 to the existing `misc=M71`. Tell the builder which.

## 2. `xs[i]` is not registered yet (tracked elsewhere)

### Evidence

Policy spike on a scratch copy, `./prove --root <copy> check 22-04-st --reference`, with `arr[j]` written in the learner region of `bsearch_finds`:

```text
  policy: `arr[j]` is not part of the course yet, so it cannot be used here (construct `[_]`) (line 70, SortedUse.bsearch_finds)
```

### What the lesson does now

The reference writes `_` for the target (`exact bsearch_complete arr _ 0 arr.size …`), and the README and hint 2 tell the learner to do the same. Supplied text (definitions and statements) uses `arr[mid]`, `arr[j]` and `arr[idx]` freely, since it is not policy-checked. A learner who writes `arr[j]` in the GAP is refused by check 12 until `DECISIONS/open-21-registry.md` lands; after that, both forms pass and nothing in 22-04 needs to change.

### Request

None beyond `DECISIONS/open-21-registry.md` (`get-proof`, `«term__[_]»`, lesson 21-01).

**Chapter applied (§1), 2026-12-02, chapter 22 integrator.** `{ "lesson": "22-04", "note": "revisit" }` added to `site/misconceptions/M2.json` and `site/misconceptions/M75.json`, and `{ "id": "M2", "note": "revisit" }`, `{ "id": "M75", "note": "revisit" }` to 22-04's `misconceptions` in `chapter.json`; both distractors keep their tags, and the build reports no 22-04 error. §2 is still open (tracked by `DECISIONS/open-21-registry.md`).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §2 done with open-21-registry. No engine item open.
