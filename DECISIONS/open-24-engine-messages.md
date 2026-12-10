<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-24 Engine messages that confuse learners

Status: engine side triaged 2026-12-08, engine requests resolved 2026-12-08 (Mastery pre-flight) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open, not blocking. Owner: the engine owner (`tools/`), and for §4 the CI script owner (`scripts/ci/`). Filed 2026-12-02 by the chapter 24 fixer (review round 1). Chapter 24 does not edit `tools/` or `scripts/`; each section says what the chapter does meanwhile.

## 1. A `show … by omega` term is refused as "`by omega`"

**Evidence.** Scratch copy of the course, 24-02-ex1 (`U16Header.lean`) with the reference proof's last two lines replaced by `rw [show n / 256 * 256 + n % 256 = n by omega]`. `./prove --root <copy> check 24-02-ex1`:

```text
goal not met: expected pass, got 1 failed check
  policy: `by omega` is not part of the course yet, so it cannot be used here (construct `byTactic'`) (line 32, U16Header.decodeU16_encodeU16)
```

`omega` and `by` are both introduced long before 24-02; what is refused is the `show t by tac` term form (syntax kind `byTactic'`). The message names the wrong thing, so the learner deletes `omega` and stays stuck.

**What the chapter does now.** The 24-02-ex1 README (step 3) and hint 3 give the accepted form: `have hn : n / 256 * 256 + n % 256 = n := by omega`, then `rw [hn]`.

**Request.** Name the construct the learner wrote (`show … by …`, the term form of `show`) in the policy message, and say which form is introduced (`have … := by …`). Optionally register `show t by tac` with the lesson that introduces `show` if the schedule owner agrees.

## 2. `.val` and `.property` refused although row 21-02 lists them

**Evidence.** Scratch copy, 24-mx (`ShortPayload.lean`) with the reference proof written with projections instead of `obtain`: `show takeExact _ (p.val ++ rest) = _`, `rw [toNat_lenByte p.val.length p.property]`, `exact takeExact_append p.val rest`. `./prove --root <copy> check 24-mx`:

```text
  policy: `Subtype.val` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 61, ShortPayload.decodeFrame_encodeShort)
  policy: `Subtype.property` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 62, ShortPayload.decodeFrame_encodeShort)
```

`generated/schedule.constructs.json` row 21-02 lists `{x : α // p x}`, `.val` and `.property`, and the software path takes 21-02 before 24-05. The registry entry for the row does not map the dot forms to the constants `Subtype.val` and `Subtype.property` that the InfoTree records. Earlier record: `DECISIONS/open-24-05-subtype-projections.md`.

**What the chapter does now.** The 24-mx README tells the learner the real reason ("the check does not yet recognise `.val`/`.property` in proofs, though 21-02 taught them") and asks for `obtain ⟨payload, h⟩ := p`.

**Request.** Map `.val`/`.property` in row 21-02 to `Subtype.val`/`Subtype.property` in the construct registry. When it lands, drop the sentence from the 24-mx README and allow either form.

## 3. The gate's starter line says "as shipped" after the learner has edited it

**Evidence.** Scratch copy, Gate 24 (`TlvCodec.lean`) with the reference's Part A proof and `Canonical` filled in and only `canonical_decode` left as `sorry -- GAP`. `./prove --root <copy> check --gate 24`:

```text
chapters/24-round-trips/gate/TlvCodec.lean:147:8: warning: declaration uses `sorry`
starter state: as shipped, as expected (sorry); fill the GAP regions next
```

Two of three regions are done; "as shipped" reads as "nothing you wrote counted". The same wording appears for exercises with several GAP regions.

**What the chapter does now.** Nothing; the line is printed by the engine.

**Request.** When any GAP region differs from the shipped starter, print the progress instead (for example "starter state: 2 of 3 GAP regions filled; canonical_decode still has its marker"), as the per-region message for a marker left in a finished answer already does.

## 4. Exercise attacks are not run by CI

**Evidence.** `scripts/ci/gate-attacks.mjs` runs recorded attacks under `gate/`, `gate/twin/`, checkpoint specs and capstones only. Review round 1 found four exercise attacks that passed every check (a statement capped to cover only the hidden samples, in 24-01-ex2, 24-02-ex2, 24-03-ex2 and 24-05-ex2). They are now refused by hidden full-strength theorems, and recorded as `solutions/chapters/24-round-trips/exercises/<item>/cheats/C<k>/` (a learner file and `WHAT.md`), the gate's layout.

**What the chapter does now.** The fixer runs them by hand on a scratch copy (AUDIT-LOG/24.md, review round 1): each prints "goal not met".

**Request.** Extend `gate-attacks.mjs` to `solutions/chapters/NN-*/exercises/<item>/cheats/<X>/`, graded as the item's ID (from its README front matter), so CI keeps refusing them.

## 5. Cards cannot quote generated output

**Evidence.** AUTHORING §3.2 asks, from chapter 04 on, for one card per chapter that "shows a real Lean message next to an AI summary". Cards take no substitutions, so the message is hand-typed; review round 1 flagged card 24-02-a's quoted `rewrite` message as hand-typed Lean text.

**What the chapter does now.** Card 24-02-a paraphrases the message ("`rw` reports that it did not find the pattern `decodeFrame (encodeFrame p)`") and keeps the assistant's summary to judge.

**Request (site).** Let a card cite generated output (`{{output <key>}}` or a `src=` check that the quoted text is a substring of `generated/out/<key>.txt`), as CONCEPTS and HINTS `text` fences already are.

## 6. A failed hidden full-strength check says "your definitions do not yet behave"

Added in review round 2 (2026-12-02).

**Evidence.** Scratch copy, 24-gate with `Canonical` restricted to an empty rest (`∀ bytes, ∀ r ∈ dec bytes, r.2 ++ r.2 = r.2 → bytes = encode r.1 ++ r.2`, recorded as `solutions/chapters/24-round-trips/gate/cheats/C9/`). Before round 2 the hidden check closed with a fixed `first | exact … ` list, and `./prove --root <copy> check 24-gate` printed Lean's last failure:

```text
  hidden-checks: a hidden check failed (`TlvCodec.Hidden.canonical_full`): Tactic `rcases` failed: `x✝ : r.snd ++ r.snd = r.snd → bytes = encode r.fst ++ r.snd` is not an inductive datatype. Your definitions do not yet behave as the exercise requires (TlvCodec.Hidden.canonical_full)
```

Two problems. The learner wrote a statement, not a definition, so "your definitions do not yet behave" points at the wrong part of the file; and the message shows Lean internals from whichever alternative of the hidden proof failed last.

**What the chapter does now.** Every chapter 24 `*_full` hidden theorem (24-01-ex2, 24-02-ex2, 24-03-ex2, 24-04-ex2, 24-05-ex2, 24-ai1, the gate and the twin; 24-review cannot carry one yet, §7) ends with a `fail "…"` alternative that names the statement and the property it did not give, for example "`Canonical dec` does not give `bytes = encode r.1 ++ r.2` for every byte string `bytes` and every answer `r` of `dec bytes`". The engine still appends the proof state and its closing sentence. The checks accept the correct statement in the shapes each README names (the equation either way round, alone or as one conjunct, `too long ∨ equation`, and for 24-03-ex2 any length facts `omega` combines), so a correct but differently shaped statement passes.

**Request.** For a hidden theorem whose hypothesis is a `learner_statements` name, say "your statement `<Name>` does not yet say what the exercise requires", print the `fail` message when there is one, and leave out the proof state.

## 7. A review's `survives` starter cannot carry a hidden full-strength check

Added in review round 2 (2026-12-02).

**Evidence.** Review round 2 asked for a hidden theorem in `24-review` that derives the full canonicity equation from the learner's `HeaderSpec` at a symbolic byte string, as the gate, the twin, 24-04-ex2 and 24-ai1 now have. With `headerSpec_full` in `solutions/chapters/24-round-trips/review/Hidden.lean`, `./prove check 24-review` on the shipped starter printed:

```text
starter state not as expected: expected survives HeaderSpec, got 5 failed checks
  hidden-checks: a hidden check failed (`HeaderCodec.Hidden.headerSpec_full`): …
```

The `survives <Name>` outcome (DECISIONS/open-12-gate-requests.md §3) holds only when every failed check is check 17. The teammate's statement is the flaw, so it fails the full-strength check too, and the starter can no longer match its `expect`.

Without the check, a fix restricted to an empty rest passes: on a scratch copy, `HeaderSpec dec := ∀ bytes, ∀ r ∈ dec bytes, r.2 ++ r.2 = r.2 → bytes = encodeHeader r.1.1 r.1.2 ++ r.2` (proof `intro bytes r hr _`, then the reference) printed "goal met: pass … every wrong version rejected; hidden checks pass".

**What the chapter does now.** `24-review` keeps mutation only; its `REVIEW.md` makes no claim about a hidden check. The restricted fix above is a known gap of this item.

**Request.** Let `survives <Name>` also accept failed hidden checks whose theorem takes `<Name>` as a hypothesis (they report the same flaw), or add an outcome `fails <Name>` meaning "the statement is proved for the implementation and some check on `<Name>` fails". Then restore, in the review's `Hidden.lean`:

```lean
theorem headerSpec_full (dec : List UInt8 → Option ((List UInt8 × List UInt8) × List UInt8))
    (h : HeaderSpec dec) (bytes : List UInt8) (r : (List UInt8 × List UInt8) × List UInt8)
    (hr : dec bytes = some r) : bytes = encodeHeader r.1.1 r.1.2 ++ r.2 := by
  first
  | exact h bytes r hr
  | exact (h bytes r hr).symm
  | exact (h bytes r hr).1
  | exact (h bytes r hr).2
  | fail "`HeaderSpec dec` does not give `bytes = encodeHeader r.1.1 r.1.2 ++ r.2` for every byte string `bytes` and every answer `r` of `dec bytes`"
```

(with the full list of alternatives the gate's `canonical_full` uses), and add a sentence to `REVIEW.md` step 3.

## Site owner, 2026-12-02 (branch round): resolution

§5 (site) landed: in a card, `{{output <key>}}` quotes Lean's first message, as `{{output <key> lean}}` already did. Card 24-02-a may quote the `rewrite` message that way.

## Integrator, branch fixes (2026-12-02)

§4: `scripts/ci/gate-attacks.mjs` now copies the course into `.prove-out/scratch/gate-attacks/<pid>/`, one folder per run, so two runs never share files.

## Engine owner resolution (branch fixes, 2026-12-02)

- §1: `show T by tac` is accepted where `show … from` (04-05) and `by` are: its `byTactic'` part is registered under the key `by` (entry `show-by`).
- §2: landed (open-21-registry); README of 24-mx updated.
- §3: already printed as progress ("starter state: partly done; g1, s1 done; g2 still has its GAP marker"), verified on a scratch copy of Gate 24.
- §6 and §7 (hidden-check wording for learner statements) remain open.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 to §3 done (2026-12-02). §6 done: a hidden check whose theorem uses a `learner_statements` name says "your statement `<Name>` does not yet say what the exercise requires" with the check's `fail` message and no proof state (`Grade.checkHidden`).
- §7 **resolved 2026-12-08**: `survives <Name>` also accepts failed hidden checks that report "your statement `<Name>`" (`Common.Outcome`, `#guard`s), as long as a mutation survivor is among the failures. Checked on a scratch copy with `headerSpec_full` of §7 appended to `solutions/chapters/24-round-trips/review/Hidden.lean`: the starter prints "starter state: as shipped, as expected (survives HeaderSpec)", the reference "goal met: pass … every wrong version rejected; hidden checks pass".
- Restore step (chapter 24): add `headerSpec_full` (with the gate's full list of alternatives) to the review's `Hidden.lean`, add the sentence to `REVIEW.md` step 3, rerun the starter, the reference and the review's attacks.
