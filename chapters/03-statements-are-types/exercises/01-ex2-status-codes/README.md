---
id: 03-01-ex2
tier: core
minutes: 8
lesson: 03-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Status codes

An HTTP client sorts each response by its status code. The file supplies the check from lesson 03-01, `isSuccess code`, which computes `true` for the codes from 200 to 299. Three claims about fixed values follow. Each one is proved in one step, with `rfl` or `decide`.

1. Read each statement aloud before you write anything, and say which kind it is: an equation whose two sides compute to the same value, or another kind of claim. `<` is read "is less than".
2. `created_ok`: 201 Created is a success code. Fill GAP g1.
3. `not_found_below_500`: 404 is less than 500, where the server-error codes start. Fill GAP g2.
4. `not_found_not_below_400`: the claim "404 is below 400, where the client-error codes begin" is false. You cannot prove a false claim, so the statement is its **Bool form**: `decide` runs the claim's decision procedure, and the statement says the answer is `false`. Fill GAP g3. Together with g2, it places 404 among the client errors, 400 to 499.

`404 < 400` is a statement, so its Bool form needs `decide`. A claim about the `Bool` check needs no Bool form: `isSuccess 404 = false` already says that the check fails.

The grader accepts any proof that works; it does not check whether you tried `rfl` first. Trying it on g2 is for you: the message is the lesson.

This is the code variant. The math variant, 03-01-ex2m, practises the same skill on parity and division; do either.

Repo path: `chapters/03-statements-are-types/exercises/01-ex2-status-codes/StatusCodes.lean`

Done when: `./prove check 03-01-ex2` prints "goal met: pass".
