<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-36 Requests from chapter 36 (algebraic structures and blueprints)

Status: engine side triaged 2026-12-08, engine requests resolved 2026-12-08 (Mastery pre-flight) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open. §2 with §10.1 is a **release blocker** (see "Release blocker (§2, §10.1)" in the fixer round 1 section, at the end): 36-01-ex2, 36-01-ex3, Gate 36 and its twin cannot pass check 12 until the `⁻¹` and `^` rows exist. §1 is resolved. §3 to §7 and §11 to §14 are not blocking (fixer round 2 re-measured the blocker and added §14): the chapter works around each one. Recorded 2026-12-01 by the chapter 36 lead.

## 1. Integrator and site owner: `part` in a branch chapter's README (blocking)

**Evidence.** `node site/build.mjs` → `error math/chapters/36-structures-and-blueprints/README.md:1 missing front-matter key "part"`. `site/lib/lint.mjs` (`CHAPTER_KEYS`) requires `part`, and `lintChapterFrontMatter` requires it to equal `chapter.json` `part`. No branch chapter's `chapter.json` has a `part` (30 to 36, 20 to 26 all read `part: null`), and the front-matter parser rejects an empty value ("front matter key \"part\" has no value"). So no branch README can pass both rules.

**What the chapter does now.** The README leaves `part` out (one lint error), because `site/build.mjs` groups branch chapters by `branch` when `part` is empty (`hasPart`, `groupLabel`).

**Request.** Make `part` optional when `chapter.json` has none (`CHAPTER_KEYS.part = 0`, compare only when both are present), or give every branch chapter a `part` value in `chapter.json` and say which. Every branch chapter lead meets the same error.

## 2. Integrator and engine owner: construct rows for chapter 36 (math package)

**Evidence.** Policy spike on a scratch copy (`.prove-out/scratch/36-lead/course`, deleted after the run). A reference for a 36-01 core item (`mul_inv_cancel` from `MyGroup`'s laws, by `apply mul_left_cancel (a := a⁻¹)` and a `rw` chain) gave `policy: \`a⁻¹\` is not part of the course yet, so it cannot be used here (construct \`⁻¹\`)`. With hand-added entries in the copy's `generated/constructs.math.json` the same reference passed: "goal met: pass … tactics within the 36-01 policy". References for a 36-02 item (the `Rot` group laws and `mul_inv_rev` applied to `Rot`), a 36-03 item (a `MonoidHom` on `DihedralGroup 4`, its kernel), a 36-04 item (Lagrange in `DihedralGroup 4`, Fermat's little theorem in `(ZMod p)ˣ`) and a 36-05 blueprint item (forbid by absence, a `helpers` region) passed with `search = true` and without new rows, because their learner lines write no new syntax: `⁻¹`, `→*`, `ˣ`, `^`, `⊤` and `⊥` appear only in supplied statement headers.

The syntax kinds were read with a scratch `elab` that prints `Syntax.getKind` on the pin.

**Rows to add** (package `math`; chapter 36's `chapter.json` lists them in the same change):

| Lesson | Item | Kind | Reading | Why |
|---|---|---|---|---|
| 36-01 | `⁻¹` | `«term_⁻¹»` | "inverse", typed `\inv` or `\-1` | learners write `a⁻¹` in 36-01 items, the Stretch and Gate 36 (blocking) |
| 36-01 | `extends`, reading only (`reading_only: ["extends"]`) | `Lean.Parser.Command.extends`, `Lean.Parser.Command.structParent` | "extends" | the chapter's `MyGroup` is `class MyGroup (G : Type) extends Mul G, One G, Inv G where …`; 36-01 shows it, 36-02 explains it |
| 36-02 | `extends` | the same two kinds | | 36-02 teaches it (M68); learners write `class … extends MyGroup G` |
| 36-03 | `→*` | `«term_→*_»` | "monoid homomorphism to", typed `\to` then `*` | a learner who writes the type of a homomorphism; Gate 36 part 2 if the gate builder lets learners write it |
| 36-04 | `ˣ` | `«term_ˣ»` | "units of", typed `\^x` | `(ZMod p)ˣ` in statements the learner writes |
| 36-05 | `⊤`, `⊥` | `«term⊤»`, `«term⊥»` | "top", "bottom" (the whole group, the trivial subgroup) | helper statements in the blueprint Core (`H = ⊥ ∨ H = ⊤`) |
| (earlier) | `^` | `«term_^_»` | "to the power" | already requested in `open-engine-branches.md` §2 (at 30-01 for math paths) |

**Library constants.** Every 36 item that names a Mathlib lemma sets `search = true` (allowed from 30-03 on math paths, §3.7 rule 6). Each lesson shows a `#check` card for the constants it uses, pinned in `demos/` (`KernelCards`, `LagrangeCards`; the 36-01 and 36-02 cards are the class's own fields and `#print Group`). Rows for them are optional; if the integrator prefers rows, the lists are: 36-02 `Group`, `CommGroup`, `Monoid`, `mul_inv_rev`, `inv_inv`; 36-03 `MonoidHom`, `MonoidHom.map_mul`, `MonoidHom.mem_ker`, `MonoidHom.ker_eq_bot_iff`, `injective_iff_map_eq_one`, `Function.Injective`; 36-04 `Subgroup`, `Nat.card`, `Subgroup.card_subgroup_dvd_card`, `Subgroup.card_mul_index`, `pow_card_eq_one`, `ZMod.card_units`; 36-05 `IsCyclic`, `Subgroup.zpowers`, `Subgroup.eq_top_of_card_eq`, `Subgroup.eq_bot_of_card_eq`, `Subgroup.zpowers_eq_bot`, `Subgroup.mem_zpowers_iff`, `Nat.Prime.eq_one_or_self_of_dvd`, `Nat.finite_of_card_ne_zero`.

**What the chapter does now.** Items keep `⁻¹` and the other new syntax out of learner lines where the exercise allows it (supplied first lines, supplied headers), and record the 36-01 items and the gate as blocked on this row in their AUDIT-LOG entries.

## 3. Engine owner: message kinds the chapter reads

**Evidence.** `generated/out/36-structures-and-blueprints/demos/MissingAxioms.txt` ("Fields missing: `mul_assoc`, `one_mul`, `mul_one`, `inv_mul_cancel`") and `GroupNoProgress.txt` ("`group` made no progress") have `first_error_kind: ""` in `generated/facts/36.json`.

**What the chapter does now.** Their sidecars use `expect = "error unclassified <regex>"`.

**Request (not blocking).** A kind `fields-missing` (prefix "Fields missing:", a core message, so it can be probed in `tools/registry/core/Kinds.lean`). The Mathlib tactics' "`group` made no progress", "`ring_nf` made no progress on the goal" and "`abel_nf` made no progress on the goal" can stay unclassified unless a math probe file is added.

## 4. Site owner: the Blueprint Viewer lab (phase 3)

**Evidence.** `site/site.json` lists `blueprint-viewer` at phase 3, and `site/build.mjs` reports `lab "blueprint-viewer" is not built yet` for any `:::lab blueprint-viewer` (`open-engine-branches.md` §4 asks for the lab).

**What the chapter does now.** 36-05 sets `lab: goal-tree` on the finished blueprint's main theorem and shows the stages with the generated `sorry` counts of each stage file (`{{fact … sorries}}`). The 36-05 builder commits the model `labs/models/blueprint-viewer/36-structures-and-blueprints-PrimeCyclic.json` (the stage files in order), so that `./prove dev labs` writes `generated/deps/…` before the lab exists.

**Restore once the lab lands.** In `lessons/05-formalizing-a-paper-result.md`: front matter `lab: blueprint-viewer`, `lab_model: 36-structures-and-blueprints-PrimeCyclic`; the LAB beat's directive becomes `:::lab blueprint-viewer model=36-structures-and-blueprints-PrimeCyclic caption="What you're looking at: the declarations of one formalization as a graph, one stage at a time; a node is proved, sorry, or blocked by a sorry it uses."`.

## 5. Figures borrowed from chapters not drawn yet

- **I94** (home chapter 26, "Spec-first with an agent"), placed in 36-05. Directive for 36-05's REASON, after the agent section: `:::figure I94 caption="What you're looking at: the statements are yours and locked; the agent fills proofs; the gate checks axioms, the statement and the witnesses." misread="the agent may edit the statements"`.
- **I95** (home chapter 30, "A slice of Mathlib's algebraic hierarchy"), placed in 36-02. Directive after the `#print Group` reading: `:::figure I95 caption="What you're looking at: Monoid, DivInvMonoid, Group and CommGroup, each built from the one below by adding fields." misread="the hierarchy is OOP inheritance"`.
- **I34** exists (`chapters/02-data-you-define/figures/I34-instance-search-tree.svg`); 36-02 also shows its generated Mathlib skin with `:::instances 36-structures-and-blueprints/demos/InstanceClimb`.

The lesson builders leave a missing figure's directive out and add it when its SVG exists.

## 6. Optional: I18 in 36-01

36-01 confronts M12 (`Type : Type`) for the math paths. The universe tower I18 (`chapters/02-data-you-define/figures/I18-universe-tower.svg`) is the right picture. Placing it in 36-01 needs a placement row in chapter 02's `figures/figures.json`, which this chapter may not edit. **Request:** add `{ "lesson": "36-01" }` to I18's placements; 36-01 then adds I18 to its `chapter.json` figures. Until then 36-01 relies on `demos/TypeOfType` (pinned messages) and I143.

## 7. For the record: `deriving Fintype` fails on this pin

`inductive Rot | r0 | r1 | r2 | r3 deriving DecidableEq, Fintype` fails on Mathlib `v4.36.0` with "Tactic `rewrite` failed: Did not find an occurrence of the pattern … `Rot.enumList_nodup`" (scratch run). The chapter does not need `Fintype Rot`: its proofs about `Rot` split cases (`cases a <;> rfl`). No request; noted for other chapters that define small finite types.

## 8. Integrator: where 36-05's "bring your own assistant" contract lives

AUTHORING §4.11 puts the optional, ungraded exercise's contract at `ai/byo/CONTRACT.lean` and its prompts in `ai/prompts/`; neither folder exists yet, and a 36-05 contract imports Mathlib, so it must be elaborated in the math package. **Proposal:** `math/chapters/36-structures-and-blueprints/ai/byo/CONTRACT.lean` (the six statements of the 36-05 blueprint with `sorry`, the imports of `demos/NoShortcut`), checked by `./prove ai-check <reply> --against math/chapters/36-structures-and-blueprints/ai/byo/CONTRACT.lean`. The 36-05 builder writes it there unless the integrator names another place.

## 2026-12-02 · 36-01 builder: the `⁻¹` row (§2), evidence from the lesson's items

**Evidence.** `./prove check 36-01-ex2 --reference` → "goal not met: expected pass, got 5 failed checks", each "policy: `a⁻¹` is not part of the course yet … (construct `⁻¹`)" on the learner's `inv_unique` (its statement and `calc` chain). `./prove check 36-01-ex3 --reference` → "got 1 failed check", the same message on `apply mul_left_cancel (a := a⁻¹)`. On a scratch copy whose `generated/constructs.math.json` has one hand-added entry (`kind: «term_⁻¹»`, `introducedBy: [{path: "*", lesson: "36-01"}]`) both print "goal met: pass … tactics within the 36-01 policy". 36-01-ex1 and 36-01-st need no `⁻¹` in learner lines and pass today.

**What the chapter does now.** The two items ship; their READMEs and the lesson's PRACTICE say that the grader refuses `⁻¹` in the learner's lines until the row lands. Nothing to restore when it lands: the items are already in their final form. The 36-01 lesson keeps `constructs: []`, as the brief says; the integrator adds `⁻¹` and the reading-only `extends` with the rows.

## 9. From the 36-05 builder (2026-12-02)

Status: open, not blocking.

**Chapter applied §4 and §8.** 36-05 sets `lab: goal-tree` with `lab_model: 36-structures-and-blueprints/examples/PrimeCyclic#isCyclic_of_card_prime` (the `#decl` selector picks the main theorem; the file's first declaration is a leaf). The Blueprint Viewer model `labs/models/blueprint-viewer/36-structures-and-blueprints-PrimeCyclic.json` lists three stages (`examples/PrimeCyclicPlan.lean`, `examples/PrimeCyclicLeaves.lean`, `examples/PrimeCyclic.lean`); `./prove dev labs` wrote `generated/deps/36-structures-and-blueprints-PrimeCyclic.json` (sorry 6/0 blocked, 2/1, 0/0). The restore of §4 stands, with the lab caption of §4. The bring-your-own-assistant contract is at `math/chapters/36-structures-and-blueprints/ai/byo/CONTRACT.lean` with `CONTRACT.check.toml` and `PROMPT.txt`, as §8 proposed; `./prove ai-check math/chapters/36-structures-and-blueprints/examples/PrimeCyclic.lean --against …/ai/byo/CONTRACT.lean` → "ai-check: no problems found". I94 (§5) is still not drawn; its directive stays out of 36-05.

**Engine owner: a one-line answer with its GAP marker left.** Evidence: on a scratch copy, `36-05-ex1`'s solution with ` -- GAP` appended to the single answer line of `g1` (or of `g2`) prints `starter state not as expected: expected sorry inv_self comm_of_sq inv_self_witness comm_of_sq_witness, got pass`. The same experiment on `35-05-ex1` (a multi-line answer) prints "goal not met: your answers are in, but GAP markers are left" and "g1 still has its GAP marker". Cause, as read in `tools/Prove/Refine.lean`: a region whose only non-blank line carries the marker counts as unanswered (`Gap.isPlaceholder`), so no `markers` finding is made. What the chapter does now: nothing; the README tells the learner to delete markers. Request: treat a marked line that is not the starter's placeholder (`sorry -- GAP`) as an answer, so the learner gets the marker message.

## 10. From the gate builder (2026-12-02): Gate 36, its twin, the review, the AI items and 36-mx

Status: open. §10.1 is **blocking** for Gate 36 and its twin (the same rows as §2). §10.2 to §10.6 are not blocking: the items ship with the workaround described.

### 10.1 The gate and the twin wait for the `⁻¹` and `^` rows (§2)

**Evidence.** `./prove check --gate 36 --reference` → "goal not met", every failure a policy line: "`x⁻¹` is not part of the course yet … (construct `⁻¹`)" in the learner's helper and Part A proofs, and "`a ^ n` is not part of the course yet … (construct `^`)" in the learner's statement `map_pow_of_isMonoidHom`. `./prove check --gate 36 --twin --reference` → five policy lines, all `⁻¹`. On a scratch copy whose `generated/constructs.math.json` has two hand-added entries (`«term_⁻¹»` at 36-01, `«term_^_»` at 30-01, path `*`) both print "goal met: pass, checked by the kernel against the locked statement (… vocabulary respected; hidden checks pass; tactics within the 36-05 policy)". The starters print "starter state: as shipped, as expected (sorry)" today.

**What the chapter does now.** Both gates ship in their final form; nothing to restore when the rows land.

### 10.2 How Part B's learner-written statements are graded (the brief asked for a recorded choice)

Gate 36 Part B (and the twin's) asks the learner to state three facts about their own definition: the identity map is a homomorphism, composition, and powers (twin: negatives). The precedents do not carry over directly:

- Gate 12 and CP2 grade `learner_statements` by mutation (§5.1 kind 4), which evaluates the statement on hidden inputs. These statements quantify over every monoid; nothing can evaluate them.
- As a kills item (§5.1 kind 5), a statement written as a `def … : Prop` with a fixed type is a closed proposition about the learner's definition; the only locked theorem about it is the statement itself, and no mutant object exists to kill.
- A statement locked "in words" cannot stay hidden: `reconstructChallenge` keeps the header of every locked theorem, so the starter would print it.
- The hidden fragment cannot apply a learner's own declaration: the engine refuses it ("the course's hidden checks write `isMonoidHom_id`, and inside the file's namespace that name now means your `isMonoidHom_id` … give your declaration another name", `Prove.shadowFindings`), which is right for helpers that shadow course names, and blocks this use.

**Choice.** The README's interface table fixes each statement's name and argument order in words ("you write this (`helpers`)", AUTHORING §7.10: "each theorem name with its statement or 'you write this'"). Five locked theorems at the end of the file use them in `ℕ`, in `ℤ` and from `ℤ` to `ℕ` (the twin: `ℤ`, `ℤ × ℤ` and any ring), each with `names_used` naming the statement it must cite. A statement too narrow for those uses cannot serve them; a statement narrower than "every monoid" that still covers them passes, and both READMEs say so under "How much to trust a local pass". This is the chapter's own Core shape ("statements first", shared notes §7) at gate scale.

**Request (engine owner, not blocking).** A key such as `learner_theorems = ["isMonoidHom_comp", …]` whose names the hidden fragment may reference (resolved to the learner's declarations, never refused as shadowing), so hidden checks can apply learner-stated theorems at monoids the file does not name. Comparator cannot take these items either way (`learner_statements`-like, Layer A only).

### 10.3 Vacuity guard on a definition over arbitrary monoids or rings

**Evidence.** `./prove dev vacuity 36-gate` → always true: caught; always false: caught; "lists the reference objects: NOT CAUGHT (no object of the right type found in the `kills` statements)". The same for `36-gate-twin`. `IsMonoidHom` takes `{M N : Type} [Monoid M] [Monoid N] (f : M → N)`, so no object of the kills (all maps `ℕ → ℕ`, `ℤ → …`) has the type `M → N`, and a listing body does not type-check without `HEq`, which check 11 refuses.

**What the chapter does now.** `math/solutions/…/gate/vacuity/extra/` holds `ListsObjects` (the `HEq` listing, refuted at `holds_family` with `k = 3`), `NoOneClause` and `NoProductClause`, all "caught"; the twin's extras `NoOneClause`, `NoAddClause` and `NoMulClause` are "caught". The twin has no `HEq` listing: at a ring other than `ℤ` and `ℤ × ℤ`, refuting it would need two function types to be provably different, which they are not (same cardinality).

**Request.** Report the object-listing probe as "not applicable" when the definition's own type parameters (here `M N`, `R S`) are left free by its binders, instead of "NOT CAUGHT", so `dev vacuity --all` does not fail on these two items.

### 10.4 36-mx: why the route is fixed by name, not by absence

**Evidence.** `ZMod.intCast_eq_intCast_iff_dvd_sub (a b : ℤ) (c : ℕ) : ↑a = ↑b ↔ ↑c ∣ b - a` states the item in one line, and it is declared in `Mathlib/Data/ZMod/Basic.lean`, the same file as `ZMod.intCast_zmod_eq_zero_iff_dvd`, the kernel fact of 36-03's `examples/ClockHom.lean`. No import set keeps the second and removes the first.

**Choice.** The item routes through the kernel ("the difference reads as 0"): `constructs_deny_by_name` refuses `ZMod.intCast_eq_intCast_iff_dvd_sub`, `ZMod.intCast_eq_intCast_iff`, `ZMod.intCast_eq_intCast_iff'` and `CharP.intCast_eq_intCast` inside `same_hour`, with `constructs_deny_reason`; `search = true`. Learner walk: citing the one-liner prints "policy: `ZMod.intCast_eq_intCast_iff_dvd_sub` is not allowed in this exercise: this item asks for the route through the clock's kernel …". Honour-system level, like every policy check.

### 10.5 Smaller findings

- **`show` in math items** is refused as "unknown to the course registry" (open-32-show-kind). The gate references use `exact` (definitional unfolding) and `simp only [h]` instead.
- **The brief's witness `∃ f, IsMonoidHom f` with `witness_applies`** cannot meet `witness_applies` (its head constant is `Exists.intro`). `holds_id` and `holds_family` show the definition is satisfiable; the hidden witnesses apply the locked theorems that have hypotheses (`respects_mul`, `kills_family`, and the two right-hand laws at a two-element `LeftGroup` on `Bool`).
- **Hidden fragments cannot declare an `inductive`**: its auxiliary `ctorIdx` carries `@[implemented_by]` and its `ctorElimType` lands under `Hidden`, and check 16 refuses both. The witnesses use an instance on `Bool` instead.
- **Check 11 on a `MonoidHom`-valued definition** (the review's `detector : DihedralGroup 4 →* ℤˣ`): the `-1` of `ℤˣ` reaches `Units.instNeg` through `CommRing.toNonUnitalCommRing`, `NonUnitalCommRing.toNonUnitalNonAssocCommRing`, `NonUnitalNonAssocCommRing.toNonUnitalNonAssocRing` and `NonUnitalNonAssocRing.toHasDistribNeg`, each refused until listed. The review's vocabulary lists those classes. Request (not blocking): treat instance projections between classes (`X.toY` whose type is a class) as instances in check 11, as `coreClassInstance` does for the core classes.
- **The twin's kill on products needs `ℤ × ℤ`.** A map out of `ℤ` that sends `1` to `1` and respects sums is the cast, so it respects products too; no kill on maps out of `ℤ` catches a definition without the product clause. `kills_shear` (`(a, b) ↦ (2a − b, b)` on `ℤ × ℤ`) does. Learners write pairs as `Prod.mk a b`, because `(a, b)` is introduced in 02-06, which the mastery-math and math-express paths do not include by 36-05; the twin README says so.

### 10.6 Attacks on the gates

`node scripts/ci/gate-attacks.mjs` scans `solutions/`, not `math/solutions/` (as for chapter 35). The six mutants of each gate were copied over the starter on a scratch copy by hand; each is refused for its `WHAT.md` reason (AUDIT-LOG/36.md, the gate entry). Request to the integrator, shared with chapter 35: scan `math/solutions/chapters/*/gate[/twin]/{mutants,cheats}` too.

## 2026-12-02 · Docs writer: §1, how the sibling chapters resolved it

Chapters 30 to 35 now carry `part: ""` in the README front matter and `"part": ""` in `chapter.json`, and both lint clean. The chapter 36 README now has `part: ""` too. `math/chapters/36-structures-and-blueprints/chapter.json` still has no `part`, so `node site/build.mjs` reports `README.md:1  part  differs from chapter.json part undefined`. **Request (chapter.json owner):** add `"part": "",` to chapter 36's `chapter.json`, as in 30 to 35. No other change is needed.

## 2026-12-02 · Chapter 36 integrator: what was applied, what stays open

**Chapter applied.**
- §1: `"part": ""` added to `chapter.json` (as in 30 to 35). `node site/build.mjs` reports no finding in chapter 36's files.
- §5: both borrowed figures now exist. I95 (`math/chapters/30-meeting-mathlib/figures/I95-a-slice-of-the-algebraic-hierarchy.svg`) is placed in 36-02 after the reading of `Group`'s parents. The drawing shows field, semifield, commutative ring, commutative semiring and semiring, not the group classes the §5 caption named, so the caption says so and the lead-in sentence asks the reader to read `Group`, `DivInvMonoid`, `Monoid` and `Semigroup` the same way. I94 (`chapters/26-state-machines/figures/I94-spec-first-with-an-agent.svg`) is placed in 36-05 after the three bullets of "Spec-first with an assistant". Both use the `misread` of their registry rows.

**Still open, unchanged by this round.**
- §2 and §10.1 (**blocking**): no `⁻¹` or `^` row exists in `generated/schedule.constructs.json`, and no registry entry exists in `tools/registry/constructs.math.json`. Re-measured: `./prove check 36-01-ex2 --reference` fails with 5 policy lines (`⁻¹`), `36-01-ex3` with 1, `--gate 36 --reference` with 6 (5 `⁻¹`, 1 `^`), `--gate 36 --twin --reference` with 5 (`⁻¹`). Each failure is a policy line, and none is a proof failure. Adding a schedule row without the engine's registry entry would not clear check 12, so the integrator left the shared schedule alone. Once the engine owner registers the rows, add `⁻¹` (and reading-only `extends`) to 36-01's `constructs` in `chapter.json` and in the lesson front matter.
- §3, §4, §6, §9 and §10.2 to §10.6: unchanged. §10.3: `./prove dev vacuity 36-gate` and `36-gate-twin` still print "lists the reference objects: NOT CAUGHT", and every other probe and extra is "caught". §10.6: `scripts/ci/gate-attacks.mjs` still does not scan `math/solutions/`.

## 2026-12-02 · Chapter 36 fixer, round 1

### Release blocker (§2, §10.1): the `⁻¹` and `^` construct rows

Status: open, **blocking** (AUTHORING §16.2). Chapter 36 ships only after both rows exist.

**Evidence, re-measured after this round.** `./prove check 36-01-ex2 --reference` → "goal not met: expected pass, got 5 failed checks", every one "policy: `a⁻¹` is not part of the course yet … (construct `⁻¹`)". `36-01-ex3 --reference` → 1 failed check, the same. `./prove check --gate 36 --reference` → 6 failed checks (5 `⁻¹`, 1 `^` in `map_pow_of_isMonoidHom`); `--twin --reference` → 5 (`⁻¹`). On a scratch copy (`.prove-out/scratch/36-fixer/course`) whose `generated/constructs.math.json` has two hand-added entries (`«term_⁻¹»` at 36-01 and `«term_^_»` at 30-01, path `*`), all four print "goal met: pass … hidden checks pass" with this round's `check.toml` files.

**Owners and requests.**

1. **Engine owner:** register `«term_⁻¹»` (reading "inverse", typed `\inv` or `\-1`) introduced at 36-01 on all paths, and `«term_^_»` (reading "to the power") introduced at 30-01 on the math paths, in `tools/registry/constructs.math.json` (already requested for `^` in `open-engine-branches.md` §2).
2. **Integrator:** add the matching rows to `generated/schedule.constructs.json`, and in the same change apply the chapter's prepared edit below, so that `scripts/ci/split-check.mjs` stays green.

**Prepared chapter edit, not applied** (applying it before the schedule row lands would break split-check): in `math/chapters/36-structures-and-blueprints/chapter.json`, lesson 36-01, `"constructs": ["⁻¹"]` and a reading-only entry for `extends` (`reading_only: ["extends"]`, owner ruling 0006 #4, #7; 36-02 then lists `extends` as written); in `lessons/01-structures-with-axioms.md` front matter, `constructs: ["⁻¹"]`.

**After the rows land** (whoever lands them, or the next chapter 36 round): re-run `--reference` on 36-01-ex2, 36-01-ex3, `--gate 36` and `--gate 36 --twin`; then copy each of `math/solutions/chapters/36-structures-and-blueprints/gate/mutants/M1`–`M7` and `gate/twin/mutants/M1`–`M7` over its starter on a scratch copy and confirm each is refused for its `WHAT.md` reason, not for the policy line. This round did that on the scratch copy with the hand-added rows: every mutant is refused for its own reason (AUDIT-LOG/36.md, fixer round 1).

The lesson and the READMEs no longer mention the row: they describe the shipped state.

### §10.2 closed: Part B statements are now graded for every monoid and ring

**Chapter applied** the engine's `helpers_checked` key (open-11-04-ex2-helper, option 2). Gate: `helpers_checked = ["isMonoidHom_id", "isMonoidHom_comp", "map_pow_of_isMonoidHom"]`, and `Hidden.lean` restates each helper at arbitrary monoids, with the README's argument order, proved by citing the learner's helper. Twin: the same for `isRingHom_id`, `isRingHom_comp`, `map_neg_of_isRingHom` at arbitrary rings. New mutant M7 in each (`IsMonoidHom` / `IsRingHom` with an extra commuting clause, helpers stated for commutative structures only) passed before the change and is refused after it by the hidden restatements. Both READMEs lost their "one gap is known" paragraph; the hidden-checks bullet says what the checks do.

### 11. Engine owner: `names_used` and unused bindings (not blocking)

**Evidence.** On a scratch copy, `have _h := kernel_has_turn` (and the same for `inv_unique`, `rot_mul_comm`, `totient_ten`, `card_one_or_p`) next to a proof that never uses it satisfies `names_used`; with `have _k := pow_card_eq_one (x := a)` and `exact ZMod.pow_totient a`, 36-04-ex2 passed before this round.

**What the chapter does now.** Each of the five items has a hidden check through `helpers_checked` that pins the helper's statement, `tactics_deny_by_name` where a case split or `decide` closed the main goal, and 36-04-ex2 refuses `ZMod.pow_totient` by name. A helper with the right statement, cited only in an unused `have`, next to a proof by another route that the policy allows, still passes.

**Request.** Let `names_used` ignore a constant that is cited only in a `have` or `let` whose binder the rest of the proof never uses (the dead-binding analysis of `hypotheses = "all-used"` already removes such bindings).

### 12. Site owner: two display requests (not blocking)

1. **Goal Tree at phone width.** At 390 px the Goal Tree in 36-05's LAB truncates step names, which are what the LAB asks the learner to read. Request: wrap node labels instead of truncating. The LAB prompt now says "On a narrow screen, open Text view to read the full step names."
2. **Generated `./prove deps` output.** `generated/deps/36-structures-and-blueprints-PrimeCyclic.json` holds each stage's statuses and `uses`, but no directive renders it, so 36-05 describes each stage in words. Request: a directive such as `:::deps 36-structures-and-blueprints-PrimeCyclic stage=1` (or the Blueprint Viewer of §4) to show a stage's lines from that file.

### 13. Chapter 30 owner: I95 as placed in 36-02 (not blocking)

I95 is chapter 30's number-system slice; reviewers reported a highlighted arrow left over from 30-04's use. 36-02 now draws the group chain itself (new figure I3605, `Monoid` → `Group` → `CommGroup` with the projections pinned in `demos/PrintGroup.lean`, as CURRICULUM asks) and keeps I95 with a caption that says it is the number-system slice. Request: check I95's highlighted arrow, or drop its 36-02 placement in `math/chapters/30-meeting-mathlib/figures/figures.json` and tell the chapter 36 owner, who then removes I95 from 36-02's front matter and `chapter.json` in the same change (split-check compares the two).

## 2026-12-02 · Chapter 36 fixer, round 2

### Release blocker (§2, §10.1): still open, re-measured

Status: open, **blocking** (AUTHORING §16.2). No `⁻¹` or `^` row exists yet in `generated/constructs.math.json`.

**Evidence, re-run today after this round's edits.** `./prove check 36-01-ex2 --reference` → "goal not met: expected pass, got 5 failed checks", each "policy: `a⁻¹` is not part of the course yet, so it cannot be used here (construct `⁻¹`)". `36-01-ex3 --reference` → 1 failed check (`⁻¹`). `./prove check --gate 36 --reference` → 6 failed checks (5 `⁻¹`, 1 `^` on `map_pow_of_isMonoidHom`). `--gate 36 --twin --reference` → 5 failed checks (`⁻¹`). No other check fails on any of the four.

**What the chapter does now (changed this round).** Round 1 removed every learner-facing mention of the gap, so a correct proof got a red verdict with no explanation. This round puts back a plain-language note, with no engine words, in the READMEs of 36-01-ex1 (which needs no `⁻¹` of its own), 36-01-ex2, 36-01-ex3, the gate and the twin, and in 36-01's PRACTICE: "Known course bug: the grader does not yet accept `⁻¹` (gate: `⁻¹` or `^`) in the lines you write …; treat the exercise as done when the only failures it prints are `policy:` lines about `⁻¹`". The last line of each README stays `Done when: ./prove check <id> prints "goal met: pass".`, because `site/build.mjs` (line 371) requires that exact shape; the sentence before it amends it for the time being.

**Restore when the rows land.** Re-run the four references and the gate and twin mutants M1–M7, then delete the "Known course bug" paragraph from: `exercises/01-ex1-cancel-on-the-left/README.md`, `exercises/01-ex2-inverses-are-unique/README.md`, `exercises/01-ex3-the-right-inverse/README.md`, `gate/README.md`, `gate/twin/README.md` and the last paragraph of PRACTICE in `lessons/01-structures-with-axioms.md`; apply the prepared 36-01 `constructs` edit of the round-1 section.

### §2 again: `ˣ`, `⊤` and `⊥` reach learner lines (not blocking)

**Evidence.** On a scratch copy, a 36-04-ex2 learner file whose helper states `∀ a : (ZMod 10)ˣ, a ^ 4 = 1` gets "policy: `(ZMod 10)ˣ` is not part of the course yet, so it cannot be used here (construct `ˣ`)". The lesson's have-then-rewrite move invites such a statement. `⊤` and `⊥` have no row either (§2's table); 36-05-ex2 and 36-ai1 supply every statement that uses them.

**What the chapter does now.** The 36-04-ex2 README says: "If you state the number of units yourself, write `Units (ZMod 10)`: the grader does not yet accept `ˣ` in your lines." The 36-ai1 README says, as 36-05-ex2's does, that the learner never needs to type `⊤` or `⊥`. **Request:** the `ˣ`, `⊤` and `⊥` rows of §2's table, with the `⁻¹` row.

### 14. Engine owner: `names_used` should follow the closing proof term (not blocking)

**Evidence (scratch copy, before this round's policy change).** 36-03-ex2 passed with a second helper `aux : ¬ Function.Injective isFlip := by decide` and a main proof `have _h := kernel_has_turn; have _i := injective_iff_map_eq_one isFlip; exact aux` ("goal met: pass … hidden checks pass"). The same helper move on 36-04-ex2 (`aux : ∀ a : Units (ZMod 10), a ^ 4 = 1 := by decide`, with the round-1 `tactics_deny_by_name`) is refused today only by "policy: `a ^ 4` is not part of the course yet … (construct `^`)"; once the `^` row lands it would pass, as the 36-03-ex2 one did. 36-02-ex2 passed with `have`s naming both constants and `induction a <;> induction b <;> exact Eq.refl _`, although its README said the proof does not split cases.

**What the chapter does now.** 36-03-ex2 and 36-04-ex2 set `tactics_deny = ["decide"]` for the whole item (the reference helpers no longer use it: `r 1 ≠ 1` by `intro h; cases h`, `Nat.totient 10 = 4` by `rfl`); 36-02-ex2 refuses `cases`, `induction`, `rcases`, `obtain`, `fin_cases`, `match`, `grind`, `decide` and `rfl` by name in the main proof, and the terms `Eq.refl`, `rfl`, `Rot.rec`, `Rot.casesOn` through `constructs_deny_by_name`. All three bypasses are now refused (AUDIT-LOG/36.md, fixer round 2). A bypass by another allowed route remains possible: this is honour-system level.

**Request.** Make `names_used` require each cited constant on the proof-term path that closes the goal, after dead `have`/`let` elimination (the analysis `hypotheses = "all-used"` already does), so that an unused `have` naming a constant no longer counts. This extends §11.

## Site owner, 2026-12-02 (branch round): resolution

§4: restored as written there (36-05 `lab: blueprint-viewer`); the finished main theorem's Goal Tree stays in LAB as `:::tree …PrimeCyclic#isCyclic_of_card_prime`. §12.1: on a phone the Goal Tree wraps step names and end marks onto more lines instead of cutting them; the "open Text view" sentence is gone from 36-05. §12.2: `:::deps 36-structures-and-blueprints-PrimeCyclic stage=N` shows one stage, if the chapter wants a stage in REASON as well.

## Integrator, branch fixes (2026-12-02)

§2, §10.1 and "§2 again" resolved: rows `⁻¹` and `extends` (reading only) at 36-01, `extends` at 36-02, `→*` at 36-03, `ˣ` at 36-04, `⊤` and `⊥` at 36-05, with registry entries and demos, plus the optional constant rows of §2; `^` (`«term_^_»`) now has a math-package row at 30-01 on `math`, `math-express` and `mastery-math` (`generated/schedule.constructs.json`, registry entry `pow-math` with its demo in `tools/registry/math/Constructs.lean`), so check 12 accepts it in learner lines from 30-01 on every math path; the core paths keep 23-00/23-01. Learner walk: `30-03-ex2` with `rw [add_comm (b ^ 2) (a ^ 2)]` passes ("tactics within the 30-03 policy"). The "Known course bug" notes are gone from 36-01-ex1, ex2, ex3, the 36-01 lesson and the gate and twin READMEs; the `Units` advice from 36-04-ex2 and the `⊤`/`⊥` advice from 36-ai1 and 36-05-ex2. Learner walk: a 36-04-ex2 helper stating `Fintype.card (ZMod 10)ˣ = 4` passes. §6: I18 is not placed in 36-01 (optional; not done this round). §8: the 36-05 contract stays at `math/chapters/36-structures-and-blueprints/ai/byo/CONTRACT.lean` (the math-package home `ai/README.md` names); its prompt moved to `ai/prompts/36-05.txt`. §10.6: the CI `math` job runs the Gate 36 attacks. Chapter applied.

## Engine owner resolution (branch fixes, 2026-12-02)

Engine owner, branch fixes: §3 (kinds) resolved (`fields-missing` and the math kinds; `group` made no progress still has none); §10.3 (vacuity) resolved with the "not applicable" cases; §10.5 (`show`) resolved; §9, §11, §14 open.

## Site owner, 2026-12-08 (Mastery pre-flight): §1, the site half

`part` is now optional in a chapter README when the chapter's `chapter.json` has none (or `""`), and still required, and compared, when it has one (`CHAPTER_KEYS` and `lintChapterFrontMatter` in `site/lib/lint.mjs`; test in `site/test/mastery.test.mjs`). The Mastery chapters' `chapter.json` files have no `part` key, so their READMEs may leave it out; the branch chapters' `"part": ""` keeps working.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §3, §9 (one-line marker), §10.3, §10.5 done (2026-12-02). §11 and §14 **resolved 2026-12-08** (`names_used` on the elaborated proof after dead-binding removal; rows 291, 292). Restore step (chapter 36, optional): the `tactics_deny` and `constructs_deny_by_name` lists added only against unused-`have` bypasses can be reviewed.
