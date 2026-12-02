---
id: 20-02-ex1
tier: warm-up
minutes: 5
lesson: 20-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Allowed means listed

An admin endpoint lets a request through when the caller's user id is on an allow-list. The check, `isAllowed`, computes a `Bool` with `contains`, which compares ids with `==`. A security review wants the check stated as membership, `u ∈ allow`, in both directions. `UserId` derives `DecidableEq`, so its `==` comes with `LawfulBEq`, and the library's lemmas apply.

1. `allowed_mem`: from `h : isAllowed allow u = true`, prove `u ∈ allow`. `isAllowed allow u` is `allow.contains u`, which is `List.elem u allow`, and Lean unfolds that by itself when it checks `exact`. One lemma from lesson 20-02 takes `h` as it is.
2. `mem_allowed`: the other direction. `unfold isAllowed` first, so the goal says `contains`; then use the lemma of lesson 20-02 that states both directions as an `↔`, and take its right-to-left half with `.mpr`.

Two witnesses, supplied, apply each theorem to a real list of two ids.

The file is `chapters/20-programs-that-do-things/exercises/02-ex1-allowed-means-listed/AllowList.lean`.

Done when: `./prove check 20-02-ex1` prints "goal met: pass".
