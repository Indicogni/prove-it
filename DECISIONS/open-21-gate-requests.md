<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-21-gate Requests from the chapter 21 gate builder

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner: §1, §2, §3). §1 is **blocking for CI** (`dev vacuity --all` exits 1 on
`21-gate`); §2 and §3 are not blocking. Each section names the workaround the items ship with.
Recorded 2026-12-01 by the chapter 21 gate builder. Every graded item of this file also waits on
`DECISIONS/open-21-registry.md` (row `dite`, see the AUDIT-LOG entries).

## 1. `dev vacuity`: object listing for a definition over a dependent type (engine)

**Evidence.** On a scratch copy patched with the registry rows of `open-21-registry.md`,
`./prove --root <scratch> dev vacuity 21-gate` prints
"21-gate  Full  lists the reference objects: NOT CAUGHT (no object of the right type found in the
`kills` statements)" and exits 1. `Full {cap : Nat} (q : BoundedQueue cap) : Prop` has the
argument type `BoundedQueue cap`. A reference object must have one concrete capacity
(`⟨[1, 2], by decide⟩ : BoundedQueue 2`), and `referenceObjects` compares the declared type as
text (`declaredType` against `firstBinderType`), so no object can ever match: `BoundedQueue 2` is
not `BoundedQueue cap`. A named object would not help either, because the listing variant
`q = fullPair` is ill-typed for an arbitrary `cap`. This is the dependent-type case of
`open-26-gate-requests.md` §1.

**What the gate does now.** The kills name their queues with anonymous constructors, and
`solutions/chapters/21-invariants-in-types/gate/vacuity/extra/` lists the object listings a
learner can actually write for a dependent type, each with an author refutation:
`ListsItems.lean` (`q.items = [1, 2]`) and `FixedCapacity.lean` (`q.items.length = 2`), both
refuted through `full_of_length` at a queue of 3; `OneFree.lean` (`q.items.length + 1 = cap`) is
caught by the battery. All three report "caught". The twin (`Percent`, not dependent) names its
objects (`everything`, `steep`, `cashierMax`, `nothing`), and its listing variant is caught
through `vacuity/ListsObjects.lean`.

**Request.** When the definition's argument type mentions one of the definition's own parameters
(`BoundedQueue cap`), report "lists the reference objects: not applicable (the argument type
depends on `cap`)" and exit 0, or match objects whose type is an instance of it and try the
variant `q.items = <the object's items>` style through the item's `vacuity/extra/`. Either
resolution lets `scripts/ci/check-all.sh` pass on `21-gate`.

**Round 1 fixer addendum (2026-12-02).** Review round 1 asked for a `vacuity/` refutation that
makes `21-gate` exit 0 by itself. No item-side file can: in `tools/Prove/Dev/Vacuity.lean`, when
`referenceObjects` returns no object, the guard reports NOT CAUGHT before it looks for
`vacuity/ListsObjects.lean`, and an object is found only when its declared type text equals the
first binder's type text (`BoundedQueue cap`). Changing the gate's locked kills to name a
supplied object declared at a variable capacity would game that text match rather than test the
learner's `Full`, so the gate is unchanged. Rerun on a scratch copy patched with the registry rows:
`./prove --root <scratch> dev vacuity 21-gate` exits 1, with "Full  lists the reference objects:
NOT CAUGHT" and every other `Full` probe and extra caught; `pop`'s identity reports "not shown"
(ill-typed for `pop`'s result type). This section stays open and blocking for `dev vacuity --all`.

## 2. `dev vacuity`: the `default` probe on a type with no `Inhabited` instance (engine)

**Evidence.** With `BoundedQueue.empty (cap : Nat) : BoundedQueue cap` as a learner definition,
the guard printed "BoundedQueue.empty  a constant (`default`): NOT CAUGHT (no locked theorem was
refuted …)". The variant does not elaborate: Lean reports "failed to synthesize instance of type
class `Inhabited (BoundedQueue cap)`", and a structure with a proof field cannot derive one. The
same held for `Percent` (twin) and `Split` (review) before the workaround.

**What the items do now.** The gate supplies `BoundedQueue.empty` (a deviation from the brief,
recorded in `AUDIT-LOG/21.md`): the learner still writes a proof field in `push` and `pop`. The
twin and the review supply a domain default (`instance : Inhabited Percent := ⟨nothing⟩`, "no
discount"; `instance : Inhabited Split`, all traffic to the stable version), and the constant
probe is caught for every learner definition.

**Request.** When `default` does not elaborate, report the constant probe as "not applicable (no
`Inhabited` instance for the result type)" instead of NOT CAUGHT, so that an item need not add an
instance for the guard's sake.

## 3. Vocabulary report after an error or a `sorry` in a definition (engine)

**Evidence.** In a learner definition that contains `sorry`, or whose proof field fails (so Lean
inserts `sorryAx` while recovering), check 11 lists `Lean.Name`, `Lean.Name.anonymous`,
`Lean.Name.str` and `Lean.Name.num` as names "not in this exercise's vocabulary"
(`./prove --root <scratch> check --gate 21 --twin` with cheat C1, `total := by sorry`;
`check 21-review` with `total := by omega` and no `if`). These are the arguments of the
`sorryAx` term, not names the learner wrote. The `sorry` check and the elaboration error already
report the real problem, and four vocabulary lines on top of it send a learner looking for a
`Lean.Name` they never typed.

**What the items do now.** Nothing; the extra lines appear below the real error.

**Request.** Skip the arguments of `sorryAx` (or every constant under `Lean.Name`) in check 11.

## Notes for the engine owner (no request)

- A file with a working answer and one `-- GAP` marker left reports "starter state not as
  expected: expected sorry …, got pass" and does not name the region that still has its marker
  (gate walk W1, twin walk T1). AUTHORING §7.6 describes "g1 still has its GAP marker; delete it
  when you have written your answer." for this case. Recorded here in case the message was meant
  to appear; the items need nothing.

## Engine owner resolution (branch fixes, 2026-12-02)

- §1 and §2: resolved in `tools/Prove/Dev/Vacuity.lean`: "lists the reference objects: not applicable (the argument type `BoundedQueue cap` depends on `cap` …)", and a `default` or object listing that does not elaborate is "not applicable (the variant does not elaborate …)". `./prove dev vacuity 21-gate` exits 0.
- §3 (vocabulary noise): check 11 skips a learner definition with an elaboration error, never reads the arguments of `sorryAx`, and follows the auxiliary `.match_<n>`, `_sparseCasesOn_<n>`, `_proof_<n>`, `_unary` and `eq_<n>` declarations a definition reaches as part of it.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 to §3 done (2026-12-02 resolution). No engine item open.
