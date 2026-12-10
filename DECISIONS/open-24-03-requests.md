<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-24-03 Mutation probes on `takeExact`, and two notes for the chapter lead

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open. Not blocking: 24-03-ex2 ships the workaround in §1 and §2. Recorded 2026-12-01 by the 24-03 lesson builder.

## 1. Engine: a polymorphic implementation is never counted as killed

**Evidence.** First draft of `chapters/24-round-trips/exercises/03-ex2-state-what-take-exact-returns` with `mutation = { spec = "Sound", impl = "takeExact", … }`, where `takeExact {α : Type} : Nat → List α → …` and `Sound (take : Nat → List UInt8 → Option (List UInt8 × List UInt8))`. With `max = 0` (hand mutants only, see §2), `./prove --root <scratch copy> check 24-03-ex2 --reference` reported all five hand mutants as survivors ("`Sound` still accepts a wrong version of `takeExact`: …"), while the graded worker showed no error at any `kill_hm<k>`: every kill probe elaborated.

`Grade.checkMutation` (tools/Grade/Mutation.lean) compares the kill theorem's type with `mkApp (mkConst ``Not) (mkApp (mkConst spec lvls) (mkConst mn))`. For a polymorphic mutant the probe's type is `¬ Sound (@hm1 UInt8)`, so the comparison fails and a killed mutant counts as a survivor.

**Request.** Compare up to the mutant's implicit arguments (for example, strip the application of `mn` to its type arguments before comparing, or compare with `isDefEq` on the instantiated probe type).

## 2. Engine: a match arm whose right-hand side starts on the next line yields a broken systematic mutant

**Evidence.** Same draft, `max = 12`. The candidates of kind 4 (one arm's right-hand side replaced by another's) and kind 6 (results replaced by a constant) rewrite the arm `| n + 1, x :: xs =>` of `takeExact`, whose body is the `match` on the following lines, into `| n + 1, x :: xs => some ([], xs)` and leave the old body lines behind. The definition still elaborates, so the reference run counts the candidate as elaborated and killable, but the left-over `match takeExact n xs with` line is a command-level parse error outside the declaration. In the graded run it surfaces as "hidden-checks: a hidden check failed: unexpected token 'match'; expected command", and the item cannot pass (`--reference`: "got 2 failed checks").

**Request.** In `Prove.Mutation.candidates`, skip kinds 4 and 6 for an arm whose right-hand side is empty on its own line (or replace the whole indented body), and treat any error after a candidate's declaration and before the next one as "does not elaborate".

## What 24-03-ex2 does now (§1 and §2)

The file supplies a monomorphic wrapper and mutates that:

```lean
/-- The stream decoder's payload reader: `takeExact` on bytes. -/
def takePayload (n : Nat) (bytes : List UInt8) : Option (List UInt8 × List UInt8) :=
  takeExact n bytes
```

with `impl = "takePayload"`, `max = 12` and the locked theorem `sound_takePayload : Sound takePayload`. The five hand mutants are one-line changes of the wrapper (a `List.take`/`List.drop` reader, a skipped byte after the chunk, a reversed chunk, an empty rest, a reader one byte short). `--reference` passes ("every wrong version rejected"), and `./prove dev vacuity 24-03-ex2` catches all four probes. `takeExact` itself stays verbatim, as the chapter conventions require.

**Restore step, once §1 and §2 land:** optional. Mutating `takeExact` directly would let systematic mutants of its recursion count too; it means renaming `sound_takePayload`, dropping the wrapper in the starter, solution, mutants, README, HINTS and `check.toml`, and rerunning `--reference` and the vacuity guard.

## 3. Note for the lead and the 24-04 builder: `r ∈ o` is first read in 24-03

The chapter conventions place the reading of `r ∈ o` for an `Option` ("`o` is `some r`") in 24-04. 24-03-ex2's statement needs it (`∀ c : Nat × List _, ∀ r ∈ take c.1 c.2, …`), so 24-03's PRACTICE gives the reading, with three evals of `demos/OptionMembership.lean` (`memSome`, `memNone`, `noAnswer`). 24-04 can treat it as a recall. `∈` itself is introduced at 06-01; check 12 accepts it in the learner's statement, and the item's `vocabulary` lists `Membership.mem`.

## 4. Note for the lead: two new demos

24-03 adds `demos/PrefixSearch.lean` (`exact?` finds `List.append_inj` for the prefix cancellation; `-- @version-scoped`) and `demos/InjectionNeedsConstructors.lean` (`injection` refuses `half a = half b`, pinned with `#guard_msgs`; the lesson paraphrases the message, because `generated/lean-kinds.json` has no kind for an `injection` failure). Both have sidecars and pass. The `List.append_inj` row requested in `DECISIONS/open-24-construct-rows.md` (24-03) is the name `exact?` prints there; the lesson shows its `#check` card from `demos/CheckCards.lean` and writes the name as a code span until the row lands.

## 4. Curriculum wording: "generalizing `rest`" (review round 1, 2026-12-02)

**Evidence.** `CURRICULUM.md`, chapter 24, line for 24-03: "induction on payloads; length prefixes; generalizing `rest`." The lesson as built teaches the opposite on purpose: in `takeExact_append` and `takeExact_sound`, `rest` is the same in every step and must *not* be generalized; what the step changes, the input and the chunk, is what gets generalized (`induction n generalizing xs chunk`; figure I2402, card 24-03-a, 24-03-st `ih_binders`). The spec-auditor reviewer flagged the deviation as unrecorded. The same section also says "LEB128 [is] defined in … 24-03's trunk"; since review round 1, LEB128 sits in 24-04's trunk, next to the padded-form canonicity example it serves.

**What the chapter does now.** Teaches "generalize what the step changes; `rest` stays fixed", and records the deviation in `AUDIT-LOG/24.md` (review round 1).

**Request (curriculum owner).** Reword the 24-03 bullet to "induction on payloads and counts; generalizing what the step changes (the input and the chunk, not the `rest`)", and the assumed-knowledge line to "TLV and LEB128 are defined in 24-01's and 24-04's trunk".

## Integrator, branch fixes (2026-12-02)

§4: CURRICULUM's 24-03 bullet and the Assumed knowledge line reworded as proposed (and 12-06's table now says LEB128 is in 24-04's trunk).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 (a polymorphic implementation compared up to its implicit arguments) and §2 (a match arm whose right side starts on the next line): **deferred, later** (mutation probes, `Prove.Mutation`). Reason: 24-03-ex2 ships its workaround, and no Mastery chapter grades by mutation (40 to 46 use locked statements, kills, hidden suites and audits); with the consolidation pass.
