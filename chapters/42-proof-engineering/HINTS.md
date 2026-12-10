<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 42 · Proof engineering at scale

Four hints for every exercise, the review, the AI item, the Mixed item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the shape of the goal, or the library change you must survive, and the move that handles it.
- **Hint 3** gives the first line, the key lemma, or the state to look at.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 42-01 · Stable and fast proofs

### 42-01-ex1 hint 1
Both theorems are true today with a bare `simp`. The task is to write proofs that stay true to their text when the library tags or untags a lemma: proofs that say which lemmas they use.

### 42-01-ex1 hint 2
`simp?` runs `simp` and prints, as a "Try this" suggestion, the `simp only […]` call that does the same rewriting (lesson 10-01). Write `simp?` in each GAP, run the check or read the Infoview, and replace `simp?` by the line it printed: a `simp only` call reads no `@[simp]` tags, so a change of tags cannot reach it. In `three_charges_bound`, what is left after the rewriting is truncated subtraction and addition, which is `omega`'s territory (lesson 07-05).

### 42-01-ex1 hint 3
`three_charges_bound` starts `simp only [charge_charge, remaining_charge]`.

### 42-01-ex1 hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/01-ex1-pin-the-simp/PinTheSimp.lean`.

### 42-01-ex2 hint 1
Three facts about any quota: after a reset, two charges leave at least the limit minus their sum; no single event changes the limit; no list of events changes the limit. Each proof must pass against both versions of the library, so it may rely only on what both versions share: the definitions, and the lemmas by name.

### 42-01-ex2 hint 2
For `charges_after_reset_bound`, write `simp?`, run the check, and pin the `simp only […]` it prints against version 1; then finish the arithmetic. For `limit_apply`, a proof that lists the cases, with bullets or with named alternatives, lists version 1's cases and fails against version 2; `t <;> s` runs `s` on every goal `t` leaves, however many there are (`CONCEPTS.md`, "One proof text for every case"). For `limit_replay`, induct on the list for every starting quota (`induction es generalizing q with`, lesson 08-04); in the step, `show` the goal with one event applied, then let the induction hypothesis and `limit_apply` rewrite it.

### 42-01-ex2 hint 3
`limit_apply` is one line that starts `cases e <;>`.

### 42-01-ex2 hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/01-ex2-survive-version-two/SurviveVersionTwo.lean`; the two library versions are in `libs/` beside it.

### 42-01-ex2m hint 1
Two closed claims: two triangles fit inside the triangle of the sum, for every pair below 30; and the thousandth triangular number is 500500. Under the item's budget, checking every pair, or unfolding `tri` a thousand times, does not fit. A lemma about every number does.

### 42-01-ex2m hint 2
The triangle of `m + n` is the triangle of `m`, plus the triangle of `n`, plus an `m` by `n` rectangle; prove that equation by induction on `n`, with `tri_succ`, and the first claim follows with `m * n` as one unknown. For the second claim, Gauss's formula, doubled so that no division appears, gives `2 * tri 1000` as a number, and `omega` divides by 2. Both helpers go in the `helpers` region, each stated for every number.

### 42-01-ex2m hint 3
The first helper is `tri_add (m n : Nat) : tri (m + n) = tri m + tri n + m * n`.

### 42-01-ex2m hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/01-ex2m-fit-the-budget/FitTheBudget.lean`.

### 42-01-st hint 1
A step can succeed, or do nothing, and still be the one that went wrong: what it leaves is the next step's input. Compare what each step leaves, in the two files, before you look at the error.

### 42-01-st hint 2
Put the goals after each line side by side, from `examples/ThreeChargesOnV1.lean` and from `demos/RepeatHidesRename.lean`. After which line are they first different? Then read version 2's docstrings: which lemma has a new name? `repeat t` stops at the first failure of `t` without a message (lesson 42-01), and an unknown name is a failure. For the proof, name each lemma in a step that fails on its own line if the lemma is missing: `rw [l₁, l₂, …]` does.

### 42-01-st hint 3
The first line whose result differs is the `repeat` line. The proof starts `rw [charge_add, charge_add, remaining_charge]`.

### 42-01-st hint 4
The protected answers are `solutions/chapters/42-proof-engineering/exercises/01-st-where-did-it-go-wrong/ANSWERS.toml`, and the model explanation is `EXPLAIN.md` in the same folder.

### 42-01 check your explanation
**A good answer, for 42-01-ex2 (survive version 2):**

- *What I proved, and why the statement says what I meant:* "Three facts any client of the quota library relies on: after a reset, two charges leave at least the limit minus their sum, and no event, or list of events, changes the limit. `./prove` checked one proof text against version 1 and version 2. The first proof names its three lemmas instead of using the simp set; the event proof covers every kind of event without listing them."
- *Which hypothesis or definition, if changed, breaks it:* "If a version renamed `remaining_charge`, the `simp only` line would fail and name it. If a new event changed the limit, `limit_apply` would be false and `rfl` would fail on that case."
- *What this proof does not establish:* "Anything about a version 3; and nothing about real quotas over time, refunds that go below zero, or concurrent clients: it is about this model."

**A good answer, for 42-01-ex2m (fit the budget):**

- *What I proved:* "Two closed claims about triangular numbers, each from a lemma that holds for every number: the triangle of a sum is the two triangles plus a rectangle, and Gauss's formula doubled. The file fits a heartbeat budget that checking every case does not fit."
- *What breaks it:* "Changing `tri`'s definition breaks the induction steps of my lemmas, at their `rw` lines. A much smaller budget would stop even the lemmas; the budget's margin is a fact about this Lean only."
- *What it does not establish:* "That the proof stays inside the budget on a later Lean; and nothing about any other figurate numbers."

**A weak answer:** "I used `simp only` and it passed against both versions."

**Why it is weak:** it names a tactic and a verdict. It does not say what the proof depends on, which change would break it, or where that break would show.

## 42-02 · Designing a lemma API

### 42-02-ex1 hint 1
Each theorem says what remains after some charges (and, in one, a reset). The library already has the right lemma for each step, `remaining_charge` and `remaining_reset`, and they are tagged `@[simp]`. A bare `simp` still does not close the goals.

### 42-02-ex1 hint 2
Run `simp?` on the first theorem: it names only `charge_def`. Because `simp` rewrites the inside of a term first, the tagged unfolding lemmas `charge_def` and `reset_def` remove every `charge` and `reset` before a push lemma can match (figure I145 in 42-02). Keep the unfolding lemmas out of the call.

### 42-02-ex1 hint 3
The first theorem is `simp only [remaining_charge]`.

### 42-02-ex1 hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/02-ex1-read-past-the-clash/ReadPastTheClash.lean`. Compare it with `demos/SimpNormalFormFixed.lean`, where the library itself removed the tag.

### 42-02-ex2 hint 1
You need one lemma the library forgot: what remains after `q.charge n`, said in terms of `q.remaining` and `n`. Every client theorem is then a short step from it. The grader runs your file against two library versions, and you cannot see either body of `remaining`.

### 42-02-ex2 hint 2
Prove `remaining_charge` from the interface only: `remaining_eq` turns `remaining` into `limit - used` on both sides, `used_charge` and `limit_charge` say what a charge does to each field, and what is left is arithmetic with truncated subtraction. A proof that writes `remaining` or `charge` inside `unfold` or `simp only […]` reads a body, and one of the two versions will refuse it.

### 42-02-ex2 hint 3
The helper's proof starts `rw [remaining_eq, remaining_eq, used_charge, limit_charge]`.

### 42-02-ex2 hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/02-ex2-seal-and-survive/SealAndSurvive.lean`; the two library versions are in its `libs/` folder.

### 42-02-ex2m hint 1
You need two facts about `tri` the library does not export: its value at 0, and how `tri (n + 1)` relates to `tri n`. Both follow from Gauss's formula at the right arguments. The client facts then follow from these two and the formula.

### 42-02-ex2m hint 2
`two_mul_tri 0` says `2 * tri 0 = 0 * (0 + 1)`; `omega` can solve that for `tri 0`. For `tri_succ`, take the formula at `n` and at `n + 1`: subtracting one from the other gives `2 * (n + 1)`. `omega` cannot use the two facts while they hold products of sums; multiply the products out first, so that both mention the same product `n * n`, which `omega` treats as one unknown number.

### 42-02-ex2m hint 3
`tri_succ` starts `have h1 := two_mul_tri n`, `have h2 := two_mul_tri (n + 1)`.

### 42-02-ex2m hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/02-ex2m-a-sealed-triangle/SealedTriangle.lean`; the two library versions are in its `libs/` folder.

### 42-02-st hint 1
The demo proves one goal in three steps. Look at the goal after each step and ask what changed: which names disappeared, and which appeared.

### 42-02-st hint 2
`./prove goals chapters/42-proof-engineering/demos/SimpNormalFormClash.lean --anchors` prints the state after `c1`, `c2` and `c3`. The `simp?` example in the same file says which lemma the `simp` step used. A tagged lemma that `simp` never used is one whose left side never appeared in the goal.

### 42-02-st hint 3
After `c1`, the goal has `remaining` of a structure: look for the step whose after-state has no `remaining` on either side. The proof names `remaining_charge` in a `simp only` call.

### 42-02-st hint 4
The protected answers and proof are in `solutions/chapters/42-proof-engineering/exercises/02-st-which-lemma-fired/`; `EXPLAIN.md` there walks through each step.

### 42-02 check your explanation
**A good answer, for 42-02-ex2 (seal and survive):**

- *What I proved, and why the statement says what I meant:* "What remains after a charge is what remained, minus the charge, stopping at 0; and three client facts from it. I proved them only from `remaining_eq`, `used_charge` and `limit_charge`, so they hold for any library that proves those three lemmas, which is what the two versions share."
- *Which hypothesis or definition, if changed, breaks it:* "If the library changed the statement of `remaining_eq`, say to a `remaining` that can go negative in `Int`, my helper's proof breaks. A change to the body of `remaining` alone does not, which is why the file passed both versions. In the exhausting charge, dropping `h` makes the statement false."
- *What this proof does not establish:* "That `remaining` models a real quota, or that `remaining_eq` is the right meaning: a library could seal a wrong definition and prove a matching wrong lemma."

**A good answer, for 42-02-ex2m (a sealed triangle):**

- *What I proved:* "`tri 0 = 0` and `tri (n + 1) = tri n + (n + 1)` from Gauss's formula alone, then three client facts from those, including that consecutive triangular numbers add up to a square."
- *What breaks it:* "A library whose `two_mul_tri` said something else. A different way of computing `tri` does not: I never unfolded it, so both versions passed."
- *What it does not establish:* "Anything about a definition of `tri` that fails Gauss's formula; and the facts are about `Nat` only."

**A weak answer:** "I used `simp only` with the lemmas and `omega`, and it passed both versions."

**Why it is weak:** it names tactics, not the claim, and it does not say why the file survives both versions: it never reads the body of the sealed definition, only lemmas whose statements both versions share.

## 42-03 · Projects

### 42-03-ex1 hint 1
Two facts every client of the quota library relies on: a charge that fits takes exactly its size off what remains, and a quota used to its limit has nothing left. The proofs must pass against two versions that compute `remaining` in different ways, so they may use only what both versions export: the names in the README's table.

### 42-03-ex1 hint 2
Each goal mentions `remaining`. The API has two lemmas about it: the push lemma `Quota.remaining_charge`, which moves `remaining` inside a charge, and the characterizing lemma `Quota.remaining_eq`, which says what `remaining` means in terms of the two fields. After either rewrite, what is left is truncated subtraction and `≤`, which is `omega`'s territory (lesson 07-05).

### 42-03-ex1 hint 3
`charge_fits` starts `rw [Quota.remaining_charge]`.

### 42-03-ex1 hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/03-ex1-only-the-public-api/PublicApi.lean`; the two library versions are in `libs/` beside it.

### 42-03-ex2 hint 1
Two facts about the end of a quota's history: after a final charge of `n`, what remains is what the history left minus `n`; after a final reset, nothing is used. The API tells you what `replay` does with the first event of a list, but both statements are about the last one.

### 42-03-ex2 hint 2
State, for every two lists `xs` and `ys` and every quota, what `replay (xs ++ ys) q` is in terms of replaying `xs` and then `ys`. Prove it by induction on `xs`, for every starting quota (`generalizing q`, lesson 08-04): in the step, the rest of the list is replayed from `e.apply q`, not from `q`. In the empty case `simp` closes the goal (the API's `replay_nil` is a simp lemma, and so is appending to an empty list); in the step, `simp [ih]`. Do not name `List.cons_append` yourself: it is taught on the software paths only, and the check refuses it here. Then each locked theorem is that lemma followed by one event, which the API's `@[simp]` lemmas handle.

### 42-03-ex2 hint 3
The helper is `replay_append (xs ys : List Event) (q : Quota) : replay (xs ++ ys) q = replay ys (replay xs q)`.

### 42-03-ex2 hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/03-ex2-extend-from-outside/ExtendQuota.lean`; the two library versions are in `libs/` beside it.

### 42-03-ex2m hint 1
Two facts about triangular numbers: the numbers up to `2n` add up to twice those up to `n`, plus `n` squared; and triangular numbers grow with `n`. The API gives `tri` only through `tri_zero` and `tri_succ`, which both versions prove, so a proof that uses only those two equations cannot notice which formula computes `tri`.

### 42-03-ex2m hint 2
Split the sum `1 + ⋯ + (m + n)` after `m`. The second part is `(m + 1) + ⋯ + (m + n)`: `n` copies of `m`, plus `1 + ⋯ + n`. So the triangle of `m + n` is the triangle of `m`, the triangle of `n`, and an `m` by `n` rectangle. State that law for every `m` and `n`, and prove it by induction on `n`. In the step, `m * (k + 1)` is a product of two unknowns, which `omega` treats as one opaque term: rewrite it into `m * k + m` first.

### 42-03-ex2m hint 3
The law is `tri_add (m n : Nat) : tri (m + n) = tri m + tri n + m * n`.

### 42-03-ex2m hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/03-ex2m-extend-tri-from-outside/ExtendTri.lean`; the two library versions are in `libs/` beside it.

### 42-03-st hint 1
A line can succeed and still be the line where a proof stops depending on the API: what it leaves is the next line's input. Read the goal after each line, not only the tactics.

### 42-03-st hint 2
`Quota.remaining` is in the API, but what it is made of is not. Look at the goal after the first line of `charge_exhausts` in `demos/ClientInternals.lean`: which name appears there that the README's list does not have? The line after it writes that name, and that is the line Lean underlines against version 2.

### 42-03-st hint 3
The answers come from the first tactic line and from the goal after it. The proof starts `rw [Quota.remaining_charge]`.

### 42-03-st hint 4
The protected answers are `solutions/chapters/42-proof-engineering/exercises/03-st-where-the-proof-leaves-the-api/ANSWERS.toml`, the model explanation is `EXPLAIN.md` in the same folder, and the solved file is `StayInside.lean` there.

### 42-03 check your explanation
**A good answer, for 42-03-ex2 (extend from outside):**

- *What I proved, and why the statement says what I meant:* "Two facts about the end of a quota's history: a final charge of `n` takes `n` off what the history left, and a final reset clears what is used. I added the lemma the library lacked, `replay_append`, in my own file, and proved it with the library's exported lemmas only. `./prove` checked the same file against version 1, an ordinary file with a recursive `replay`, and version 2, a module that computes `replay` with a fold and adds a refund event."
- *Which hypothesis or definition, if changed, breaks it:* "If a version stopped exporting `replay_cons` or `remaining_charge`, my proof would fail at the line that names it. If I had unfolded `remaining`, version 2's private helper would have stopped me."
- *What this proof does not establish:* "Anything about events that arrive out of order or twice, or about a version 3 that changes what `replay` means."

**A good answer, for 42-03-ex2m (extend tri from outside):**

- *What I proved:* "That the triangle of `2n` is twice the triangle of `n` plus `n` squared, and that triangular numbers grow, both from a law I added, `tri (m + n) = tri m + tri n + m * n`, proved with `tri_zero` and `tri_succ` only."
- *What breaks it:* "A version whose `tri` no longer satisfies `tri_succ`, which would be a different function. Unfolding `tri` would break against the closed-form version, even though the function is the same."
- *What it does not establish:* "Anything about other figurate numbers, or the closed form itself: my proofs never use it."

**A weak answer:** "My file passed against both library versions."

**Why it is weak:** it reports a verdict. It does not say what the file depends on (the exported names), which change would break it, or why the other version's internals could not reach it.

## 42-04 · Upgrades

### 42-04-ex1 hint 1
Two facts about any quota: three charges in a row are one charge of the total, and after any charge what remains is at most the limit. Each proof must use only names that version 2 and version 3 both have.

### 42-04-ex1 hint 2
Each fact is one library lemma away. Version 1 called those lemmas `charge_charge` and `remaining_le`; version 2 still accepts them, with a warning that names the new lemma, and version 3 does not accept them at all. The warnings are pinned in `chapters/42-proof-engineering/demos/RenameOnV2.lean`, above each client theorem.

### 42-04-ex1 hint 3
`charge_three` starts `rw [charge_add, charge_add`.

### 42-04-ex1 hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/04-ex1-follow-the-warnings/FollowTheWarnings.lean`; the two library versions are in `libs/` beside it.

### 42-04-ex2 hint 1
Three facts about any quota: two charges commute, what remains after two charges is at most the limit, and two charges take their sum off what remains. One proof text must pass against three versions of the library, so it may cite only what all three have.

### 42-04-ex2 hint 2
The merging lemma and the bound have different names in version 1 and version 3, so neither name works everywhere. Restate each as a helper of your own. The merge follows from the definition of `charge`, which `simp only` can unfold, and `Nat.add_assoc`; the bound follows from `remaining_eq` and `omega`. `remaining_charge` has the same name in every version.

### 42-04-ex2 hint 3
The first helper is `merge_charges (a b : Nat) (q : Quota) : (q.charge a).charge b = q.charge (a + b)`, proved from the definition of `charge`.

### 42-04-ex2 hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/04-ex2-span-three-versions/SpanThreeVersions.lean`; the three library versions are in `libs/` beside it.

### 42-04-ex2m hint 1
Two claims: `k` divides the `2k`-th triangular number, and `k + 1` divides the next one. Both follow from closed forms, and the proofs must use only names that version 2 and version 3 of `TriLib` share.

### 42-04-ex2m hint 2
Gauss's formula doubled, `two_mul_tri`, at `2 * k` says `2 * tri (2 * k) = 2 * k * (2 * k + 1)`. Regroup the right side as `2 * (k * (2 * k + 1))` and linear arithmetic halves both sides, treating the product as one unknown. One step further is `tri_add_one`, not `tri_succ`, which version 3 deleted. To show `a ∣ a * c`, cite the core lemma for it (lesson 10-01). Do not end a branch with a bare `simp` that needs `tri_zero`: version 3 no longer tags it.

### 42-04-ex2m hint 3
The first closed form is `tri_two_mul (k : Nat) : tri (2 * k) = k * (2 * k + 1)`.

### 42-04-ex2m hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/04-ex2m-migrate-the-triangle/MigrateTheTriangle.lean`; the two library versions are in `libs/` beside it.

### 42-04-st hint 1
The same proof text, two library versions. In one it builds with a warning, in the other it stops. Find the first line where the two runs differ before you look at anything later.

### 42-04-st hint 2
Against version 3, a line that names a deleted lemma fails, and the goal under it is unchanged. Against version 2 that line works, and the pinned warning above the theorem names the lemma to use instead. Put the cursor after the first line of the proof in the version 2 file to read the goal it leaves.

### 42-04-st hint 3
The first line of `remaining_reset_charges` is the step; the fixed proof is the teammate's, with the name the warning gives.

### 42-04-st hint 4
The protected answers are `solutions/chapters/42-proof-engineering/exercises/04-st-the-name-that-left/ANSWERS.toml`, and the model explanation is `EXPLAIN.md` in the same folder.

### 42-04-ex3 hint 1
Two facts about any quota: a charge that fits takes exactly its size off what remains, and a charge that fits under the limit keeps the quota within it. The version-1 proofs above the regions are right except for the names they cite, and each replacement takes its arguments differently.

### 42-04-ex3 hint 2
Each warning in `demos/ReorderedOnV2.lean` has a note that prints the replacement's type under the old one. Compare the two lines: in one, the quota and the amount swapped places; in the other, they moved into braces, `{q : Quota} {n : Nat}`, which means Lean fills them in from the other arguments and the goal, and you do not write them.

### 42-04-ex3 hint 3
`charge_fits_exactly` starts `have h1 := remaining_after q a`.

### 42-04-ex3 hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/04-ex3-not-a-drop-in/NotADropIn.lean`; the two library versions are in `libs/` beside it.

### 42-04-ex4m hint 1
Two facts about the sum `0 + 1 + ⋯ + n`: twice it is `n * (n + 1)`, and it is not always at most `2 * n`. The library's lemma that turns a triangular number into that sum was renamed; your file must use the name both versions keep.

### 42-04-ex4m hint 2
The lemma states `tri n = ∑ i ∈ range (n + 1), i`, so `rw [← …]` turns the sum back into `tri n`, where Gauss's formula applies. For the negation: `¬ P` is `P → False`, so `intro h` gives the bound for every `n`; `h 4` is the bound at 4, and `tri 4` is a closed number that `decide` can evaluate.

### 42-04-ex4m hint 3
`two_mul_sum_range` starts `rw [← tri_eq_sum_range]`.

### 42-04-ex4m hint 4
The full solution is `math/solutions/chapters/42-proof-engineering/exercises/04-ex4m-bump-the-mathlib-file/BumpTheMathlibFile.lean`; the two library versions are in `libs/` beside it.

### 42-ai1 hint 1
The agent says it fixed every error. Read what it changed: put each of its two theorems next to the team's, statement against statement, before you look at any proof.

### 42-ai1 hint 2
An equation `x - b = y` promises more than `y ≤ x`: the second follows from the first, not the other way round. A hypothesis `∀ n, e ≠ Event.refund n` removes refunds from the theorem; ask whether the team's statement is true for a refund (a refund lowers what is used). Pasting the agent's theorems over the regions lets the statement lock show both changes (lesson 00-05).

### 42-ai1 hint 3
Version 2 keeps `Quota.remaining_charge`; only its tag is gone. The team's `remaining_charge_split` starts `rw [Quota.remaining_charge, Quota.remaining_charge]`.

### 42-ai1 hint 4
The verdict, its evidence and the fix are in `solutions/chapters/42-proof-engineering/ai/1-upgrade-agent/ANSWER.md`. Write your own verdict before you open it.

### 42-04 check your explanation
**A good answer, for 42-04-ex2 (span three versions):**

- *What I proved, and why the statement says what I meant:* "Three facts about charges and what remains, with one proof text that `./prove` checked against all three versions of the quota library. The two lemmas that were renamed have no name common to all three, so I restated them as my own helpers, from the definition of `charge` and from `remaining_eq`."
- *Which hypothesis or definition, if changed, breaks it:* "A version that changes the definition of `charge`, or restates `remaining_eq`, breaks my helpers at the line that cites them. A version that renames `remaining_charge` breaks `remaining_two_charges`."
- *What this proof does not establish:* "Anything about a version 4; and nothing about real quotas: it is about this model. Once every team is on version 3, my helpers duplicate the library's lemmas and should go."

**A good answer, for 42-04-ex2m (migrate the triangle):**

- *What I proved:* "`k` divides `tri (2 * k)` and `k + 1` divides `tri (2 * k + 1)`, through closed forms I stated myself, with one proof text checked against version 2 and version 3 of the library."
- *What breaks it:* "A version that renames `tri_add_one` or `two_mul_tri` breaks my helper lemmas at the line that names them. My proofs do not depend on which lemmas are tagged `@[simp]`, so untagging `tri_zero` did not reach them."
- *What it does not establish:* "Anything about a later version, or about triangular numbers defined another way."

**A weak answer:** "I replaced the old names and it built."

**Why it is weak:** it reports an action and a verdict. It does not say where the new names came from (the warnings), which versions the proof was checked against, or what a later release could break.

## 42-05 · Working at community scale

### 42-05-ex1 hint 1
A minimal working example is not a fix. Your file should still fail, with the same message, and be small enough that a stranger reads all of it in a minute. Start from what the failing step sees: the goal and hypotheses after the `simp only` line.

### 42-05-ex1 hint 2
The rubric for "minimal", which the check cannot judge for you. Keep: every definition the goal or a hypothesis mentions, and the hypotheses exactly as the Infoview shows them. Replace: the tactic steps before the failing one, by stating the goal they left. Cut: definitions nothing kept mentions (`reset`, `Within`, `Event`, `apply`, `replay`), lemmas the step does not use, other theorems. If deleting a line keeps the same message, the line goes. A file that still contains `replay` passes the check and fails the rubric.

### 42-05-ex1 hint 3
The example's goal is `(charge n q).used ≤ q.limit`, with `h : n ≤ remaining q` and `hq : q.used ≤ q.limit`.

### 42-05-ex1 hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/05-ex1-make-it-minimal/MakeItMinimal.lean`, with a model answer in `EXPLAIN.md` beside it.

### 42-05-ex2 hint 1
A blueprint is worth its statements. Write both lemma statements first, with `sorry`, and the main theorem's proof from them, before you prove either lemma: if the main theorem does not follow, a statement is wrong, and you find out while it costs one line.

### 42-05-ex2 hint 2
The leaf talks about one event: `(apply e q).used` is at most `q.used` plus `e.cost`; one case per kind of event. The middle node talks about a log from any starting quota, so prove it by induction on the log `generalizing q` (lesson 08-04): the rest of the log is replayed from `apply e q`, not from `q`. Use `≤`, not `=`: a reset makes `used` smaller than the sum.

### 42-05-ex2 hint 3
The middle node is `used_replay_le (es : List Event) (q : Quota) : (replay es q).used ≤ q.used + cost es`.

### 42-05-ex2 hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/05-ex2-blueprint-first/BlueprintFirst.lean`.

### 42-05-ex2m hint 1
Two leaves and a main theorem. The main theorem only needs to combine them: twice `tri n` is `n * (n + 1)`, and 3 divides `n * (n + 1)`. Write both leaf statements and the main proof first, with the leaves still `sorry`.

### 42-05-ex2m hint 2
Gauss's formula, doubled, is an induction on `n`; in the step, multiply out and let `omega` treat `k * k` as one unknown (lesson 42-01's math Core did the same). For the second leaf, `n % 3 ≠ 1` leaves remainder 0 or 2: then 3 divides `n`, or 3 divides `n + 1`, and a number divides any multiple of itself (`Nat.dvd_mul_right`, with `Nat.dvd_trans` to chain the two). In the main theorem, `omega` knows that 3 dividing `2 * x` means 3 divides `x`, when `x` is one unknown.

### 42-05-ex2m hint 3
The second leaf is `three_dvd_mul_succ (n : Nat) (h : n % 3 ≠ 1) : 3 ∣ n * (n + 1)`.

### 42-05-ex2m hint 4
The full solution is `solutions/chapters/42-proof-engineering/exercises/05-ex2m-blueprint-a-bound/BlueprintABound.lean`.

### 42-05-st hint 1
`omega` reads the goal and the hypotheses as linear arithmetic over unknown numbers. Any term it cannot read inside becomes one unknown, listed after `where`. Which unknown there is not a variable of the statement?

### 42-05-st hint 2
Once `remaining q` is `q.limit - q.used`, the goal needs a value or bound for each of `q.limit`, `q.used`, `a` and `b`. For each hypothesis, ask: if I deleted it, could `omega` still prove the goal? Check it in a scratch copy, one deletion at a time.

### 42-05-st hint 3
The term is `remaining q`. The proof starts `unfold remaining`.

### 42-05-st hint 4
The protected answers are `solutions/chapters/42-proof-engineering/exercises/05-st-strip-it-down/ANSWERS.toml`, and the model explanation is `EXPLAIN.md` in the same folder.

### 42-05 check your explanation
**A good answer, for 42-05-ex2 (blueprint first):**

- *What I proved, and why the statement says what I meant:* "If a quota's `used` plus the total cost of a log fits in the limit, then after the log `used` is within the limit. The cost counts a charge as its amount and a reset as nothing, so it is an upper bound on what the log can add. The witness shows the hypothesis can hold, for a log with a reset in the middle."
- *Which hypothesis or definition, if changed, breaks it:* "If `used_replay_le` said `=` instead of `≤`, it would be false for any log with a reset, and its proof would fail at the reset case; the main theorem's one-line proof would still be fine. If `Event.cost` charged a reset something, the bound would still hold but say less."
- *What this proof does not establish:* "Nothing about `remaining`, refunds or logs with other kinds of event; and nothing about whether a real service enforces the cost bound before it accepts a log."

**A good answer, for 42-05-ex2m (blueprint a bound):**

- *What I proved:* "3 divides the `n`-th triangular number whenever `n % 3` is 0 or 2. The hypothesis is needed: `tri 1 = 1` and `tri 4 = 10`."
- *What breaks it:* "Dropping the hypothesis from `three_dvd_mul_succ` makes it false at `n = 1`, and its proof fails in the remainder-1 case. Stating Gauss's formula with a division instead of doubled would put rounding into every later step."
- *What it does not establish:* "Anything about other divisors, or about `tri n` when `n % 3 = 1`, where 3 never divides it; that would be a separate theorem."

**A weak answer:** "I wrote two lemmas and the main theorem used them."

**Why it is weak:** it describes the shape of the file, not what the statements say, which statement carries the weight, or what a wrong statement would have done to the main proof.

## 42-gate · Gate 42 and its twin

### 42-gate hint 1
Five theorems, five version-1 proofs in comments. Sort them first: which still pass against version 2 and version 3, and which fail against one of them? A proof can fail for three reasons here: it relies on a `@[simp]` tag that version 2 removed, it names a lemma by a name that version 3 no longer has, or it lists the moves one by one and a version adds a move. A statement never needs to change: none of the definitions it mentions computes differently.

### 42-gate hint 2
`reserve_more_leaves_less` ends with `omega` after a `simp` that does not close the goal (a non-terminal `simp`, lesson 42-01): name the lemma it needs instead of trusting the simp set. In `two_shipments`, version 2's warning names the new name one release before version 3 deletes the old one (lesson 42-04). `covered_apply` has a bullet per move; `t <;> s` runs `s` on every goal `t` leaves, however many moves there are (lesson 42-01). `receive_then_ship` and `covered_replay`: run them as they are before you change them.

### 42-gate hint 3
`two_shipments`: the version-1 line with `Stock.ship_add` in place of `Stock.ship_ship`.

### 42-gate hint 4
The reference solution is `solutions/chapters/42-proof-engineering/gate/StockClient.lean`. Before you open it, run `./prove check --gate 42` and read which theorem, which check and which version the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

### 42-gate-twin hint 1
Five facts, five version-1 proofs in comments. Version 2 changes no value: it seals `oddSum` and makes an argument implicit. Sort the proofs: which ones look inside `oddSum` by computation, which ones pass `oddSum_succ` its argument by position, and which use only the lemmas, by rewriting?

### 42-gate-twin hint 2
A sealed definition stops the proofs that unfold it by computation, `rfl`, `decide` and a `show` that restates the goal, but not its lemmas (lesson 42-02); the closed form `oddSum_eq` turns `oddSum 5` into arithmetic. An implicit argument is found from the goal, so `rw [oddSum_succ]` works with either binder, and so does naming the argument, `oddSum_succ (n := k)`; writing it by position, `oddSum_succ k`, works only while it is explicit (lesson 42-04).

### 42-gate-twin hint 3
`oddSum_five` is `rw [oddSum_eq]`.

### 42-gate-twin hint 4
The reference solution is `solutions/chapters/42-proof-engineering/gate/twin/OddSumClient.lean`. Before you open it, run `./prove check --gate 42 --twin` and read which theorem and which version the report names.

### 42-gate paper rubric
**A complete answer contains these four parts.** If one is missing, reread the lesson named in that part, then rewrite it. A proof that differs from the reference is fine if your note names the same kind of dependency for it. A proof that unfolds the definitions instead of citing a lemma (the second route in the gate README) is also fine: its note names the bodies it depends on, says that the release notes promise what those definitions compute and not how they are written, and says which kind of release would break it.

1. The two survivors (lesson 42-01). `receive_then_ship`: its `simp` is terminal, so it either closes the goal or fails on its own line, and every lemma it needs (`onHand_ship`, `onHand_receive`, then arithmetic) is still tagged in both versions; a change of tags could only make it fail where it stands, and none did. `covered_replay`: it names `covered_apply`, the file's own theorem, and the definition of `replay`, which neither version changed; it broke only through `covered_apply`, and passes again once that is fixed.
2. The tag (lesson 42-01). `reserve_more_leaves_less`: the old line `simp` relied on `available_reserve` being tagged; version 2 untagged it, so `simp` had nothing to rewrite (the report says it made no progress), and `omega` never got the goal it was written for. The new line `simp only [Stock.available_reserve]` names the lemma, which both versions keep; a tag change cannot reach it, a rename of that lemma would, and it would fail on the line that names it.
3. The name (lesson 42-04). `two_shipments`: the old line names `ship_ship`. Version 2 accepts it with a warning that names `ship_add`; version 3 deletes the alias, so the old line fails there as an unknown constant. The new line names `ship_add`, which both versions have. (Proving it without naming either, by unfolding `available` and `ship`, is also correct, and survives the next rename too, at the cost of depending on the definitions.)
4. The moves (lesson 42-01). `covered_apply`: the old proof had one bullet per move of version 1, in order. Version 2 inserts `release` before `ship`, so the third bullet, written for `ship`, lands on `release`; its `simp only` list does not unfold `release`, and its `omega` fails. The `ship` case is left open, and against version 3 `sell` as well: the error about them is reported at the end of the proof, far from the bullet that went wrong. The new proof runs one tactic on every case `cases` makes, so it does not count them; it depends instead on the `simp only` list unfolding every operation that `apply` uses, which is why version 3's `sell`, built from `reserve` and `ship`, needs nothing new.

Part 2 of the paper: the teammate would have seen, on the first build against version 3, an unknown-constant error on the `rw` line of `two_shipments`; the version-2 warning had named the replacement and given them a release to move, where the error only says what is missing. Part 3: any change that reaches what a new proof still depends on, for example a version 4 that renames `available_reserve` or `ship_add`, or adds a move built from a new operation that the `simp only` list of `covered_apply` does not unfold. The grader ran against versions 2 and 3 only; no check can test a version that does not exist yet.

**A weak answer:** "I replaced simp with simp only, fixed the deprecated name, and used <;> for the cases. The other proofs were fine."

**Why it is weak:** it lists edits, not dependencies: it never says which library change each old line depended on, why each new line does not, or what the new lines still depend on; and "were fine" gives no reason why no change could reach them.

### 42-gate-twin paper rubric
**A complete answer contains these four parts.** If one is missing, reread the lesson named in that part, then rewrite it.

1. The survivors (lessons 42-01 and 42-02). `oddSum_step`: a terminal `simp` with `oddSum_succ`, which stays tagged; `simp` finds the argument from the goal, so the binder change cannot reach it, and it never unfolds `oddSum` by computation. `dvd_oddSum`: it rewrites with `oddSum_eq`, unchanged, and cites `Nat.dvd_mul_right_of_dvd`, a core lemma neither version touches.
2. The seal (lesson 42-02). `oddSum_five` (`rfl`) and `oddSum_add_two` (`show`) both asked Lean to unfold `oddSum` by computation; version 2 seals it, so the elaborator may no longer do that, and both fail on their own lines. The new proofs go through the lemmas: `rw [oddSum_eq]` reduces the first to `5 * 5 = 25`; two rewrites with `oddSum_succ` turn the second into arithmetic for `omega`.
3. The binder (lesson 42-04). `oddSum_pos` wrote `oddSum_succ k`, passing `k` by position; in version 2 `n` is implicit, so `oddSum_succ` already has its argument filled in and is not a function. `rw [oddSum_succ]` lets Lean find `n` from the goal; `oddSum_succ (n := k)` names it; both work with either binder.
4. Part 2: computing `1 + 3 + 5 + 7 + 9` and using the closed form are both proofs on paper; only the second survives, because the first depends on how `oddSum` is computed, which the sealed library no longer lets clients see, and the second on a lemma the library promises. Sealing says: use the lemmas, the definition may change. Part 3: a version 3 that restates the closed form as `oddSum n = n ^ 2` breaks `dvd_oddSum`, whose `exact` line gives `k ∣ n * n` where the goal now asks for `k ∣ n ^ 2`; one that renames `oddSum_succ` with no alias breaks the two proofs that name it, `oddSum_pos` and `oddSum_add_two`.

**A weak answer:** "rfl and show stopped working because of irreducible, so I used the lemmas. The implicit argument broke the have."

**Why it is weak:** it names the cause of each failure but not what the new proofs depend on, says nothing about the two proofs that survived and why, and does not answer part 3.

### 42-review hint 1
The teammate's change is one attribute. The client theorems did not change, and two of them now stop with a goal that `simp` could not finish. Look at that goal: is there a `charge` left in it?

### 42-review hint 2
`simp` rewrites the parts of a term before the whole (lesson 42-02). Which part of `(q.charge n).remaining` does it reach first, and what does `charge_def` do to it? After that, which lemma would have rewritten the whole term, and can it still match? `simp?` on the first client's goal lists the lemmas `simp` used.

### 42-review hint 3
Look at `charge_def`: is it a push lemma or an unfolding lemma?

### 42-review hint 4
The fix and a model review comment are in `solutions/chapters/42-proof-engineering/review/REVIEW-ANSWER.md`. Write your own three sentences before you open it.

### 42-mx hint 1
Two facts about the vectors of lesson 40-01, checked against two versions of their library. The length lemma has a different name in each version, and no name both share; the lemma about `map` keeps its name but loses its `@[simp]` tag.

### 42-mx hint 2
For the length: the type of `xs.map f` is `Vec β n`, so any proof that a vector of length `n` has a list of length `n` applies to it; you do not need to know anything about `map`. When no name is shared, prove the fact yourself from what is: the definition of `toList`, by induction on the vector, in the `helpers` region. For the two maps: name `Vec.toList_map`, which both versions keep.

### 42-mx hint 3
The helper is `length_of_toList {α : Type} {n : Nat} (xs : Vec α n) : xs.toList.length = n`.

### 42-mx hint 4
The reference is `solutions/chapters/42-proof-engineering/exercises/mx-vectors-across-versions/VecClient.lean`, and `EXPLAIN.md` beside it says why each proof has its shape.
