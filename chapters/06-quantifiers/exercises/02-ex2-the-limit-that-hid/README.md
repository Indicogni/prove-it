---
id: 06-02-ex2
tier: core
minutes: 8
lesson: 06-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The limit that hid

A request is its cost in milliseconds, a `Nat`. A teammate wanted to record: "if the limit is at most 100, then every request within the limit is within 100." They wrote this (it is `demos/LimitHid.lean`):

```lean
theorem under_limit (limit : Nat) (h : limit ≤ 100) : ∀ limit : Nat, limit ≤ 100 := by
```

The `∀` reuses the name `limit`, so it binds a new variable that has nothing to do with the parameter. Read on its own, the part after the colon says that every number is at most 100. No proof of it exists, so the teammate was stuck.

1. `every_number_under_100_false`: show that the inner statement is false. `intro hall` is supplied, so `hall` says every number is at most 100 and the goal is `False`. Use `hall` at one number and show that what it gives you is impossible.
2. `requests_under_limit`: the statement the teammate meant, with the request named `r`. Prove it. Introduce the request and its bound under names a reader can tell apart from `limit` and `h`. The grader does not check those names, since the statement already fixes what each one is; the naming is for the reader.

The file is `chapters/06-quantifiers/exercises/02-ex2-the-limit-that-hid/LimitShadow.lean`. A math variant of the same skill is `06-02-ex2m`; do either.

Done when: `./prove check 06-02-ex2` prints "goal met: pass".
