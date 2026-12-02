<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-09 Schedule rows chapter 09 needs: `split` on the Essentials path, and the constants it introduces

Status: **resolved** 2026-12-01. Engine requests resolved by the engine owner and integrator requests by the integrator (sections below); owner ruling yes (DECISIONS/0006 #10); §5 (the Mathlib live link) resolved by the chapter 09 fixer, round 3 ("Chapter 09 fixer resolution", below), who re-ran every reference on the real tree and recorded the verdicts in `AUDIT-LOG/09.md`. Nothing in this file blocks chapter 09 any more.

## Owner ruling needed (yes or no)

**Question.** May `split` be introduced at lesson 09-03 on every path, so that it is on the Essentials path (the request in §1), which amends the CURRICULUM §4.12 sentence "never `split`, which 09-01 introduces off the Essentials path"?

- **Yes:** the integrator adds `{"lesson": "09-03"}` to the `split` row; the chapter changes nothing; 09-03-ex2, 09-03-ex2m, 09-mx and both gate references stop failing on `split`. The Essentials capstone of §4.12 may still avoid `split`.
- **No:** the chapter applies the fallback at the end of §1 (`by_cases h : c` with `rw [if_pos h]` / `rw [if_neg h]`, and `if_pos`, `if_neg`, `dif_pos`, `dif_neg` registered at 09-03) to the files listed under "Consequence if the owner refuses", in the next fixer round.

No ruling had been recorded in `DECISIONS/0000-owner-rulings.md` on 2026-12-01, so the chapter still ships the `split` version.

**Also affected: the Essentials capstone** (added 2026-12-01 by the essentials capstone fixer). Its option (a) and its hand mutant `solutions/capstones/essentials/sort/mutants/M1` (`split` in `insert_sorted`) relied on `split` being off the Essentials path. Either ruling is now safe for it: `capstones/essentials/sort/check.toml` denies `split` per item (`tactics_deny = ["split"]`, message "`split` is not allowed in this exercise"), and the capstone's prose states the ban as a capstone rule, not as a fact about the path. With a "yes", nothing in the capstone changes; CURRICULUM §4.12's sentence "never `split`, which 09-01 introduces off the Essentials path" then needs its reason reworded, not its rule.

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #10).** **Yes.** `split` is introduced at 09-03 on every path that includes 09-03, beside 09-01. CURRICULUM §4.4 (09-03) and §4.12 (the capstone keeps its ban as a capstone rule) are amended. The integrator adds `{"lesson": "09-03"}` to the `split` row; the chapter keeps the `split` version and re-runs the references above on the real tree when the row lands.

## Every policy message on the real tree, 2026-12-01 (fixer round 2)

`./prove check <ID> --reference` on the repository's own `generated/` (distinct messages per item; each names a row of §1-2 or of `open-02-registry.md`):

| Item | Policy messages |
|---|---|
| 09-01-ex3 | `Nat.dvd_zero`, `Nat.dvd_mod_iff` "is not introduced in the course yet" |
| 09-02-ex1 | `List.mem_cons` |
| 09-02-st | `List.mem_cons` (three lines) |
| 09-03-ex2 | "`split` is introduced in 09-01, which the essentials path through lesson 09-03 does not include" |
| 09-03-ex2m | the same `split` line (five lines) |
| 09-03-st | `Nat.mod_lt` |
| 09-04-ex2 | "`n + 1` is not part of the course yet … (construct `«term_+_»`)" |
| 09-06-ex2m | `Nat.gcd`, `Nat.gcd_dvd_left`, `Nat.gcd_dvd_right`, `Nat.dvd_gcd` (eleven lines) |
| 09-mx | the `split` line (two lines) |
| 09-ai1 | `Option.some`; "`n % d` … (construct `«term_%_»`)" and `n % r`; "`k + 1` … (construct `«term_+_»`)" |
| `--gate 09 --reference` | `List.mem_cons`, the `split` line, "`z ∈ ys` … (construct `«term_∈_»`)", "`2 * n` is not part of the course yet … (construct `«term_*_»`)" (16 lines) |
| `--gate 09 --twin --reference` | `List.mem_cons`, the `split` line, `z ∈ ys`, "`10 * n` … (construct `«term_*_»`)" (16 lines) |

The other 18 graded items pass on the real tree. On a scratch copy carrying the rows of §3 and of `open-02-registry.md`, with `split` at 09-03, all twelve lines above print "goal met: pass", and both gates add "hidden checks pass"; gate mutants M1-M6 each fail for the reason in their `WHAT.md`.

**After the rows land:** re-run every `--reference` above, `./prove check --gate 09 --reference` and `--gate 09 --twin --reference`, on the real tree (not a scratch copy), and record each verdict line in `AUDIT-LOG/09.md`.

## 1. `split` is not on the Essentials path, but Essentials lesson 09-03 and Gate 09 need it

**Evidence.** `split` is scheduled at 09-01 only (`generated/schedule.tactics.json`), and 09-01 is a core lesson: the Essentials path (`site/paths.json`) has 09-02 and 09-03 but not 09-01. A spike exercise tagged `lesson: 09-03` on a scratch copy (`.prove-out/scratch/09-lead/course`, item `09-03-ex1`), whose reference unfolds a definition by well-founded recursion with `rw [log2]` and then splits its `if`:

```text
policy: `split` is introduced in 09-01, which the essentials path through lesson 09-03 does not include, so it cannot be used here (line 37, EuclidSpike.euclid_zero)
policy: `fun_induction log2 n with` is introduced in 08-05, which the essentials path through lesson 09-03 does not include, so it cannot be used here (line 27, EuclidSpike.log2_lt)
```

Lesson 09-03 teaches that a definition by well-founded recursion is reasoned about through its equation, and every such equation in the chapter (`log2`, `euclid`, `gcdSub`, `digits`) is an `if`. Gate 09 (CURRICULUM 4.4: a `maxList` defined with an `if`, and a `log2` accepted through `termination_by`) is a spine gate, so its policy lesson must be on the Essentials path, which means 09-03.

**Request.** Add `{"lesson": "09-03"}` (every path) to the `split` entry, beside 09-01, the way `rfl` lists 01-05 and 01-00. On core paths 09-01 has already introduced it; on the Essentials path 09-03 does. Lesson 09-03 then lists `split` in `introduces` (its tactic count stays within four). With the scratch patch below, the spike passes: "goal met: pass … tactics within the 09-03 policy".

**Owner decision needed, not only an integrator one.** CURRICULUM §4.12 (the Essentials capstone row) rules against this request as written: "Both options and the worked example use only Essentials-path tactics and constructs (`by_cases h : x ≤ y`, now in 05-06 on Essentials, then `simp [insert, h]` from 10-01, which closes both branches of an `insert` step [V]; never `split`, which 09-01 introduces off the Essentials path); the draft's `introduces: [split, by_cases]` patch is withdrawn." Adding `split` at 09-03 puts it on the Essentials path, which that ruling says it is not, and revives the withdrawn patch in part. The integrator should not approve §1 without an owner ruling that either amends CURRICULUM §4.12 (the capstone may then still avoid `split`, but the sentence "never `split` … off the Essentials path" no longer holds) or confirms it.

**Consequence if the owner refuses:** the chapter switches to the fallback below, `by_cases h : c` followed by `rw [if_pos h]` or `rw [if_neg h]`, and these files are rewritten: `chapters/09-recursion-and-specs/exercises/03-ex2-a-loop-that-skips/` (starter, README, check.toml, HINTS section) and its solution; `exercises/03-ex2m-subtraction-gcd/` and its solution; `exercises/mx-one-collatz-step/` (`09-mx`) and its solution; `examples/EuclidSteps.lean` (`euclid_zero`, quoted in 09-03 "Past the `if`"); `gate/MaxAndLog.lean` and `gate/twin/MinAndDigits.lean` references (`log2_double`, `digits_mul_ten`, and the `maxList`/`minList` cases) with their hidden fragments and mutants M1-M6; the 09-03 front matter and `chapter.json` (`introduces: [split]` removed; `if_pos`, `if_neg` added to `constructs`, with their `#check` cards in `demos/PrintSpecs.lean`); the 09-03 sections "Past the `if`: `split`" and card 09-03-b; `CONCEPTS.md` 09-03.

**Fallback, if the owner or the integrator refuses.** Register `if_pos`, `if_neg`, `dif_pos` and `dif_neg` at 09-03, and the chapter's essentials items use `by_cases h : c` (05-06) followed by `rw [if_pos h]` or `rw [if_neg h]`. The gate and 09-03 would then teach two ways to take an `if` apart. The chapter lead prefers the `split` row.

`fun_induction` and `induction … using` (08-05) stay core-only; no Essentials item of chapter 09 uses them.

## 2. Constants and constructs chapter 09 writes in learner lines or names in prose

Rows to add (introducing lesson, `#check` card in `chapters/09-recursion-and-specs/demos/PrintSpecs.lean`, generated in `generated/out/09-recursion-and-specs/demos/PrintSpecs.txt`):

| Constant or construct | Lesson | Used by |
|---|---|---|
| `Nat.gcd` | 09-01 | gcd spec (`IsGcd (Nat.gcd a b) a b`), prose |
| `Nat.gcd_dvd_left`, `Nat.gcd_dvd_right`, `Nat.dvd_gcd` | 09-01 | the bridge from `Nat.gcd` to the divisibility spec |
| `Nat.dvd_zero` | 09-01 | gcd examples, the Stretch |
| `List.mem_cons` | 09-02 | "the result is in the list" (Gate 09 part a and its twin) |
| `Nat.mod_lt` | 09-03 | Euclid's decrease lemma |
| `Nat.dvd_mod_iff` | 09-01 | the Stretch `09-01-ex3` (Euclid correct against `∣`) |
| `IO.getStdin`, `IO.FS.Stream.lines`, `String.toNat?`, `List.filterMap`, `Array.toList`, `List.toArray`, `Array.push`, `Array.size` | 09-06 | the `sortlines` program and its exercises |
| `x ∈ xs` as a term (`«term_∈_»`) | 06-01, with the binder form `∀ x ∈ xs,` | a learner's `have h : y ∈ y :: ys := …` in Gate 09 |

Rows other chapters already requested and chapter 09 also needs (do not duplicate; listed so the chapter's scratch patch is complete): `+`, `*`, `%`, `<`, `≤`, `>`, `≥` (`open-01-construct-rows.md`, `open-02-registry.md`, `open-03-plus-construct.md`); `List.nil`, `List.cons`, `Nat.zero`, `Nat.succ`, `Option.some`, `Option.none`, `Bool.true`, `Bool.false` (`open-02-registry.md`). Without `List.nil` and `List.cons`, `induction xs with | nil => … | cons x xs ih => …` is refused in a learner line ("`List.nil` is not introduced in the course yet"); chapter 09 writes those inductions with `next` until the rows land (spike `09-05-ex2`: with `next`, "goal met: pass … tactics within the 09-05 policy").

## 3. Recipe for chapter 09 builders (scratch copies only)

1. Apply the chapter 02 patch first (`DECISIONS/open-02-registry.md`, "Recipe for builders"), which supplies `+`, `*`, `<`, `≤`, `List.nil` and the other shared rows.
2. Save this block as `<scratch>/registry-patch-09.json` and apply it with the same script:

```json
[
 {"id": "Nat.gcd", "name": "Nat.gcd", "constant": "Nat.gcd", "lessons": ["09-01"]},
 {"id": "Nat.gcd_dvd_left", "name": "Nat.gcd_dvd_left", "constant": "Nat.gcd_dvd_left", "lessons": ["09-01"]},
 {"id": "Nat.gcd_dvd_right", "name": "Nat.gcd_dvd_right", "constant": "Nat.gcd_dvd_right", "lessons": ["09-01"]},
 {"id": "Nat.dvd_gcd", "name": "Nat.dvd_gcd", "constant": "Nat.dvd_gcd", "lessons": ["09-01"]},
 {"id": "Nat.dvd_zero", "name": "Nat.dvd_zero", "constant": "Nat.dvd_zero", "lessons": ["09-01"]},
 {"id": "Nat.dvd_mod_iff", "name": "Nat.dvd_mod_iff", "constant": "Nat.dvd_mod_iff", "lessons": ["09-01"]},
 {"id": "List.mem_cons", "name": "List.mem_cons", "constant": "List.mem_cons", "lessons": ["09-02"]},
 {"id": "Nat.mod_lt", "name": "Nat.mod_lt", "constant": "Nat.mod_lt", "lessons": ["09-03"]},
 {"id": "IO.getStdin", "name": "IO.getStdin", "constant": "IO.getStdin", "lessons": ["09-06"]},
 {"id": "IO.FS.Stream.lines", "name": "IO.FS.Stream.lines", "constant": "IO.FS.Stream.lines", "lessons": ["09-06"]},
 {"id": "String.toNat?", "name": "String.toNat?", "constant": "String.toNat?", "lessons": ["09-06"]},
 {"id": "List.filterMap", "name": "List.filterMap", "constant": "List.filterMap", "lessons": ["09-06"]},
 {"id": "Array.toList", "name": "Array.toList", "constant": "Array.toList", "lessons": ["09-06"]},
 {"id": "List.toArray", "name": "List.toArray", "constant": "List.toArray", "lessons": ["09-06"]},
 {"id": "Array.push", "name": "Array.push", "constant": "Array.push", "lessons": ["09-06"]},
 {"id": "Array.size", "name": "Array.size", "constant": "Array.size", "lessons": ["09-06"]},
 {"id": "mem-term", "name": "x ∈ xs", "kind": "«term_∈_»", "lessons": ["06-01"]}
]
```

3. Patch the tactic registry of the scratch copy for request 1:

```sh
python3 - <scratch> <<'PY'
import json, sys, os
root = sys.argv[1]
assert ".prove-out/scratch" in os.path.abspath(root), "scratch copies only"
p = os.path.join(root, "generated/tactics.core.json")
d = json.load(open(p))
for e in d["entries"]:
    if e["name"] == "split" and not any(i["lesson"] == "09-03" for i in e["introducedBy"]):
        e["introducedBy"].append({"path": "*", "lesson": "09-03"})
json.dump(d, open(p, "w"), ensure_ascii=False, indent=2)
PY
```

Never apply either patch to the repository's own `generated/`. Each AUDIT-LOG entry records the policy findings that remain on the real registry; every one must name a row of this file or of the files it points to.

## 4. Recorded in `chapter.json` as proposals

The rows of section 2 that chapter 09 introduces are listed in the `constructs` of their lessons in `chapters/09-recursion-and-specs/chapter.json`, and `split` in the `introduces` of 09-03, so `scripts/ci/split-check.mjs` reports chapter 09 as disagreeing with the schedule until the integrator promotes them. Lesson front matter copies these lists. (Fixer round 1 withdrew the earlier waiver for `for … in … do` in supplied `main`s: AUTHORING §3.7 rule 5 covers examples and starters with no supplied-code exemption, and `for … in … do` is scheduled at 21-01. Every `main` in chapter 09 now prints through a recursive `printAll : List Nat → IO Unit` in `do` form (02-06), so no row is needed.)

## 5. The chapter's Mathlib live link (AUTHORING §2.7)

AUTHORING §2.7 asks every spine chapter from 03 to 12 for at least one `:::from-math` live-link item that touches ℝ or Mathlib. `{{live <key>}}` resolves `math/chapters/<key>.lean`, and the math package has no `.lake` on the build machine (as for chapters 03 to 08), so nothing here can be elaborated against Mathlib. **Proposal:** `math/chapters/09-recursion-and-specs/live/MathlibSort.lean` (namespace `MathlibSort`, `import Mathlib`), showing that Mathlib, unlike core, defines sortedness and proves both halves of the sort specification for its own insertion sort: the sortedness half and the permutation half, applied to one list such as `[3, 1, 2]`. The names involved (Mathlib's sortedness predicate, its insertion sort, and the two theorems) are not checked here; whoever adds the file confirms each name and statement on the pin first and pins them with `#check` under `#guard_msgs`. Lesson 09-02's `:::from-math` fold then carries `{{live 09-recursion-and-specs/live/MathlibSort}}`. Until the file passes in the math package, the fold says in words that a library such as Mathlib (chapter 30) states sortedness once for any order and proves both halves for its own sorts, names no Mathlib constant, and has no link.

## What the chapter does now

- Demos and examples are not policed by check 12; they use the constructs of their lesson as planned.
- Exercise, gate, review and AI references are written to this proposal and verified with `./prove --root <scratch> check <ID> --reference` on a patched scratch copy.
- Prose writes the constants above as `{{name …}}` only after their rows land; until then, code spans, with a restore table in the lesson's AUDIT-LOG entry.

## Integrator resolution (2026-12-01)

- **§1 (tactic row): resolved** (DECISIONS/0006 #10). `generated/schedule.tactics.json` introduces `split` at 09-01 and 09-03; `./prove dev tactics` regenerated the registry and `split-check` no longer reports 09-03. The `--reference` runs this file lists pass on the real tree (chapter 09 folder: 0 not met; `--gate 09` and its twin pass); chapter 09 records them in `AUDIT-LOG/09.md`.
- **§2 (schedule): resolved.** 09-01: `Nat.gcd`, `Nat.gcd_dvd_left`, `Nat.gcd_dvd_right`, `Nat.dvd_gcd`, `Nat.dvd_zero`, `Nat.dvd_mod_iff`; 09-02: `List.mem_cons`; 09-03: `Nat.mod_lt`; 09-06: `IO.getStdin`, `IO.FS.Stream.lines`, `String.toNat?`, `List.filterMap`, `Array.toList`, `List.toArray`, `Array.push`, `Array.size`; `∈` at 06-01.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§2 (registry):** **Resolved (engine half).** Registered with `#check` demo regions: `Nat.gcd`, `Nat.gcd_dvd_left`, `Nat.gcd_dvd_right`, `Nat.dvd_gcd`, `Nat.dvd_zero`, `List.mem_cons`, `Nat.mod_lt`, `Nat.dvd_mod_iff`, `IO.getStdin`, `IO.FS.Stream.lines`, `String.toNat?`, `List.filterMap`, `Array.toList`, `List.toArray`, `Array.push`, `Array.size`, and the term `x ∈ xs` (`mem`, kind `«term_∈_»`, read "is in"). Each enters the generated registry with its schedule row.

## Chapter 09 fixer resolution (2026-12-01, round 3)

- **§5 (Mathlib live link): resolved.** `math/chapters/09-recursion-and-specs/live/MathlibSort.lean` (namespace `MathlibSort`, `import Mathlib.Data.List.Sort`, the narrowest module that holds every name; BUILDER-NOTES "Math package"). Names confirmed on the pin (Mathlib `v4.36.0`, rev `fc4f59e5`, file `Mathlib/Data/List/Sort.lean`), each card pinned with `#check` under `#guard_msgs`: `List.SortedLE` (sortedness, `[Preorder α]`, defined as `Monotone l.get`), `List.insertionSort`, `List.sortedLE_insertionSort` (the order half, `[LinearOrder α]`), `List.perm_insertionSort` (the permutation half), and `List.sortedLE_iff_pairwise` (Mathlib's sortedness is core's `List.Pairwise (· ≤ ·)`). The proposal's "sortedness predicate" is `List.SortedLE` on this pin; there is no `List.Sorted`. The file evaluates `[3, 1, 2].insertionSort (· ≤ ·)` (`[1, 2, 3]`, pinned), proves both halves on that list, and proves `insertionSort_sorts`: both halves for every list in any linear order. `cd math && lake env lean chapters/09-recursion-and-specs/live/MathlibSort.lean`: no messages, exit 0. `./prove dev facts --only 09` elaborates it in the math package: fact `09-recursion-and-specs/live/MathlibSort`, verdict `pass`, axioms `propext, Classical.choice, Quot.sound`.
- **09-02 `:::from-math` fold:** now carries `{{live 09-recursion-and-specs/live/MathlibSort}}` with an optional, ungraded live-link item (state and prove the same pair for `(· ≥ ·)`; verified on the pin with `List.sortedGE_insertionSort` and `List.SortedGE`). As the 09-02 restore table asked, the prose describes what Mathlib does and names no Mathlib constant; the names are in the linked file. The built page's link decodes to the file (`project=mathlib-stable`).
- **Workarounds dropped** now that the schedule rows of §1-2 have landed: the restore tables of `AUDIT-LOG/09.md` are applied in the lessons (`{{name …}}` for `Nat.gcd`, `Nat.gcd_dvd_left`, `Nat.gcd_dvd_right`, `Nat.dvd_gcd`, `Nat.dvd_zero`, `Nat.dvd_mod_iff` in 09-01; `List.mem_cons` in 09-02; `Nat.mod_lt` in 09-03; `IO.println`, `IO.getStdin`, `IO.FS.Stream.lines`, `Array.toList`, `List.filterMap`, `String.toNat?` and the three gcd facts in 09-06; `{{tactic split}}` in 09-03 "Past the `if`"). The build checks each on every path through its lesson: 0 errors.
- **Engine note (fixed during this round by another session):** a spine chapter's `math/chapters/NN-…/live/` folder made `dev facts` delete every `generated/out/NN-…` and `generated/states/NN-…` file (its stale-output pass looked for sources only under `math/chapters/`) and write `generated/facts/NN.json` twice, the math folder's one fact last. `tools/Prove/Dev/Facts.lean` now merges the two folders of a chapter into one shard and accepts a source in either package; `dev facts --only 09` gives 288 facts (287 plus the live file) and `--check` is up to date.

