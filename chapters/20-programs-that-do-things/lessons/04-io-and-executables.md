---
id: 20-04
title: IO and executables
minutes: 36
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [List.nil_append, List.cons_append, Nat.zero_max, Nat.max_assoc, String.splitOn, ToString.toString, IO.print, IO.getStdout, IO.RealWorld, IO.eprintln, IO.getStderr, max]
requires: []
lens: both
lab: none
figures: [I69, I2041, I2042]
recall: [09-06-b, 20-01-a, 12-05-a]
skills: [evidence, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back first: what a theorem about `insertionSort` leaves out of `sortlines` ({{lesson 09-06}}), what the line `s := s + x` inside a loop stands for ({{lesson 20-01}}), and the rungs of the trust ladder ({{lesson 12-05}}). In 09-06 you built and ran a program with a proved sort inside it; this lesson asks exactly what a proof can say about such a program, and what it cannot.

## COMMIT

Here is a program cut in two, from `demos/ShellWiring.lean`. `report` is **pure** (not the same as the function `pure` of {{lesson 20-01}}, which wraps a value in a monad): it computes a value from its arguments and does nothing else, here the text to print from the input lines. `runWith` is the program's **shell**, the part that touches the outside world (not the terminal program you type commands into): it reads every line of standard input, the text the program is given ({{lesson 09-06}}), and prints. `main` puts the two together, and a theorem says how.

```lean
/-- The pure core: how many input lines there were, as text. -/
def report (lines : Array String) : String :=
  "lines: " ++ toString lines.size

/-- The shell: read every line of standard input, then print what `core` makes of them. -/
def runWith (core : Array String → String) : IO Unit := do
  let stdin ← IO.getStdin
  let lines ← stdin.lines
  IO.println (core lines)

def main : IO Unit := runWith report

/-- `main` is the shell wrapped around `report`, as a definition, checked by `rfl`. -/
theorem main_uses_report : main = runWith report := rfl
```

```commit
id: a
kind: choice
prompt: `main_uses_report` is checked by `rfl`. What does it establish about the program?
choice: x | That `main` prints the number of lines it reads, for every input. | misc=io-proof-covers-output
choice: z | Nothing at all: a theorem that `rfl` can check is always trivial. | misc=rfl-means-trivial
choice: w | That `main` cannot crash, whatever text it is given to read. | misc=rfl-proves-safety
choice: y | That `main` is `runWith` applied to `report`. | correct
feedback: x | That is what you hope `main` does, and `report` does build the text from the count. But read the statement: it mentions `main`, `runWith` and `report`, and nothing else. Whether `IO.println` puts that text on your screen is not part of it. REASON follows `IO.println` down to the point where no proof can follow.
feedback: y | Right. The statement is an equation between two programs: `main` is, by definition, the shell applied to the core. It tells you which function the input reaches. It says nothing about the text that appears on the terminal.
feedback: z | `rfl` checks that both sides compute to the same term ({{lesson 01-05}}). Here that is quick work, but the equation still says something: rewire `main` to another core, and the theorem no longer checks. A short proof is not an empty statement.
feedback: w | A crash is something that happens while the program runs: the input, memory, the operating system. The statement compares two Lean definitions and is silent about all of that.
```

This lesson's program is `logstat`. A web server writes one line to its **access log** for every request it answers, such as `GET /api 503 0`: the method, the path, the **status code** and the size of the response in bytes. <!-- lint-allow: number reason=status code ranges, not counts --> Status codes run from 100 to 599, with 4xx a client error and 5xx a server error ({{lesson 20-03}}). `logstat` reads a log and prints three numbers: the requests, the server errors among them, and the bytes sent. `parseLine` turns one line of text into an entry, or drops the line. The pure part, `summarize`, turns a list of entries into a summary, and the file proves `summarize_append`: summarizing a log in two pieces and merging the two summaries gives the summary of the whole log.

```commit
id: b
kind: choice
prompt: `summarize_append` is proved for every two lists of entries. Two `#guard` lines test `summarize` on fixed logs. What does `summarize_append` guarantee?
choice: x | That the three numbers `logstat` prints are right, since the theorem covers every input. | misc=core-proof-covers-program
choice: y | That summarizing its entries in two pieces and merging gives the same summary. | correct
choice: z | Nothing beyond the two logs the `#guard` lines tried; a new log is outside it. | misc=proof-is-a-test
choice: v | About the same as the two `#guard` lines: with tests on two varied logs passing, the theorem adds little. | misc=M2
choice: w | Nothing: a proof never applies to a program that really runs. | misc=proof-never-runs
feedback: x | "Every input" means every input of the statement: every two lists of entries. The statement says how summaries combine, not that a count is right. The program's input is text: between the text and the entries sits `parseLine`, and after the summary comes the printing. Neither is in the statement.
feedback: y | Right. For every two lists of entries, including whatever entries come out of `parseLine` on a real log, a split anywhere, merged, gives the summary of the whole. Which lines become entries, whether the counts are the ones you wanted, and how the summary reaches your screen are outside it. REASON lays the program out part by part.
feedback: z | That reads the proof as if it were a test. A `#guard` checks the one input it names. The theorem is about every two lists of entries, including the ones your log produces, which nobody wrote down. Tests check the inputs they try; a proof covers every input its statement allows.
feedback: v | Two passing tests on varied logs are evidence about those two logs, however varied. The theorem holds for every two lists of entries, including logs nobody has run yet and splits nobody tried. A green test suite is not almost a proof; it checks what it tried.
feedback: w | The program calls the same `summarize` the theorem is about; turning it into machine code is the compiler's job, which you trust ({{lesson 09-06}}). So the theorem holds of the summaries the program computes. What it cannot reach is the part of the program outside its statement.
```

## LAB

Today's lab is your terminal again. You add `logstat` to the Lean project you made in {{lesson 09-06}}, the folder you exported with `./prove my-proofs export` (say `~/sortlines`), or one you made with `lake new`. The course's own folder is never changed.

**1. Copy the program in.** From the repository root:

```sh
cp chapters/20-programs-that-do-things/examples/LogStat.lean ~/sortlines/LogStat.lean
```

The file goes straight into the project's top folder, not through `./prove my-proofs export` as in 09-06: it is a finished file of the course, not your own work, and copying it there makes it the module `LogStat`, the name the next step uses.

**2. Name the executable.** If your project has `lakefile.toml`, add these three lines at the end:

```toml
[[lean_exe]]
name = "logstat"
root = "LogStat"
```

If it has `lakefile.lean` instead, add this at the end:

```text
lean_exe logstat where
  root := `LogStat
```

`root` names the module that holds `main`: the file `LogStat.lean` in the project's top folder.

**3. Build it and run it.**

```sh
cd ~/sortlines
lake build logstat
printf 'GET / 200 512\nGET /api 503 0\nGET /x 404 120\n' | lake exe logstat
```

If you have never met the last line's parts: a program run from a terminal has **standard input**, the stream of text it reads, and **standard output**, the stream it writes. By default the keyboard feeds the first and the terminal window shows the second. `printf` writes its text to its standard output, with `\n` for each line break. The `|`, a **pipe**, connects the standard output of the program on its left to the standard input of the program on its right. So `logstat` reads three log lines, as if you had typed them. (No `printf`? Run `lake exe logstat`, type the lines, and end with Ctrl-D, or Ctrl-Z then Enter on Windows.)

After Lake's progress lines, the program prints the summary of those three lines. Its pure part computes {{fact 20-programs-that-do-things/demos/LogStatRuns#run1 eval}}, and `render` turns that into the text {{fact 20-programs-that-do-things/demos/LogStatRuns#out1 eval}}, where each `\n` is a line break: three lines on the terminal. Those values come from `#eval` in `demos/LogStatRuns.lean`, a copy of the pure part; what your terminal shows is your own observation, self-reported, and nothing in the course records it. A `#guard` in `examples/LogStat.lean` checks the same summary.

Now give it lines nobody planned for. The first has two spaces after the path:

```text
GET /  200 512
GET /api 503
GET /x 404 1_2_0
```

Write down what you expect first, then run:

```sh
printf 'GET /  200 512\nGET /api 503\nGET /x 404 1_2_0\n' | lake exe logstat
```

:::fold Write something before opening: what did it print, and which of the lines did it count?
Its pure part gives {{fact 20-programs-that-do-things/demos/LogStatRuns#run2 eval}}: one request. The first line has two spaces after the path, so `splitOn " "` on it gives {{fact 20-programs-that-do-things/demos/LogStatRuns#split2 eval}}, with an empty word in it, and `parseLine` wants exactly four words: the line is dropped, silently. The second line has three words and is dropped too. The third reads `1_2_0` as a number, {{fact 20-programs-that-do-things/demos/LogStatRuns#under2 eval}}, because `String.toNat?` accepts an underscore between digits, as you saw in 09-06. No theorem in the file is about any of this.
:::

:::reveal a
The statement of `main_uses_report` is `main = runWith report`. Both sides are programs, values of type `IO Unit`, and `rfl` checks that unfolding the definition of `main` gives the right side. That is all it says. It is still worth having: it pins the wiring, so a later edit that hands the input to a different core breaks the check. What `IO.println` does with the text is a question about the outside world, and REASON shows where Lean's definitions stop.
:::

:::reveal b
`summarize_append` says, for every two lists `xs` and `ys` of entries, `summarize (xs ++ ys) = (summarize xs).merge (summarize ys)`. Your second run showed what lies outside it: `parseLine` silently dropped two of the three lines and read `1_2_0` as a number. Whatever entries reach `summarize`, the theorem holds of them; which entries reach it was never its business. Nor is how the summary is printed.
:::

## REASON

If you picked "that `main` prints the number of lines", you read a theorem about how a program is put together as a theorem about what it does to the world. To see where the line falls, start with what a value of type `IO` is.

### An `IO` value describes an action

By its card from {{lesson 09-06}}, `stdin.lines` has type `IO (Array String)`, read "IO of array of string". A value of that type is a **description** of an action: run it, and it reads standard input to its end and gives back the lines as an array. Writing the description down runs nothing, the way writing a recipe bakes nothing. Inside a `do` block, two arrows look alike and mean different things:

- `let lines ← stdin.lines` (the `←` is read "from", typed `\l` or `<-`) runs the action at this point of the program and names its **result**, an `Array String`;
- `let lines := stdin.lines` names the **action itself**, still unrun, an `IO (Array String)`.

`demos/MissingArrow.lean` writes the second where the first was meant:

```lean
def main : IO Unit := do
  let stdin ← IO.getStdin
  let lines := stdin.lines
  IO.println (report lines)
```

:::read-the-error 20-programs-that-do-things/demos/MissingArrow
- Lean underlines `lines`, the argument of `report`, on line {{fact 20-programs-that-do-things/demos/MissingArrow first_error_line}}: an application type mismatch, a function applied to an argument of the wrong type.
- "has type `IO (Array String)`" is what `lines` names: the action that would read the input. "is expected to have type `Array String`" is what `report` takes: the lines themselves. An action is not its result.
- The cause is one line up: `:=` named the action instead of running it.
- The fix is `let lines ← stdin.lines`, as `runWith` in `demos/ShellWiring.lean` writes it.
:::

:::figure I2041 caption="What you're looking at: one action, stdin.lines, named two ways. With := the name holds the unrun action, and report refuses it; with ← main runs it and the name holds the array of lines." misread="`let x := action` runs the action"

:::familiar code
Lean found the mistake while checking the file; checking a definition of type `IO Unit` performs none of its actions. A compiled program starts at the definition named `main`, of type `IO Unit` ("IO of Unit": an action whose result carries no information), and the **runtime**, the support code every compiled Lean program carries, performs the actions `main` describes, in order. `lake exe logstat` builds that program and starts it ({{lesson 09-06}}).
:::

### A proved core inside an unproved shell

`logstat` follows the shape of `sortlines`. Its middle is pure, from `examples/LogStat.lean`:

```lean
/-- The summary of a single request. -/
def Summary.ofEntry (e : Entry) : Summary :=
  { requests := 1,
    errors := if e.status ≥ 500 then 1 else 0,
    bytes := e.bytes }

/-- The pure core: summarize a list of requests, one entry at a time. -/
def summarize : List Entry → Summary
  | [] => Summary.zero
  | e :: es => (Summary.ofEntry e).merge (summarize es)
```

An `Entry` holds a status code and a response size; a `Summary` holds three counters. One request counts once, as an error when its status is at least `500` (`≥` is read "is at least", typed `\ge`), and adds its bytes. `Summary.merge` adds two summaries field by field (`a.merge b` is `Summary.merge a b`, dot notation from {{lesson 02-01}}), and `Summary.zero` is the summary of no requests.

At the ends, `parseLine` splits a line at each space with {{name String.splitOn}} and reads the third and fourth words with `String.toNat?`, and `main` reads and prints:

```lean
def main : IO Unit := do
  let stdin ← IO.getStdin
  let lines ← stdin.lines
  IO.println (LogStat.render (LogStat.summarizeLines lines))
```

The layers are those of `sortlines`:

:::figure I69 caption="What you're looking at: sortlines from 09-06, layer by layer. logstat has the same layers: read, parseLine, summarize with its law (append splits, not a proof the counts are right), render, and the trusted base." misread="the program is verified"

### What a theorem can say

**About the core, for every input.** Lemmas come first in the file: merging with `Summary.zero` on either side changes nothing (`zero_merge`, `merge_zero`), and it does not matter which two summaries are merged first (`merge_assoc`). Each unfolds `Summary.merge` and uses one fact about `+`. Then:

```lean
theorem summarize_append (xs ys : List Entry) :
    summarize (xs ++ ys) = (summarize xs).merge (summarize ys) := by
  induction xs -- @at i1
  case nil =>
    simp only [List.nil_append, summarize, zero_merge] -- @at i2
  case cons x xs ih =>
    simp only [List.cons_append, summarize, ih] -- @at i3
    rw [merge_assoc] -- @at i4
```

`xs ++ ys`, read "xs append ys", is the list of `xs` followed by `ys`. Induction on `xs` makes two cases (IN YOUR EDITOR shows them). Two library facts about `++` move the append inside the list: {{name List.nil_append}} (`[] ++ as = as`) and {{name List.cons_append}} (`a :: as ++ bs = a :: (as ++ bs)`); `CONCEPTS.md` ("More from the lesson") has their cards.

In the step, unfolding `summarize` and using the induction hypothesis `ih` leaves {{goals 20-programs-that-do-things/examples/LogStat@i3}}: the same three summaries merged in two groupings, which `merge_assoc` equates. On the LAB log, cut after its first line, the merged summaries give {{fact 20-programs-that-do-things/demos/LogStatRuns#shards eval}}, the summary of the whole: one test. The theorem says it for every log and every cut. The Warm-up proves a second fact of this kind: a summary never counts more server errors than requests.

**About the wiring.** `main_uses_report` from COMMIT says which function `main` hands its input to, and nothing else.

**Not about the output.** A proof works by unfolding definitions. Follow `IO.println` down:

:::lean src=chapters/20-programs-that-do-things/demos/IoIsOpaque.lean
`#print IO.println` shows that it calls `IO.print` with a line break added. `#print IO.print` shows that it asks `IO.getStdout` for the standard output stream and writes to it. And `#print IO.getStdout` shows the bottom of the chain.
:::

```lean
/-- info: opaque IO.getStdout : BaseIO IO.FS.Stream -/
#guard_msgs in
#print IO.getStdout
```

An **opaque** constant has a type and no definition a proof can unfold. The [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/IO/) calls many basic side effects opaque constants of the logic.

:::figure I2042 caption="What you're looking at: IO.println unfolds twice, then stops at the opaque IO.getStdout. The terminal is outside the logic, reached only by the trusted runtime." misread="a proof about main covers what it prints"

So no theorem can tell you which characters reach your terminal: the definitions stop before the terminal does. Nor will an axiom list warn you: an opaque constant is not an axiom (the fold "why an opaque constant is not an axiom" says why), and `#print axioms IO.getStdout` says it depends on no axioms (`demos/OpaqueNoAxiom.lean`). No theorem says what it does, so the trust you place in it must be written down by hand.

:::deeper why an opaque constant is not an axiom
An opaque constant is a name for *some* value of its type, and Lean accepts it only when the type has a value: `demos/OpaqueNoAxiom.lean` pins the refusal of `opaque noValue : Empty`, for a type with none. So an opaque constant cannot be used to prove `False`, as an axiom could; it only hides which value it names.
:::

:::deeper what `IO` itself is made of
Even the type `IO` unfolds only so far (`demos/OpaqueNoAxiom.lean`): `IO` is `EIO IO.Error`, `EIO ε α` is `EST ε IO.RealWorld α`, and `IO.RealWorld` is defined from another opaque constant, `IO.RealWorld.nonemptyType`.
:::

### The evidence for `logstat`, part by part

- **`summarize`**, by `summarize_append`, a kernel-checked theorem. It covers the statement as written, for every two lists of entries. It leaves whether the statement says what you meant, and the compiled program.
- **`parseLine`, `summarize` and `render`**, by `#guard` lines. They cover the inputs tried, and leave every other input.
- **`main` in `demos/ShellWiring.lean`**, by `main_uses_report`, checked by `rfl`. It covers which function `main` hands its input to, and leaves what the program does to the world.
- **`String.splitOn`, `String.toNat?`, printing, the compiler, the runtime and the operating system**: no evidence in the file. All of it is trusted.

:::misconception M2 src=chapters/20-programs-that-do-things/examples/LogStat.lean
If you picked "about the same as the two `#guard` lines", you read a passing test suite as almost a proof; the mirror belief, "nothing beyond the two logs the `#guard` lines tried", reads a proof as a test. Both miss the same line: the `#guard` lines in `examples/LogStat.lean` check the inputs they name, and `summarize_append` covers every input its statement allows.
:::

:::paper
Claim: for all lists `xs` and `ys` of entries, `summarize (xs ++ ys)` is the merge of `summarize xs` and `summarize ys`. By induction on `xs`. If `xs` is empty, the left side is `summarize ys`, and the right side merges the zero summary with it, which changes nothing, since `0 + n = n` in each field. If `xs` is `x :: xs'`, the left side is the summary of `x` merged with `summarize (xs' ++ ys)`, which by the induction hypothesis is the summary of `x` merged with the merge of `summarize xs'` and `summarize ys`. The right side merges the summary of `x` with `summarize xs'` first, then with `summarize ys`. The two groupings agree because merging is associative, since `+` is associative in each field.
:::

:::from-math
`summarize_append`, together with `summarize [] = Summary.zero`, says that `summarize` is a monoid homomorphism from lists of entries under `++`, with `[]` as unit, to summaries under `merge`, with `Summary.zero` as unit. `zero_merge`, `merge_zero` and `merge_assoc` are the monoid laws on the target. Lists under `++` form the free monoid on `Entry`, so `summarize` is the homomorphism determined by its value on one-element lists, `Summary.ofEntry`. This is why sharded log processing is sound: cut the log into **shards**, pieces processed on separate machines, summarize each, then merge, in any grouping.
:::

:::from-code
Pure functions in the middle, input and output at the edges, is often called "functional core, imperative shell". `logstat` pushes it one step further than `sortlines`: the text it prints is built by the pure function `render`, so a `#guard` can test it, and `main` is three lines. The thinner the shell, the less of the program sits outside every check.
:::

:::not-proved
`summarize_append` is about `summarize` and `Summary.merge`, for every two lists of entries. It is a homomorphism law, not a check of the counts: it would hold as well if `ofEntry` counted client errors as errors too. It does not cover which lines become entries: `String.splitOn` and `String.toNat?` are tested on a few inputs, nothing more. It says nothing about reading standard input or printing: those bottom out in opaque primitives such as `IO.getStdout`, which no proof can unfold and no axiom list shows. The `Nat` counters never overflow, unlike a 64-bit counter in deployed code (chapter 23). The compiler and runtime are trusted. The file's axiom list is {{fact 20-programs-that-do-things/examples/LogStat axioms}}.
:::

## IN YOUR EDITOR

Open `chapters/20-programs-that-do-things/examples/LogStat.lean` and put the cursor at the end of line {{fact 20-programs-that-do-things/examples/LogStat#i1 line}}, the line `induction xs` in `summarize_append`. The Infoview shows the two cases of the induction:

:::state 20-programs-that-do-things/examples/LogStat@i1 after

The `cons` case names its parts `head✝`, `tail✝` and `tail_ih✝`, names you cannot type; the line `case cons x xs ih =>` renames them. Step down to the end of line {{fact 20-programs-that-do-things/examples/LogStat#i3 line}} and compare the two groupings of merges before `rw [merge_assoc]`.

Run this lesson's checks from the repository root:

```sh
./prove check 20-04
```

Each exercise reports "starter state" until you fill its GAPs. The example itself checks clean:

:::expected 20-programs-that-do-things/examples/LogStat

## PRACTICE

**Warm-up** (`20-04-ex1`, about 5 minutes): a second fact about `logstat`'s core, in the shape of a worked theorem beside it: a summary never counts more server errors than requests.

**Core** (`20-04-ex2`, about 8 minutes): a summary that also keeps the largest response. Prove `summarize_append` for it, stating the lemmas about `merge` yourself.

**Read the state** (`20-04-st`, off the clock): follow `IO.eprintln`, the printer for standard error, down to its opaque bottom, and read an axiom list for what it does not show.

:::exercises

## EXPLAIN IT

Open `chapters/20-programs-that-do-things/NOTES.md` (run `./prove notes 20` first if it does not exist yet) and answer the three prompts under 20-04, about the Core exercise `20-04-ex2`.

Compare your answers with "20-04 check your explanation" in `chapters/20-programs-that-do-things/HINTS.md`.

## CARDS

```card
id: 20-04-a
q: What can a theorem say about `main`?
a: How `main` is built from other definitions (`main = runWith report`, by `rfl`), and everything about the pure functions it calls, for every input. Not what it prints: `IO` ends in opaque primitives such as `IO.getStdout`, which no proof can unfold.
```

```card
id: 20-04-b
q: `let lines := stdin.lines` versus `let lines ← stdin.lines`: what does each name?
a: The first names the action, of type `IO (Array String)`, without running it. The second runs the action at that point of the program and names its result, an `Array String`.
```
