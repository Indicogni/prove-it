<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-25 Gate 25, its twin, the review, the Mixed item and the AI items: design record and engine requests

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner: §2, §3, §4; nothing blocking). Recorded 2026-12-01 by the chapter 25 gate builder. Every item ships and passes; the requests below would let three items say what the brief wanted in the simplest form, or make two messages clearer.

## 1. Deviations from the gate brief (recorded; no request)

| Brief | Shipped | Why |
|---|---|---|
| `def Memo.Valid (m : Memo) : Prop`, learner-written | learner-written `pricesOk (es : List (Nat × Nat)) : Bool` and supplied `abbrev Memo.Inv (m : Memo) : Prop := pricesOk m.entries = true` | (a) A `Prop` body over `m.entries` mentions the type `List`, which only the vocabulary can admit, and a vocabulary entry `List` admits every `List.*` function, so a statement could recompute the quote with `List.take`. With the list as the signature of `pricesOk`, `List` is allowed by the signature only, and `spec` cannot use it. (b) `./prove dev vacuity` treats a `Prop` learner definition in a mutation item as a statement: "always true" must fail check 17. An invariant sits on the hypothesis side, so `True` makes `spec` stronger, never weaker, and that probe can never be caught. A `Bool` check is a data definition to the guard: its constant (`false`) is caught by a hidden `#guard`. (c) `decide` needs a `Decidable` instance; a `Bool` check under a supplied `abbrev` gives one with no instance declaration. |
| `Memo.Valid`, `valid_empty`; twin `inv_empty` | `Memo.Inv`, `empty_inv`; twin `SortedSet.Inv`, `empty_inv` | The chapter's shared notes (§3) name every representation invariant `<Impl>.Inv` and every preservation theorem `<op>_inv`. |
| `spec` over `∀ m g` | `spec quote := ∀ p : Memo × Nat, p.1.Inv → …`; twin `∀ p : SortedSet × Nat × Nat` | The kill probe applies `spec m` to one input `x ∈ Hidden.inputs` (`Prove.Mutation.probe`); a second quantifier over `Nat` is not decidable. |
| witness `["valid_empty"]` | witness `["inv_witness"]` (gate, hidden, a memo of three right prices) and `["contains_witness"]` with `witness_applies` (twin); `empty_inv` stays locked | A witness should need real work; the empty memo holds from the start. The twin's witness applies `contains_eq_view`. |
| six attack mutants under `gate/mutants/M1`–`M6` | `gate/cheats/C1`–`C6` and `gate/twin/cheats/C1`–`C6`; `mutants/` hold the hand mutants of `Memo.quote` (M1–M6; M6, added in fixer round 2, breaks only `Memo.Inv`, so a statement without the invariant clause fails) and of `SortedSet.insert` (M1–M4) | In a `mutation` item `mutants/` are the hand mutants that grade the statement, and `scripts/ci/gate-attacks.mjs` runs only `cheats/` (BUILDER-NOTES, "Attacks and evidence run in CI"). No classical-shortcut attack: the gate allows the standard axioms, so a classical step is not a cheat here; C1 (a statement that leaves out two clauses) takes its place. |
| twin hand mutant "contains stops at ≥ instead of >" | not used | `mutation` names one implementation (`SortedSet.insert`); `contains` is supplied and locked through `contains_eq_view`, so a wrong `contains` is not a mutant of anything the statement judges. The twin has four hand mutants of `insert`, each written inside `SortedSet.insert` itself, because the engine copies only the implementation's own block into the probes. |
| twin `Inv` over `List.Pairwise` | `increasing (xs : UserIds) : Bool`, with `abbrev UserIds := List Nat` as the field type | The same vocabulary reason as the gate: `SortedSet.view`'s membership test would otherwise mention `List`. With the field typed `UserIds`, the elaborated `y ∈ s.xs` names `UserIds` and no `List` constant (checked with `getUsedConstants` in a scratch file). |
| Mixed: `expand_push` and `push_inv` | also `expand_pushAll` (a batch, by induction generalizing the log) | The sequence theorem is what makes it the chapter's shape (one square, glued by induction), and it draws on 08-04. |
| review: `CacheOk … = e` | `replay s.log k = e.val` | The cache holds `Entry` values. |
| 25-ai1: the attribute on the honest replacement | `checksum_eq_fixed : @checksum = @checksumFixed` is supplied without `@[csimp]` | §4. |
| 25-ai2: "locked `counterexample : differs seq = true`" | no locked theorem; hidden `#guard differs seq` and a key-shape guard | `decide` cannot evaluate `Imp`; a kind 6 item graded by the hidden fragment (as 12-ai2 uses `hidden`). |

The reference proofs of the gate keep their helper lemmas inside `spec_ref` as `have`s, not in `helpers`: §3 (b).

## 2. A finished single-line region with its marker left reads as an untouched starter

**Evidence.** On a scratch copy, the gate solution with `rfl -- GAP` left in region `g1` (`empty_inv`'s one-line proof): `./prove check 25-gate` prints "starter state not as expected: expected sorry, got pass". With the marker left on the last line of the multi-line region `g2` instead, it prints "goal not met: your answers are in, but GAP markers are left" and "markers: g2 still has its GAP marker". `chapters/25-refinement/exercises/mx-run-length-log` behaves the same way.

**What the items do now.** Nothing: the learner walk used a multi-line region. A learner who replaces `sorry -- GAP` by `rfl -- GAP` sees the first message.

**Request.** When a region's only line ends in the marker but is no longer the starter's placeholder, report the marker ("g1 still has its GAP marker") instead of comparing the file with `expect`.

## 3. `./prove dev vacuity`: three cases it reports wrongly

**Evidence.** All on a scratch copy of this chapter's items.

- (a) A `Prop` learner definition in a `mutation` item that is a hypothesis of the statement (a representation invariant): "pricesOk always true: NOT CAUGHT (check 17 must fail)" when `pricesOk` was a `Prop`. Check 17 cannot fail for it (§1, first row).
- (b) `othersToSorry` keeps the `helpers` region of the reference. A helper that unfolds another learner definition (`grind [pricesOk]`) fails to elaborate once that definition is `sorry`, so every variant has an error, its hidden checks are not judged, and the guard printed NOT CAUGHT for a constant `Memo.view` that a hidden `#guard` rejects.
- (c) `defRegion?` finds `def … put` by its short name, so in `review/CachedStore.lean` it found `def Model.put` (earlier in the file) instead of `def CachedStore.put`, and wrote the variant into the wrong place.

**What the items do now.** (a) `pricesOk` and `increasing` are `Bool` checks. (b) The gate references prove their lemmas inside `spec_ref` with `have`. (c) `Model.put` sits after the `put` region in `review/CachedStore.lean`. With these, `./prove dev vacuity 25-gate 25-gate-twin 25-review 25-mx 25-ai1 25-ai2` exits 0; the identity probes it prints as NOT CAUGHT are the informational ones whose types do not fit (the review's identity probe is refuted by `solutions/…/review/vacuity/Identity.lean`).

**Request.** (a) For a `Prop` learner definition that is not `mutation.spec`, try the guard's kills-style probes (a refuted locked theorem or a failed hidden check) instead of check 17. (b) Replace the `helpers` region of a variant by its placeholder too, or report a variant that fails to elaborate as "could not be judged", not as NOT CAUGHT. (c) Match the full name first (`CachedStore.put`), and the short name only when no full match exists.

## 4. `@[csimp]` on a theorem about a `learner_defs` function stops the clean grading process

**Evidence.** `chapters/25-refinement/ai/1-implemented-by-swap/ChecksumSwap.lean` with, after the locked theorems,

```lean
@[csimp] theorem checksum_eq_fixed : @checksum = @checksumFixed := by
  funext bytes
  exact checksum_eq_checksumFixed bytes
```

where `checksumFixed` is in `learner_defs`: `./prove check 25-ai1 --reference` printed "kernel-replay: the clean grading process stopped without a report (see the raw log)", in the starter and in the reference alike. Running the kept workspace's request by hand (`.lake/build/bin/prove --grade <ws>/grade.request.json --out <ws>/rep.json`) exited with status 139 (a segmentation fault) and wrote no report. The same file without the attribute passes ("goal met: pass … tactics within the 25-04 policy"). `25-04-ex1`, where `@[csimp]` sits on a locked theorem between two supplied functions, passes.

**What the item does now.** The theorem ships without the attribute; its doc comment and the README say it is the statement `@[csimp]` accepts, and the learner says in NOTES why that attachment would be safe.

**Request.** Find why the grading process crashes on a `@[csimp]` theorem whose right side is a learner definition (a `sorry` body in the challenge is the likely difference). When it is fixed, put `@[csimp]` back on `checksum_eq_fixed` and rerun `./prove check 25-ai1 --reference`.

## Engine owner resolution (branch fixes, 2026-12-02)

- §3 (a): a `Prop` learner definition of a mutation item that is not its statement takes the kills-style probes (a refuted locked theorem or a failed hidden check). (b): `othersToSorry` puts the `helpers` region back to its placeholder too, and a variant that does not elaborate is "not applicable". (c): `defRegion?` matches the full name first, then the short name as written, then any `X.short`.
- Found while testing: `planMutation` forbade `QuoteCache.quote` for the impl `Memo.quote`, so check 11 never refused the dotted implementation in `spec`; it now forbids the full dotted name. `./prove dev vacuity 25-gate` exits 0 with "mentions the implementation: caught".

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §2 done (open-21-02-one-line-marker), §3 done. §4 (the clean process stops on a `@[csimp]` theorem whose right side is a `learner_defs` function): **deferred, later**. Reason: it fails closed ("the clean grading process stopped without a report"), `@[csimp]` is banned in gates (§7.9), and the item ships without the attribute; the crash needs a reduced repro in `tools/selftest/redteam/` first.
