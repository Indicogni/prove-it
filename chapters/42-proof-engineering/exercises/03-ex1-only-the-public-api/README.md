---
id: 42-03-ex1
tier: warm-up
minutes: 5
lesson: 42-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Only the public API

Your file starts with `import QuotaKit`, a small quota library. The grader checks your file twice, once against each of two versions of that library, and it passes only if it passes against both. The two versions offer the same API:

| Name | What it is |
|---|---|
| `Quota` | a structure with two fields, `used` and `limit` |
| `Quota.remaining q` | the units left before the limit: `limit - used`, and 0 once `used` passes `limit` |
| `Quota.charge n q` | the quota after `n` more units of use |
| `Quota.remaining_eq` | `q.remaining = q.limit - q.used` |
| `Quota.used_charge` (`@[simp]`) | `(q.charge n).used = q.used + n` |
| `Quota.limit_charge` (`@[simp]`) | `(q.charge n).limit = q.limit` |
| `Quota.remaining_charge` (`@[simp]`) | `(q.charge n).remaining = q.remaining - n` |

What is behind the API differs. Version 1 is an ordinary Lean file, and its `remaining` goes through a helper that the table leaves out. Version 2 is a `module` file: its `remaining` goes through a different helper, private to the module.

1. `charge_fits` (GAP `g1`): a charge that fits takes exactly its size off what remains.
2. `nothing_left` (GAP `g2`): a quota used up to or past its limit has nothing left.

Use the names in the table and nothing else from the library. The last two theorems apply yours to quotas that meet their hypotheses; they pass once your proofs do.

Your editor cannot load `QuotaKit`: the module exists only in the grader's workspace, where `./prove` builds each version. Write the proofs, then run `./prove check 42-03-ex1`; it prints Lean's messages and names the version that failed.

File: `chapters/42-proof-engineering/exercises/03-ex1-only-the-public-api/PublicApi.lean`

**Working without the Infoview.** Your editor cannot load the library: it exists only in the grader's workspace, so the Infoview shows no goals here. Read the library's statements in the table above. Put `trace_state` on its own line in a proof and run the check: it prints the goal at that line as an "information" message. Read Lean's message before the line that names a version: a mistake such as a typo fails against every version, and the check still names the first. The grader prints only the failing version's messages, never a passing version's warnings.

Done when: `./prove check 42-03-ex1` prints "goal met: pass".
