<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-drills Engine requests for the drills (engine owner)

Status: engine sections resolved 2026-12-09 (see the last section). Before: open. **Blocking** for §1 (no rep can be graded by `./prove check rep-NN`) and §2 (the math variants of D1 and D2 cannot be graded, so `./prove check --drill N` passes only through a software variant). §3 to §6 are not blocking. Recorded 2026-12-09 by the drills builder (CURRICULUM §4.13).

**2026-12-09, drills master fixer: §1, §2, §3, §4 and §7 applied in the repository** (`tools/Common/Id.lean` `rep-NN` and `ItemId.isRep`; `tools/Common/Paths.lean` `setDir?`: the reps folder of either package, and a drill part in the package whose drill folder holds its `check.toml`; `tools/Prove/Check.lean` `itemIdOfRel?`, the rep's README `lesson:` as its policy point, the `drills` step judged on `mastery-math` for a part under `math/` and on `mastery-software` otherwise (all paths when the course has neither), and `setFolders` listing `drills/reps` of both packages so `check --all`, `dev gen --check`, `dev vacuity --all` and "did you mean" reach the reps; `tools/Prove/Sets.lean` grades the drill folder of both packages and words a drill's pass "one variant passing is the drill's rule; nothing in a drill is self-checked"; `tools/Prove/Cmd/Hint.lean` reads `drills/reps/HINTS.md` and says "part of a mastery drill"; `tools/Prove/Verdict.lean` prints `hints: ./prove hint rep-NN` under a failed rep; `#guard`s in `Id.lean` and `Check.lean`; selftest rows 321 to 323; `scripts/ci/gate-attacks.mjs` lists the drills and the reps; `.github/workflows/proofs.yml` runs the math reps and variants). Verdicts on the repository's engine are in `AUDIT-LOG/drills.md`, master fixer entry. §5 and §6 stay open, not blocking.

Everything below was verified with a scratch copy of the engine only (`.prove-out/scratch/drills/course`, an rsync of the repository with `tools/` patched as in "The patch" and rebuilt with `lake build prove prove-worker`); `tools/` in the repository is untouched. The verdicts quoted in `AUDIT-LOG/drills.md` come from that copy.

## §1 Rep IDs (blocking for the reps)

**Evidence.** CURRICULUM §4.13 asks for `drills/reps/` with "each one `./prove check`". `Common.ItemId` has no kind for a rep, and `Prove.itemIdOfRel?` maps no path under `drills/reps/`, so on the current engine:

```text
$ ./prove check rep-04
usage: rep-04 is not an item ID, a file or a folder (`./prove next` names the next item on your path)
$ ./prove check drills/reps/04-calc-chains
advice: drills/reps/04-calc-chains looks like a copy of an item folder; it was not checked
nothing to check
```

**What the drills do now.** Eighteen reps ship in the item shape of an exercise, so nothing in them changes when the engine lands: `drills/reps/NN-slug/` (core; `math/drills/reps/NN-slug/` for reps 13 to 15, which need Mathlib) with `README.md` (front matter `id: rep-NN`, `tier: rep`, `minutes: 10`, `lesson:`), the starter, `check.toml`, and the protected mirror under `solutions/` (`math/solutions/`). Hints are in `drills/reps/HINTS.md` and `math/drills/reps/HINTS.md` (`### rep-NN hint K`). Each README's last line is "Done when: `./prove check rep-NN` prints …".

**Request.**

- IDs `rep-NN` (two digits), resolved to the folder `drills/reps/NN-*` of whichever package holds it; `itemIdOfRel?` maps `[math/]drills/reps/<NN-slug>` to `rep-NN`.
- A rep is graded with its README's `lesson:` as the policy point (as an AI item is), not at the `drills` step: a rep drills one lesson's skill, and rep 12 is meant for Essentials learners (owner ruling 0006 #13), whose paths have no `drills` step. The rules may stay the gate rules (`banned = "gate"`), which every rep meets.
- `./prove hint rep-NN` reads the `HINTS.md` of the rep's `reps` folder; progress records `rep-NN`.
- `check --all`, `dev gen --check` (starter equals the challenge rebuilt from the solution) and `dev vacuity --all` include `drills/reps/` in both packages, and `scripts/ci/gate-attacks.mjs` and `.github/workflows/proofs.yml` cover them (integrator, §7).

## §2 A drill whose variants sit in two packages (blocking for the math variants)

**Evidence.** CURRICULUM §4.13 gives D1 and D2 a `software/` and a `math/` variant each; the math variants import Mathlib, so they cannot live in the core package (AUTHORING §6, §12 rule 5). They sit at `math/drills/mastery/D<n>/math/` with mirrors under `math/solutions/drills/mastery/D<n>/math/`, the same relative path under `math/`, as math-lens items of core chapters do (`open-45-05-math-item-lookup.md`). `Common.setDir?` returns the first package whose `drills/mastery/D<n>` exists, so with `drills/mastery/D1/` present in core, `D1-math` resolves to `drills/mastery/D1/math`, which does not exist:

```text
$ ./prove check D1-math
usage: no item `D1-math`; chapter D1 has D1-software, D1-software-twin (`./prove next` names the next item on your path)
$ ./prove check --drill 1
…
D1: not passed yet: one of software must pass (software in its starter state)
```

`./prove check --drill 1` grades the software folder only: its rule, one variant of the parts, never sees `math`. `check --all` lists both set folders (`setFolders`) and fails on the math parts for the same reason.

**What the drills do now.** The math variants and twins ship complete (starters, `check.toml`, READMEs, mirrors with `Hidden.lean`, hand mutants, `vacuity/extra/` readings). The drill READMEs give `./prove check D1-math` and `./prove check --drill 1` as the commands.

**Request.** `setDir?` (and so `resolveItem`) picks, for a part of `D<n>`, the package whose `D<n>` folder holds that part; `cmdCheckSet` for `--drill N` grades the `D<n>` folders of both packages and takes `mirrorParts` from both; the rule stays "one variant passes". The patch below does this in 20 lines.

## §3 Each drill variant judged on its own Mastery path

**Evidence.** A part's policy is decided at its set's step, `drills`, "available there on every path that includes the step": `mastery-software` and `mastery-math` both end with `drills`, and `mastery-math` includes its math-express variant. On the scratch copy with §2 patched and the filter below removed:

```text
$ ./prove check D2-math --reference
goal not met: expected pass, got 42 failed checks
  policy: `ℝ` is introduced in 30-01, 31-01, a lesson that not every path through drills takes, so it cannot be used here …
  policy: `ring` is introduced in 31-03, a lesson that not every path through drills takes, so it cannot be used here …
$ ./prove check D1-math --reference
goal not met: expected pass, got 4 failed checks
  policy: `ℕ` is introduced in 30-01, a lesson that not every path through drills takes, so it cannot be used here …
  policy: `A ∪ B` (`∪`, read "union") is introduced in 32-02, a lesson that not every path through drills takes, so it cannot be used here …
```

The software variants meet the same rule from the other side: on the repository's engine the first reference of D2-software was refused for `split`, `subst` and `simpa` (09-01, 21-02, 10-05), which the math-express variant of `mastery-math` skips. The same question is open for math items of core Mastery chapters (`open-42-engine-requests.md` §9 c).

**What the drills do now.** The software references avoid those tactics (`by_cases`, `rw`, `cases`), so `./prove check D1-software --reference`, `D1-software-twin`, `D2-software` and `D2-software-twin` pass on the repository's engine today. The math variants pass only with the filter. The READMEs say a variant is judged on its own Mastery path, which is what the request asks for; until it lands, a software learner who writes `split` is refused although `split` is on every software path.

**Request.** At the `drills` step, judge a part under `math/` on the `mastery-math` path variants and a part in the core package on `mastery-software`. The patch does it in `policyInput` (two lines). A rule by folder name (`software/`, `math/`) would also do.

## §4 Hint message for a drill part

`./prove hint D1-software 1` prints "D1-software is part of a checkpoint, which has no hints on purpose (its README says why) …". A mastery drill has no hints on purpose too, but it is not a checkpoint. **Request:** say "part of a mastery drill" for a `D<n>` part.

## §5 A systematic mutant that does not parse breaks every hidden check

**Evidence.** The first draft of D2-software's `latest` had an arm whose right side starts on the next line:

```lean
  | s :: rest =>
    match latest w rest with
```

Mutation operator 4 ("one match arm's right-hand side replaced by another's") read that arm's right side as empty and wrote a mutant with `| [] => ` followed by the next arm, which does not parse. `--reference` then failed with two lines "a hidden check failed: unexpected token 'match'; expected command" and no declaration name, although the reference is right.

**What the drill does now.** The `match` starts on the arm's line (`| s :: rest => match latest w rest with`), and the reference passes.

**Request.** Skip an arm whose right side is empty on its line, or drop a candidate that does not parse before the probes are assembled, so one bad candidate cannot fail the item.

## §6 Hidden checks do not run when the goal is an error

**Evidence.** Rep 12 (`goal = "error omega-failed free g"`) pins the learner's `free` with a hidden `rfl` theorem, as `42-05-ex1` pins `charge`. A reproduction that defines `free g := g.spaces` also fails with omega's message naming `free g`, and passes: "goal met: error omega-failed free g". The same holds for `42-05-ex1` with `charge` adding `n + 1` (both checked on the scratch copy).

**What the drills do now.** Rep 12 keeps its `Hidden.lean`; the README says that whether the file is minimal is the learner's to judge, and the AUDIT-LOG records the survivor.

**Request.** Run the hidden fragment for an item whose goal is an `error` outcome too (the fragment's own declarations elaborate after the failing `example`), and report a failed hidden check as for a `pass` goal.

## The patch (scratch copy only)

```diff
--- tools/Common/Id.lean
-  if let some rest := Text.dropPrefix? s "capstone-" then
+  if let some rest := Text.dropPrefix? s "rep-" then
+    if rest.length == 2 && rest.toList.all Char.isDigit then some (.item { chapter := 0, kind := .part "rep" rest }) else none
+  else if let some rest := Text.dropPrefix? s "capstone-" then
--- tools/Common/Paths.lean (setDir?)
+    else if scope == "rep" then
+      let d := base / "drills" / "reps"
+      if let some n := (← listDir d).find? (·.startsWith (path ++ "-")) then
+        return some (pkg, d, [n])
     else if ← (base / "drills" / "mastery" / scope).isDir then
-      return some (pkg, base / "drills" / "mastery" / scope, ws)
+      -- a drill's variants may sit in both packages (software/ in core, math/ under math/)
+      let d := base / "drills" / "mastery" / scope
+      if ws.isEmpty || (← (d / "-".intercalate ws / "check.toml").pathExists) ||
+          (← (d / "-".intercalate (ws.dropLast) / "twin" / "check.toml").pathExists) then
+        return some (pkg, d, ws)
+  -- fall back to the first package that has the drill folder
+  if scope.startsWith "D" then
+    for pkg in [Package.core, .math] do
+      let d := l.pkgRoot pkg / "drills" / "mastery" / scope
+      if ← d.isDir then return some (pkg, d, if path.isEmpty then [] else path.splitOn "-")
   return none
--- tools/Prove/Check.lean
   | "drills" :: "mastery" :: d :: sub => return s!"{d}-{← partPath? sub}"
+  | ["drills", "reps", d] => return s!"rep-{(d.splitOn "-").headD ""}"
 (policyInput)
+  -- a drill's math variant is judged on the Mastery math path, its software variant on the software one
+  let paths := if lesson == "drills" then paths.filter (·.name == (if pkg == .math then "mastery-math" else "mastery-software")) else paths
 (checkItem)
-  let lesson := if f.id.isPart then some (setStep k (setRelOf f.relDir)) else
+  let lesson := if f.id.isPart && !(f.id.kind matches .part "rep" _) then some (setStep k (setRelOf f.relDir)) else
--- tools/Prove/Sets.lean (cmdCheckSet)
-  let (code, rs) ← runJobs c (← setJobs c dir (some (args.contains "--twin"))) opts
+  -- a drill's variants may sit in both packages: grade the folder of each
+  let dirs ← if drill then
+      [Package.core, .math].filterMapM fun p => do
+        let d := c.layout.pkgRoot p / "drills" / "mastery" / (dir.fileName.getD "")
+        return if ← d.isDir then some d else none
+    else pure [dir]
+  let jobs ← dirs.foldlM (fun acc d => return acc ++ (← setJobs c d (some (args.contains "--twin")))) #[]
+  let (code, rs) ← runJobs c jobs opts
-  let lost := (← mirrorParts c dir).filter fun n => !parts.any (·.1 == n)
+  let mirror ← dirs.foldlM (fun acc d => return acc ++ (← mirrorParts c d)) #[]
+  let lost := mirror.filter fun n => !parts.any (·.1 == n)
```

Not in the patch, and needed for §1: `check --all`, `dev gen --check`, `dev vacuity --all` and `allItems` over `drills/reps/` in both packages; a `#guard` for `itemIdOfRel? "drills/reps/04-calc-chains" == some "rep-04"`; selftest rows for a rep and for a drill split across packages.

## §7 Integrator and CI

- `scripts/ci/gate-attacks.mjs` lists no drill: add `[math/]solutions/drills/mastery/D<n>/<variant>[/twin]/{mutants,cheats,accepts}/` graded as `D<n>-<variant>[-twin]` (in the two software variants, which are mutation items, `mutants/` are the hand mutants, so only `cheats/` and `accepts/` are attacks).
- `.github/workflows/proofs.yml` and `scripts/ci/check-all.sh` reach the drills through `check --all` once §1 and §2 land.
- Rep 18 (`macro`) waits for the 43-03 construct row of `open-43-construct-rows.md`, as chapter 43's items do. With the row added on the scratch copy, `./prove check rep-18 --reference` prints "goal met: pass … hidden checks pass; tactics within the 43-03 policy".

## Engine owner resolution (Mastery fixes, 2026-12-09)

- **§5 Unparsable mutants: done.** The arm-swap and constant-result operators leave out a match arm whose right side starts on the next line, so no candidate writes `| [] => ` followed by the next arm (`Prove.Mutation`).
- **§6 Hidden checks for an error goal: done.** An `error` outcome is met only when no hidden check fails, and an item whose goal is an error reports its hidden checks instead of deferring them behind its expected error (selftest row 319 on the planted item `05-02-ex4`). Rep 12's survivor (`free g := g.spaces`) is now refused, as `42-05-ex1`'s cheat C1 is; `./prove check rep-12 --reference` and `42-05-ex1 --reference` still meet their goals.
