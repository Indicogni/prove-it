<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-07 Site requests from the chapter 07 round-2 fixer

Status: resolved 2026-12-01 by the site owner (§1, §2). Before: open question (site owner). Recorded 2026-12-01. Not blocking.

## 1. A failed step as a dead branch of a Goal Tree

**Evidence.** Review round 2 asked for a dashed branch in lesson 07-04: `rw [Nat.zero_add]` on `(fun x : Nat => 0 + x) = (fun x => x)`, grafted on the tree of `examples/FunctionsEqual.lean`, from `demos/BinderFence.lean`. That rewrite fails (pinned there with `#guard_msgs`). In `generated/states/07-equality/demos/BinderFence.json` the step has `new: []` and its `after` holds the same goal (same `mvar`), so `goalTree` in `site/lib/figgen.mjs` finds no new goal to draw and reports "dead branch …: the step leaves no new goal to draw", which fails the build. Also, `decl0` takes the first declaration of a states file, and every `example` of a file shares the name `<Namespace>._example`, so the steps of all examples merge into one declaration.

**What the chapter does now.** 07-04 has no dead branch; its reveal a shows the pinned refusal. 07-05 got its dead branch (`:::tree 07-equality/demos/CalcChainTree dead=07-equality/demos/CalcEveryLink@k1`), because a `calc` one link short leaves a new goal (`case calc.step`); the tree needed a host file of its own, `demos/CalcChainTree.lean`, because the first declaration of `CalcEveryLink` is its merged failing examples.

**Request.** Draw a step that fails (an error at that step, or a `#guard_msgs`-captured one, which the states file records with no new goal) as a dead-end leaf under its host goal, labelled with the tactic and "fails here". Optionally, let `dead=` and the tree key name a declaration (`key#decl@anchor`).

**Site owner, 2026-12-01: resolved.** A dead branch whose step fails (an error, or a pinned one that leaves the same goal and no new one) is drawn as a leaf "✗ fails here: <tactic>" under its goal. `:::tree <key>#<decl>` and `dead=<key>#<decl>@<anchor>` pick one declaration; without `#decl` a dead anchor is looked up in every declaration of the file.

## 2. Code spans in lesson titles

**Evidence.** The H1 and `<title>` of a lesson rendered the backticks of its `title:` front matter literally (07-01 "Why `n + 0` reduces …", 07-02 "`rw` is find-and-replace …", 07-03 "`rw … at`, and the dagger …").

**What the chapter does now.** The three titles have no backticks, in the front matter and in `chapter.json`.

**Request.** Render a code span in a `title:` as `<code>` in the H1 and drop the backticks in `<title>`, the navigation and the path pages; the chapter then restores them.

**Site owner, 2026-12-01: resolved.** As `open-09-title-backticks.md`; the chapter can restore its backticked titles.
