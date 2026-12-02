<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-02 Chapter 02: engine, site and integrator requests

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); engine items §1, §2 and §7 resolved 2026-12-01 by the engine owner (below); §2 chapter applied 2026-12-01. §8 to §11 added by the chapter 02 fixer, round 1 (2026-12-01); §12 added and §9 amended by the fixer, round 2 (2026-12-01). Otherwise open, not blocking (the blocking registry rows are in `open-02-registry.md`). Recorded 2026-11-30 by the chapter 02 lead. Each section names its owner, the evidence, what the chapter does now, and the request. Site requests resolved 2026-12-01 by the site owner (11; a note under each). §7 chapter applied 2026-12-01 by the chapter 02 fixer, round 3 (note under §7).

## 1. Message kinds for chapter 02's errors (engine)

**Evidence.** Chapter 02's demos pin five messages that `generated/lean-kinds.json` does not classify (its kinds are `unknown-identifier`, `unknown-constant`, `type-mismatch`, `app-type-mismatch`, `rfl-failed`, `decide-failed`, `omega-failed`, `termination-failed`, `no-goals`, `contradiction-failed`, `anonymous-constructor`, `function-expected`, `rcases-failed`, `apply-failed`, `parse-error`, `unsolved-goals`, `declaration-uses-sorry`, `unused-variable`, `failed-to-synthesize`, `deprecated`):

| Message (first line, from the pinned demo) | Demo | Lean's tag |
|---|---|---|
| `Missing cases:` | `demos/MissingCase.lean`, `demos/WildcardSwallows.lean` | untagged |
| `Redundant alternative: Any expression matching` | `demos/TypoPattern.lean` | `lean.redundantMatchAlt` |
| ``Invalid field `triple`: The environment does not contain `Nat.triple` …`` | `demos/NamespaceDot.lean` | `lean.invalidField` |
| ``could not synthesize a `Repr` or `ToString` instance for type`` | `demos/ReprMissing.lean` | untagged |
| ``Expression … did not evaluate to `true` `` (a failing `#guard`) | chapter 01's `demos/GuardTests.lean`; every chapter 02 hidden check | untagged |

**What the chapter does now.** Each message is pinned under `#guard_msgs`, so the demo passes (or reports the `sorry` Lean puts in place of a refused definition), and lessons quote the pinned block as a verbatim `lean` fragment. Nothing can be shown with `:::expected` or `:::read-the-error`, which need an unpinned demo with `expect = "error <kind>"`. The only unpinned error demo is `demos/NotSmaller.lean` (`termination-failed`, which exists).

**Request.** Kinds `missing-cases`, `redundant-alternative`, `invalid-field`, `no-printer` (the `Repr`/`ToString` message; or fold it into `failed-to-synthesize`) and `guard-failed`, each with a probe.

## 2. Hidden-check wording for function items (engine; same shape as `open-00-requests.md` §5)

**Evidence.** Spike `02-03-ex2` on a scratch copy (count the active phases in a list), with a wrong answer that never adds one:

```text
hidden-checks: a hidden check failed at line 12 of the hidden checks: Type mismatch rfl has type ?m = ?m but is expected to have type countActive [Phase.active, Phase.revoked, Phase.active, Phase.signedOut] = 2. The hidden checks use your theorems exactly as the file states them; keep each statement and its binders as given
```

A chapter 02 learner has met `rfl` only as "a test that both sides compute to the same value" (01-05). The message says "theorems" and "binders" about an item that has neither, and the `rfl` part reads as a Lean internals error.

**What the chapter does now.** Hidden checks use `#guard … == …` wherever the type has `==` (numbers, strings, `Bool`, lists and options of those, and every type that derives `BEq` from 02-05 on), and `example : f x = v := rfl` only for course types without `BEq` before 02-05. Every check line carries a plain-words comment, and each exercise README says in words what the hidden checks evaluate.

**Request.** For a failing hidden `example … := rfl` or `#guard` in an item with no locked theorem, print "the hidden check `<statement>` failed: Lean computed a different value" plus the remediation lesson, and drop the sentence about theorems and binders.

## 3. Borrowed figures (chapter 01 builders; integrator)

- **I147** (names live in namespaces; home 01-06) is revisited in 02-01, which is where the Essentials path meets namespaces and `open` (01-06 is not on it). If the SVG does not exist when 02-01 is built, 02-01 leaves the directive out and records it here.
  - 02-01 builder, 2026-12-01: `chapters/01-values-types-functions/figures/` has no I147 SVG yet, so 02-01 leaves the directive out (front matter still lists I147, as `chapter.json` does). Insert, in `lessons/01-structures-and-counting-inhabitants.md`, REASON section "The dot is a function call", right after the paragraph that starts "That needs one more idea. A **namespace** is a prefix for names": `:::figure I147 caption="What you're looking at: names live in namespaces; the dot on a value looks only in the namespace named like the value's type." misread="dot notation is a method call on an object"`, then one sentence pointing at it.
  - Chapter applied, 2026-12-01 (chapter 02 integrator): `I147-names-live-in-namespaces.svg` now exists in chapter 01. 02-01 places `:::figure I147` after the namespace paragraph of "The dot is a function call", with a caption written to what the drawing shows (namespaces as regions, full names as paths, short-name lookup) rather than the caption proposed above, and one sentence tying the dot in a full name to the dot after a value.
- **I153** (binder kinds; home 01-04) is revisited in 02-05, which opens the `[ ]` binder.
  - 2026-12-01 (02-05 builder): I153 is not drawn yet, so 02-05 leaves the directive out and shows a binder table instead; the directive text and insertion point are in `open-02-05-front-matter-and-figures.md` §3.
  - Chapter applied, 2026-12-01 (chapter 02 integrator): I153 now exists; 02-05 places it right after the binder table, with the directive text of `open-02-05-front-matter-and-figures.md` §3 and one sentence on the new row.
- **I21** (inductive types as trees) is drawn in 02-02 with four panels, `List`, `Nat`, `Or`, `False`, because 05-02 and 05-03 reuse it with the caption "Or and False drawn as trees of constructors, next to List and Nat" (`open-05-integrator-requests.md` §4). In 02-02 the `Or` and `False` panels are labelled as statements met in chapter 05.

## 4. Figure placements added for 02-00 (integrator, record)

02-00 replaces 02-01 to 02-04 on the math fast lane and had no figure. `chapter.json` and `figures/figures.json` now place **I21** and **I44** in 02-00 as well (`scripts/ci/split-check.mjs`: "all data files agree"). CURRICULUM.md's chapter 02 "Figures:" line does not mention 02-00; add "(I21 and I44 also in 02-00)".

## 5. Misconception tags in 02-00 (integrator, optional)

02-00's COMMIT items double as the placement check (§2.7), so they test the beliefs of 02-01 to 02-04. On the math fast lane none of M57, M91 or M39's 02 placements is on the path, so the coverage lint asks nothing of 02-00. 02-00 uses the tags M57 and M91 and the chapter's local tags in its distractors, with short callouts after the reveals. If the integrator wants the register to say so, add `{ "lesson": "02-00", "note": "revisit" }` to `M57.json`, `M91.json` and `M39.json`.

## 6. What `#eval` prints for course types (record for prose)

On this pin `#eval` prints a structure value with no `deriving` clause (`demos/SessionHook.lean`: `{ loggedIn := true, expired := false, revoked := false }`), and prints a constructor of an inductive type with its full name, namespace included (`demos/PhaseEnum.lean`: `PhaseEnum.Phase.active`), but refuses a list of structure values (`demos/ReprMissing.lean`). Lessons 02-01 to 02-04 rely on the first two and must not show `#eval` of a list of values of the chapter's own types before 02-05; 02-05 uses the third as its hook.

## 7. The Evaluation Stepper in 02-03 and 02-00 (engine and site; blocked upstream)

**Evidence.** CURRICULUM names the Evaluation Stepper ("recursion on lists") as chapter 02's lab. `DECISIONS/open-01-stepper-model-format.md` shows that `./prove dev labs` and the site read two incompatible model formats, so no model can be committed without breaking one of the two checks.

**What the chapter does now.** `demos/LengthSteps.lean` proves every neighbouring pair of frames of `length [10, 20, 30]` and `append [1, 2] [3]` by `rfl` (`./prove check` passes; `#lengthValue` = 3). 02-03 and 02-00 set `lab: none`, show the frames as a numbered list beside those lines, and keep the planned model as text in `AUDIT-LOG/02.md`.

**Request.** None beyond the chapter 01 request. When the format is agreed, the 02-03 builder commits `labs/models/evaluation-stepper/02-data-you-define/examples/ListLength.json`, and 02-03 and 02-00 switch to `:::lab evaluation-stepper`.

**Chapter applied (2026-12-01, chapter 02 fixer, round 3).** Done: the model is committed and both lessons embed it; details in `open-02-integrator-requests.md` §5.

## Resolution of the engine items (engine owner, 2026-12-01)

- **§1 Message kinds: resolved.** `generated/lean-kinds.json` has `missing-cases`, `redundant-alternative`, `invalid-field`, `no-printer` (the `Repr`/`ToString` message) and `guard-failed`, each with a probe region in `tools/registry/core/Kinds.lean`. Demos can drop their `#guard_msgs` pins and write `expect = "error <kind>"`.
- **§2 Hidden-check wording: resolved.** A failing hidden `example … := rfl` in an item with no locked theorem now prints "a hidden check failed … at line N of the hidden checks: `countActive [...] = 2` failed: Lean computed a different value", with the `-- @lesson` remediation and without the sentence about theorems and binders (selftest row 190). A failing `#guard` already printed the expression and the learner's value (row 154).
- **§7 Evaluation Stepper: unblocked** by `open-01-stepper-model-format.md` (resolved).

Chapter applied, §2 (chapter 02 fixer, round 1, 2026-12-01): a failing hidden check now prints, for example, "`decode 4 = none` failed: Lean computed a different value" or "`(three.mul four).toNat == 12` is false for your answer (it evaluates your `mul`)", with no sentence about theorems or binders. All 22 hint-1 entries dropped their apology for that sentence; `02-02-ex2` hint 1 quotes the new `rfl` wording; every hint 1 now says the message "quotes the check and says that it is false for your answer".

## 8. "Prove the step from what the course has introduced" on items with no theorem (engine)

**Evidence.** On the real registry, `./prove check 02-01-ex1 --reference` prints "policy: `Bool.true` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 23, ExpireSession.expire)". The same tail follows every unregistered constant in chapter 02 (`Option.some`, `Option.none`, `Pure.pure`, `MonadExcept.throw`, …). Every chapter 02 item asks for a function body, has `learner_defs` and no theorem, and its `witness` line says "no theorem". "Prove the step" asks a chapter 02 learner for something the item does not involve.

**What the chapter does now.** Nothing; the message appears only while registry rows are missing (`open-02-registry.md`), so no learner sees it once they land.

**Request.** For a policy finding inside a definition body (an item with `learner_defs` and no locked theorem), end the message with "write it with what the course has introduced" (or nothing) instead of "prove the step from what the course has introduced".

## 9. `forbid_local` does not apply to learner definitions (engine)

**Evidence.** In `02-03-ex2m`, `nodes` written as `t.leaves - 1` passed every hidden check. On a scratch copy, `forbid_local = { "TournamentCount.BinTree.nodes" = ["TournamentCount.BinTree.leaves"] }` in `check.toml` changed nothing: the same answer printed "goal met: pass", and no problem was reported about the key, although `tools/Common/CheckToml.lean` documents `forbid_local` for "theorems" in `locked` or `kills`.

**What the chapter does now.** `02-03-ex2m` sets `constructs_deny = ["sub"]`: neither count needs `-`, and the plainest shortcut now fails with "`t.leaves - 1` (`sub`) is not allowed in this exercise". This does not close the gap: `match t.leaves with | 0 => 0 | k + 1 => k` derives the count without `-` and passes (fixer round 2), and no hidden check can tell it from a recursive count. The README asks for the recursion and says the shortcut is not blocked. This request is the real fix.

**Request.** Let `forbid_local` name learner definitions (refuse a body of `nodes` that cites `leaves`), or report an unknown or ineffective `forbid_local` key as a `check.toml` problem instead of ignoring it.

## 10. `./prove notes 02 --help` writes the notes file (engine)

**Evidence.** On a scratch copy, `./prove --root <scratch> notes 02 --help` printed "wrote chapters/02-data-you-define/NOTES.md (7 lessons)" and exited 2, instead of printing the command's help. A learner who asks for help gets a file instead.

**Request.** Treat `--help` (and unknown flags) on `notes` as a usage error that prints help and writes nothing.

## 11. Per-lane recall substitution (site)

**Evidence.** 02-05's recall cards are `02-01-a`, `02-03-b` and `01-04-b`; 02-06's include `02-03-a` and `02-02-b`. A reader on the math fast lane took `02-00` instead of `02-01` to `02-04`, and `01-00` instead of `01-01` to `01-06`, so these cards are about lessons they skipped, though the same ideas were taught (02-00's cards `02-00-a` and `02-00-b` cover recursion and counting).

**What the chapter does now.** The RECALL beats of 02-05 and 02-06 and their back-references say "or {{lesson 02-00}} on the fast lane". No recall id is shared by both lanes inside chapter 02, so the picks are unchanged.

**Request.** Let a lesson list a per-lane substitute for a recall id (for example `recall: [02-01-a|02-00-b, …]`), and let the site show the card of the reader's lane.

**Site owner, 2026-12-01: resolved.** `recall: [02-01-a|02-00-b, …]`: the page shows the fast-lane card to a reader on the math fast lane (a path with the lane, Math lens) and the other card otherwise; without JavaScript, the first. The lint accepts card IDs joined by `|`.

**Applied, 2026-12-01 (site fixer, spine review).** Substitutes are now in use in 01-06, 02-05, 02-06, 03-01, 03-02, 07-01, 08-01, 08-02, 08-03 and 09-01 (for example `02-01-a|02-00-b`, `02-03-b|02-00-a`, `01-05-b|00-01-a`). Where no fast-lane card teaches the same idea (`01-01-b`, `01-04-a`, `01-04-b`, `02-02-a`, `02-02-b`), the substitute is the nearest on-route card, since 01-00 and 02-00 hold exactly two cards each. The page now picks the card per path and lens (the build writes which card each route took), so math-express readers get the substitute too. A new build check fails a recall item when a route through the lesson takes none of its cards' lessons before it.

## 12. A named catch-all row passes a "no wildcard" item (engine)

**Evidence.** `02-03-ex1` sets `constructs_deny = ["hole"]`, so `| Phase.active => true | _ => false` fails with "`_` (`hole`) is not allowed in this exercise". The same body with a name in place of `_`, `| Phase.active => true | other => false`, passes on a scratch copy patched per `open-02-registry.md` ("goal met: pass"): a bare name in a pattern is a variable that matches every phase, Lean accepts the definition with only the unused-variable warning, and the grader does not fail on warnings in learner definitions. The item's skill, listing every constructor, is then optional.

**What the chapter does now.** The README of `02-03-ex1` says that the item refuses `_`, that any name in that position is also a catch-all that defeats the purpose, and that Lean only warns about it. The `check.toml` comment says the same.

**Request.** Either (a) a `constructs_deny` entry (for example `"catch-all"`) that refuses a `match` alternative whose whole pattern, or whose pattern for one discriminant, is a bare variable or `_`; or (b) a `check.toml` switch that fails an item on an unused-variable warning raised by a pattern in a learner definition.

## Integrator resolution (2026-12-01)

- **§4: resolved.** CURRICULUM's chapter 02 "Figures:" line ends "I21 and I44 also in 02-00".
- **§5: resolved differently.** 02-00's commits no longer tag M57, M91 or M39; they tag M32 (placed in 07-01). M32 gets a placement `{ "lesson": "02-00", "note": "preview" }` in `M32.json` and in 02-00's `misconceptions`.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§8:** **Resolved** with open-01-engine-messages §2 ("write it from what the course has introduced" for a `def`).
- **§9:** **Resolved.** `forbid_local` now applies to learner definitions: the cause was the decoder, which kept a quoted dotted key as the escaped name `«TournamentCount.BinTree.nodes»`. Keys of every by-name table are read unescaped (`tools/Common/CheckToml.lean`, build-time test). On a scratch copy, `02-03-ex2m` with `forbid_local = { "TournamentCount.BinTree.nodes" = ["TournamentCount.BinTree.leaves"] }` and `match t.leaves with …` prints "policy: `nodes` may not use `leaves` (directly or through a helper): this exercise asks you to write it yourself".
- **§10:** **Resolved.** `./prove notes` takes exactly one argument; `--help` or any extra word is a usage error and writes nothing.
- **§12:** **Deferred, with an estimate.** Refusing a bare-variable `match` pattern needs the worker to record, per alternative, whether a pattern identifier became a variable (about 25 lines, `Worker.Constructs` and a `catch-all` id). Planned before chapter 20; the README's honest wording stands.
