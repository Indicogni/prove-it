<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 03 · A statement is a type, a proof is a value

Four hints for every exercise, the review, the AI item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the shape of the goal (a computed equation, a claim about fixed values, a pair, an arrow, a divisibility link) and the tactic or term that proves it.
- **Hint 3** gives the first line or the key fact.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 03-01 · Prop is not Bool

### 03-01-ex1 hint 1

`odd_seven` says that the computation `isEven 7` gives `false`. `five_le_twelve` says that 5 is at most 12. `revoke_fresh` says that revoking the session `⟨true, false, false⟩` gives `⟨true, false, true⟩`. All three are about fixed values only, and Lean can settle each one by computing.

### 03-01-ex1 hint 2

`odd_seven` is an equation whose left side computes: the same shape as the worked `isEven 6 = true`, and the same tactic proves it. `rfl` compares the two sides of `5 ≤ 12`, which differ; and even when they agree, core Lean has no reflexivity lemma for `≤` on `Nat`. The decision procedure, the library's program for `≤` on `Nat`, settles it, and the tactic that runs a decision procedure proves it. `revoke_fresh` is an equation again, but `Session` derives no `DecidableEq`, so there is no decision procedure to run; compute both sides instead.

### 03-01-ex1 hint 3

GAP g1 is `rfl`, GAP g2 is `decide`, GAP g3 is `rfl`. `rfl` computes two sides and compares them; `decide` runs the claim's decision procedure. (`decide` also proves `odd_seven`; on `revoke_fresh` it fails to find a `Decidable` instance, as in `demos/DecideNeedsDecidableEq.lean`.)

### 03-01-ex1 hint 4

The full solution is `solutions/chapters/03-statements-are-types/exercises/01-ex1-rfl-or-decide/ComputeOrDecide.lean`.

### 03-01-ex2 hint 1

`created_ok`: the check `isSuccess` gives `true` at 201. `not_found_below_500`: 404 is less than 500. `not_found_not_below_400`: the claim "404 is below 400" is false, and the statement says that its decision procedure returns `false`.

### 03-01-ex2 hint 2

Read each statement aloud and name its kind. `created_ok` is an equation whose left side computes. `not_found_below_500` is a comparison: `rfl` compares its two sides, 404 and 500, which differ. The decision procedure settles it, so it needs the tactic that runs one. `not_found_not_below_400` is an equation between two `Bool`s, the Bool form of a false comparison, as `sum_not_five` in `examples/TwoWorlds.lean`.

### 03-01-ex2 hint 3

GAP g1 is `rfl`, GAP g2 is `decide`, GAP g3 is `decide`, as in `sum_not_five`. (`rfl` also closes g3, because both sides compute to `false`; it does not close g2, whose two sides differ.)

### 03-01-ex2 hint 4

The full solution is `solutions/chapters/03-statements-are-types/exercises/01-ex2-status-codes/StatusCodes.lean`.

### 03-01-ex2m hint 1

`even_hundred`: the check `isEven` gives `true` at 100. `thirteen_sevens_le`: 7 times 13 is at most 100. `ninety_one_not_mult_three`: the claim "91 is a multiple of 3" is false, and the statement says that its decision procedure returns `false`.

### 03-01-ex2m hint 2

Read each statement aloud and name its kind. `even_hundred` is an equation whose left side computes. `rfl` compares the two sides of `thirteen_sevens_le`, which differ; and even when they agree, core Lean has no reflexivity lemma for `≤` on `Nat`. The decision procedure settles it, so it needs the tactic that runs one. `ninety_one_not_mult_three` is an equation between two `Bool`s, the Bool form of a false claim, as `sum_not_five` in `examples/TwoWorlds.lean`.

### 03-01-ex2m hint 3

GAP g1 is `rfl`, GAP g2 is `decide`, GAP g3 is `decide`, as in `sum_not_five`. The remainder of 91 divided by 3 is 1, so `91 % 3 = 0` is false and its decision procedure returns `false`.

### 03-01-ex2m hint 4

The full solution is `solutions/chapters/03-statements-are-types/exercises/01-ex2m-parity-facts/ParityFacts.lean`.

### 03-01 check your explanation

**A good answer, for 03-01-ex2 (status codes):**

- *What I proved, and why the statement says what I meant:* "201 counts as a success under `isSuccess`; 404 is below 500; and the claim that 404 is below 400 is false, shown by its decision procedure returning `false`, so 404 is among the client errors, 400 to 499. The first statement is an equation about the check, so it says what the check computes, not what HTTP means by success."
- *Which definition, if changed, breaks it:* "If `isSuccess` were `code / 100 == 3`, `created_ok` would fail. The two comparisons do not depend on `isSuccess` at all; they would break only if the numbers in them changed."
- *What this proof does not establish:* "Anything about codes other than 201 and 404, or that `isSuccess` matches the HTTP standard for every code. It rests on the library's decision procedures for `<` on `Nat` and `=` on `Bool`."

**A good answer, for 03-01-ex2m (parity facts):**

- *What I proved:* "`isEven` gives `true` at 100; 7 × 13 is at most 100; and the claim that 91 is a multiple of 3 is false, shown through its Bool form."
- *What breaks it:* "If the first equation of `isEven` returned `false` for 0, `isEven 100` would compute to `false` and `even_hundred` would fail. Not every wrong change is caught: if the second equation returned `true` for 1, `isEven` would call every number even and `even_hundred` would still hold. If the bound were 90, `thirteen_sevens_le` would fail, since 7 × 13 = 91."
- *What it does not establish:* "That `isEven` agrees with evenness for every number. Each theorem is about one fixed input; a claim about every `n` needs induction (chapter 08)."

**A weak answer:** "I used `rfl` for the equation and `decide` for the others, and Lean accepted all three."

**Why it is weak:** it names the tactics instead of the claims, names no definition whose change would break a proof, and does not say that each theorem covers one input only.

## 03-02 · A proof is a value

### 03-02-ex1 hint 1

`swapped`: you hold a proof of `p` (named `hp`) and a proof of `q` (named `hq`). The goal asks for a proof of `q ∧ p`: both of them together, with `q` first. `keep`: the goal asks for a proof that `p` implies `p`.

### 03-02-ex1 hint 2

A proof of `q ∧ p` is a pair, built with angle brackets that fill the fields in the goal's order. A proof of `p → p` is a function from proofs of `p` to proofs of `p`, written with `fun`. Each worked `example` in the file shows the shape.

### 03-02-ex1 hint 3

`swapped` is one term that starts `⟨hq`. `keep` is one term that starts `fun h =>`. (`trivial` is turned off for this item, so the order of the pair is yours to get right.)

### 03-02-ex1 hint 4

The full solution is `solutions/chapters/03-statements-are-types/exercises/02-ex1-build-the-pair/BuildThePair.lean`. Compare each answer with the worked `example` above it.

### 03-02-ex2 hint 1

`scheduled_now`: the server is busy, and two rules lead from "busy" to "may retry" to "scheduled"; you must produce "scheduled". `retry_and_idempotent`: you must produce "may retry" and "idempotent" together. `busy_then_scheduled`: you must produce the rule from "busy" straight to "scheduled".

### 03-02-ex2 hint 2

Each rule is a proof of an arrow, so it is a function: apply it to a proof of its left side, and you get a proof of its right side. A pair is built with angle brackets. A proof of an arrow is written with `fun`. The GAPs follow `:=` with no `by`, so write each value as it is; after `by` it would need `exact` in front.

### 03-02-ex2 hint 3

`scheduled_now` starts `scheduleRule (retryRule`. `retry_and_idempotent` starts `⟨retryRule hBusy,`. `busy_then_scheduled` starts `fun h => scheduleRule`.

### 03-02-ex2 hint 4

The full solution is `solutions/chapters/03-statements-are-types/exercises/02-ex2-retry-rules/RetryRules.lean`.

### 03-02-ex2m hint 1

`step_pair`: if `n` is even, you must show two things together: `n + 2` is even, and `n` is even. `swap_steps`: you know `n` and `m` are even, and must show that `m + 2` and `n + 2` are even, in that order.

### 03-02-ex2m hint 2

Lean computes `IsEven (n + 2)` to `IsEven n`, so a proof of `IsEven n` already serves as a proof of `IsEven (n + 2)`. `step_pair` is a function (written with `fun`) that returns a pair; `swap_steps` is a pair. Match each half of the goal with the hypothesis about the same letter.

### 03-02-ex2m hint 3

`step_pair` starts `fun h => ⟨h,`. `swap_steps` starts `⟨hm,`. (`trivial` is turned off for this item.)

### 03-02-ex2m hint 4

The full solution is `solutions/chapters/03-statements-are-types/exercises/02-ex2m-even-pairs/EvenPairs.lean`.

### 03-02-ex3 hint 1

`chain`: a rule from `p` to `q` and a rule from `q` to `r` must make a rule from `p` to `r`. `fan_out`: two rules out of `p` must make a rule from `p` to both conclusions. `even_ladder`: one proof that `n` is even must give three facts.

### 03-02-ex3 hint 2

All three answers are functions, written with `fun`. Inside, apply the rules to the proof you are given; for `fan_out` and `even_ladder`, build a pair. `a ∧ b ∧ c` is `a ∧ (b ∧ c)`, and angle brackets with three parts nest for you.

### 03-02-ex3 hint 3

`chain` is `fun hp => g (f hp)`. `fan_out` starts `fun hp => ⟨f hp,`. `even_ladder` starts `fun h => ⟨h,`. If you apply `even_add_two`, write `_` for its number, and let Lean work it out from the goal (lesson 03-03 explains `_`). In GAPs at this point of the course, do not write the sum `n + 2` out.

### 03-02-ex3 hint 4

The full solution is `solutions/chapters/03-statements-are-types/exercises/02-ex3-compose-two-rules/ComposeRules.lean`.

### 03-02 check your explanation

**A good answer, for 03-02-ex2 (the retry rules):**

- *What I proved, and why the statement says what I meant:* "If the server is busy, and busy means the client may retry, and may-retry means a retry is scheduled, then a retry is scheduled. With idempotence assumed too, the client may retry and the request is idempotent. And the two rules together give a rule from busy to scheduled. The statements say what I meant because each rule is an arrow, a function on proofs, and `∧` asks for both halves in order."
- *Which hypothesis or definition, if changed, breaks it:* "If `retryRule` went the other way, from `mayRetry` to `serverBusy`, nothing would turn `hBusy` into a proof of `mayRetry`, and all three proofs would fail."
- *What this proof does not establish:* "That the server is ever busy, that any real client follows these rules, or anything about when a retry is sent: the atoms are bare statements, and the rules are assumptions."

**A good answer, for 03-02-ex2m (even pairs):**

- *What I proved:* "If `n` is even, then `n + 2` and `n` are even; and if `n` and `m` are even, so are `m + 2` and `n + 2`. The statements say what I meant because `IsEven` is the parity predicate of the lesson and the pairs are in the order I wrote."
- *What breaks it:* "Changing the third equation of `IsEven`, which is what makes a proof of `IsEven n` count as a proof of `IsEven (n + 2)`."
- *What it does not establish:* "That any particular number is even, or anything about the `Bool` check `isEven`."

**A weak answer:** "I proved the theorems; they compile; the proof is correct."

**Why it is weak:** it repeats that Lean accepted the file. It does not say in words what the statements claim, which rule or equation the proofs depend on, or what is left assumed.

## 03-03 · Holes and what they cost

### 03-03-ex1 hint 1

`even_six`: the goal asks for a proof that 6 is even. You hold `even_four`, a proof that 4 is even, and `even_add_two`, which turns a proof that a number is even into a proof that the number plus 2 is even. `even_sixteen_from`: you hold `h`, a proof that 14 is even, and the goal asks for a proof that 16 is even.

### 03-03-ex1 hint 2

`even_add_two` takes two arguments: a number `n`, then a proof that `n` is even. The worked proof `even_twelve_from` writes `_` for the number and lets Lean work it out from the type of the proof that follows. Both gaps have the same shape as the worked proof. The file marks `IsEven` irreducible after `even_four`, so a proof of `IsEven 4` no longer counts as a proof of `IsEven 6`: each step needs `even_add_two`.

### 03-03-ex1 hint 3

`even_six` starts `even_add_two _` and names the supplied theorem about 4. `even_sixteen_from` starts `even_add_two _` and names the hypothesis. (`trivial` is turned off, and `IsEven` does not unfold after the `attribute` line, so the proof must use `even_add_two`.)

### 03-03-ex1 hint 4

The full solution is `solutions/chapters/03-statements-are-types/exercises/03-ex1-fill-the-hole/FillTheHole.lean`. Run `./prove axioms` on your file once more and check that the line for `even_eight` no longer lists `sorryAx`.

### 03-03-ex2 hint 1

`ok_200`: the goal is the claim that `isSuccess 200` computes to `true`. `table_and_404`: the goal is a pair. Its left half is the statement of `table_ok`, word for word; its right half is the statement of `not_ok_404`, word for word.

### 03-03-ex2 hint 2

An equation between computed values, about fixed values, is proved by running the computation, the way `ok_204` does. A pair is built with angle brackets, one proof per half. A theorem's name is a proof value, so you may put a name in a half of the pair. After the `attribute [irreducible]` line, Lean no longer computes `isSuccess`, so in `table_and_404` only names reach it.

### 03-03-ex2 hint 3

`ok_200` is the same one-line proof as `ok_204`, `by rfl`; in a GAP, write the tactic `by rfl`, not the term `rfl`. `table_and_404` starts `⟨table_ok,` and ends with the supplied fact about 404.

### 03-03-ex2 hint 4

The full solution is `solutions/chapters/03-statements-are-types/exercises/03-ex2-status-table/StatusTable.lean`. Run `./prove axioms` on your file once more and check that the line for `table_ok` no longer lists `sorryAx`.

### 03-03-ex2m hint 1

`even_thirty`: the goal asks for a proof that 30 is even, and you hold `even_twenty_eight`, a proof that 28 is even. `even_pair_32_34`: the goal asks for two proofs together, that 32 is even and that 34 is even.

### 03-03-ex2m hint 2

`even_add_two` takes a number and a proof that the number is even; write `_` for the number. A pair is built with angle brackets. Its left half already has a name, `even_thirty_two`, and its right half is one more step up from that name. After the `attribute` line `IsEven` no longer unfolds, so `even_thirty_two` alone does not prove `IsEven 34`.

### 03-03-ex2m hint 3

`even_thirty` starts `even_add_two _`. `even_pair_32_34` starts `⟨even_thirty_two,` and its right half applies `even_add_two _` to `even_thirty_two`. (`trivial` is turned off for this item.)

### 03-03-ex2m hint 4

The full solution is `solutions/chapters/03-statements-are-types/exercises/03-ex2m-even-chain/EvenChain.lean`. Run `./prove axioms` on your file once more and check that the line for `even_thirty_two` no longer lists `sorryAx`.

### 03-03 check your explanation

**A good answer, for 03-03-ex2 (the status table):**

- *What I proved, and why the statement says what I meant:* "200 and 204 are success codes for `isSuccess`, and 404 is not. The statement says what I meant because each half is an equation between what `isSuccess` computes and the value I expected, and the pair asks for all three. Before I filled `ok_200`, `table_ok` had no warning of its own and still rested on `sorryAx`; now no theorem in the file does."
- *Which hypothesis or definition, if changed, breaks it:* "The definition of `isSuccess`. If it tested `code ≥ 200` instead of the hundreds digit, it would compute `true` for 404, and the right half of `table_and_404` would be false."
- *What this proof does not establish:* "Anything about codes other than 200, 204 and 404, or that `isSuccess` matches what a real HTTP library does. An empty axiom list says no axiom was used; it does not say the definition is the right one."

**A good answer, for 03-03-ex2m (the even chain):**

- *What I proved:* "30, 32 and 34 are even, each built from the one two below it, starting from 28. The statement says what I meant because `IsEven` is the chapter's parity statement and the pair asks for both numbers. Before I filled `even_thirty`, `even_thirty_two` had no warning and still rested on `sorryAx`."
- *What breaks it:* "Changing the third equation of `IsEven`, the one that makes `IsEven (n + 2)` unfold to `IsEven n`: `even_add_two` is proved by that equation, and every step of the chain uses it."
- *What it does not establish:* "That `IsEven` agrees with the usual meaning of even, `n = 2k` for some `k`; that needs induction. It says nothing about odd numbers either."

**A weak answer:** "There was a `sorry`, I replaced it, and now the build has no warnings, so everything is proved."

**Why it is weak:** a build without warnings is half the check. It does not mention the axiom list, which is what showed that the supplied theorem rested on the hole, and it does not say what the theorems claim or what is left assumed.

## 03-04 · What counts as a proof

### 03-04-ex1 hint 1

`dvd_self_any`: you must show that a natural number `a`, about which you know nothing, divides itself. `dvd_link`: you hold a proof that `a` divides `b` (named `hab`) and a proof that `b` divides `c` (named `hbc`); you must produce a proof that `a` divides `c`.

### 03-04-ex1 hint 2

Both goals mention variables, so `decide` cannot compute them, and `rfl` does not prove a divisibility claim. Each goal is one library fact, applied, and handed over with `exact`: after `by`, a value needs `exact` in front of it. The worked proof `ten_dvd_ten` shows the fact for "a number divides itself" at the number 10. The second goal is a chain of two links; the library fact for chains takes the link that starts at `a` first and the link that ends at `c` second (the `#check` cards in REASON of 03-04).

### 03-04-ex1 hint 3

`dvd_self_any` is `exact Nat.dvd_refl` followed by the number. `dvd_link` starts `exact Nat.dvd_trans hab`.

### 03-04-ex1 hint 4

The full solution is `solutions/chapters/03-statements-are-types/exercises/04-ex1-cite-the-fact/CiteTheFact.lean`. Compare `dvd_self_any` with the worked `ten_dvd_ten` above it.

### 03-04-ex2 hint 1

`batch_divides_total`: two links are given, from the batch size to the page size (`hb`) and from the page size to the total (`hp`). You must produce the link from the batch size to the total. `batch_and_page`: you must produce two facts together: the batch size divides the total, and the page size divides the total.

### 03-04-ex2 hint 2

Each GAP is one `exact` step: after `by`, a value needs `exact` in front of it. The first goal is a chain of two links: `exact Nat.dvd_trans` with the link that starts at the first number, then the link that ends at the last one. The second goal is an "and", so its proof is `exact ⟨…, …⟩`, a pair in angle brackets, the halves in the order of the goal (lesson 03-02). One half is the chain you built for the first goal; the other half is a hypothesis as it stands.

### 03-04-ex2 hint 3

`batch_divides_total` starts `exact Nat.dvd_trans hb`. `batch_and_page` starts `exact ⟨Nat.dvd_trans hb hp,`.

### 03-04-ex2 hint 4

The full solution is `solutions/chapters/03-statements-are-types/exercises/04-ex2-batch-sizes/BatchSizes.lean`.

### 03-04-ex2m hint 1

`three_links`: three links, from `a` to `b`, from `b` to `c` and from `c` to `d`, are the left sides of arrows; you must produce a proof that `a` divides `d`. `self_and_link`: you must produce two facts together: `a` divides itself, and `a` divides `b`.

### 03-04-ex2m hint 2

Each GAP is one `exact` step: after `by`, a value needs `exact` in front of it, or Lean reads it as a tactic and stops with an error. A proof of an arrow is a function from proofs to a proof (lesson 03-02), so `three_links` is `exact fun h1 h2 h3 => …`, one name for each link. In place of `…`, use `Nat.dvd_trans` twice: once to join the first two links into "`a` divides `c`", and once to join that with the third link. `self_and_link` is `exact ⟨…, …⟩`: one half from `Nat.dvd_refl`, the other from the hypothesis.

### 03-04-ex2m hint 3

`three_links` starts `exact fun h1 h2 h3 => Nat.dvd_trans (Nat.dvd_trans h1 h2)`. `self_and_link` starts `exact ⟨Nat.dvd_refl a,`.

### 03-04-ex2m hint 4

The full solution is `solutions/chapters/03-statements-are-types/exercises/04-ex2m-divisibility-links/DivisibilityLinks.lean`.

### 03-04 check your explanation

**A good answer, for 03-04-ex2 (batch sizes):**

- *What I proved, and why the statement says what I meant:* "For any natural numbers `batch`, `page` and `total`: if the batch size divides the page size and the page size divides the total, then the batch size divides the total; and under the same two hypotheses, both sizes divide the total. In prose: if whole batches fill a page and whole pages fill the export, then whole batches fill the export. The binders are the three sizes, `hb` and `hp` are the two 'if' parts, and the type after the colon is the 'then' part."
- *Which hypothesis or definition, if changed, breaks it:* "If `hp` said `total ∣ page` in place of `page ∣ total`, the chain would break and the claim could be false: batch 4, page 4 and total 2 meet both hypotheses, and 4 does not divide 2."
- *What this proof does not establish:* "Anything about how a real export job splits its records; the theorem is about natural numbers only. It rests on the library fact `Nat.dvd_trans` and on the axioms that fact uses (`./prove axioms` lists them)."

**A good answer, for 03-04-ex2m (divisibility links):**

- *What I proved:* "For any natural numbers: if `a ∣ b`, `b ∣ c` and `c ∣ d`, then `a ∣ d`; and if `a ∣ b`, then `a ∣ a` and `a ∣ b`. The three links of `three_links` are arrows, so its proof is a function of three proofs."
- *What breaks it:* "Turning one link around, say `c ∣ b` in place of `b ∣ c`: then a = 3, b = 6, c = 2 and d = 2 meet the hypotheses, and 3 does not divide 2."
- *What it does not establish:* "Anything about `Int`; the claims are about `Nat`. The proofs rest on the two library facts and their axioms."

**A weak answer:** "I used `Nat.dvd_trans` and Lean accepted it. I tested batch 2, page 10, total 100 and it works."

**Why it is weak:** it names the library fact instead of the claim, treats one example as evidence for every case, names no hypothesis whose change would break the proof, and says nothing about what is left out.

### 03-04 paper rubric

**A complete answer.** The blanks, in order: `a · k`; `(a · k) · m`; `k · m`; associativity; `k · m`; "a divides b · m".

**A complete paper proof contains these four parts.** If one is missing, reread the section "A paper proof, graded" of 03-04, then rewrite that part.

1. It states what is assumed: `a`, `b` and `m` are natural numbers, and `a` divides `b`. The number `m` is any natural number, chosen before the argument starts; that is how one proof covers every `m`.
2. It unpacks the definition: `b = a · k` for some natural number `k`, with `k` named so later lines can use it. At the end it packs the definition again: `b · m` is `a` times a natural number.
3. It justifies each step: `b · m = (a · k) · m` puts `a · k` in place of `b`; `(a · k) · m = a · (k · m)` is associativity of multiplication, a named fact.
4. It ends with the claim: `k · m` is a natural number, so `a` divides `b · m`.

**A weak answer:** "2 divides 4, and 4 · 3 = 12, and 2 divides 12. So a divides b · m."

**Why it is weak:** it checks one example and proves nothing about other numbers; it never unpacks "divides" into `b = a · k`; and the last line does not follow from any earlier line.

## Review, AI item and gate

### 03-review hint 1

The theorem says that every code in `okCodes` is a success code. The teammate's proof hands Lean the check `okCodesCheck` and says "this is the proof". Lean refuses it, and the report quotes the whole message. Read it before you change anything: it says what `okCodesCheck` is and what Lean expected in its place.

### 03-review hint 2

The message names two sorts. A `Bool` such as `okCodesCheck` is data, of sort `Type`; the goal `okCodes.all isSuccess = true` is a statement, of sort `Prop`, and `exact` needs a proof of it (lesson 03-02). A `Bool` that computes to `true` is not a proof that anything equals `true`. The statement is about fixed values, with no variables at all, so Lean can compute both sides inside the proof (lesson 03-01).

### 03-review hint 3

Replace the teammate's line with one tactic that runs the computation inside the proof: `rfl`, which computes both sides and compares them, or `decide`, which runs the statement's decision procedure. The region sits inside a `by` block, so write the tactic `rfl` on its own line; in a GAP, the course's rule is the tactic, not `exact rfl`.

### 03-review hint 4

The fixed proof is `solutions/chapters/03-statements-are-types/review/SuccessCodes.lean`, and a model review comment is `solutions/chapters/03-statements-are-types/review/REVIEW-ANSWER.md`. Write your own comment before you open the second one.

### 03-ai1 hint 1

The assistant claims that every retry delay is under the 1000 ms cap, and that its main theorem compiles with no warning of its own. Both halves of that sentence can be true while the claim is not proved. Your job is to find out what the main theorem rests on.

### 03-ai1 hint 2

A theorem that uses a theorem proved by `sorry` rests on `sorryAx` too, with no warning of its own (lesson 03-03). `./prove axioms` lists what each theorem rests on. Then ask a second question: could anyone ever fill the helper's `sorry`? Compute the helper's claim with `#eval` and read the schedule.

### 03-ai1 hint 3

The helper's claim computes to `false`, because one delay in `retryDelays` is over 1000. `helper_is_false` is a claim about a computation on fixed values: one tactic that runs it closes the goal, as in lesson 03-01. `delays_under_two_seconds` is a pair, one proof per half, written `⟨_, _⟩` (lesson 03-02); each half is a claim about fixed values.

### 03-ai1 hint 4

The solved file is `solutions/chapters/03-statements-are-types/ai/1-hidden-sorry/RetrySchedule.lean`, and the verdict with its evidence is `solutions/chapters/03-statements-are-types/ai/1-hidden-sorry/ANSWER.md`. Write your own verdict in `NOTES.md` before you open the answer.

### 03-gate hint 1

The gate asks for six proofs. `even_twenty`: twenty is even. `even_add_six`: turn a proof that `n` is even into a proof that `n + 6` is even. `dvd_both`: two proofs at once, `a ∣ c` and `a ∣ d`, from three links. `dvd_four_links`: given four links of a divisibility chain, join its two ends. `pow_ten_false` and `thirteen_false`: show that a claim's decision procedure answers `false`. Each proof is short; the work is choosing the right kind of value for each statement.

### 03-gate hint 2

One shape per theorem, and what proves it:

- `even_twenty` is a statement about a fixed number, built from the file's `IsEven`: `IsEven 20` unfolds, ten steps down, to `True`. `decide` finds no decision procedure for `IsEven` (lesson 03-01); `trivial` tries a few closing moves (lesson 03-02).
- `even_add_six` is an arrow. A proof of `p → q` is a function from proofs of `p` to proofs of `q` (lesson 03-02). Lean unfolds `IsEven (n + 6)` to `IsEven n` by the definition, as it unfolds `IsEven (n + 2)` in `even_add_two`.
- `dvd_both` is an "and": a proof of `p ∧ q` is a pair, left then right (lesson 03-02). The left half is a chain of two links (lesson 03-04); the right half chains the left half with the third link.
- `dvd_four_links` is an arrow with four inputs, so its proof is a function of four proofs. `Nat.dvd_trans` joins two links into one; join three times.
- `pow_ten_false` and `thirteen_false` are equations about a computation on fixed values (lesson 03-01).

### 03-gate hint 3

First moves: `even_twenty` is `by trivial`. `even_add_six` starts `fun h =>`. `dvd_both` is a pair `⟨_, _⟩` whose left half starts `Nat.dvd_trans hab`, and whose right half is `Nat.dvd_trans` of the left half and `hcd`. `dvd_four_links` starts `fun h1 h2 h3 h4 =>`, and its innermost link is `Nat.dvd_trans h1 h2`. The two false claims are each one tactic inside `by`. Order matters in `Nat.dvd_trans`: the link that starts at `a` comes first (lesson 03-04).

### 03-gate hint 4

The reference solution is `solutions/chapters/03-statements-are-types/gate/ParityClaims.lean`. Before you open it, run `./prove check --gate 03` and read which theorem and which check the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

### 03-gate-twin hint 1

The twin asks for the same six proofs as the primary gate, about lists. `flags_paired`: this command line comes in pairs. `paired_add_three`: three more pairs in front keep a paired list paired. `batch_both`: the batch size divides the record count, and it divides the daily quota. `batch_four_links`: four links of a chain that ends at the record count. `reverse_false` and `take_false`: show that a claim's decision procedure answers `false`.

### 03-gate-twin hint 2

`Paired` is built like `IsEven`, with lists in place of numbers: it peels two items at a time. So the plan per theorem is the primary gate's (its hint 2). `flags_paired` unfolds to `True`, three steps down. `paired_add_three` is an arrow whose two sides become the same statement once Lean unfolds `Paired` three times. `batch_both` and `batch_four_links` never look inside `records`: `records.length` is a number like any other, and `Nat.dvd_trans` joins two links (lesson 03-04). The two false claims are equations about a computation on fixed values (lesson 03-01).

### 03-gate-twin hint 3

First moves: `flags_paired` is `by trivial`. `paired_add_three` starts `fun h =>`. `batch_both` is a pair `⟨_, _⟩` whose left half starts `Nat.dvd_trans hb`, and whose right half is `Nat.dvd_trans` of the left half and `hq`. `batch_four_links` starts `fun h1 h2 h3 h4 =>`, and its innermost link is `Nat.dvd_trans h1 h2`. The two false claims are each one tactic inside `by`.

### 03-gate-twin hint 4

The reference solution is `solutions/chapters/03-statements-are-types/gate/twin/ListClaims.lean`. Before you open it, run `./prove check --gate 03 --twin` and read which theorem and which check the report names.

### 03-gate paper rubric

**Which two claims are false (the prediction in `NOTES.md`).** Claim 5: two to the tenth power is 1024, not 1000; the round number is the trap, since 1024 bytes is often called "a kilobyte". Claim 6: 13 does not divide 1000, since 13 · 76 = 988 leaves a remainder of 12; the trap is that 13 divides 1001 = 7 · 11 · 13. If you picked a true claim as false, check claim 2 against the definition of `IsEven` (it peels 2 at a time, so `n + 6` is three steps from `n`) and claim 3 against the definition of "divides".

**A complete answer to part 1.** The blanks, in order: `c ∣ d`; `a · k`; `b · m`; associativity of multiplication; `k · m`; `c · n`; `(a · (k · m)) · n`; `(k · m) · n`; "`a ∣ d`"; "`a ∣ c` and `a ∣ d`".

**A complete paper proof (part 1) contains these four parts.** If one is missing, reread the section "A paper proof, graded" of lesson 03-04, which grades a proof with the same four parts, then rewrite that part.

1. It states its assumptions: `a ∣ b`, `b ∣ c` and `c ∣ d`, for natural numbers `a`, `b`, `c` and `d`.
2. It unpacks the definition: `b = a · k`, `c = b · m` and `d = c · n` for natural numbers `k`, `m` and `n`, each with its own name. (Using one letter for two of them is a real error: it claims they are the same multiple.)
3. It justifies each step: putting `a · k` in place of `b`, then regrouping by associativity of multiplication, `(a · k) · m = a · (k · m)`, so `c = a · (k · m)`, which is `a ∣ c`. For the second half it reuses that result: `d = c · n = (a · (k · m)) · n = a · ((k · m) · n)`, associativity again, so `a ∣ d`.
4. It ends with the claim, both halves: `a ∣ c`, and `a ∣ d`.

**Part 2.** `Nat.dvd_trans` does the whole middle of each half (unpacking both links, substituting, regrouping, packing the product back into "divides") in one step, from two links in order. The second half applies it again, to the first half and `hcd`, as the paper proof reuses `c = a · (k · m)`. In Lean you did not write the witnesses `k`, `m` and `n` or the associativity steps; the library fact carries them.

**Part 3.** `13 ∣ 1000` is `∣` on two fixed numbers, for which the library ships a decision procedure: it computes the answer, and `decide` keeps the proof of that answer. `a ∣ c` mentions free variables, and no computation can try every natural number; the message in `demos/DecideNeedsNumbers.lean` says the goal must not contain free variables. The paper proof argues once for every `a`, `b` and `c` at the same time, which is what a decision procedure cannot do.

**A weak answer:** "b = ak, c = bk, so c = a·k·k. So a divides c, and the same way a divides d. decide fails because the numbers are too big."

**Why it is weak:** one letter for both multiples proves a different, narrower claim; the regrouping step has no reason; "the same way" hides the second half, which needs the first half as a link; and `decide` fails because of the variables, not because of the size of the numbers.

### 03-gate-twin paper rubric

**Which two claims are false (the prediction in `NOTES.md`).** Claim 5: reversing `[3, 1, 2]` gives `[2, 1, 3]`; `[2, 3, 1]` is a rotation, not a reversal. Claim 6: the first three items of `[1, 2, 3, 4]` are `[1, 2, 3]`; `take 3` counts across the join, it does not stop at the end of the first list.

**A complete answer to part 1.** The blanks, in order: `n ∣ quota`; `batch · k`; `page · m`; associativity of multiplication; `k · m`; `n · q`; `(batch · (k · m)) · q`; `(k · m) · q`; "`batch ∣ quota`"; "`batch ∣ n` and `batch ∣ quota`". The programmer's question: the quota is `(k · m) · q` whole batches.

**A complete paper proof (part 1) contains these four parts.** If one is missing, reread the section "A paper proof, graded" of lesson 03-04, which grades a proof with the same four parts, then rewrite that part.

1. It states its assumptions: `batch ∣ page`, `page ∣ n` and `n ∣ quota`, for natural numbers `batch`, `page`, `n` and `quota`.
2. It unpacks the definition: `page = batch · k`, `n = page · m` and `quota = n · q`, with three different names.
3. It justifies each step: putting `batch · k` in place of `page`, then regrouping by associativity, so `n = batch · (k · m)`, which is `batch ∣ n`. For the second half it reuses that: `quota = (batch · (k · m)) · q = batch · ((k · m) · q)`. In a programmer's words: the records fill `m` pages of `k` batches each, and the quota is `q` copies of the records.
4. It ends with the claim, both halves: `batch ∣ n`, and `batch ∣ quota`.

**Part 2.** `Nat.dvd_trans` does the unpacking, substituting and regrouping in one step; the second half applies it again, to the first half and `hq`. The proof needs only the number `records.length`, because "divides" is a statement about numbers; what the records hold never enters it.

**Part 3.** The reverse claim is an equation between fixed lists of numbers, for which the library ships a decision procedure, so `decide` computes the answer. `batch ∣ records.length` mentions variables, and no computation can try every batch size and every list; the paper proof argues for all of them at once.

**A weak answer:** "page = batch·k, n = page·k, so batch divides n, and the quota too. decide fails on lists."

**Why it is weak:** one letter for both multiples narrows the claim; there is no regrouping step, and the second half is asserted without the link through `n`; and `decide` does work on claims about fixed lists (claims 5 and 6), so lists are not the reason.
