---
id: 09-06
title: Run it: a verified function in a real program, in your own project
minutes: 43
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [def main : IO Unit, IO.println, Array, "#[…]", "a[i]?", "a[i]!", lake new, lake build, lake exe, IO.getStdin, IO.FS.Stream.lines, String.toNat?, List.filterMap, Array.toList, List.toArray, Array.push, Array.size, Nat.dvd_gcd]
requires: []
lens: both
lab: none
figures: [I69, I158]
recall: [02-06-a, 09-05-a, 09-02-a]
skills: [evidence, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back before you start: one from {{lesson 02-06}} on what a `do` block does when a step fails, which REASON uses inside a proof, one from {{lesson 09-05}} on the induction that proved insertion sort returns a sorted list, and one from {{lesson 09-02}} on the two halves of a sort's specification. This lesson puts that proved sort inside a program you build and run, and asks what the proof still says once it is there.

## COMMIT

So far every function in this course ran inside Lean, through `#eval`, `#guard` or a proof. This lesson builds a program that runs on its own. It reads its input as an **array**: a sequence of values stored side by side and numbered from `0`. `#[10, 20, 30]` is an array of three numbers. `a[i]?`, written with a question mark, reads the element of `a` at index `i`.

```commit
id: a
kind: choice
prompt: What is the value of `#[10, 20, 30][5]?`?
choice: y | `none`. | correct
choice: x | An error that stops the program, since index 5 does not exist. | misc=index-throws
choice: z | `0`, the default number. | misc=index-bare-default
choice: w | `some 0`. | misc=index-some-default
feedback: x | Stopping is what many languages do on a bad index. The `?` asks for the other behaviour: an answer that says "nothing there", which the program must then handle.
feedback: y | Right. `a[i]?` returns an `Option` ({{lesson 02-06}}): `some` of the element when the index is in range, `none` when it is not.
feedback: z | `0` with no wrapper is what the other reader, `a[i]!`, gives, and it reports a problem first. With `?` the answer is an `Option`, so it cannot be a bare number.
feedback: w | `some 0` would say "the element at index 5 is `0`", which is false: there is no element there. `none` cannot be mistaken for any element.
```

The program `sortlines` reads lines of text, keeps the lines that are numbers, sorts them with the `insertionSort` of {{lesson 09-05}}, and prints them. The theorem `insertionSort_sorted` from that lesson is in the same file, proved.

```commit
id: b
kind: choice
prompt: `insertionSort_sorted` is proved. `sortlines` reads lines, keeps the numbers, sorts them with `insertionSort`, and prints them. What does the theorem cover?
choice: x | The whole program's output. | misc=M1
choice: y | The output of the pure function `insertionSort`, for every list. | correct
choice: z | The parsing of the input lines too, since it is in the same file. | misc=program-verified
choice: w | The compiled machine code that runs. | misc=compiled-covered
feedback: x | The output also depends on which lines were read as numbers and on how they were printed. The theorem mentions neither; it is about `insertionSort` and nothing else.
feedback: y | Right. It says `Sorted (insertionSort xs)` for every list `xs`, whatever list the program hands it. Everything around that call is outside the statement. And it is only one half of a sort's spec, the half that `badSort` also meets ({{lesson 09-02}}).
feedback: z | Being in the same file proves nothing. A theorem covers what its statement says, and `Sorted (insertionSort xs)` does not mention how lines become numbers.
feedback: w | The theorem is about the function as Lean's logic defines it. Turning that function into machine code is the compiler's job, and no theorem in the file is about the compiler.
```

## LAB

Today's lab is your terminal. You will build `sortlines` as a program of your own, outside the course, and run it. Every step below was run on the course's Lean version, {{version lean}}.

**1. Set up your own folder.** From the repository root:

```sh
./prove my-proofs init
```

This copies a template into `my-proofs/`, a folder that `git` ignores, so it stays on your machine. Copy the lesson's program into it:

```sh
cp chapters/09-recursion-and-specs/examples/SortLines.lean my-proofs/SortLines.lean
./prove check my-proofs/SortLines.lean
```

The check ends with "goal met: pass", as the example does in IN YOUR EDITOR.

**2. Name the program.** Each file `X.lean` in `my-proofs/` becomes the module `MyProofs.X` of your library, so your copy is `MyProofs.SortLines`. Open `my-proofs/export/lakefile.toml`. Its last three lines describe an executable, commented out with `#`. Remove the `#` at the start of those three lines, and point `root` at your file's module:

```toml
[[lean_exe]]
name = "sortlines"
root = "MyProofs.SortLines"
```

**3. Export, build and run.** Pick a folder outside the course, such as `~/sortlines`:

```sh
./prove my-proofs export ~/sortlines
cd ~/sortlines
lake build
printf '30\n4\nx\n17\n' | lake exe sortlines
```

`lake build` compiles the library: the **compiler** turns the Lean definitions into a program your computer runs, and the file's `#guard` lines are checked on the way. `lake exe sortlines` builds the program, then runs it with the four lines from `printf` as its input. After Lake's own progress lines, the program prints the numbers of the list {{fact 09-recursion-and-specs/demos/SortLinesRuns#run1 eval}}, which `sortNumbers` returns for those four lines, one number per line, without brackets or commas. A `#guard` in `examples/SortLines.lean` checks the same list.

No `printf` on your system? Run `lake exe sortlines`, type the lines, and end the input with Ctrl-D (on Windows, Ctrl-Z then Enter).

**4. Check the project.** Back in the course folder:

```sh
./prove doctor --project ~/sortlines
```

It checks that the project's toolchain file names the course's Lean version and ends with `Ready.` when it does.

Now try input nobody planned for. Before you run it, write down what you expect for each line:

```sh
printf '4_2\n 42\n-3\n007\n' | lake exe sortlines
```

:::fold Write something before opening: what did it print, and which line surprised you?
It printed the list that `sortNumbers` returns for those four lines, {{fact 09-recursion-and-specs/demos/SortLinesRuns#run2 eval}}, one number per line; a `#guard` in `examples/SortLines.lean` checks the same list. The `42` is not the line ` 42`. That line starts with a space, and `-3` has a minus sign, so neither reads as a natural number, and both are dropped without a word. `007` is `7`. The `42` comes from `4_2`: on this Lean version `String.toNat?` accepts an underscore between digits (`demos/ToNatEdges.lean` pins all four answers). The sort did its job on every run. Which lines count as numbers was never part of its theorem.
:::

:::reveal a
`demos/ArrayIndex.lean` pins the three ways to read an element:

```lean
/-- info: some 20 -/
#guard_msgs in
#eval #[10, 20, 30][1]?

/-- info: none -/
#guard_msgs in
#eval #[10, 20, 30][5]?

/-- info: 20 -/
#guard_msgs in
#eval #[10, 20, 30][1]!
```

`a[i]!` gives the element itself, with no `some` around it. Out of range it has nothing to give, so the program reports a **panic**: it prints an error message that something went wrong, and carries on with the default value of the type, `0` for `Nat`. The same file evaluates `#[10, 20, 30][5]!`; Lean shows two messages, the panic and then the value:

```lean
/--
info: Error: index out of bounds
---
info: 0
-/
#guard_msgs in
#eval #[10, 20, 30][5]!
```

Evaluation did not stop. A proof sees only the value; `demos/BangInLogic.lean` proves it, and nothing in the statement mentions the panic:

```lean
theorem bang_out_of_range : (#[10, 20, 30] : Array Nat)[5]! = 0 := by
  decide
```

Plain `a[i]`, with no mark, is the third reader: Lean accepts it only with a proof that `i` is in range, so it can never be out of range when the program runs. REASON shows what Lean says without one.
:::

:::reveal b
The theorem is `insertionSort_sorted (xs : List Nat) : Sorted (insertionSort xs)`. It quantifies over lists, and nothing else appears in it: not the input lines, not `String.toNat?`, not printing, not the compiler. Your second run showed what that means. The output was sorted, as the theorem promises, and the program read `4_2` as `42` and dropped ` 42` and `-3` without a word, which no theorem in the file is about. REASON draws the line between the two parts.
:::

## REASON

If you picked "the whole program's output", you read a theorem about one function as a theorem about the program that calls it. The theorem covers `insertionSort`, for every list. Name the second gap up front too: what is proved is the `Sorted` half of a sort's spec, the half that `badSort` also meets ({{lesson 09-02}}). The permutation half, that no number is lost, is proved in {{lesson 10-05}}; `demos/InsertPermPreview.lean` shows its proof, to read only. To see what lies outside the theorem, look at the program piece by piece.

### A program is a value of type `IO Unit`

Here is the end of `examples/SortLines.lean`:

```lean
/-- Print each number of the list on its own line, first to last. -/
def printAll : List Nat → IO Unit
  | [] => return ()
  | n :: ns => do
    IO.println n
    printAll ns

/-- The shell: read every line of standard input, then print the sorted numbers, one per line. -/
def main : IO Unit := do
  let stdin ← IO.getStdin
  let lines ← stdin.lines
  printAll (SortLines.sortNumbers lines)
```

`IO` stands for input and output. A value of type `IO Unit` is a description of actions that may read input and print output, and that return no useful value when they are done: `Unit` is the type with one value, `()`, which carries no information. Checking the definition runs nothing. The actions run when the program runs, and a compiled Lean program starts at the definition named `main`.

The `do` block of {{lesson 02-06}} chains the actions. `let stdin ← IO.getStdin` runs an action and names its result, as `←` did with `Option`. `printAll` is recursion on a list ({{lesson 02-03}}, or {{lesson 02-00}} on the fast lane) whose result is an action: for `n :: ns` it prints `n` and then the rest, and for `[]` it does nothing, `return ()`. The `#check` cards of the three library actions, from `demos/PrintSpecs.lean`:

```lean
/-- info: IO.println.{u_1} {α : Type u_1} [ToString α] (s : α) : IO Unit -/
#guard_msgs in
#check IO.println

/-- info: IO.getStdin : BaseIO IO.FS.Stream -/
#guard_msgs in
#check IO.getStdin

/-- info: IO.FS.Stream.lines (s : IO.FS.Stream) : IO (Array String) -/
#guard_msgs in
#check IO.FS.Stream.lines
```

{{name IO.println}} prints any value that has a `ToString` instance ({{lesson 02-05}}), then a line break. {{name IO.getStdin}} gives the program's **standard input** as a stream: the text a terminal, or a pipe such as `printf … |`, feeds it. `BaseIO` is a kind of `IO` that cannot fail. {{name IO.FS.Stream.lines}} reads the stream to its end and returns its lines as an `Array String`, one element per line.

### Arrays and lists

`#[…]` is read "array literal". In a running program an `Array` keeps its elements in one block of memory, so reaching index `i` takes the same time for every `i`, while a `List` must walk from the front ([Lean reference manual, arrays](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Arrays/)). The three readers, `a[i]?` ("a at i, or none"), `a[i]!` ("a at i, or a panic") and `a[i]`, are in the reveal of commit a. Here is the third one without its proof:

```lean
/--
error: failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
a : Array Nat
⊢ 2 < a.size
-/
#guard_msgs in
def third (a : Array Nat) : Nat := a[2]
```

Lean wants a proof of `2 < a.size`, and nothing about an arbitrary `a` gives one. With a hypothesis `h : 2 < a.size` in the definition, the same `a[2]` is accepted (`thirdOf`, in the same demo).

Why are the proofs in this chapter about lists, then? Because, in Lean's logic, an array is a list:

:::lean src=chapters/09-recursion-and-specs/demos/ArrayIsAList.lean
`#print Array` shows a structure with one field, `toList : List α`. A proof about an array can work on its `toList`, a list, whose two constructors induction follows (chapter 08). The fast block of memory exists only in compiled code; the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Arrays/) calls the list the logical model and the block the run-time representation.
:::

So `sortlines` converts at the edge, with {{name Array.toList}}, and every proof is about the list. The cards of {{name List.filterMap}}, which the parser uses, of the two conversions, and of two operations the Warm-up uses:

```lean
/-- info: List.filterMap.{u, v} {α : Type u} {β : Type v} (f : α → Option β) : List α → List β -/
#guard_msgs in
#check List.filterMap

/-- info: Array.toList.{u} {α : Type u} (self : Array α) : List α -/
#guard_msgs in
#check Array.toList

/-- info: List.toArray.{u_1} {α : Type u_1} (xs : List α) : Array α -/
#guard_msgs in
#check List.toArray

/-- info: Array.push.{u} {α : Type u} (a : Array α) (v : α) : Array α -/
#guard_msgs in
#check Array.push

/-- info: Array.size.{u} {α : Type u} (a : Array α) : Nat -/
#guard_msgs in
#check Array.size
```

`push` adds one element at the end; `size` counts the elements.

### A proved core inside an unproved shell

Below the program sit the compiler and the **runtime**, the support code that every compiled Lean program carries (it manages memory and reports panics), and below them the operating system.

:::figure I69 caption="What you're looking at: sortlines step by step, above what it runs on. The sort is proved for every list; parsing is tested by #guard; reading and printing are run by hand; compiler, runtime and system are trusted." misread="the program is verified"

The middle of the file, between reading and printing, is where the proof lives. The same split, in two programs:

:::two-handed code name="sortlines"
```lean
def parseNumbers (lines : Array String) : List Nat :=
  lines.toList.filterMap String.toNat?

/-- The pure part of the program: parse the lines, then sort the numbers. -/
def sortNumbers (lines : Array String) : List Nat :=
  insertionSort (parseNumbers lines)

/-- Whatever the lines are, is the list the program prints sorted? -/
theorem sortNumbers_sorted (lines : Array String) : Sorted (sortNumbers lines) := by
  unfold sortNumbers -- @at u1
  exact insertionSort_sorted (parseNumbers lines) -- @at u2
```

`List.filterMap f` applies `f` to each element and keeps `x` wherever the answer is `some x`; {{name String.toNat?}} answers `some n` when the text reads as the number `n`. On `#["30", "4", "x", "17"]`, `parseNumbers` gives {{fact 09-recursion-and-specs/demos/SortLinesRuns#parse1 eval}} and `sortNumbers` gives {{fact 09-recursion-and-specs/demos/SortLinesRuns#run1 eval}}. After `unfold`, the goal asks for `Sorted` of `insertionSort` applied to the list `parseNumbers lines` (IN YOUR EDITOR shows that state), and `insertionSort_sorted` closes it for that list without ever looking at what `parseNumbers` does.
:::

:::two-handed math name="the gcd tool"
```lean
/-- The number the tool prints for the pair `p`. -/
def gcdOfPair (p : Nat × Nat) : Nat := Nat.gcd p.1 p.2

/-- For every pair, does the printed number meet the spec? -/
theorem gcdOfPair_isGcd (p : Nat × Nat) : IsGcd (gcdOfPair p) p.1 p.2 :=
  ⟨Nat.gcd_dvd_left p.1 p.2, Nat.gcd_dvd_right p.1 p.2, fun _ ha hb => Nat.dvd_gcd ha hb⟩
```

`examples/GcdTool.lean` reads lines such as `12 18`, keeps those that hold two numbers (its `parsePair`), and prints `gcdOfPair` of each pair. `IsGcd` is the divisibility spec of {{lesson 09-01}}, and the proof is that lesson's three library facts, at `p.1` and `p.2`: {{name Nat.gcd_dvd_left}} (the gcd divides the first number), {{name Nat.gcd_dvd_right}} (it divides the second) and {{name Nat.dvd_gcd}} (a number that divides both divides the gcd). On `#["12 18", "7 x", "0 0", "1071 462"]` the tool's pure part gives {{fact 09-recursion-and-specs/examples/GcdTool#run1 eval}}. Nothing in the proof mentions how a line becomes a pair, so nothing in the theorem does either.

The card of the third fact, which the Core uses again:

```lean
/-- info: Nat.dvd_gcd {k m n : Nat} : k ∣ m → k ∣ n → k ∣ m.gcd n -/
#guard_msgs in
#check Nat.dvd_gcd
```
:::

:::fold Write something before opening: which edit to the file would break sortNumbers_sorted, and which would not?
Changing `insert` or `insertionSort` can break it: the proof rests on `insertionSort_sorted`. Changing `parseNumbers`, say to drop the number `0` or to read every line as `7`, cannot: whatever list it returns, the sort of that list is sorted. The proof never opens `parseNumbers`, so it cannot depend on what is inside.
:::

The parsing is tested, not proved. Here is the card of the function that decides which lines count, and some of its answers, pinned in `demos/ToNatEdges.lean`:

```lean
/-- info: String.toNat? (s : String) : Option Nat -/
#guard_msgs in
#check String.toNat?
```

```lean
/-- info: none -/
#guard_msgs in
#eval "-3".toNat?

/-- info: some 7 -/
#guard_msgs in
#eval "007".toNat?

/-- info: some 42 -/
#guard_msgs in
#eval "4_2".toNat?
```

Each pin is evidence about one input, the way a test is. None of them is a theorem, and the theorem says nothing about any of them.

The edge between array and list is also where a first draft goes wrong. `demos/ArrayNotList.lean` skips the `toList`:

```lean
def sortNumbers (lines : Array String) : List Nat :=
  insertionSort (lines.filterMap String.toNat?)
```

:::read-the-error 09-recursion-and-specs/demos/ArrayNotList
- Lean underlines the argument of `insertionSort`, on line {{fact 09-recursion-and-specs/demos/ArrayNotList first_error_line}} of the file, and calls the problem an application type mismatch: a function was applied to an argument of the wrong type.
- "The argument `Array.filterMap String.toNat? lines`" is how Lean read your `lines.filterMap`: the dot looks for `filterMap` in the namespace of the value's type, and `lines` is an `Array`. "has type `Array Nat`" is what you gave; "is expected to have type `List Nat`" is what `insertionSort` takes.
- The cause is the missing conversion at the edge, not the sort: `Array.filterMap` exists and returns another array.
- The fix is to convert first: `lines.toList.filterMap String.toNat?`, as `parseNumbers` does.
:::

### A check you can prove something about

`sortlines` drops a line it cannot read, without a word. The parser of {{lesson 02-06}} did the opposite: each step returned an `Except`, and a failed step stopped the chain with a message. Here is that shape once the text has become numbers, from `examples/CheckedRange.lean`:

```lean
/-- A port is a number below 65536; any other number is refused with a message. -/
def checkPort (n : Nat) : Except String Nat :=
  if n < 65536 then Except.ok n else Except.error "port out of range"

/-- Check both ends, then refuse a range that runs backwards. -/
def checkRange (lo hi : Nat) : Except String (Nat × Nat) := do
  let a ← checkPort lo
  let b ← checkPort hi
  if hi < lo then throw "empty range" else return (a, b)
```

On the ranges 80 to 8080, 80 to 70000 and 8080 to 80 it returns {{fact 09-recursion-and-specs/examples/CheckedRange#good eval}}, {{fact 09-recursion-and-specs/examples/CheckedRange#tooBig eval}} and {{fact 09-recursion-and-specs/examples/CheckedRange#backwards eval}}. Those are three tests. A theorem can say what every success promises:

```lean
theorem checkRange_ok (lo hi a b : Nat) (h : checkRange lo hi = Except.ok (a, b)) :
    a ≤ b ∧ b < 65536 := by
  unfold checkRange checkPort at h -- @at c1
  split at h -- @at c2
  · split at h -- @at c3
    · split at h -- @at c4
      · cases h -- @at c5
      · cases h -- @at c6
        omega -- @at c7
    · cases h -- @at c8
  · cases h -- @at c9
```

The definitions sit in the hypothesis, not in the goal, so `unfold … at h` writes them out there. The block now holds three `if`s, and each `split at h` takes one apart, as `split at` did in {{lesson 09-04}}. After the first one there are two cases:

:::state 09-recursion-and-specs/examples/CheckedRange@c2 after

In the second case, `h` says that a `do` block whose first step is `Except.error "port out of range"` returns `Except.ok (a, b)`. You know from {{lesson 02-06}} what that block returns: the error, unchanged, because the later steps never run. `cases h` works that out as well. It computes the left side to the error, finds a constructor other than `Except.ok`, and closes the case, since no proof of `h` can exist there. Every case where a check fails ends this way. In the one case where all three checks pass, the left side computes to `Except.ok (lo, hi)`; `cases h` matches the two sides, puts `lo` for `a` and `hi` for `b`, and leaves {{goals 09-recursion-and-specs/examples/CheckedRange@c6}}. `omega` closes it from the facts the splits recorded.

`checkRange_witness`, in the same file, puts one range through `checkRange_ok`, so its hypothesis can hold. A check that refused every range would make `checkRange_ok` true and empty, the vacuous truth of {{lesson 05-05}}. The Core exercise `09-06-ex2` asks the same of a stricter `sortlines` that checks a reading before it inserts it.

### Your own project

:::figure I158 caption="What you're looking at: the files of the exported project and the tool that reads or writes each. Below: lake new writes your default Lean into lean-toolchain; the export writes the course pin." misread="lake new picks the course's Lean"

A **Lake project** is a folder that Lake, Lean's build tool, can build. `./prove my-proofs export` wrote one for you. `lean-toolchain` is one line naming the Lean version; **elan**, the tool that installs Lean versions, reads it and runs that version whenever you work in the folder. `lakefile.toml` names the library (your files, as modules `MyProofs.SortLines` and so on) and the executables. `lake build` builds the default target, what Lake builds when you name nothing, here the library; `lake exe sortlines` builds the program and runs it. Lake writes `lake-manifest.json`, the exact versions of any dependencies (yours has none yet), and puts everything it builds under `.lake/`, the program included as `.lake/build/bin/sortlines`.

You could also start from `lake new hello`. It writes `lean-toolchain`, `lakefile.toml`, a `Main.lean` whose `main` prints a greeting, a small library, a `README.md`, a `.gitignore` and a workflow file for GitHub's continuous integration: a script GitHub runs on every push. Its `lean-toolchain` names whatever Lean version elan ran `lake new` with, which outside the course folder is your default, not necessarily the course's. If you start that way, write the course's version, {{version lean}}, into `lean-toolchain`, and run `./prove doctor --project` on the folder.

Your own proofs may hold code or research you do not want published, so keep the project private. To keep its history online, create a **private** repository from the exported folder; never hold it in a fork of the course, GitHub's copy of someone else's repository under your account, because a fork of a public repository is public.

:::paper
`sortNumbers lines` is, by definition, `insertionSort` applied to the list `parseNumbers lines`. Insertion sort returns a sorted list for every list (09-05), so in particular for this one. Hence the output of `sortNumbers` is sorted, for every array of lines, whatever the parser kept.
:::

:::not-proved scope=system
`sortNumbers_sorted` says that `insertionSort` returns a sorted list, for every list, and therefore for whatever `parseNumbers` produces. It does not say which lines count as numbers: `String.toNat?` is tested on a few inputs, nothing more. It says nothing about reading standard input, printing, the compiler that turns `main` into a program, the runtime, or the operating system; those are trusted. It does not say the output keeps every number: it is the `Sorted` half of the spec, the half `badSort` also meets, and the permutation half is proved in {{lesson 10-05}}. Its axiom list is {{fact 09-recursion-and-specs/examples/SortLines axioms}}.
:::

:::from-code
This shape, pure functions in the middle and input and output at the edges, is often called "functional core, imperative shell". In Lean it pays twice: the core is what you can prove, and the shell is small enough to read. Keep parsing out of `main` and in a pure function, as `parseNumbers` is, so you can at least `#guard` it.
:::

:::from-math
`(#[10, 20, 30] : Array Nat)[5]! = 0` is a theorem (`bang_out_of_range` in `demos/BangInLogic.lean`), although there is no element at index 5. Lean's logic needs every expression to have a value, so an operation with no sensible answer returns a fixed *junk value* instead: `a[i]!` out of range gives the default, natural-number subtraction `n - m` gives `0` when `m > n`, and `x / 0` gives `0`. The convention keeps every function total. The price is that a theorem about such an expression may hold for a junk reason, so a statement about `a[i]!` usually carries the hypothesis `i < a.size`.
:::

## IN YOUR EDITOR

Open `chapters/09-recursion-and-specs/examples/SortLines.lean` and put the cursor at the end of the line `unfold sortNumbers` in `sortNumbers_sorted`. The Infoview shows the shell as an argument that the next line never opens:

:::state 09-recursion-and-specs/examples/SortLines@u1 after

Run this lesson's checks from the repository root:

```sh
./prove check 09-06
```

Each exercise reports "starter state" until you fill its GAPs. The example itself checks clean:

:::expected 09-recursion-and-specs/examples/SortLines

## PRACTICE

The Warm-up reads four small arrays. The Core gives you `sortlines` or the gcd tool with its theorem proved, and asks you to change the proof for a changed program: in the code variant, a program that adds one reading and a stricter one that checks the reading first, with `Except` and `do`; in the math variant, the gcd of a pair read the other way round and the gcd of three numbers. The read-the-state item has you read the axiom lists of a theorem and of `main`. Your own project, from LAB, is not graded: `./prove doctor --project` is its check.

- Warm-up `09-06-ex1` in the browser: {{live 09-recursion-and-specs/exercises/06-ex1-reading-an-array/ArrayReads}}
- Core `09-06-ex2` in the browser: {{live 09-recursion-and-specs/exercises/06-ex2-the-sorted-output/SortedOutput}}
- Core `09-06-ex2m` in the browser: {{live 09-recursion-and-specs/exercises/06-ex2m-the-gcd-tool/GcdTriples}}

Do either Core variant; both count.

:::exercises

## EXPLAIN IT

Open `chapters/09-recursion-and-specs/NOTES.md` (run `./prove notes 09` first if it does not exist yet) and answer the three prompts under 09-06, about the Core exercise you did (`09-06-ex2` or `09-06-ex2m`).

Compare your answers with "09-06 check your explanation" in `chapters/09-recursion-and-specs/HINTS.md`.

## CARDS

```card
id: 09-06-a
q: `a[i]?`, `a[i]!` and `a[i]`: what does each do when `i` is out of range?
a: `a[i]?` returns `none`. `a[i]!` reports a panic and carries on with the default value (`0` for `Nat`). `a[i]` is refused unless you supply a proof that `i` is in range, so it is never out of range when the program runs.
```

```card
id: 09-06-b
q: Name three things a theorem about `insertionSort` does not cover in `sortlines`.
a: Which lines count as numbers (`String.toNat?`); reading the input and printing the output; the compiler, runtime and operating system. Also that no number is lost: the permutation half, open until 10-05.
```
