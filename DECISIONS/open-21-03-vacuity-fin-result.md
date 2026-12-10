<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-21-03 The vacuity guard's constant variant does not elaborate at a `Fin cap` result

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner). Not blocking for the lesson's definition of done, but `./prove dev vacuity --all` (a step of `scripts/ci/check-all.sh`) reports `21-03-ex1` as NOT CAUGHT until it is resolved. Recorded 2026-12-01 by the 21-03 lesson builder.

## Evidence

`./prove --root <scratch> dev vacuity 21-03-ex1` (scratch copy patched with `DECISIONS/open-21-registry.md`):

```text
21-03-ex1  prevSlot  a constant (`default`): NOT CAUGHT (no locked theorem was refuted; prove one false in solutions/…/vacuity/Constant.lean as `theorem refute_… : ¬ …`)
21-03-ex1  prevSlot  the identity: NOT CAUGHT (not shown (…); it fits only when `cap` has type `Fin cap`)
```

`prevSlot (cap : Nat) (hCap : 0 < cap) (cur : Fin cap) : Fin cap` is the learner definition of `chapters/21-invariants-in-types/exercises/03-ex1-the-previous-slot/`. The guard replaces its body with `default`, which does not elaborate: there is no `Inhabited (Fin cap)` for a variable `cap` (a scratch file gave "failed to synthesize instance of type class Inhabited (Fin cap)", and `#print` showed the body as `sorry`). Every theorem about the variant then uses `sorryAx`, so neither the battery nor an author file `vacuity/Constant.lean` can refute it honestly.

The item does catch the honest constants. On a scratch file, with `prevSlot` replaced by `⟨0, hCap⟩` (a constant that type-checks) and by `cur` (the identity), `decide` proves `¬ (prevSlot 4 _ ⟨2, _⟩ = ⟨1, _⟩)` for both, so `kills_middle` is false for each.

## What the chapter does now

The item ships as designed (three closed evaluations, including a single-slot buffer). No `vacuity/Constant.lean` is written, because no honest refutation of an ill-typed variant exists.

## Request

When `default` does not elaborate at the result type, either report the constant variant as "not applicable (the result type has no default value)" instead of NOT CAUGHT, or accept an author-supplied constant body (for example `solutions/<item>/vacuity/Constant.body` holding `⟨0, hCap⟩`) and refute that variant as usual.

## Round 2 addendum (chapter 21 fixer, 2026-12-02)

Review round 2 asked for `solutions/…/vacuity/Constant.lean` refutations for `21-03-ex1` (constant and identity) and `21-04-ex2` (constant). They are not written, because no honest one exists:

- In both items the guard's variant does not elaborate: `default : Fin cap` (no `Inhabited (Fin cap)` for a variable `cap`), `cap` as the body of `prevSlot` (a `Nat` where a `Fin cap` is expected), and `default : NonEmptyList α` (no `Inhabited α` for an arbitrary `α`). The variant's body becomes `sorryAx`, so every theorem that mentions the definition depends on `sorryAx`, and `runRefutation` (tools/Prove/Dev/Vacuity.lean) rightly drops it (`!d.usesSorry`; the axiom list in `tools/Worker/Decls.lean` is transitive).
- The guard accepts any theorem named `refute_…` with no `sorry` and no error, whether or not it mentions the definition. A `Constant.lean` that refutes something unrelated would turn the line to "caught" without catching anything; that games the guard, so the chapter does not do it.
- No learner can write either variant: Lean refuses the file first.

`./prove --root <scratch> dev vacuity` on 2026-12-02 (patched copy) still prints NOT CAUGHT for the constant of `21-03-ex1` and of `21-04-ex2`, and for `21-gate`'s object listing (`open-21-gate-requests.md` §1); every other variant of the chapter's definition items is caught, or is an ill-typed identity that the guard reports without counting. The request above (report "not applicable" when the variant does not elaborate) covers all three.

## Engine owner resolution (branch fixes, 2026-12-02)

Resolved: a `default` variant that does not elaborate (no `Inhabited (Fin cap)`) is reported "not applicable (the variant does not elaborate, so no answer can take this form: …)" and not counted. `./prove dev vacuity 21-03-ex1` exits 0; no author refutation is needed.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done ("not applicable" for a variant that does not elaborate). No engine item open.
