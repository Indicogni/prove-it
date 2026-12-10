---
id: 42-mx
tier: mixed
minutes: 10
lesson: 42-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Vectors across two versions

Your file starts with `import VecLib`, a small library of the length-indexed vectors of lesson 40-01: `Vec α n` holds exactly `n` values, `xs.toList` is the list of its values, front first, and `xs.map f` applies `f` to every value. The grader checks your file against version 1 and version 2 of the library, and it passes only if it passes against both.

| Declaration | Version 1 | Version 2 |
|---|---|---|
| `Vec`, `Vec.toList`, `Vec.map` | as above | same |
| `xs.toList.length = n` | `Vec.toList_length` | `Vec.length_toList`; the old name is gone, with no deprecated alias |
| `(xs.map f).toList = xs.toList.map f` | `Vec.toList_map`, tagged `@[simp]` | same name, no longer tagged |

1. `map_toList_length`: mapping keeps the length of the list. No name for the length lemma exists in both versions. Before you reach for one, read the type of `xs.map f`: what does it already say about its length? You may state and prove your own lemma in the `helpers` region, from what both versions share.
2. `toList_map_map`: two maps, read as a list. Use what version 2 kept.

A shortcut is to declare the missing lemma yourself as an `axiom`, so that one name exists in both versions. An axiom is a statement Lean accepts without proof, and the grader allows only the three standard axioms of lesson 41-03: try it, and read which check refuses it.

Your editor cannot load `VecLib`: the module exists only inside the grader's workspace. Write the proofs here, run `./prove check 42-mx`, and read which version failed.

File: `chapters/42-proof-engineering/exercises/mx-vectors-across-versions/VecClient.lean`

**Working without the Infoview.** Your editor cannot load the library: it exists only in the grader's workspace, so the Infoview shows no goals here. Read the library's statements in the table above. Put `trace_state` on its own line in a proof and run the check: it prints the goal at that line as an "information" message. Read Lean's message before the line that names a version: a mistake such as a typo fails against every version, and the check still names the first. The grader prints only the failing version's messages, never a passing version's warnings.

Done when: `./prove check 42-mx` prints "goal met: pass".
