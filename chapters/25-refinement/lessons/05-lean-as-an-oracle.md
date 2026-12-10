---
id: 25-05
title: Lean as an oracle
minutes: 39
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [List.filter, s!]
requires: []
lens: both
lab: none
figures: [I86b, I90]
recall: [25-03-b, 24-05-a, 00-01-a]
skills: [evidence, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: when compaction may drop a tombstone ({{lesson 25-03}}), which today's bug breaks; what to check about the code that runs before a theorem about the model decoder `decodeFrame` says anything about the service ({{lesson 24-05}}); and what forty prime values of n² + n + 41 said about the forty-first ({{lesson 00-01}}). The last two ask the question of this lesson: a check passed, so what exactly do you know now?

## COMMIT

{{lesson 25-01}} and {{lesson 25-03}} proved that the write log refines the key-value model: for every sequence of operations, compaction included, the log answers every read as the model does. From here on, call that model **the spec**. A spec is not proved: it is the definition other code is proved against. Now take a second implementation of the same store, `Imp`, that nobody has proved anything about. It keeps its writes in an array and compacts them with loops, the way production code often does.

A small driver in `demos/OracleRun.lean` makes request sequences from a pseudo-random generator, sends each sequence to the spec and to `Imp`, and counts the sequences on which their replies differ. Here is its first run, over 1000 sequences of 3 requests each:

```lean
#eval failures 3 1000 -- @at short
```

It counts {{fact 25-refinement/demos/OracleRun#short eval}}.

```commit
id: a
kind: choice
prompt: The driver tried 1000 sequences of 3 requests, and on every one `Imp` replied exactly as the spec did, the spec the write log is proved to refine. What does that run establish about `Imp`?
choice: x | It is correct: a thousand sequences passed, and the write log is proved against the same spec. | misc=M74
choice: z | The run shows it is correct for every sequence of three requests. | misc=M74
choice: y | Agreement on the sequences it tried; it says nothing about any other sequence. | correct
choice: w | It does what users of the store need, since it matches the spec. | misc=oracle-checks-the-model
feedback: x | The proofs are about the write log. They say nothing about `Imp`, and a thousand passing sequences are a thousand cases, not all of them. Longer sequences were never tried.
feedback: y | Right. A run is evidence about the sequences it ran, and silence about every other one. LAB shows what a longer run found.
feedback: z | As it happens, that is true: REASON checks every sequence of up to three requests, none skipped. But this run did not show it. A thousand random draws need not hit every sequence of three requests, and nothing says the driver drew without repeats. And even the complete check says nothing about four.
feedback: w | Matching the spec is only as good as the spec. Whether the spec says what users need is a separate question, which no run against it can answer.
```

Here is `Imp`. Its log is an array, **oldest first**, the other way round from the write log of {{lesson 25-01}}, and a delete appends a tombstone, `none`:

```lean
/-- The implementation under test: an append-only array of writes, oldest first; `none` is a
tombstone. -/
structure Imp where
  log : Array (String × Option String)

/-- Read `k`: the last write to `k` wins. -/
def Imp.get (s : Imp) (k : String) : Option String := Id.run do
  let mut ans : Option String := none
  for e in s.log do
    if e.1 = k then ans := e.2
  return ans

/-- Compaction: drop the tombstones, then keep only the newest write for each key. -/
def Imp.compact (s : Imp) : Imp := Id.run do
  let mut live : Array (String × Option String) := #[]
  for e in s.log do
    if e.2.isSome then live := live.push e
  let mut kept : Array (String × Option String) := #[]
  for e in live.reverse do
    if !(kept.any (fun o => o.1 = e.1)) then kept := kept.push e
  return ⟨kept.reverse⟩
```

`Imp.get` walks the whole log and keeps the last write it sees. The first loop of `compact` keeps the entries whose value is `some`, so it drops every tombstone. The second walks the survivors newest first and keeps the first entry it meets for each key: `kept.any (fun o => o.1 = e.1)` is `true` when some entry already kept has the key of `e`, and `!` negates it, so `e` is kept only when its key is new. Requests arrive as lines of text, `put k v`, `del k`, `get k` or `compact`. In Lean a request is a value of `Req`, and `.put k v` is short for `Req.put k v` (where Lean knows the type, a leading dot names one of its constructors). Each request gets one reply line:

```lean
/-- One request of the line protocol. -/
inductive Req where
  | put (k v : String)
  | del (k : String)
  | get (k : String)
  | compact
```

```lean
/-- The reply to a read: `found v`, or `missing`. -/
def reply : Option String → String
  | some v => s!"found {v}"
  | none => "missing"

/-- The model answers one request: the new model and the reply line. Compaction changes nothing
the model can see. -/
def Model.handle (m : Model) : Req → Model × String
  | .put k v => (fun k' => if k' = k then some v else m k', "ok")
  | .del k => (fun k' => if k' = k then none else m k', "ok")
  | .get k => (m, reply (m k))
  | .compact => (m, "ok")
```

```lean
/-- The implementation answers one request. -/
def Imp.handle (s : Imp) : Req → Imp × String
  | .put k v => (⟨s.log.push (k, some v)⟩, "ok")
  | .del k => (⟨s.log.push (k, none)⟩, "ok")
  | .get k => (s, reply (s.get k))
  | .compact => (s.compact, "ok")
```

`Model.handle` restates the spec's `put` and `delete` from {{lesson 25-01}}, written for requests: the same functions, with a reply line beside each. `Model.replies` and `Imp.replies` run a list of requests from a start state, one `handle` at a time, and collect the reply lines; `Req.toLine` writes a request back as its line of text. The driver's second run tries 1000 sequences of 8 requests. The first one on which the replies differ is {{fact 25-refinement/demos/OracleRun#found eval}}: it ends with a read that the two programs answer differently. A **shrinker** cuts such a sequence down: it removes one request at a time, keeps any removal after which the replies still differ, and stops when no single removal does.

```commit
id: b
kind: number
prompt: Cross out the requests of that 8-request sequence that the difference does not need: a request whose removal leaves the replies still differing. When no single request can go, how many are left?
answer: {{fact 25-refinement/demos/OracleRun#shrunkLen eval}}
band: exact | Right. LAB shows what the shrinker kept, and REASON reads it request by request.
band: low | Too few. The read at the end answers wrongly only because of the requests before it; without them it agrees with the spec. | misc=bug-in-one-step
band: high | That is more requests than the sequence has. | misc=bug-in-one-step
band: other | Not quite. Requests on key `a` cannot change the replies to `get b`, and a compaction with nothing to remove changes nothing, so those can go. Then try each request that is left: if the replies still differ without it, it was not needed. | misc=bug-in-one-step
```

## LAB

Open `chapters/25-refinement/demos/OracleRun.lean` in your editor. Its last lines run the driver; put the cursor on each `#eval` and read the Infoview, or read the values here. The two runs, and the first failing **seed** (the starting number the generator turns into a sequence):

```lean
#eval failures 3 1000 -- @at short
#eval failures 8 1000 -- @at long
```

```lean
#eval (firstFailure 8 1000).getD 0 -- @at firstSeed
```

They give {{fact 25-refinement/demos/OracleRun#short eval}}, {{fact 25-refinement/demos/OracleRun#long eval}} and {{fact 25-refinement/demos/OracleRun#firstSeed eval}}. The sequence of that seed, written in the protocol, one string per request:

```lean
#eval (genReqs 4 8).map Req.toLine -- @at found
```

It is {{fact 25-refinement/demos/OracleRun#found eval}}, the sequence of commit b.

:::fold Write something before opening: after you have crossed out the requests for commit b, what did the shrinker keep, and what do the two programs reply to it?
```lean
#eval (shrink 20 (genReqs 4 8)).map Req.toLine -- @at shrunk
```

The shrinker kept {{fact 25-refinement/demos/OracleRun#shrunk eval}}. The replies, the spec's list first:

```lean
#eval (Model.empty.replies (shrink 20 (genReqs 4 8)), (Imp.mk #[]).replies (shrink 20 (genReqs 4 8))) -- @at replies
```

They are {{fact 25-refinement/demos/OracleRun#replies eval}}.
:::

Last, keep the counterexample. `demos/RegressionGuard.lean` copies the spec and `Imp` and asks, with `#guard`, that the two give the same replies to the shrunk sequence. Run it from the repository root:

```sh
./prove check chapters/25-refinement/demos/RegressionGuard.lean
```

You should see:

:::expected 25-refinement/demos/RegressionGuard

:::reveal a
The 8-request run counts {{fact 25-refinement/demos/OracleRun#long eval}} disagreeing sequences out of 1000, and the first is seed {{fact 25-refinement/demos/OracleRun#firstSeed eval}}. So `Imp` has a bug, and the 3-request run could not see it. REASON shows that no sequence of three requests or fewer can: a check of every one of them, not a sample, finds no difference. "A thousand sequences passed" was true, and it was evidence about those thousand sequences only.
:::

:::misconception M74 src=chapters/25-refinement/demos/OracleRun.lean
Differential testing against a spec samples. On the inputs it runs, it says whether the implementation agrees with the spec; about every other input it says nothing, whatever has been proved about other implementations of the same spec. The same driver found no failure among the short sequences and {{fact 25-refinement/demos/OracleRun#long eval}} among the long ones.
:::

:::reveal b
{{fact 25-refinement/demos/OracleRun#shrunkLen eval}} requests: {{fact 25-refinement/demos/OracleRun#shrunk eval}}. The fold in LAB shows the replies, {{fact 25-refinement/demos/OracleRun#replies eval}}: they differ at the last request. Each request kept is needed: without the write there is nothing to find, without the delete there is nothing to hide, without the compaction nothing breaks the hiding, and without the read nobody looks.
:::

## REASON

### The spec as a test oracle

If you picked "it is correct: a thousand sequences passed", you let the proofs about the write log stand in for a proof about `Imp`. The store your team ships is often written in another language, and nobody will rewrite it in Lean. The spec is still useful: it is short, it runs, and it says what every reply should be. A program used that way is a **test oracle**: a program that says what the right answer is, so that a test can compare another program's answer with it. Running two programs on the same inputs and comparing their outputs is **differential testing**. Here `Imp` is imperative Lean standing in for code in another language; a real driver would send the same request lines to both compiled programs and compare what they print.

Cedar is the language Amazon Web Services (AWS) designed for access-control policies, rules that say who may do what; its production code is written in the Rust programming language. AWS writes executable Lean models of Cedar's components, proves properties about them, and checks the Rust implementation against them with differential random testing (C. Disselkoen and others, ["How We Built Cedar: A Verification-Guided Approach"](https://arxiv.org/abs/2407.01688), FSE Companion 2024; [Lean FRO use case](https://lean-lang.org/use-cases/cedar/)). <!-- lint-allow: number reason=publication year, not a count -->

### The spec as a program

An oracle reads the same input as the implementation: here a **line protocol**, one request per line, words separated by spaces. The parser is total: every line gets an answer, a request or `none`.

```lean
def parseReq (line : String) : Option Req :=
  match (line.splitOn " ").filter (fun w => w ≠ "") with
  | ["put", k, v] => some (.put k v)
  | ["del", k] => some (.del k)
  | ["get", k] => some (.get k)
  | ["compact"] => some .compact
  | _ => none
```

`line.splitOn " "` cuts the line at every space, and the `filter` drops the empty pieces that two spaces in a row leave. So `get  a`, with two spaces, parses to {{fact 25-refinement/demos/ParseReq#twoSpaces eval}}. `put a` gives {{fact 25-refinement/demos/ParseReq#short eval}}, and so does `PUT a 1`. And `put a hello world` has four pieces, so it gives {{fact 25-refinement/demos/ParseReq#spaced eval}}: a value with a space cannot be sent at all. The protocol is part of the spec, and a run never tests what it cannot send.

`examples/KvModel.lean` makes the spec a program in the shape of `sortlines` ({{lesson 09-06}}): a pure function in the middle, input and output at the edges. A line that does not parse gets the reply `error` and changes nothing.

```lean
def respondFrom (m : Model) : List String → List String
  | [] => []
  | line :: rest =>
    match parseReq line with
    | some r =>
      let (m', out) := m.handle r
      out :: respondFrom m' rest
    | none => "error" :: respondFrom m rest
```

On the lines `put a 1`, `PUT a 2`, `get  a` it answers {{fact 25-refinement/examples/KvModel#mixed eval}}. The shell, `main`, reads the lines typed into the program (its standard input) and prints one reply per line; it is not proved, so it is kept short.

### Differential testing, step by step

:::figure I90 caption="What you're looking at: the oracle loop. Seeded request lines go to the implementation and the spec; their replies are compared; a difference is shrunk into a regression test. Below: short sequences all checked, longer ones sampled." misread="many passing cases make a proof"

The driver in `demos/OracleRun.lean` has four parts.

1. **Generate.** `nextSeed` is a pseudo-random generator: multiply, add a constant, keep the remainder. `genReqs seed n` turns a seed into `n` requests over two keys and three values. The same seed always gives the same requests, so a failure can be replayed exactly.
2. **Compare.** `differs` sends the same requests to `Model.empty` and to an empty `Imp` and compares the replies.
3. **Search.** `failures` counts the seeds whose sequence differs; `firstFailure` returns the first.
4. **Shrink.** `shrink` keeps the first one-request removal after which the replies still differ, and repeats.

`Imp` could be proved, as {{lesson 20-05}} proves a loop; much production code never is, and that is the case this lesson serves. Here is the shrunk sequence, request by request, once for each program. The spec's state is shown by its value for `b` after each request. `Imp`'s state is its log after each request, oldest first, where `(b, 2)` is a write of `2` under `b` and `(b, none)` is a tombstone. The last column is the reply line.

The spec:

| Request | `b` after | Reply |
|---|---|---|
| {{fact 25-refinement/demos/OracleRun#req1 eval}} | {{fact 25-refinement/demos/OracleRun#model1 eval}} | {{fact 25-refinement/demos/OracleRun#specReply1 eval}} |
| {{fact 25-refinement/demos/OracleRun#req2 eval}} | {{fact 25-refinement/demos/OracleRun#model2 eval}} | {{fact 25-refinement/demos/OracleRun#specReply2 eval}} |
| {{fact 25-refinement/demos/OracleRun#req3 eval}} | {{fact 25-refinement/demos/OracleRun#model3 eval}} | {{fact 25-refinement/demos/OracleRun#specReply3 eval}} |
| {{fact 25-refinement/demos/OracleRun#req4 eval}} | {{fact 25-refinement/demos/OracleRun#model4 eval}} | {{fact 25-refinement/demos/OracleRun#specReply4 eval}} |

`Imp`:

| Request | Log after | Reply |
|---|---|---|
| {{fact 25-refinement/demos/OracleRun#req1 eval}} | {{fact 25-refinement/demos/OracleRun#imp1 eval}} | {{fact 25-refinement/demos/OracleRun#impReply1 eval}} |
| {{fact 25-refinement/demos/OracleRun#req2 eval}} | {{fact 25-refinement/demos/OracleRun#imp2 eval}} | {{fact 25-refinement/demos/OracleRun#impReply2 eval}} |
| {{fact 25-refinement/demos/OracleRun#req3 eval}} | {{fact 25-refinement/demos/OracleRun#imp3 eval}} | {{fact 25-refinement/demos/OracleRun#impReply3 eval}} |
| {{fact 25-refinement/demos/OracleRun#req4 eval}} | {{fact 25-refinement/demos/OracleRun#imp4 eval}} | {{fact 25-refinement/demos/OracleRun#impReply4 eval}} |

After the delete, `Imp`'s log ends with the tombstone, so a read answers `none`, as the spec does. The compaction drops the tombstone first, then keeps the newest entry left for `b`, which is the write the tombstone was hiding.

### Reading the bug

The spec forgets `b` at `del b`, and `compact` changes nothing it can see. `Imp` dropped the tombstone before it removed the older write the tombstone hid: the step {{lesson 25-03}} warned about, since a tombstone may go only once no older entry for its key remains. The shrunk sequence becomes a **regression test**, a test kept so that a fixed bug cannot come back unnoticed:

```lean
def shrunk : List Req := [.put "b" "2", .del "b", .compact, .get "b"]

#guard Model.empty.replies shrunk == (Imp.mk #[]).replies shrunk
```

:::read-the-error 25-refinement/demos/RegressionGuard
- Lean underlines the `#guard` line itself, line {{fact 25-refinement/demos/RegressionGuard first_error_line}}: a test failed, not a definition.
- "Expression … did not evaluate to `true`": Lean ran the Boolean expression and got `false`, so the two lists of replies differ somewhere. `#guard` does not say where.
- `{ log := #[] }` is how Lean prints `Imp.mk #[]`: a structure value written with its field name ({{lesson 02-01}}).
- The cause is the order of the two loops in `Imp.compact`: the first loop drops a tombstone while the older write it hides is still in the log, and the second loop then keeps that write as the newest entry for its key.
:::

### What a run establishes

The short run found nothing, and here that can be checked without sampling. `demos/OracleRun.lean` also lists every sequence over the generator's alphabet of {{fact 25-refinement/demos/OracleRun#alphabetSize eval}} requests, none skipped, and counts how many differ. For lengths 0 to 3 the pairs (sequences, differing) are {{fact 25-refinement/demos/OracleRun#upTo3 eval}}; for length 4 the pair is {{fact 25-refinement/demos/OracleRun#len4 eval}}. So no sequence of three requests or fewer exposes the bug, and some of four do. That is a statement about every input of a bounded domain, of a different kind from a sample; like `#guard`, it trusts the compiled code that ran it. A passing random run is a sample, drawn by a generator with its own blind spots: two keys, three values, no value with a space. The rows of the evidence table ({{lesson 12-05}}):

| Method | What it covers | What it leaves |
|---|---|---|
| Differential testing against a Lean spec | the inputs sampled | everything else; the model gap |
| Exhaustive check over a bounded domain | every input in that domain | inputs outside it; the model gap |

The two programs also reach Lean differently. `decide` proves the spec's replies to the shrunk sequence, and gets stuck on the same statement about `Imp`.

:::lean src=chapters/25-refinement/demos/ImpDecideStuck.lean
`decide` proves `model_replies_shrunk`. It also proves `imp_replies_no_compact`, `Imp`'s replies to a write, a delete and a read with no compaction: `decide` can evaluate the `for` loop of `Imp.get` and the reply strings. It stops on `imp_replies_shrunk` with "failed to reduce", and the term it got stuck at contains `.compact`: `Imp.compact` uses `Array.reverse` and `Array.any`, which `decide` cannot evaluate here. The `#guard` on the same claim runs compiled code and passes. A fact about this code on this version of Lean, not a law about `decide`.
:::

### The model gap, again

:::figure I86b caption="What you're looking at: 24-05's model gap for the store. Shaded, carried over: proofs inside Lean. Outlined, new: the evidence that crosses it, sampled and exhaustive checks, and what they leave: the protocol's limits and concurrency." misread="a proved spec and a passing oracle run make the shipped store verified"

{{lesson 24-05}} named the **model gap** for a decoder: a proof covers the model, and the code that runs is something else. The oracle narrows that gap from one side, on sampled inputs. Nothing compares the spec with what users need. Values with spaces cannot be sent, keys outside the generator's two letters (Unicode keys among them) are never tried, and two clients writing at once or a crash during a compaction are not in the spec at all. So "the service is verified" does not follow from any number of passing sequences; 25-ai2 shows an assistant making that claim.

### Sampling and proof, twice

:::two-handed code name="the store oracle"
The same driver, two lengths:

```lean
#eval failures 3 1000 -- @at short
#eval failures 8 1000 -- @at long
```

They count {{fact 25-refinement/demos/OracleRun#short eval}} and {{fact 25-refinement/demos/OracleRun#long eval}}. A thousand random sequences of three requests passed, and sequences of eight failed. The run sampled one shape of input, and the bug lived in another; the exhaustive count shows the shortest failures have four requests.
:::

:::two-handed math name="Euler's polynomial"
n² + n + 41 is prime for every n from 0 to 39: the check over all forty in chapter 00 gave {{fact 00-the-claim-that-held/examples/Euler#first40 eval}}. At n = 40 the value is {{fact 00-the-claim-that-held/examples/Euler#at40 eval}}, which is 41 · 41. Below 100, {{fact 00-the-claim-that-held/examples/Euler#count100 eval}} inputs give a value that is not prime.
:::

Both have one shape: a check over many inputs passed, and an input outside the checked set broke the claim. Neither sample says anything about the next input; a theorem about every input is a different kind of claim.

:::paper
Claim: put b 2, del b, compact, get b is a counterexample to "`Imp` gives the spec's replies on every sequence". Spec: put b 2 maps b to 2; del b maps b to nothing; compact changes nothing; so get b finds nothing for b. `Imp`: put b 2 appends (b, 2); del b appends the tombstone (b, none); compact keeps the entries with a value, leaving (b, 2), then the newest entry per key, still (b, 2); so get b takes the last write to b and finds the value 2. The first three requests get the same reply from both. The fourth gets different replies.
:::

:::not-proved scope=system
An oracle run buys confidence on the sequences it sampled, of the shapes the generator makes: two keys, three values, fixed lengths. The exhaustive count covers every sequence of up to four requests over that alphabet, and nothing longer. Neither shows that `Imp` agrees with the spec anywhere else, nor that the spec says what users need; values with spaces are never even sent. Nothing here covers speed, two clients at once, a crash during compaction, or the compiler and runtime of the real store's language. The proofs of {{lesson 25-01}} and {{lesson 25-03}} cover the write log only.
:::

:::from-code
In continuous integration, teams that run an oracle usually keep a fixed list of seeds in the repository, so every run repeats the same sequences, plus one seed that changes on each run, so new sequences get tried over time. The changing seed is printed with every failure, so anyone can replay it. Each shrunk failure becomes a permanent regression test next to the others, as `RegressionGuard` did here.
:::

:::from-math
A check of every input in a bounded domain settles the claim for that domain: every sequence of at most four requests over the generator's alphabet was examined, so the counts are facts about all of them, which a sample is not. The first counterexample to a numerical conjecture can lie far beyond any range anyone checks. Mertens's conjecture, that the partial sums of the Möbius function stay below √n in absolute value, held for every n ever computed and was disproved in 1985 by A. Odlyzko and H. te Riele, with no explicit counterexample known even now. Littlewood proved that π(x) − li(x) changes sign, although it is negative for every x ever computed, and Skewes's first bound on where it first does is so large it has no practical meaning. <!-- lint-allow: number reason=year of publication -->
:::

:::deeper
The shrinker removes one request at a time and keeps the first removal that still fails. When it stops, no single removal keeps the failure, so the result is **locally minimal**: no sub-list one request shorter fails. It need not be the shortest failing sequence overall: a failure might need two requests removed together before a shorter one appears, and a one-at-a-time shrinker never tries that. Here the exhaustive count in REASON settles the question: no sequence of three requests or fewer fails, so this one is also as short as a failure can be. The seed makes the whole process repeatable: `genReqs 4 8` gives the same eight requests on every machine and every run, so a failure found once can be shrunk, discussed and turned into a test.
:::

## IN YOUR EDITOR

Open `chapters/25-refinement/examples/KvModel.lean` and put the cursor on line {{fact 25-refinement/examples/KvModel#shrunk line}}, the `#eval` of `respond` on the shrunk sequence. The Infoview shows the model's replies, {{fact 25-refinement/examples/KvModel#shrunk eval}}. The `#guard` lines above it test the same function on three inputs. Check the file from the repository root:

```sh
./prove check chapters/25-refinement/examples/KvModel.lean
```

You should see:

:::expected 25-refinement/examples/KvModel

Then check this lesson's exercises with `./prove check 25-05`.

To run the spec as a program on lines you type, follow the steps of {{lesson 09-06}} with this file. A library holds one `main`, and `KvModel.lean` has its own, like `SortLines.lean` in 09-06, so the third step below sets the 09-06 program aside.

1. `./prove my-proofs init`, if `my-proofs/` does not exist yet (it does if you did 09-06).
2. `cp chapters/25-refinement/examples/KvModel.lean my-proofs/KvModel.lean`
3. If `my-proofs/SortLines.lean` is there from 09-06: `mv my-proofs/SortLines.lean my-proofs/SortLines.lean.off`. A file whose name does not end in `.lean` is not part of the library; rename it back to run `sortlines` again.
4. In `my-proofs/export/lakefile.toml`, make the `[[lean_exe]]` block read as below. If you did 09-06, the block is there with `sortlines`: change its two lines. If not, its three lines are commented out: remove the `#` from each and set the two lines.

```toml
[[lean_exe]]
name = "kvmodel"
root = "MyProofs.KvModel"
```

5. `./prove my-proofs export ~/kvmodel`
6. `cd ~/kvmodel` and `lake build`
7. `printf 'put b 2\ndel b\ncompact\nget b\n' | lake exe kvmodel`

The program prints one reply per line, the replies of `#shrunk` above.

## PRACTICE

**Warm-up** (`25-05-ex1`, 5 minutes): pin the model's side of the counterexample with proofs: its replies to the shrunk sequence, to a write then a read, and to the shrunk sequence's shape for every key and value.

**Core** (`25-05-ex2`, 8 minutes): write `Imp.compact` so that it keeps one entry per key and changes no read. Hidden checks run the oracle on your compaction, over sequences from 4 to 10 requests long, and replay the shrunk sequence.

**Read the state** (`25-05-st`, off the clock): follow the 8-request sequence the shrinker started from, say where the two programs' states first part ways, how long `Imp`'s log is then and at the end, and what each program replies to the last request.

**AI** (`25-ai2`, off the clock): an assistant reports a million generated cases with no mismatch and calls the service verified. Read its generator, judge the claim, and write a sequence the generator could never produce.

**Mixed** (`25-mx`, off the clock): a sensor's event log stores runs of repeated status codes. Prove that recording an event, or a batch of them, appends to the events the log stands for, and that recording keeps the log well formed.

:::exercises

## EXPLAIN IT

Open `chapters/25-refinement/NOTES.md` (run `./prove notes 25` first if it does not exist yet) and answer the three prompts under 25-05, about the Warm-up `25-05-ex1`, the lesson's proving exercise: what your three theorems about the spec say, which definition would break them if changed, and what they do not establish about `Imp`.

Compare your answers with "25-05 check your explanation" in `chapters/25-refinement/HINTS.md`.

## CARDS

```card
id: 25-05-a
q: What does a differential-testing run against the spec establish?
a: That the implementation agrees with the spec on the inputs tried; nothing about other inputs, and nothing about whether the spec says what users need (the model gap).
```

```card
id: 25-05-b
q: How do you know that no sequence of three requests exposes the compaction bug, and why is that a different kind of claim from "1000 random sequences passed"?
a: Every sequence of up to three requests over the generator's alphabet was checked, none skipped, and none differs; a random run only samples. Reading the bug says why: it needs a write, a delete, a compaction and a read of the same key.
```
