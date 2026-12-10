---
id: 23-02-ex2
tier: core
minutes: 8
lesson: 23-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Find the quota bug

A storage service admits an upload of `req` bytes when `withinQuota used req quota` is `true`: the bytes the tenant has already used plus the request must fit in the quota. All three are `UInt64` byte counts. The check looks right. Find an upload it admits although the request alone is larger than the whole quota, and pin it as the theorem `withinQuota_wrongly_approves`.

1. Search first, in a file of your own. This item's file is locked outside its GAP, so do the search elsewhere: run `./prove my-proofs init` once, create `my-proofs/QuotaSearch.lean`, and copy `withinQuota` into it. Put `import Std.Tactic.BVDecide` on its first line. Below the definition, state the property you expect: `theorem admitted_fits (used req quota : UInt64) (h : withinQuota used req quota = true) : req ≤ quota`. Prove it with `unfold withinQuota at h` and then `bv_decide`.
2. Put the cursor on the `bv_decide` line and read the assignment in the Infoview. Check it on paper: does `used + req` wrap?
3. In GAP g1 of `QuotaBug.lean`, replace `sorry` with `⟨used-value, req-value, quota-value, by decide⟩`, each value a decimal or hexadecimal numeral (hex with underscores shows the bits of large ones); a power such as `2 ^ 63` makes `decide` stop (lesson 23-05).
4. Delete the `-- GAP` marker. Then delete `my-proofs/QuotaSearch.lean` now, or rename it to `my-proofs/QuotaSearch.lean.off` to keep it. It was a search, not an answer, and it does not build: `admitted_fits` is false, so `bv_decide` ends in an error by design. A file that does not build breaks every later export: `./prove my-proofs export` copies every file in `my-proofs/` whose name ends in `.lean` into the project it makes, and `lake build` there builds them all, so one file with an error makes the whole build fail. A name ending in `.lean.off` is left out.

A math variant of the same skill is `23-02-ex2m`; do either.

Repo path: `chapters/23-bits/exercises/02-ex2-find-the-quota-bug/QuotaBug.lean`

Done when: `./prove check 23-02-ex2` prints "goal met: pass".
