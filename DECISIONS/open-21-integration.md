<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-21 Integration: what still stops chapter 21 from passing CI

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner: §1, §2; §3 is a record; integrator: §4 to §6). **Blocking** for chapter 21's definition of done through §1 (`DECISIONS/open-21-registry.md`). Recorded 2026-12-02 by the chapter 21 integrator.

## Evidence

All commands from the repository root on 2026-12-02, real tree unless a scratch copy is named.

- `./prove dev constructs --check` → "core: not registered yet (20 tokens): … xs[i] if h : … then … else {x : α // p x} .val .property Fin n ↑ Coe CoeFun CoeSort Fin.ext Fin.val_inj …".
- `./prove check <ID> --reference` fails check 12 on the real tree for 11 of the chapter's 22 graded items, each only on a row of `open-21-registry.md`: `21-01-ex1`, `21-04-ex1`, `21-review`, `21-ai2`, `21-gate`, `21-gate-twin` (construct `termDepIfThenElse`, row `dite`); `21-02-ex1`, `21-02-ex2`, `21-02-st` (`Subtype.val`, `Subtype.property`); `21-03-ex1` (`Fin.val` and `termDepIfThenElse`); `21-03-ex2` (`Fin.ext`). On a scratch copy patched with that file's JSON block, all 11 → "goal met: pass".
- `./prove dev vacuity` exits 1 for three items:
  - `21-gate`: "Full  lists the reference objects: NOT CAUGHT (no object of the right type found in the `kills` statements)", `open-21-gate-requests.md` §1.
  - `21-03-ex1`: "prevSlot  a constant (`default`): NOT CAUGHT", `open-21-03-vacuity-fin-result.md` (`default : Fin cap` does not elaborate).
  - `21-04-ex2`: "NonEmptyList.append  a constant (`default`): NOT CAUGHT". `append {α : Type} (xs ys : NonEmptyList α) : NonEmptyList α` has no `Inhabited (NonEmptyList α)` for an arbitrary `α`, and no instance can give one (an empty `α` has no head), so the variant does not elaborate. No learner can write this answer either. The identity (`xs`) is caught through `solutions/…/04-ex2-a-pool-never-empty/vacuity/Identity.lean`.

## What the chapter does now

- Items are written to the registry rows and verified on the patched scratch copy. Prose writes the unregistered constants as code spans (restore table in `open-21-registry.md`).
- `21-04-ex1` gains a domain default in supplied text, `instance : Inhabited Split := ⟨⟨10000, 0, rfl⟩⟩` ("no release yet: all of the traffic goes to the stable version"), the shape the review and the twin already use (`open-21-gate-requests.md` §2), plus author refutations `vacuity/Constant.lean` and `vacuity/Identity.lean`. Its vacuity guard now exits 0.
- `21-04-ex2` ships as it is: an instance cannot exist for every `α`.

## Request

1. **Engine owner, blocking:** the registry entries of `open-21-registry.md`.
2. **Engine owner, not blocking for the lessons, blocking for `dev vacuity --all`:** when the `default` variant does not elaborate (no `Inhabited` instance for the result type, as for `Fin cap` and `NonEmptyList α`), report the constant probe as "not applicable" and do not count it. This is the request of `open-21-gate-requests.md` §2 and `open-21-03-vacuity-fin-result.md`, with a third case that no item-side instance can fix. Together with `open-21-gate-requests.md` §1 it lets `./prove dev vacuity --all` pass on chapter 21.
3. **Record, no request:** the build warns that the 21-05 slug `inside-the-type-or-beside-it` ends in "it". The slug is the whole title, not a truncation, so the chapter keeps it; the owner may rename it before URLs freeze (and add the old slug to `site/redirects.old.json`).

## Round 1 fixer additions (2026-12-02)

4. **Integrator, slug.** Proposal: rename lesson 21-05 to "Inside or beside the type", slug
   `inside-or-beside-the-type`, before URLs freeze. The build warns about the slug ending in "it"
   (`node site/build.mjs`: "21-05: slug "inside-the-type-or-beside-it" ends in "it""). The rename
   touches `chapter.json` (title and slug), the lesson front matter and file name, every
   `{{lesson 21-05}}` link (unchanged, the ID stays) and needs the old slug in
   `site/redirects.old.json` and a regenerated `generated/short-urls.json`. The chapter task does
   not edit `generated/`, so the integrator makes the change in one step.
5. **Integrator, schedule rows.** After review round 1, lesson 21-03 shows `CoeFun` and `CoeSort`
   only inside a `:::deeper` fold (their instances from `demos/CoeKinds.lean`); `Coe` keeps its
   `#check` card in the trunk. Review round 2 asked for them to leave the lesson's `constructs`.
   **Chapter applied (round 2 fixer, 2026-12-02):** `CoeFun` and `CoeSort` removed from the 21-03
   front matter and `chapter.json`, and, so that `scripts/ci/split-check.mjs` keeps agreeing, from
   the 21-03 row of `generated/schedule.constructs.json` (items, and the text now reads "`Coe`
   (with a note on `CoeFun`, `CoeSort`)"). That is an edit of a shared seed file in one row only;
   please confirm it or redo it your way. Their registry rows are withdrawn from
   `open-21-registry.md`.
6. **Integrator, other chapters (out of scope here).** Review round 1 found that every choice
   commit of chapter 21 listed the correct answer second, which `site/lib/md.mjs` renders as option
   B, so the answer could be guessed by position. Chapter 21 now varies it (A, B, C and D; the
   distribution is in `AUDIT-LOG/21.md`). Reference chapter 05 has the same pattern and should get
   the same fix; a lint that warns when one letter holds most of a chapter's correct answers would
   catch it course-wide.

## Round 2 fixer additions (2026-12-02)

- §1 is escalated again, with the five blocking rows and the 10 item ids in one table (`open-21-registry.md`, "Round 2: the rows that block, exactly").
- §2: review round 2 asked for author refutations of the `default` variants of `21-03-ex1` and `21-04-ex2`. No honest one exists, and one that does not mention the definition would game the guard; the reasons are in the round 2 addendum of `open-21-03-vacuity-fin-result.md`. The request stands.
- §5 applied by the chapter (schedule row of 21-03), for the integrator to confirm.

## Integrator, branch fixes (2026-12-02)

§3, §4: 21-05 is now "Inside or beside the type", slug `inside-or-beside-the-type` (chapter.json, front matter, file name, the chapter's PREDICT/README/HINTS/CONCEPTS headings, CURRICULUM); the old slug is in `site/redirects.old.json`; `generated/short-urls.json` regenerated. §5: the 21-03 row edit is confirmed (`CoeFun`, `CoeSort` stay out of the row; the row now also carries `↑` again at 31-02 on the math paths). `abbrev` has a reading-only row at 21-02. §6: chapter 05's choice commits now put the correct answer at A, B, C and D (2, 3, 4, 1 of 10), and `site/lib/lint.mjs` `lintAnswerPositions` warns when one letter holds most of a chapter's correct answers (it currently warns for chapters 00, 03, 04, 06, 07, 09, 10, 11, 20, 22, 25, 26, 32 and 36).

## Engine owner resolution (branch fixes, 2026-12-02)

- §1: landed (open-21-registry.md resolution).
- §2: `./prove dev vacuity` reports "not applicable" (exit 0) when a variant does not elaborate (`default` at `Fin cap`, `NonEmptyList α`; an ill-typed identity) and when the argument type depends on the definition's own parameters. `./prove dev vacuity 21-03-ex1 21-04-ex2 21-gate` exits 0.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 and §2 done. No engine item open.
