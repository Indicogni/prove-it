---
id: 42-04
title: Upgrades
minutes: 40
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [attr-deprecated, lake update]
requires: []
lens: both
lab: proof-theater
lab_model: 42-proof-engineering/demos/RenameOnV2#remaining_reset_charges
figures: [I121]
recall: [42-01-a, 12-05-a, 42-02-a]
skills: [evidence, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: why a `simp` in the middle of a proof is fragile ({{lesson 42-01}}), the rungs of the trust ladder, one of which is "read every warning" ({{lesson 12-05}}), and when a true `@[simp]` lemma never fires ({{lesson 42-02}}). {{lesson 42-01}} wrote proofs that survive changes inside a library. This lesson is about the day you decide to move to a new version of that library, or of Lean itself.

## COMMIT

Code you copy, from an old tutorial, a forum answer or an AI assistant, was written against some version of Lean and its libraries. That version is not always the one your project uses. The first prediction is about such code on this course's pinned Lean, {{version lean}}; the second, about a library your own code depends on.

In `Nat.lt_succ.mpr h`, `.mpr` takes the right-to-left direction of an `↔` (read "if and only if", {{lesson 05-04}}): here, from `m ≤ n` to `m < n + 1`.

```commit
id: a
kind: choice
prompt: An AI answer proves `m < n + 1` from `h : m ≤ n` with `Nat.lt_succ.mpr h`. On the course's pinned Lean, what happens?
choice: w | It fails: unknown identifier. | misc=deprecated-is-broken
choice: y | It builds, with no message. | misc=M83
choice: x | It builds, with a deprecation warning. | correct
choice: z | It fails: type mismatch. | misc=rename-restates
feedback: w | A renamed lemma usually keeps its old name for a while, marked deprecated. The old name still works, and every use prints a warning. It fails only after a later release deletes it.
feedback: y | The name is in the library, but only as an old name kept for compatibility. Lean marks such a name and says so at every use. A name being accepted today does not make it the current name, and the next release may remove it.
feedback: x | Right. The reveal shows the warning, which names the replacement and shows the edit.
feedback: z | A rename keeps the statement: the old name is a second theorem with the same statement, so `.mpr h` still has the type it had.
```

{{lesson 42-01}}'s quota library is used by a teammate's client file, written when the library was at version 1. Version 2 renamed `charge_charge` to `charge_add` and kept the old name as a deprecated alias: every use of `charge_charge` builds and prints a warning that names `charge_add`. The teammate did not act on the warning.

```commit
id: b
kind: choice
prompt: Version 3 deletes the alias `charge_charge`. The teammate's line `rw [charge_charge]` is unchanged. What does Lean report at that line against version 3?
choice: y | The same deprecation warning: an old name that built once keeps building. | misc=M13
choice: z | An error that names `charge_add` as the replacement, as the warning did. | misc=deletion-names-replacement
choice: x | An error, unknown identifier, with no word about `charge_add`. | correct
feedback: y | Version 2 kept the old name for a while; version 3 ended that. Code written against an older library does not carry over by itself.
feedback: z | The replacement was named by the alias, and the alias is gone. Lean now knows nothing about `charge_charge`, so it cannot say what replaced it.
feedback: x | Right. The LAB's last file shows it, and REASON says what that costs.
```

## LAB

Settle commit a with Lean. From the repository root, run

```sh
./prove check chapters/42-proof-engineering/demos/CoreDeprecation.lean
```

`CoreDeprecation.lean` pins its warnings under `#guard_msgs` ({{lesson 11-06}}), so it passes; open it in your editor to see each warning in the comment above its example.

<!-- lint-allow: number reason="version 1", "version 2" and "version 3" name library releases; they are not counts -->
Then the teammate's file. Here it is against version 2:

<!-- lint-allow: number reason="version 1" and "version 2" name library releases; they are not counts -->
:::lab proof-theater model=42-proof-engineering/demos/RenameOnV2#remaining_reset_charges caption="What you're looking at: a client proof written against version 1 of the quota library, stepped against version 2, where the lemma it cites survives only under an old, deprecated name."
Before you step past the first `rw`, predict: does the deprecated name still rewrite the goal, and what does the goal look like afterwards? The warning Lean prints at that line is pinned in the comment above the theorem.
:::

<!-- lint-allow: number reason="version 3" names a library release; it is not a count -->
And the same file against version 3, for commit b:

```sh
./prove check chapters/42-proof-engineering/demos/RenameOnV3.lean
```

:::reveal a
It builds, with a warning. The demo pins what Lean says:

```lean
/--
warning: `Nat.lt_succ` has been deprecated: Use `Nat.lt_succ_iff` instead

Note: `Nat.lt_succ_iff` is protected. References to this constant must include its prefix `Nat` even when inside its namespace.

Hint: Replace the deprecated name:
  Nat.lt_succ_̲i̲f̲f̲
-/
#guard_msgs in
example (m n : Nat) (h : m ≤ n) : m < n + 1 :=
  Nat.lt_succ.mpr h
```

The warning names the replacement, says how to write it (always with the `Nat.` prefix), and the hint shows the edit: the underlined letters are the ones to add. The file also proves the same fact under the new name, with no message. This is a fact about the pinned Lean only. The demo is marked version-scoped: on another Lean the same line may build silently or fail.
:::

:::reveal b
An unknown identifier, on line {{fact 42-proof-engineering/demos/RenameOnV3 first_error_line}} of `demos/RenameOnV3.lean`, and no word about `charge_add`:

{{output 42-proof-engineering/demos/RenameOnV3}}

The second error is the same failure seen from the proof: the `rw` did nothing, so the goal was still open when the proof ended. While the alias existed, the fix was a rename the warning spelled out. Now the error no longer names the replacement, and you must find it in the release notes, by searching ({{lesson 11-03}}), or by reading the lemma's statement in the new version.
:::

:::misconception M83 src=chapters/42-proof-engineering/demos/CoreDeprecation.lean
A name or tactic from the web or an AI answer is not necessarily current. On the pinned Lean, `Nat.lt_succ` still builds, but only as an old name kept, with a warning, for `Nat.lt_succ_iff`; on the pinned Mathlib, `push_neg` builds with a warning that asks for `push Not` (REASON). Check the pin: build the snippet and read every warning.
:::

:::misconception M13 src=chapters/42-proof-engineering/demos/RenameOnV3.lean
Old code does not carry over by itself. An old name lasts only until the release that deletes its alias, and Lean 3 syntax and names fail in Lean 4 (REASON). In both cases the message talks about what exists now ("unknown identifier"), never about the version the code came from. When pasted or old code fails on a name, suspect its version before your mathematics.
:::

## REASON

### What a version pins

If you picked "no message", you took a name's presence in the library as proof that it is current. If you picked "unknown identifier", you took deprecated to mean deleted; if "type mismatch", you took a rename for a restatement. On another pin the first two answers could be right. What your proofs may use depends on versions, and versions should move only when you move them.

Lean and Mathlib keep changing. Each Lean release has release notes ([Lean releases](https://github.com/leanprover/lean4/releases)), and Mathlib publishes tags for the Lean versions it builds with ([Mathlib repository](https://github.com/leanprover-community/mathlib4)). Three files decide which versions your project sees:

| File | What it pins | Who reads it |
|---|---|---|
| `lean-toolchain` | the exact Lean release, on one line | elan, the toolchain manager, which installs Lean releases and picks the one a folder names (on the core paths, {{lesson 09-06}}): every `lean` and `lake` command run in the folder uses that Lean |
| `lake-manifest.json` | the exact revision, a commit, of every dependency, including dependencies of dependencies | Lake, on every build; Lake writes this file, you do not edit it by hand |
| `lakefile.toml`, the `rev` of each `require` | what an update may choose: a tag, a branch or a commit | `lake update` |

This course's own math package is an example: its `lakefile.toml` asks for Mathlib at the tag {{version mathlib}}, and its `lake-manifest.json` records the commit that tag named when the course was built.

`lake update` with no argument upgrades every dependency to the newest revision its `rev` allows and rewrites `lake-manifest.json`; `lake update <package>` does the same for the packages you name (`lake update --help` on the pinned Lake; the [Lake documentation](https://lean-lang.org/doc/reference/4.36.0/) in the reference manual). After Mathlib moves, run `lake exe cache get` again (as in {{lesson 30-01}}, if your path included it), or Lake starts building Mathlib from source.

<!-- lint-allow: number reason="step 1" names a step of the upgrade below; it is not a count -->
:::fold Write something before opening: your `lakefile.toml` requires Mathlib at a branch name, not a tag, and a teammate runs `lake update`. Which file changes, and what changes for your proofs?
`lake-manifest.json` now records whatever commit the branch pointed to that day, so the next build compiles your proofs against a different Mathlib, which may differ in every name and every `@[simp]` tag. Nobody chose that upgrade, and nothing in your own files says it happened. A tag, or a commit, in `rev` makes `lake update` a decision: the revision moves only when you edit `rev`, in an upgrade of its own (step 1 below), and the manifest records the result.
:::

### An upgrade, step by step

<!-- lint-allow: number reason="step 5" and the numbered list name steps of the upgrade; they are not counts -->
Moving the pins is two edits and one command. The work is everything the new versions change underneath your proofs. Two more Git words first. A **diff** is the list of lines a change adds and removes. A **merge** brings the commits of one branch into another, and a **pull request** asks a project's maintainers to review a branch's diff and merge it.

1. **Branch.** Make a branch for the upgrade (`git switch -c upgrade`), so the main line keeps building while you work.
2. **Bump the toolchain.** Edit `lean-toolchain` to the new Lean release; elan runs that Lean in this folder from now on.
3. **Update the dependencies.** Edit each `rev` if it names a tag, then run `lake update`; it rewrites `lake-manifest.json`. After Mathlib moves, run `lake exe cache get`.
4. **Build.** Run `lake build` and fix the errors first: a deleted name, a changed statement, a tactic that now behaves differently.
5. **Read every warning,** not only the errors: a deprecation warning today is an error in a later release, and it names the replacement.
6. **Migrate.** Act on each warning, one line at a time: rename, or re-prove. Never weaken a statement to finish (below).
7. **Rebuild** until no error and no warning is left; go back to the warnings while any remain.
8. **Merge.** Open a pull request whose diff the reviewers read, statements first, then merge it: the pins move for everyone.

:::figure I121 caption="What you're looking at: the eight steps as a column on a branch, a release-candidate job above them as a project would schedule it, and one name's life across three versions: kept with a warning, then deleted." misread="upgrades are one command"

<!-- lint-allow: number reason="step 5" names a step of the upgrade; it is not a count -->
A **release candidate** is a version published for testing before its release. A release-candidate job builds the project against each new candidate, on a schedule, and reports what would break without blocking anyone's work. The course plans such a job for itself, weekly and on each Lean release candidate, starting with the demos marked version-scoped such as `CoreDeprecation.lean`. It is planned, not running yet: the course's continuous integration (CI, the builds a server runs on every change) does not have it. Where such a job runs, a red result tells you what step 5 will show before the release exists.

### Deprecations are the migration guide

A **deprecated** name is one that still works but that its authors plan to remove; Lean warns at every use. The attribute `@[deprecated new (since := "date")]`, read "deprecated in favour of new, since date", marks a declaration that way. When a lemma is renamed, the old name usually stays as an **alias**: a second theorem with the same statement, proved by the new one, and marked deprecated. Two deprecations on this course's pins, one per lens:

:::two-handed math name="the retired tactic"
`push_neg` moves a `¬` (read "not") inward through quantifiers and connectives: from `¬ ∀ n, p n` it makes `∃ n, ¬ p n`, "some `n` fails `p`". Many Mathlib tutorials use it. On the pinned Mathlib it still works, and Lean says this (`math/chapters/42-proof-engineering/demos/PushNegRetired.lean`):

```lean src=math/chapters/42-proof-engineering/demos/PushNegRetired.lean lines=12-24
```

The warning names the replacement, `push Not`, the general `push` tactic aimed at `Not` (taught in {{lesson 30-01}}, if your path took it), and offers a macro that keeps the old spelling in your own project. The same file proves the same goal with `push Not` and no message. The demo is marked version-scoped: the deprecation is a fact about this Mathlib.
:::

:::two-handed code name="the renamed bound"
The quota library's version 2 renames `remaining_le` to `remaining_le_limit`, a name that says what the bound is. The old name stays as a second theorem with the same statement, proved by the new one, and marked deprecated (`demos/DeprecatedRename.lean`):

```lean
/-- The old name, kept for one release so that clients have time to move. -/
@[deprecated remaining_le_limit (since := "2026-12-01")]
theorem remaining_le (q : Quota) : remaining q ≤ q.limit := remaining_le_limit q
```

A client written against version 1 still builds. Each use of the old name prints a warning that names the new one:

```lean
/--
warning: `DeprecatedRename.remaining_le` has been deprecated: Use `DeprecatedRename.remaining_le_limit` instead

Hint: Replace the deprecated name:
  remaining_le_̲l̲i̲m̲i̲t̲
-/
#guard_msgs in
/-- A client written against version 1. -/
theorem client_bound (q : Quota) : remaining q ≤ q.limit + 1 := by
  have h := remaining_le q
  omega
```
:::

In both, the author wrote the migration down once, and every client reads it at the line that needs changing. Lean's own library does the same: on the pin, `Nat.lt_succ` points to `Nat.lt_succ_iff` (commit a) and `List.take_succ` to `List.take_add_one` (`demos/CoreDeprecation.lean`, version-scoped).

A deprecation is the middle stage of a name's life, the bottom strip of I121. A release renames the lemma and keeps the old name as a deprecated alias; clients build, with warnings. A later release deletes the alias, and every remaining use becomes an unknown identifier, as commit b showed. While the alias exists, a migration costs one rename per warning; after the deletion, the error no longer names the replacement.

:::lean src=chapters/42-proof-engineering/demos/DeprecatedRename.lean
`@[deprecated new (since := "…")]` keeps an old name working and makes Lean warn, naming `new`, at every use.
:::

:::misconception M69 src=chapters/42-proof-engineering/demos/RenameOnV3.lean
<!-- lint-allow: number reason="version 1", "version 2" and "version 3" name library releases, and "step 5" names a step of I121; they are not counts -->
The teammate's proof passed against version 1 and against version 2. Against version 3 it does not build, with its statement and every line unchanged. A passing proof depends on names that its authors do not control; the warnings against version 2 were the notice.
:::

If you write the library: keep the old name as an alias for at least one release; date it with `since`, so that a later maintainer knows when deleting it is fair; and choose the new name by the library's naming convention ([Mathlib's contributor guide](https://leanprover-community.github.io/contribute/index.html) documents its conventions).

### Old snippets

A deprecation bridges two releases of one language. Nothing bridges Lean 3, the previous major version of Lean, to Lean 4: Lean 3's library spells many names differently, and its proofs sit between `begin` and `end` instead of after `by`. A `begin … end` block fails on its first word (`demos/Lean3Proof.lean`):

{{output 42-proof-engineering/demos/Lean3Proof}}

After `:=`, Lean 4 expects a term, reads `begin` as the name of something, and finds nothing by that name. The second error follows from the first: Lean 4 reads the Lean 3 proof's closing `end` as the command that closes a namespace, here `Lean3Proof`, and asks for its name. Do not follow that hint, which would close the namespace too early; delete the whole `begin … end` block and write a Lean 4 proof after `by`. Names fail the same way:

:::read-the-error 42-proof-engineering/demos/Lean3Name
- Lean underlines the name `nat.le_succ`, on line {{fact 42-proof-engineering/demos/Lean3Name first_error_line}}, not the theorem around it.
- "Unknown identifier" means that no declaration in scope has exactly that name. Names are case-sensitive: `nat` and `Nat` are different words.
- The cause is the snippet's version. Lean 3's library spelled namespaces in lower case; Lean 4's library spells the namespace like the type, `Nat`.
- The fix is the Lean 4 name: `Nat.le_succ` states `n ≤ n.succ`, and `n.succ` is `n + 1`, so the same one-line proof builds (`demos/Lean4Name.lean`). When you do not know the new name, ask Lean with `exact?`, or search as in {{lesson 11-03}}.
:::

### Never weaken a statement to finish an upgrade

An upgrade that breaks fifty proofs invites a shortcut: add a hypothesis here, drop a conclusion there, until the build is green. The theorems now say less, and the build does not say so. In this course the statement lock of `./prove` ({{lesson 12-05}}) catches it: a weakened statement fails even when every proof builds. In your own project nothing locks the statements, so the review of an upgrade reads the diff of every theorem statement first. The chapter's AI item, `42-ai1`, is a version-bump pull request that takes the shortcut.

:::paper
<!-- lint-allow: number reason="version 1", "version 2" and "version 3" name library releases, and "step 5" names a step of I121; they are not counts -->
The migration note for the teammate's client file, from version 1 to version 2 of the quota library. `charge_charge` is now `charge_add`: renamed to say what it states, a charge followed by addition of the amounts; same statement. `remaining_le` is now `remaining_le_limit`: renamed to name both sides of the bound; same statement. No statement and no definition changed, so no proof needed new reasoning: each changed line is a rename at the place that cites the lemma, and each came from a warning. To check the migration: build the client against version 2 and see no warning left, then against version 3, which no longer has the old names.
:::

:::not-proved
A migrated file that builds with no warnings proves its statements against the new versions, and nothing more. A build that passes may still rest on a definition whose meaning changed: had version 3 redefined `remaining` to hold one unit in reserve, a proof that only cites lemmas about it could still build while its statement now says something new. Re-read the statements and definitions you depend on, in the release notes and in the diff. The pins name the Lean and the revisions that checked the proofs; another Lean is another check. Axioms of the renamed bound's file: {{fact 42-proof-engineering/demos/DeprecatedRename axioms}}.
:::

:::from-code
The pins are the toolchain file and the lockfile you know from other ecosystems: `lean-toolchain` plays the role of a pinned compiler version, `lake-manifest.json` is the lockfile, and `lake update` is the command that moves a lockfile on purpose. A deprecated alias is the classic way to rename a public function: keep the old symbol for a release with a warning, then remove it in a release whose notes say so. The difference in Lean is reach: a lemma name, a `@[simp]` tag and a tactic's behaviour are all part of the interface your proofs compile against.
:::

:::from-math
On paper, a renamed lemma costs nothing: readers cite "the lemma above" by its content. A formal proof cites names, so a library that renames for clarity must keep the old names alive long enough for everyone downstream to move, which is why Mathlib marks its renames with dated deprecations. The warning is a citation repaired at the place it occurs. The optional math-lens extra, `42-04-ex4m`, moves a small Mathlib-based file across such a rename (it cannot be checked by `./prove` yet; PRACTICE says why).
:::

## IN YOUR EDITOR

Open `chapters/42-proof-engineering/demos/RenameOnV3.lean` and put the cursor on the first line of `remaining_reset_charges`, line {{fact 42-proof-engineering/demos/RenameOnV3#m1 line}}. The Infoview shows the goal that line received; the line itself fails, so the goal is never changed:

:::state 42-proof-engineering/demos/RenameOnV3@m1 before

<!-- lint-allow: number reason="version 1", "version 2" and "version 3" name library releases, and "step 5" names a step of I121; they are not counts -->
Replace `charge_charge` with the name the version 2 warning gave in the LAB file. That error goes; the second theorem still uses the other old name. Fix it from its warning too, and the file has no errors left. Undo your edits.

**Your own warnings (ungraded).** The grader never prints a passing version's warnings, so you do not see the deprecation warnings your own Warm-up proofs cause. To see them, copy `demos/RenameOnV2.lean`, which holds version 2 of the library, to `my-proofs/WarmUpOnV2.lean` (run `./prove my-proofs init` first if that folder does not exist). In the copy, delete everything from the first comment block that starts with `warning:` down to the line `end Quota`, keeping that line, and paste in its place the two Warm-up theorems, written with the old names `charge_charge` and `remaining_le`. The editor shows a deprecation warning at each old name, with the hint that names its replacement, as the LAB file shows for the teammate's proofs. Replace each name as its hint says, and the warnings go.

Then check this lesson's exercises from the repository root:

```sh
./prove check 42-04
```

Each item reports "starter state" until you fill its GAPs. The Warm-up, for example:

:::expected 42-proof-engineering/exercises/04-ex1-follow-the-warnings/FollowTheWarnings

## PRACTICE

<!-- lint-allow: number reason="version 1", "version 2" and "version 3" name library releases, and "step 5" names a step of I121; they are not counts -->
**Warm-up** (`42-04-ex1`, about 5 minutes): two client facts that `./prove` checks against version 2 and version 3 of the quota library. The version 2 warnings in the LAB file give the new names; the old names fail against version 3.

**Core, code** (`42-04-ex2`, about 8 minutes): a client file shared by teams on version 1, 2 and 3 of the quota library. No spelling of the renamed lemmas exists in all three, so you state your own helpers from what every version shares.

**Core, math** (`42-04-ex2m`, about 8 minutes): two divisibility facts about triangular numbers, with closed forms you state yourself, checked against two versions of the library: one renames `tri_succ` and keeps an alias, the next deletes the alias and untags `tri_zero`.

Do either Core variant; both count.

**Read the proof state** (`42-04-st`, off the clock): the teammate's proof against version 2 and version 3. Name the step that stops, the replacement the warning names and the goal after that step, then repair the proof.

**Stretch** (`42-04-ex3`, off the clock, the chapter's Stretch): two client facts against version 2 and version 3 of a quota library whose replacements are not drop-ins: one takes its arguments in another order, the other takes them as implicit arguments. Each warning names the replacement and prints its new type; renaming alone fails, and Lean's message says why.

**Math-lens extra** (`42-04-ex4m`, optional, off the clock): bump a small file built on Mathlib's finite sums across a renamed lemma, and replace a deprecated tactic. It is in the math package: `math/chapters/42-proof-engineering/exercises/04-ex4m-bump-the-mathlib-file/`. `./prove check 42-04-ex4m` grades it. Run the Mathlib setup of {{lesson 30-01}} first if you did not take that lesson (the software paths do not): `cd math && lake exe cache get`.

**AI item** (`42-ai1`, off the clock): an assistant's version-bump pull request. Judge it before you merge it.

:::exercises

## EXPLAIN IT

Open `chapters/42-proof-engineering/NOTES.md` (run `./prove notes 42` first if it does not exist yet) and answer the three prompts under 42-04, about the Core exercise you did (`42-04-ex2` or `42-04-ex2m`). Under "What this proof does not establish", say which later release would break your file, and where the failure would show.

Compare your answers with "42-04 check your explanation" in `chapters/42-proof-engineering/HINTS.md`.

## CARDS

```card
id: 42-04-a
q: What does `@[deprecated new (since := "…")]` on an old name do for a client of the library?
a: The old name still works, with a warning at every use that names the new one, until a later release deletes it; then the old name is an unknown identifier.
```

```card
id: 42-04-b
q: Lean printed "warning: `DeprecatedRename.remaining_le` has been deprecated: Use `DeprecatedRename.remaining_le_limit` instead", with a hint to replace the name. An AI summary says: "The build fails: remaining_le was removed in version 2." Is the summary accurate?
a: No. The file builds; the line is a warning, not an error. The old name works until a later release deletes it, and the warning names the replacement (`demos/DeprecatedRename.lean`).
```
