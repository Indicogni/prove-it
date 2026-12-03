<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 21 · Invariants in types

Four hints for every exercise, the review, both AI items and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names where the needed fact lives (a hypothesis named by `if h :`, a `.property`, an `.isLt`, a proof field) and the move that brings it out.
- **Hint 3** gives the first line or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 21-01 · Bounds are propositions

### 21-01-ex1 hint 1
`fieldOr fields i fallback` is the field at index `i` when the line has one, and `fallback` otherwise. The read must be the plain `fields[i]`, with no `!` and no `?`, so Lean must find a proof of `i < fields.size` where the read happens.

### 21-01-ex1 hint 2
The check and the read have to be connected. A plain `if i < fields.size` decides the bound and forgets it, and the read then fails with "failed to prove index is valid". An `if` that names its proof puts `h : i < fields.size` into the `then` branch, and the read finds it there. The five evaluations are closed statements: once the definition is right, both sides compute to the same string. In `portOf_default_or_field`, `portOf` hides `portField fields` inside its `match`, so plain `cases portField fields` changes nothing that `simp` can use: the split must leave an equation behind, as `if h :` leaves a proof.

### 21-01-ex1 hint 3
The body starts `if h : i < fields.size then`. Each evaluation is proved by `rfl`. The last theorem is `cases h : portField fields with`, then `| none => simp [portOf, h]` and `| some p => simp [portOf, h]`.

### 21-01-ex1 hint 4
The full solution is `solutions/chapters/21-invariants-in-types/exercises/01-ex1-the-field-or-a-default/FieldOr.lean`.

### 21-01-ex2 hint 1
Three facts about round robin. An empty pool never answers. A pool with a backend always answers something. And once every backend has had one request, the next round starts again from the first: request `n + backends.size` goes to the backend request `n` went to, when `n` is below the size.

### 21-01-ex2 hint 2
Each proof starts by replacing `pick` by its body, then removing the `if` with a fact that says which branch is taken. For the empty pool, the check `0 < #[].size` fails, and Lean can compute that on its own. For the other two, `simp` takes the `then` branch when you give it a proof of `0 < backends.size`; `pick_second_round` has no such hypothesis, so derive one from `h` first. Then the index `(n + backends.size) % backends.size` has to become `n`, and it sits inside a read that carries a proof about it: `rw`, and every suggestion `rw?` makes there, fails with "motive is not type correct" (lesson 21-01, "Rewriting inside a read"), while `simp` rewrites the index and its proof together. `simp` already knows that adding the divisor leaves a remainder unchanged; the fact it needs from you is that a number below the divisor is its own remainder. Find its name with `exact?` on a standalone `have`.

### 21-01-ex2 hint 3
`pick_empty` is `rfl`. `pick_some` starts `unfold pick`. `pick_second_round` starts `unfold pick`, then `have hpos : 0 < backends.size := by omega`; the remainder lemma is `Nat.mod_eq_of_lt`, and it goes into one `simp` call with `hpos`, applied to `h`.

### 21-01-ex2 hint 4
The full solution is `solutions/chapters/21-invariants-in-types/exercises/01-ex2-round-robin/RoundRobinCore.lean`.

### 21-01-st hint 1
Put the cursor at the end of the `split` line, the one that ends `-- @at r2`, and read both goals. Each has one hypothesis that the goal before `split` did not have. Compare its name and its type in the two goals.

### 21-01-st hint 2
`split` does not reuse the name `h` from the definition of `statusOr`: it gives the new hypothesis a name with a mark after it, which you cannot type in a proof. In the second goal the check failed, so its hypothesis says the opposite of the check. Then look for the hypothesis that says how many fields the line has. To use the new hypothesis by name, rename it first.

### 21-01-st hint 3
The name is the letter `h` followed by the mark `✝` (typed `\dag`). The second case starts `next h =>`; then `exact absurd (has_index_two hs) h`.

### 21-01-st hint 4
The protected answers are in `solutions/chapters/21-invariants-in-types/exercises/01-st-the-fact-split-names/ANSWERS.toml`, and the full proof in `SplitNames.lean` beside it.

### 21-01 check your explanation
**A good answer, for 21-01-ex2 (round robin):**

- *What I proved, and why the statement says what I meant:* "An empty pool never answers; a pool with at least one backend always answers; and request `n + backends.size` goes to the same backend as request `n` when `n` is below the size, so the second round repeats the first. The last statement says `some backends[n]`, and that read needs `h` in the statement itself, which is also the condition under which 'the same backend as in the first round' makes sense."
- *Which hypothesis or definition, if changed, breaks it:* "Without `h` in `pick_some`, the pool may be empty and `pick` returns `none`, so the statement is false. Without `h` in `pick_second_round`, the statement does not even compile, because `backends[n]` has no proof. In `pick`, dropping the name `h` from the `if` leaves the proof term `Nat.mod_lt n h` pointing at nothing: Lean reports 'Unknown identifier `h`' (`pickNoName` in `demos/DropTheProof.lean`). Dropping `'(Nat.mod_lt n h)` instead gives 'failed to prove index is valid', with `h` in the context (`pickStuck` in `demos/RoundRobin.lean`)."
- *What this proof does not establish:* "Anything about health checks, weights, retries, or a pool that changes between two requests; nothing about the real server that runs this choice. The witness checks one pool of two backends."

**A weak answer:** "Round robin is proved safe: it can never read out of bounds."

**Why it is weak:** the read in `pick` is in bounds by construction, because Lean refused to compile it without a proof; no theorem in the exercise is needed for that. The answer does not name what the three theorems state, which hypothesis each one needs, or what they leave out. "Safe" also claims more than the statements say: they are about which backend is chosen, not about the system that sends the request.

## 21-02 · Subtypes

### 21-02-ex1 hint 1
`shardOf key shards` is the shard that stores `key`: the remainder when `key` is divided by the shard count. `shardOf_lt` says that remainder is always below the count. `kills_17` says key 17 with five shards lands on shard 2.

### 21-02-ex1 hint 2
`shards` is a pair, a number and a proof that it is positive: `.val` takes the number out, `.property` the proof. A remainder is below the divisor when the divisor is positive; lesson 21-01 used the library lemma for that in round robin, and it needs exactly the proof that `shards` carries. `kills_17` is a closed statement: once the definition is right, both sides compute to the same number.

### 21-02-ex1 hint 3
The body is `key % shards.val`. `shardOf_lt` is one line, `exact Nat.mod_lt key shards.property`. `kills_17` is `rfl`.

### 21-02-ex1 hint 4
The full solution is `solutions/chapters/21-invariants-in-types/exercises/02-ex1-a-shard-count-above-zero/ShardMod.lean`.

### 21-02-ex2 hint 1
`port_eq`: two ports whose numbers are equal are the same port. `parse_roundtrip`: give the parser a port's own number, and it returns that port. `parse_injective`: if parsing `m` and parsing `n` both gave the port `p`, then `m` and `n` are the same number.

### 21-02-ex2 hint 2
`port_eq`'s goal is about ports, and `h` is about numbers, so `rw [h]` finds nothing to replace; one tactic turns a goal about two subtype values into a goal about their `.val` parts. `parse_roundtrip`: unfold the parser; the check it makes is a fact the port already carries in its `.property`, and `simp` takes the right branch when you give it that fact. `parse_injective`: each hypothesis says which number `p` carries, but only after you open the parser; state that once as a helper lemma, the lab's `parse_val`, and use it on `hm` and on `hn`.

### 21-02-ex2 hint 3
`port_eq` is `ext` then `exact h`. `parse_roundtrip` is `unfold Port.parse?` then `simp [p.property]`. For the helper, copy the statement of `parse_val` from `examples/PortCheck.lean` into the `helpers` region and prove it as the lab does (`unfold … at hp`, `split at hp`, `simp at hp`, `subst hp`, `rfl`, and `contradiction` in the second case). Then `parse_injective` starts `have hm' := parse_val m p hm`.

### 21-02-ex2 hint 4
The full solution is `solutions/chapters/21-invariants-in-types/exercises/02-ex2-parse-a-port/PortRoundTrip.lean`.

### 21-02-st hint 1
Put the cursor at the end of the `subst h` line, the one that ends `-- @at q1`, and compare the hypotheses with the line before: one variable and one hypothesis are gone. Then go to the `split` line, `-- @at q3`, and read the second goal, the one tagged `isFalse`.

### 21-02-st hint 2
`subst h` removes the variable that the equation `h` defines: the one that stands alone on a side of `h`. Every place that mentioned it now shows the other side. In the `isFalse` case the check failed, so its new hypothesis says the opposite of the check. The port `p` carries a proof of the check itself in one of its two fields, so the case cannot happen; `contradiction` does not see that proof, because it is inside `p`, not a hypothesis.

### 21-02-st hint 3
The variable that disappears is the number. The second case starts `next hBig =>`, then `exact absurd p.property hBig`. (`omega` is refused here: it would close the case without the name.)

### 21-02-st hint 4
The protected answers are in `solutions/chapters/21-invariants-in-types/exercises/02-st-what-subst-removed/ANSWERS.toml`, and the full proof in `SubstSteps.lean` beside it.

### 21-02 check your explanation
**A good answer, for 21-02-ex2 (parse a port):**

- *What I proved, and why the statement says what I meant:* "Two ports with the same number are equal; parsing a port's own number returns that port; and two numbers that parse to the same port are equal. Together they say that `Port.parse?` neither invents nor merges ports: every port comes back from its own number, and no two numbers share a port. Equality of ports needs only equal numbers, because the proof parts of two ports never differ."
- *Which hypothesis or definition, if changed, breaks it:* "Without `h`, `port_eq` is false: 80 and 443 are different ports. Without `hm` or `hn`, `parse_injective` has nothing linking `m` or `n` to `p`. If `Port` were written with `def` instead of `abbrev`, `ext` would find no rule for it. If the parser clamped large numbers to 65535 instead of returning `none`, `parse_injective` would be false: 70000 and 80000 would both give the port 65535."
- *What this proof does not establish:* "How the number was read from the config text, whether 65536 is the right limit for the protocol, or anything about the socket that listens on the port. The witnesses check a few ports only."

**A weak answer:** "I proved the port parser is correct."

**Why it is weak:** "correct" names no statement. The answer does not say which three facts were proved, which hypothesis each one needs, or that the theorems are about `Port.parse?` on numbers, not about reading a config file.

## 21-03 · `Fin` and indices

### 21-03-ex1 hint 1
Write the slot before `cur`: the slot with number one less, or, when `cur` is slot 0, the last slot of the buffer, number `cap - 1`. The result is a `Fin cap`, so whatever you return must come with a proof that its number is below `cap`.

### 21-03-ex1 hint 2
Copy the shape of `nextSlot` from the doc comment: an `if` that names its proof (lesson 21-01) on whether `cur` is past slot 0, and in each branch a pair `⟨number, proof⟩`. The proofs are arithmetic about `cur.val` and `cap`; `omega` reads `cur.val` as a number and knows it is below `cap`. One branch needs `hCap`. The literal `0` is not a value of every `Fin cap` (the lesson's read-the-error).

### 21-03-ex1 hint 3
The body starts `if h : 0 < cur.val then ⟨cur.val - 1, by omega⟩ else`. Each evaluation is closed by `rfl`.

### 21-03-ex1 hint 4
The full solution is `solutions/chapters/21-invariants-in-types/exercises/03-ex1-the-previous-slot/PrevSlot.lean`.

### 21-03-ex2 hint 1
`nextSlot_last`: from the last slot, the next slot is slot 0. `same_shard`: two keys whose remainders are equal give the same shard. `reported_le`: what holds for every length as a signed integer holds for it as a natural number. `reported_frames`: a bound on the cast of each sum is the same bound on the sum of the casts.

### 21-03-ex2 hint 2
`nextSlot_last` is the worked `nextSlot_wraps` run the other way: `unfold`, then `split`; one branch clashes with `hLast`, and the other is already the pair in the goal. `same_shard` is an equation between `Fin` values: the lesson's two lemmas turn an equation between their numbers into one between the values. `reported_le` is a job for a cast tactic, because `omega` does not use a `∀` hypothesis. In `reported_frames` the cast sits outside the sum in `h` and on the parts in the goal: move it inward in `h`, the direction of the lesson's `batch_header`.

### 21-03-ex2 hint 3
`nextSlot_last`: after `unfold nextSlot` and `split`, the cases close by `omega` and `rfl`. `same_shard` is `exact Fin.ext h` (or `exact Fin.val_inj.mp h`). `reported_le` is `exact_mod_cast h`. `reported_frames` is `push_cast at h`, then `exact h`.

### 21-03-ex2 hint 4
The full solution is `solutions/chapters/21-invariants-in-types/exercises/03-ex2-wrap-and-shard/RingAndShard.lean`.

### 21-03-st hint 1
Each answer is text you copy from a proof state: put the cursor at the end of the anchored line and read the Infoview. For the GAP: in the second case, show that `cur` was the last slot.

### 21-03-st hint 2
Lean writes the number inside a `Fin` value with the cast arrow. `split at hWrap` adds the check of the `if` in each case, as it did in lesson 21-01, under a name you cannot type. `cur.isLt` is the proof stored inside `cur` (the second field that `#print Fin` lists).

### 21-03-st hint 3
The answers to 1, 2 and 5 all start with `↑cur`. The GAP is one tactic: the context holds `¬↑cur + 1 < cap` and `↑cur < cap`, which is linear arithmetic.

### 21-03-st hint 4
The full solution is `solutions/chapters/21-invariants-in-types/exercises/03-st-where-the-cast-went/WrapStates.lean`, and the protected answers are in `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 21-03 check your explanation
**A good answer, for 21-03-ex2 (wrap and shard):**

- *What I proved, and why the statement says what I meant:* "From the last slot the cursor goes to slot 0; keys with equal remainders share a shard; lengths at most the capacity as `Int` are at most the capacity as `Nat`; and a bound on each frame's cast size is the same bound on the cast payload plus the cast header. The first is stated with `cur.val + 1 = cap`, which is what 'last slot' means for a `Fin cap`. The second compares `Fin` values, and two of them are equal exactly when their numbers are."
- *Which hypothesis or definition, if changed, breaks it:* "Without `hLast` the first theorem is false for every slot but the last. If `shardOf` used `key / n`, `h` would no longer be about the numbers in the goal. Without `hCap` the pair `⟨0, hCap⟩` could not even be written."
- *What this proof does not establish:* "Nothing about what the slots hold, two writers moving the cursor at once, how keys are hashed, or whether the monitoring API reports the right numbers; and nothing about how a `Fin` value is stored."

**A weak answer:** "I used `Fin.ext` and `exact_mod_cast` and it worked."

**Why it is weak:** it names tactics, not claims; it does not say which hypothesis each theorem needs, or what the casts connect.

## 21-04 · Structures that carry invariants

### 21-04-ex1 hint 1
`Split.shift s d` is one step of the release: when the stable version has at least `d` basis points, the new split has `d` fewer on the stable side and `d` more on the canary side; otherwise it is `s` itself. The new split is a new value, so it needs its own proof that its shares add up to 10000.

### 21-04-ex1 hint 2
The proof of the new `total` needs two facts in the context: the old split's sum, which lives in the field `s.total`, and the fact that `d` is at most `s.stable`, without which `s.stable - d` stops at zero and the sum breaks. The second fact comes from an `if` that names its proof (lesson 21-01), exactly as in `Split.ofCanary?`. The `else` branch can return `s` unchanged: its proof already exists.

### 21-04-ex1 hint 3
The body starts `if h : d ≤ s.stable then { stable := s.stable - d, canary := s.canary + d, total := by … } else s`. The proof after `by` is `have := s.total` and then `omega`, separated by `;` or on two lines. Each evaluation is `rfl`.

### 21-04-ex1 hint 4
The full solution is `solutions/chapters/21-invariants-in-types/exercises/04-ex1-shift-the-traffic/ShiftTraffic.lean`.

### 21-04-ex2 hint 1
`xs.append ys` is the pool with the backends of `xs` first, then those of `ys`, and it must again be a `NonEmptyList`: a `head` and a `tail`. Then: listing the merged pool is joining the two lists; its length is the sum of the two lengths; and it is longer than `xs` alone.

### 21-04-ex2 hint 2
The head of the merged pool is the head of `xs`; everything else goes in the tail, and `ys.toList` gives all of `ys` as a plain list. With that definition, `toList_append` holds by computation. For the length, rewrite with `toList_append` and let `simp` count. The last theorem needs the fact that `ys` has at least one backend, which `omega` cannot see in the type of `ys`: prove the supplied lemma `toList_length_pos` (the shape lesson 21-04 shows as `length_pos` in `examples/BackendPool.lean`) and bring it into the context with `have`.

### 21-04-ex2 hint 3
`NonEmptyList.append` starts `{ head := xs.head, tail := xs.tail ++`. The kills and `toList_append` are one tactic each, the one for closed computations. `length_append` starts `rw [toList_append]`. `toList_length_pos` starts `unfold NonEmptyList.toList`; `length_lt_append` starts `have := toList_length_pos ys`.

### 21-04-ex2 hint 4
The full solution is `solutions/chapters/21-invariants-in-types/exercises/04-ex2-a-pool-never-empty/PoolNeverEmpty.lean`.

### 21-04-st hint 1
Run the check of `demos/OmegaWithoutField.lean` and find the lines after `where`: each names one number `omega` reasons about. Then put the cursor at the end of the line that ends `-- @at f1` in `OmegaField.lean` and compare the context with the one on the line before it.

### 21-04-st hint 2
`omega` works over the integers, so it shows each natural number with the cast mark of lesson 21-03 in front. Without the `have`, nothing in the context links `s.canary` to anything, so `omega` knows only that it is at least zero. The `have` adds one hypothesis named `this`; its type is the type of the field it came from, written for `s`.

### 21-04-st hint 3
The type of `this` is the field's statement with `s.` in front of each share. For `canary_eq`, use the same two lines as `canary_le`: `have := s.total`, then `omega`.

### 21-04-st hint 4
The protected answers are in `solutions/chapters/21-invariants-in-types/exercises/04-st-the-field-omega-needs/ANSWERS.toml`, and the full proof in `OmegaField.lean` beside it.

### 21-04 check your explanation
**A good answer, for 21-04-ex2 (a pool never empty):**

- *What I proved, and why the statement says what I meant:* "Merging two backend pools lists the first pool's backends, then the second's (`toList_append`); the merged pool has as many backends as both together (`length_append`); and merging always adds at least one backend (`length_lt_append`). The last one is the point of the type: for plain lists it is false, because the second list may be empty."
- *Which hypothesis or definition, if changed, breaks it:* "If the pool were a `List`, `length_lt_append` would fail for an empty second pool. If my `append` dropped `ys.head`, the kills would catch it, and the length theorem would be false. The helper `toList_length_pos` holds only because `NonEmptyList` has no empty value."
- *What this proof does not establish:* "That the addresses are distinct, reachable or healthy, or that the merge keeps any order the service relies on beyond 'first pool first'. Nothing about the configuration the pools are loaded from."

**A weak answer:** "I proved the backend pool is never empty, so the service can never crash."

**Why it is weak:** "never empty" is not proved; it holds by construction, because the type has no empty value, and the theorems are about `append`. "Can never crash" claims something about a running service that no statement here mentions.

## 21-05 · Inside or beside the type

### 21-05-ex1 hint 1
`Pool.release` hands back a pool with one connection fewer in use. A pool is a count together with a proof that the count is at most `cap`, so your definition must return both: the new count, and a proof that it fits.

### 21-05-ex1 hint 2
Build the pool with `⟨count, proof⟩`. The count is `p.inUse - 1`. For the proof, write `by` and prove `p.inUse - 1 ≤ cap`. The old pool's proof `p.fits` says `p.inUse ≤ cap`; once it is in the context, the rest is arithmetic on `Nat`, where `0 - 1` is `0`.

### 21-05-ex1 hint 3
The proof part is `by` followed by `have hp := p.fits` and then `omega`, each on its own line. The two kills are each `rfl`.

### 21-05-ex1 hint 4
The full solution is `solutions/chapters/21-invariants-in-types/exercises/05-ex1-release-a-connection/ReleaseInside.lean`. Compare it with `Pool.release` in `examples/PoolInside.lean`.

### 21-05-ex2 hint 1
`acquire_none_of_zero`: a pool with no room at all never hands out a connection, whatever pool `p` you start from. `acquire_zero`: the same, beside the type, for any count. `dropOldest_room`: if the window holds at least one message, then after the oldest is dropped there are fewer than `cap` left, so a new message fits.

### 21-05-ex2 hint 2
In the first theorem, `cap` sits in the type of `p`, so `rw [h]` cannot replace it (lesson 21-05, "Inside: rewriting a value the type mentions"). `subst h` replaces `cap` by `0` everywhere at once; then open `Pool.acquire` and remove its `if`, whose check `p.inUse < 0` cannot hold. In the third, take `r` apart into its list and its proof in one step, one case per shape of the list: the empty case clashes with `h`, and in the other the proof `hfits` talks about `oldest :: rest`, the list `dropOldest'` drops from.

### 21-05-ex2 hint 3
`acquire_none_of_zero` starts `subst h`, then `unfold Pool.acquire`. `acquire_zero` starts `unfold acquire`. `dropOldest_room` starts `rcases r with ⟨_ | ⟨oldest, rest⟩, hfits⟩`. In the first case `h` contradicts itself. In the second, `hfits` speaks of the length of `oldest :: rest`, which `omega` cannot read until `simp at hfits` has rewritten it in terms of `rest.length`.

### 21-05-ex2 hint 4
The full solution is `solutions/chapters/21-invariants-in-types/exercises/05-ex2-a-pool-with-no-room/NoRoom.lean`.

### 21-05-ex3 hint 1
`acquire_agrees`: both versions of `acquire` succeed or fail together, and when they succeed they agree on the new count. `release_agrees`: both versions of `release` give the same count. `acquire_fits_of_pool`: when the count comes from a real pool, whatever `acquire` hands back fits.

### 21-05-ex3 hint 2
For the first, open both definitions; each has an `if` on the same check, `p.inUse < cap`, so one `split` gives one case per outcome, and in each case both sides compute. For the third, the beside version knows nothing about the bound, but the inside version does: `acquire_agrees` turns a statement about `acquire cap p.inUse` into one about `p.acquire`, and every pool that comes out of `p.acquire` carries `fits`.

### 21-05-ex3 hint 3
`acquire_agrees` is `unfold Pool.acquire acquire`, then `split <;> simp_all`. `release_agrees` is `rfl`. `acquire_fits_of_pool` starts `rw [← acquire_agrees] at h`, then `simp at h`, which leaves "there is a pool `q` with `p.acquire = some q` and `q.inUse = next`"; take it apart with `obtain ⟨q, _, rfl⟩ := h`.

### 21-05-ex3 hint 4
The full solution is `solutions/chapters/21-invariants-in-types/exercises/05-ex3-two-pools-agree/PoolsAgree.lean`.

### 21-05-st hint 1
Put the cursor at the end of the `rw [h] at pool` line, the one that ends `-- @at r1`, and read the context from the top. Count the hypotheses whose type is a `Pool`, and look at which of them the goal names.

### 21-05-st hint 2
`rw … at pool` builds a new hypothesis with the rewritten type; the old one stays when the goal still mentions it, under a name with a mark that you cannot type (lesson 07-03). To use the old pool you must name it first: lesson 11-06 has the tactic that names inaccessible hypotheses. Then its proof `fits` says its count is at most `cap`, and `h` says `cap` is 3.

### 21-05-st hint 3
The second and third answers are the two types of pool in the context, and the tactic is `rename_i`. The proof continues `rename_i old`, then `subst h`, then `exact old.fits`. If you run `subst h` without naming the old pool first, read the context after it before you write `exact`: the names may not sit where they did.

### 21-05-st hint 4
The full solution is `solutions/chapters/21-invariants-in-types/exercises/05-st-two-pools-named-pool/NamedPool.lean`, and the protected answers are `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 21-05 check your explanation
**A good answer, for 21-05-ex2 (a pool with no room):**

- *What I proved, and why the statement says what I meant:* "A pool configured with capacity 0 never hands out a connection, once with the bound inside the type (`Pool 0`) and once on plain counts; and dropping the oldest message from a non-empty window leaves room for one more. The first statement quantifies over every pool `p : Pool cap` with `cap = 0`, which is what 'any pool with no room' means."
- *Which hypothesis or definition, if changed, breaks it:* "Without `h : cap = 0` the first theorem is false: a pool of three with two in use hands one out. Without `h : r.events ≠ []` the third is false for an empty window when `cap` is 0. If `dropOldest'` matched on `r.events` instead of `r`, its own proof would not go through (`demos/MatchForgets.lean`)."
- *What this proof does not establish:* "That the service never configures a pool of size 0, that the real pool library behaves like `Pool.acquire`, or anything about two requests at once: the model counts connections and has no time."

**A weak answer:** "I used subst and simp, and rcases on the window, and omega finished."

**Why it is weak:** it lists moves, not claims. It does not say why `subst` was needed (the capacity sits in the type of `p`), which hypothesis each theorem needs, or what the model leaves out.

## 21-mx · Mixed

### 21-mx hint 1
`le_maxOf`: every weight in the pool is at most `maxOf`. `maxOf_mem`: `maxOf` is itself one of the weights. `maxOf xs` is `maxFrom xs.head xs.tail`, so both are facts about `maxFrom` with a particular start and list.

### 21-mx hint 2
Prove the general facts about `maxFrom acc l` first, by induction on `l`, as lemmas in the `helpers` region: the result is at least `acc` and at least every item of `l`; and the result is `acc` or an item of `l`. The start `acc` changes at every step of the scan, so the induction hypothesis must hold for every start (lesson 08-04). In the step, `rw [maxFrom]` exposes the `if`, `split` takes it apart, and membership in `y :: ys` splits into "equal to `y`" or "in `ys`" (lesson 09-02).

### 21-mx hint 3
State `theorem le_maxFrom (l : List Nat) (acc : Nat) : acc ≤ maxFrom acc l ∧ ∀ x ∈ l, x ≤ maxFrom acc l` and `theorem maxFrom_mem (l : List Nat) (acc : Nat) : maxFrom acc l = acc ∨ maxFrom acc l ∈ l`. Both start `induction l generalizing acc with`. In the `cons y ys ih` case: `rw [maxFrom]`, `split`, then `next hy =>` in each branch, with `ih y` in the first and `ih acc` in the second. `List.mem_cons.mp hx` splits a membership in `y :: ys`.

### 21-mx hint 4
The full solution is `solutions/chapters/21-invariants-in-types/exercises/mx-the-largest-weight/PoolMax.lean`.

## 21-review · The rollout split

### 21-review hint 1
The type `Split` promises that the two shares add up to all traffic, 10000 basis points. The teammate's `Split.ofPercent` never proves that promise; its proof field is `sorry`. Your job is to find out whether the promise is true for every percentage the function accepts, and to make the function keep it, with the agreed rule above 100 percent: all traffic to the canary.

### 21-review hint 2
Two tools point at the problem before you read the arithmetic. `./prove axioms` on the file lists `sorryAx` for the teammate's theorem, whose own proof is one `rfl`: the axiom check follows the definition into its proof field. The linter says the teammate's `h` is never used. Then try `p = 150` by hand: what is `10000 - 150 * 100` on `Nat`, and what is the canary share? Lesson 21-04 (`demos/SorryField.lean`) shows what Lean does with such a split.

### 21-review hint 3
Replace the `sorry` with `by omega` once, and read the counterexample `omega` reports: it is the range of `p` where the claim is false. The fix starts `if h : p ≤ 100 then`, so that `h` is in scope for `omega` in the `then` branch, and the `else` branch builds the agreed split with `total := rfl`. The teammate's theorem then starts with `unfold Split.ofPercent` and closes with `simp [h]`; the kills are `rfl`.

### 21-review hint 4
The fixed file is `solutions/chapters/21-invariants-in-types/review/RolloutPercent.lean`, and the model review comment is `solutions/chapters/21-invariants-in-types/review/REVIEW-ANSWER.md`.

## 21-ai1 · A `Fin` index instead of `!`

### 21-ai1 hint 1
The message makes four claims: no `!` remains, every index obligation is discharged by a proof, there is no `sorry`, and the code depends only on the standard axioms. Check each with a tool or by reading, then prove three facts about `route`: an empty pool gets `none`, any other pool gets `some`, and the backend is the one the old code picked.

### 21-ai1 hint 2
For each read, find where its proof comes from: `backendAt` reads with `i : Fin backends.size`, whose bound is part of the value (lesson 21-03); `route` builds the `Fin` from `Nat.mod_lt n h`, and `h` comes from `if h :` (lesson 21-01). `./prove axioms` answers the last two claims. In the proofs, unfold `route` and remove the `if` with what you know about the pool's size.

### 21-ai1 hint 3
`route_empty` and the kills are computations (`rfl` or `decide`). `route_some` is `unfold route` then `simp [h]`. For `route_agrees`, `unfold route backendFor backendAt` then `simp [h]` leaves the proved read on the left and the read with `!` of the same index on the right; `exact?` on that goal finds `getElem!_pos`, used the other way round: `exact (getElem!_pos _ _ _).symm`. (Rewriting first with `rw [getElem!_pos backends (n % backends.size) (Nat.mod_lt n h)]`, then `simp [h]`, also works.)

### 21-ai1 hint 4
The full solution is `solutions/chapters/21-invariants-in-types/ai/1-get-bang/RouteCheck.lean`, and the verdict with its evidence is `solutions/chapters/21-invariants-in-types/ai/1-get-bang/ANSWER.md`.

## 21-ai2 · "Safe: it compiles"

### 21-ai2 hint 1
The message says the read can never go out of range because the file compiles. Find out what `statusOf` answers for a log line with fewer than three fields. If it compiles and still answers something on such a line, the read was never checked at compile time.

### 21-ai2 hint 2
`fields[2]!` is the reader that checks while the program runs (lesson 09-06), and out of range it returns the default value of the element type. Evaluate `statusOf #["GET"]` in a scratch file and read both what it prints and what it returns. For the fix you name in your verdict, the plain read `fields[2]` needs `2 < fields.size` in scope; an `if` that names its proof puts it there (lesson 21-01).

### 21-ai2 hint 3
`statusOf_short` is a computation: `decide` proves it. The fix to name in your verdict is lesson 21-01's `statusOr`, which starts `if h : 2 < fields.size then fields[2] else`.

### 21-ai2 hint 4
The full solution is `solutions/chapters/21-invariants-in-types/ai/2-bang-is-safe/StatusCheck.lean`, and the verdict with its evidence is `solutions/chapters/21-invariants-in-types/ai/2-bang-is-safe/ANSWER.md`.

## 21-gate · A job queue with its capacity in its type

### 21-gate hint 1
Every value of `BoundedQueue cap` carries a proof that its list has at most `cap` jobs, so `push` and `pop` must supply that proof for each queue they build. `push` adds at the back and refuses a full queue; `pop` takes from the front and refuses an empty one. `Full` says when there is no room left, for every queue, without naming particular ones. The theorems then say how the size moves and when `push` refuses.

### 21-gate hint 2
In `push`, the new queue's proof needs the fact that there was room, so decide it with an `if` that names its proof (lesson 21-01): a plain `if` leaves `omega` without the fact. In `pop`, match on the queue itself, list and proof together (lesson 21-05): matching on `q.items` alone leaves the proof about `q.items` unrelated to the tail you got. In the theorems, open the definition with `unfold`, at `h` when the hypothesis mentions it, then `split at h` or `simp`; take a queue apart with `rcases q with ⟨_ | ⟨x, rest⟩, hf⟩`.

### 21-gate hint 3
`push` starts `if h : q.items.length < cap then some { items := q.items ++ [job], fits := by`; the length of an append has to be simplified before `omega` can use `h`. `pop` starts `match q with` and has a row for `⟨[], _⟩` and one for `⟨job :: rest, h⟩`. `Full q` can say that the number of jobs equals the capacity. `size_le` is one line from the proof field. `push_size` starts `unfold BoundedQueue.push at h` and `split at h`; `pop_size` starts with the `rcases` above and `simp [BoundedQueue.pop] at h` in each case.

### 21-gate hint 4
The reference solution is `solutions/chapters/21-invariants-in-types/gate/JobQueue.lean`. Before you open it, run `./prove check --gate 21` and read which theorem and which check the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

## 21-gate-twin · A percentage type

### 21-gate-twin hint 1
Every value of `Percent` carries a proof that its number is at most 100, so each function must supply that proof for the discount it builds. `ofNat?` refuses a number above 100; `clamp` turns it into 100; `complement` is what is left to pay. `NeedsApproval` states the shop's rule for every discount, without naming particular ones.

### 21-gate-twin hint 2
Where a number may be too large, decide the bound with an `if` that names its proof, and use the proof in the `then` branch (lesson 21-01); in the other branch, build the 100 percent discount with a proof `decide` can give. For `complement`, `omega` can prove the bound from nothing: subtraction on `Nat` stops at zero. For `complement_complement`, two discounts are equal when their numbers are: take `p` apart with `rcases` and let `simp` compare the fields (lesson 21-04).

### 21-gate-twin hint 3
`ofNat?` starts `if h : n ≤ 100 then some ⟨n, h⟩ else`. `complement` is `⟨100 - p.val, by omega⟩`. `NeedsApproval p` can say `70 < p.val`. `ofNat?_val` starts `unfold Percent.ofNat? at h` and `split at h`; `complement_complement` starts `rcases p with ⟨v, hv⟩` and `simp [Percent.complement]`; `clamp_of_le` starts `unfold Percent.clamp`.

### 21-gate-twin hint 4
The reference solution is `solutions/chapters/21-invariants-in-types/gate/twin/Percent.lean`. Before you open it, run `./prove check --gate 21 --twin` and read which theorem and which check the report names. Opening this hint marks the twin "passed with help".

### 21-gate paper rubric
**A complete answer contains these four parts.** If one is missing, reread lesson 21-04 (proofs in structure fields, checked when Lean checks the file and erased from the program) and lesson 21-05 (an invariant inside the type or beside it), then rewrite that part.

1. The bound for `push`: when `push` returns `some`, it built a `BoundedQueue cap` value, and building one means supplying a proof that the new list has at most `cap` jobs. The `then` branch has `h : q.items.length < cap` in scope (named by `if h :`), and the new list is one longer, so the bound holds. The `else` branch builds nothing.
2. The bound for `pop`: the returned queue is the tail of the old list, and its proof comes from the old queue's proof (`h` in the matched row): one job fewer than a list that fit still fits. `empty` has length 0, which is at most every `cap`. So every queue any sequence can produce was built with a proof, by induction on the number of operations or because every value of the type has one.
3. Why no theorem is needed: the bound is checked when Lean checks the file, at the place where each value is built, not while the program runs; a definition that could return an over-full queue does not compile, unless its proof field is `sorry` or an axiom, which the gate's `sorry` and axiom checks refuse. Without the `fits` field, the gate would need a theorem such as "`push` returns a queue whose size is at most `cap`" about `push`, and one about `pop`, carried by every caller beside the type.
4. What the type leaves open, with the check that covers it: the order of the jobs (`kills_fifo` and the hidden three-in, two-out check: a `push` that adds at the front still fits the bound), how the size changes (`push_size`, `pop_size`: a `push` that returns the queue unchanged also fits), that `push` refuses only when full (`push_room`, `push_full`), and nothing about duplicate job ids, which no check covers.

**A weak answer:** "The queue can't overflow because `push` checks the capacity. The type makes it safe, so no theorem is needed. The type doesn't check the order."

**Why it is weak:** "`push` checks the capacity" describes the code, not the proof: it never says that building the value requires the proof, or which fact in scope supplies it; "the type makes it safe" does not say when the check happens or by what, which is the point of 21-04; and the last sentence names a gap without the theorem or hidden check that covers it.

### 21-gate-twin paper rubric
**A complete answer contains these four parts.** If one is missing, reread lessons 21-04 and 21-05, then rewrite that part.

1. Each function supplies the bound when it builds its result: `ofNat?` and `clamp` use `h : n ≤ 100` from `if h :` in the `then` branch; `clamp` gives 100 with a closed proof in the other branch, and `ofNat?` builds nothing there. `complement` needs no fact at all: `100 - p.val` is at most 100 because subtraction on `Nat` stops at zero, so its proof does not use `p.le100`. Nesting changes nothing, because every intermediate value is a `Percent` built the same way.
2. The bound is checked when Lean checks the file, at each place a value is built, and erased from the shop's program; a function whose result could exceed 100 does not compile, unless its proof is `sorry` or an axiom, which the gate refuses. Without `le100`, the twin would need a theorem per function (`clamp`, `complement`, and `ofNat?` on its `some` results) stating the bound, and every caller would carry it beside the value.
3. `complement p := p` satisfies `complement_complement`, because applying the identity twice gives the identity. `kills_complement` (30 percent off leaves 70 to pay) refutes it, and so does the hidden check on `complement` of 0 and 100. One equation that holds for the wrong function is not a specification.
4. A property of `clamp` that nothing states, for example that it never decreases (a larger number never clamps to a smaller discount), or that `ofNat? n` is `some (clamp n)` whenever `n ≤ 100`.

**A weak answer:** "The functions all return a `Percent`, so the value is at most 100. `complement_complement` proves `complement` is right. `clamp` should never go over 100."

**Why it is weak:** the first sentence names the type but not the proof each function supplies, or when it is checked; the second is false (the identity passes it); and the third is already guaranteed by the type, so it is not a property the type leaves open.
