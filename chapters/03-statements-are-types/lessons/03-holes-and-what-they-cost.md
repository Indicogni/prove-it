---
id: 03-03
title: Holes and what they cost
minutes: 38
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [sorry]
constructs: [sorry, _, "#print axioms"]
requires: []
lens: both
lab: plausible-proof
lab_model: 03-statements-are-types/ai/1-hidden-sorry
figures: [I37, I302, I305]
recall: [03-02-a, 00-04-a, 03-01-a]
skills: [reading-goals, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what a proof value is ({{lesson 03-02}}), what to look for before you say "Lean accepted it" ({{lesson 00-04}}), and one from {{lesson 03-01}} on statements and computed answers. This lesson leans on the first two. `sorry` turns out to be a value of every statement, and the warning it leaves is one of the three things {{lesson 00-04}} told you to look for. Answer each card in your head before you turn it over. Recall is never required, and the site shows only the cards that are due for you.

## COMMIT

The chapter opened with a theorem that says two plus two is five, and its proof was the word `sorry`. {{lesson 00-04}} showed that `sorry` closes any goal and leaves a warning. This lesson asks what happens to the theorems you build *on* a `sorry`.

These lines come from `demos/SorrySpreads.lean`. `IsEven n` is the chapter's statement "`n` is even", and `even_add_two` says that adding 2 to an even number gives an even number ({{lesson 03-02}} proved it with `fun h => h`).

```lean
theorem even_add_two (n : Nat) : IsEven n → IsEven (n + 2) := fun h => h

theorem even_ten : IsEven 10 := sorry

theorem even_twelve : IsEven 12 := even_add_two 10 even_ten
```

`even_ten` has no proof. `even_twelve` has a proof of a kind: it applies `even_add_two` to the number 10 and to `even_ten`.

```commit
id: a
kind: number
prompt: `demos/SorrySpreads.lean` proves `even_ten : IsEven 10` with `sorry`, then `even_twelve : IsEven 12 := even_add_two 10 even_ten`. How many "declaration uses `sorry`" warnings does the file print?
answer: {{fact 03-statements-are-types/demos/SorrySpreads warnings}}
band: exact | Right: Lean warns only at the declaration whose text contains the word `sorry`. `even_twelve` gets no warning, although it rests on the same hole.
band: close | Close, but a count of warnings is exact. Look for the word `sorry` in each theorem.
band: low | Too few. As {{lesson 00-04}} showed, a `sorry` always leaves a warning: it is how Lean marks a proof that is missing. | misc=M7
band: high | Too many. `even_add_two` has a full proof, and Lean does not warn at a theorem because of what it uses. | misc=sorry-warns-downstream
band: other | If you said two, you expected a warning at every theorem that rests on the hole; Lean warns only where the word `sorry` is written. | misc=sorry-warns-downstream
```

```commit
id: b
kind: choice
prompt: In the same file, what does `#print axioms even_twelve` report? ({{lesson 00-04}} used this command: it lists the axioms a theorem rests on.)
choice: x | That it depends on no axioms: `even_twelve` has no `sorry` of its own. | misc=sorry-local
choice: y | That it depends on `sorryAx`. | correct
choice: z | An error: `even_twelve` is not proved. | misc=sorry-fails-build
choice: w | That `even_twelve` depends on no axioms, because `sorry` is skipped. | misc=M7
feedback: x | `even_twelve` has no `sorry` in its text, but its proof uses `even_ten`, whose proof is `sorry`. A proof is only as complete as the proofs it uses, and `#print axioms` follows every one of them.
feedback: y | Right. The hole in `even_ten` travels into every theorem that uses it, and the axiom list is where it shows.
feedback: z | The file builds: the messages of commit a are warnings, not errors. Lean accepts `even_twelve` as a theorem. What it rests on is the question.
feedback: w | `sorry` is not skipped. It stands for a use of an axiom, `sorryAx`, and `#print axioms` reports that axiom for every theorem that reaches it, `even_twelve` included.
```

## LAB

Run the file from the repository root:

```sh
./prove check chapters/03-statements-are-types/demos/SorrySpreads.lean
```

You should see:

:::expected 03-statements-are-types/demos/SorrySpreads

Read it one line at a time. "elaborated: no errors" means Lean read the whole file and found no error. Each warning line gives the file, the line and the column where Lean put the warning, then the warning itself. The last line is the course's verdict on its own demo: this file is meant to contain a hole, and "as expected" names every declaration that rests on one.

Now ask what each theorem rests on. The file asks Lean with `#print axioms` (read "print axioms"), the command of {{lesson 00-04}}, and locks in its answers with `#guard_msgs`, so each comment is Lean's own output on the course's toolchain:

```lean
/-- info: 'SorrySpreads.even_ten' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms even_ten

/-- info: 'SorrySpreads.even_twelve' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms even_twelve

/-- info: 'SorrySpreads.even_add_two' does not depend on any axioms -/
#guard_msgs in
#print axioms even_add_two
```

Compare these lines with the warnings. The course's command `./prove axioms chapters/03-statements-are-types/demos/SorrySpreads.lean` runs the same walk for every declaration in a file; run it and find the same three answers in its lines.

The same hole, in a claim an assistant made. Before you open the reveals, judge one AI item: an assistant says a retry schedule is proved. The lab asks you to name the flaw with one of four tags, the course's names for kinds of flaw: `sorry-hidden` (a `sorry` that a claim of "proved" does not mention), `tests-not-proof` (tests offered in place of a proof), `overclaimed-evidence` (a message that claims more than its evidence shows) and `axiom-smuggled` (an `axiom` declared so that a proof can lean on it).

:::lab plausible-proof model=03-statements-are-types/ai/1-hidden-sorry caption="What you're looking at: an assistant's proof that a retry schedule is safe, and its claim that the proof is complete. Tag the line you would check first, then run the checks."
Can the helper's `sorry` be replaced by a proof? Say yes or no before you run the `#eval` probe.
:::

:::reveal a
Warnings printed: {{fact 03-statements-are-types/demos/SorrySpreads warnings}}, on the `even_ten` line, where the word `sorry` is written. `even_twelve` gets none. Its text has no `sorry`: it names `even_ten`, and to Lean that name is an ordinary constant with the type `IsEven 10`. Yet the verdict line names both declarations, because both rest on the hole.
:::

:::reveal b
"That it depends on `sorryAx`", as the pinned block in LAB shows. `#print axioms` is a command. It takes the name of a declaration, follows its statement and its proof, and every name they use, down to the bottom, and lists the axioms it finds there. `even_twelve` has no `sorry` of its own and still rests on `sorryAx`, the axiom behind the word `sorry`. `even_add_two` rests on none: its proof is complete. `./prove axioms` runs the same walk for every declaration in a file.
:::

:::misconception M7 src=chapters/03-statements-are-types/demos/SorrySpreads.lean
If you picked "that `even_twelve` depends on no axioms, because `sorry` is skipped", you read `sorry` as a comment, a TODO the checker steps over. It is not skipped. It is a use of an axiom, `sorryAx`, which hands back a proof of any statement at all, and every theorem built on it inherits that "proof". The warning marks where the hole is written; the axiom list marks everything that rests on it.
:::

## REASON

### Why sorry proves anything

Go back to the chapter's opening theorem, `two_plus_two : 2 + 2 = 5 := sorry`. {{lesson 03-02}} said that a proof is a value whose type is the statement. So here `sorry` is a value of type `2 + 2 = 5`, a statement that has no proof at all. Where does such a value come from? Ask Lean what stands behind the word (`demos/SorryAxiom.lean`):

```lean
/-- info: sorryAx.{u} (α : Sort u) (synthetic : Bool) : α -/
#guard_msgs in
#check sorryAx
```

Read it as the type of a function. `sorryAx` takes a type `α` and returns a value of `α`. `(α : Sort u)` means α is any type at all, a data type or a statement (`Sort u` is the sort of such types, {{lesson 03-02}}); ignore `.{u}` until chapter 41. The second argument, a `Bool`, is bookkeeping for Lean, and you never write it. Give `sorryAx` the statement `2 + 2 = 5`, and it returns a proof of `2 + 2 = 5`.

No function you could define has that type. A definition must build its result from something, and nothing builds a proof of `2 + 2 = 5`. `sorryAx` is an **axiom**: a constant the kernel, Lean's small checker, accepts without a definition and without a proof. {{lesson 00-04}} met three axioms that ordinary mathematics accepts, the standard axioms. `sorryAx` is an axiom of another kind: its type promises a value of *every* type, and nobody accepts it as a principle. Where you write `sorry`, Lean puts `sorryAx` applied to the goal, and prints a warning.

:::lean src=chapters/03-statements-are-types/demos/TwoPlusTwo.lean
`sorry` stands for a use of the axiom `sorryAx`. The file builds with a warning at the declaration that contains it, and `#print axioms` of that declaration lists `sorryAx`; the chapter's opening file locks in that line.
:::

So this is what Lean accepted for two plus two: not the claim, but a proof term made from an axiom that would prove anything. That is useful while you work. You can state a theorem, leave its proof for later, and build the rest of the file on top. It is also why a `sorry` must never ship.

### The cost: a hole spreads

A proof can name another theorem, as `even_twelve` names `even_ten`. Lean checks that the name has the type the proof needs, here `IsEven 10`, and moves on. It does not open `even_ten` again: that declaration's warning was printed where it was written. So the hole spreads without a sound.

:::figure I302 caption="What you're looking at: even_ten, whose proof is sorry, and even_twelve, built on it. Only even_ten gets a warning; #print axioms even_twelve starts at even_twelve and walks through every name it uses to the hole." misread="only the theorem with the warning is unproved"

The same hole, once in code and once in mathematics:

:::two-handed code name="the status gap"
An HTTP client keeps facts about status codes. `isSuccess code` is `true` for the success codes, 200 to 299. One helper is left as `sorry`, and a pair of facts is built on it (`demos/StatusGap.lean`):

```lean
theorem ok_200 : isSuccess 200 = true := by rfl

theorem created_201 : isSuccess 201 = true := sorry

theorem both_ok : isSuccess 200 = true ∧ isSuccess 201 = true := ⟨ok_200, created_201⟩

/-- info: 'StatusGap.both_ok' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms both_ok
```

`both_ok` is a pair ({{lesson 03-02}}) whose right half is the hole. The build warns at `created_201` only.
:::

:::two-handed math name="the even gap"
The commit's file, `demos/SorrySpreads.lean`: `even_ten` is `sorry`, and `even_twelve` applies `even_add_two` to it. The build warned at `even_ten` only, and `#print axioms even_twelve` names `sorryAx`. On paper this is the argument "12 is even, because 10 is even and adding 2 keeps a number even", in a book where nobody has shown that 10 is even.
:::

The status gap's output, with its one warning line:

:::expected 03-statements-are-types/demos/StatusGap

In both, the theorem you care about, `both_ok` or `even_twelve`, has no warning and no complete proof. Only its axiom list says so.

:::fold Write something before opening: why does Lean warn at the hole, and not at the theorems built on it?
A warning is a message about the text Lean is reading. While it reads `even_twelve`, it sees the name `even_ten` and checks its type. Nothing in that text is missing. The hole is inside the proof of `even_ten`, which Lean finished checking, warning included, one declaration earlier. To see that `even_twelve` rests on the hole, something must follow the statement and the proof of `even_twelve`, and every name they use, `even_ten` included, into that name's own proof, and so on down. That walk is what `#print axioms` does, and what a warning does not.
:::

### Reading an axiom list

Every answer of `#print axioms` is a list, maybe empty, of the axioms a proof rests on. Three small theorems, each in a demo file with its answer locked in:

| Theorem | Its proof | What it rests on |
|---|---|---|
| `pair_of`, a pair built from two hypotheses (`demos/AxiomsNone.lean`) | `⟨hp, hq⟩` | {{fact 03-statements-are-types/demos/AxiomsNone axioms}} |
| `join_strings : "ab" ++ "c" = "abc"` (`demos/AxiomsPropext.lean`) | `by decide` | {{fact 03-statements-are-types/demos/AxiomsPropext axioms}} |
| `join_by_rfl`, the same claim (`demos/AxiomsFromDefinitions.lean`) | `rfl` | {{fact 03-statements-are-types/demos/AxiomsFromDefinitions axioms}} |
| `two_plus_two : 2 + 2 = 5` (`demos/TwoPlusTwo.lean`) | `sorry` | the block below |

The hook's theorem, from its locked-in block:

```lean
/-- info: 'TwoPlusTwo.two_plus_two' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms two_plus_two
```

You need not predict these lists; read them. {{lesson 00-04}} named the three standard axioms. Here is what each name in a list tells you about the proof:

- **No axioms.** The proof is built from its hypotheses and definitions alone, by steps the kernel checks.
- **`propext`**, short for propositional extensionality: two statements that imply each other are equal. It appears when anything the theorem mentions or uses, a definition or a library proof, relies on it. In `join_strings` it comes from the definition of `++` on strings: the same list appears with `rfl`, and `demos/AxiomsFromDefinitions.lean` pins `#print axioms String.append` with the same answer. It does not make a proof classical. Which definition or library proof uses which axiom can change between Lean releases, so the course reads every list from its pinned toolchain, never from memory.
- **`Quot.sound`**: quotients, types made by declaring some values equal (chapter 41).
- **`Classical.choice`**: a global choice principle. From a proof that a type is not empty, it produces an element of the type; in form it is stronger than the axiom of choice of set theory. It is the only one of the three standard axioms that marks a proof as **classical**: resting on the principle that every statement is true or false, which a proof may then use without showing which. With `propext` and `Quot.sound` it yields that law of excluded middle (Diaconescu's theorem); chapter 05 teaches it.
- **`sorryAx`**: not a principle anyone accepts. It is a hole, and a theorem whose list holds it is not proved.

:::preview
A proof that uses excluded middle, from `demos/AxiomsClassical.lean`. `∨` is read "or" and `¬` "not"; chapter 05 teaches both, and the library fact it cites says that every statement is true or false.

```lean
theorem true_or_not (p : Prop) : p ∨ ¬p := Classical.em p

/-- info: 'AxiomsClassical.true_or_not' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms true_or_not
```

Its list is {{fact 03-statements-are-types/demos/AxiomsClassical axioms}}: all three standard axioms, and `Classical.choice` is the one that makes it classical.
:::

An axiom list describes one layer of what a theorem rests on. The figure shows the others.

:::figure I37 caption="What you're looking at: the layers a theorem rests on, from its hypotheses down to the kernel. The axioms of the definitions and library proofs it uses show up in its axiom list, the layer #print axioms reports." misread="no axioms means no assumptions at all"

:::fold Write something before opening: pair_of depends on no axioms. Does it assume nothing?
No. `pair_of` assumes `hp : p` and `hq : q`: it says that *if* you have both proofs, you have the pair. It trusts the definitions it mentions, here `And`, and the kernel that checked it. For `even_add_two`, the definition of `IsEven` is part of what you trust: if `IsEven` were defined wrongly, the theorem would still be proved, and would mean the wrong thing. An empty list says only that no axiom was needed. The block "What this proof does not establish", near the end of every REASON, names the rest.
:::

### A hole that Lean fills: `_`

`sorry` is a hole that nobody fills. Lean has a second kind of hole, `_`, read "underscore". In a term, `_` asks Lean to fill a hole from what it already knows. The worked file, `examples/HoleRepaired.lean`, repairs the even gap and uses one. `#check` prints a term with its holes filled in, so the file asks it about the same term:

```lean
/-- 12 is even, built on `even_ten`. The `_` is the number `n` of `even_add_two`. -/
theorem even_twelve : IsEven 12 := even_add_two _ even_ten

-- `#check` prints the same term with the hole filled in, and its type before Lean computes 10 + 2.
/-- info: even_add_two 10 even_ten : IsEven (10 + 2) -/
#guard_msgs in
#check (even_add_two _ even_ten : IsEven 12)
```

`even_add_two` takes a number `n` and a proof of `IsEven n`. Write the hole as `?n` and read the term as `even_add_two ?n even_ten`. Lean has two clues. The second argument must have type `IsEven ?n`, and `even_ten` has type `IsEven 10`: Lean matches the two types piece by piece, `IsEven` against `IsEven` and `?n` against 10, and takes `?n = 10`. The result has type `IsEven (?n + 2)`, and the goal is `IsEven 12`: matching gives `?n + 2 = 12`, which 10 meets. The two clues agree. Filling a hole by matching types piece by piece, and taking the values that make the pieces agree, is called **unification**.

:::figure I305 caption="What you're looking at: the hole in even_add_two _ even_ten, fixed by two clues that agree, and a pair whose hole no clue in the term reaches." misread="`_` guesses any value that makes the proof go through"

`_` never invents a proof. It fills only what the rest of the term forces. If you thought `_` tells Lean to guess anything that makes the proof go through, here is what happens when nothing forces the answer (`demos/HoleNamesItsType.lean`):

```lean
/--
error: don't know how to synthesize placeholder for argument `right`
context:
p q : Prop
hp : p
hq : q
⊢ q
-/
#guard_msgs in
theorem pair_hole (p q : Prop) (hp : p) (hq : q) : p ∧ q := ⟨hp, _⟩
```

Read the message from the top. "Synthesize" means build, and "placeholder" is the `_`. "Argument `right`" says which hole: `right` is the name of the second field of `And`, the proof of the right half of `p ∧ q` (`demos/PrintAnd.lean` prints the structure). Under "context:" come the names Lean had, each with its type: `p` and `q` are statements, `hp` is a proof of `p`, and `hq` is a proof of `q`. The last line starts with `⊢`, read "the goal is" and typed `\|-`. So the hole needs a proof of `q`. This is a goal display inside an error, like the one in the `rfl` message of {{lesson 03-01}}; chapter 04 is about reading them.

A proof of `q` is right there, `hq`, but `_` does not search the context: nothing in the term forces `hq`, so Lean reports the hole instead of guessing. Write `hq` in its place, and the pair is complete. That makes `_` a tool. Put it where you are unsure what a piece must be, read the type the error asks for, then replace the `_`.

:::deeper A caution: on numerals, IsEven unfolds all the way
`IsEven 10` and `IsEven 12` both unfold to `True`. So Lean also accepts a step with the "wrong" number, or no step at all, because the two types agree after unfolding (`demos/NumeralsUnfold.lean`):

```lean
/-- The "wrong" number 4, and still accepted: `IsEven 4` and `IsEven 10` both unfold to `True`. -/
theorem twelve_with_four : IsEven 12 := even_add_two 4 even_ten

/-- No step at all: `IsEven 10` and `IsEven 12` both unfold to `True`. -/
theorem twelve_from_ten : IsEven 12 := even_ten
```

Both are still proofs of `IsEven 12`, but neither exercises `even_add_two`. The lesson's two parity exercises add the line `attribute [irreducible] IsEven` after their base facts: from there on Lean does not unfold `IsEven` by itself when it compares types, so only the steps of `even_add_two` prove it. The status table does the same for `isSuccess`. In the same demo, after that line, `even_add_two _ even_ten` still proves `IsEven 12`, and `even_ten` alone is refused with a type mismatch.
:::

### Holes as scaffolding

Holes are how proofs get written. State the theorem, write `sorry`, build the next theorem on it, and come back. This lesson adds the check at the end. You are done when both hold:

- the build prints no warning about `sorry`;
- `#print axioms`, or `./prove axioms`, on the theorem you care about lists no `sorryAx`, and no axiom you did not expect.

The second check catches what the first misses: a hole in a file you did not open, or in a lemma someone else wrote. `./prove check` runs it on every graded theorem, and counts an exercise as done only when no proof in it rests on `sorryAx`.

:::from-code
`sorry` is a TODO the type checker accepts, or a function body that throws "not implemented", except that nothing ever runs it: a proof is checked, not executed, so the hole never fails at run time. Its only traces are a warning where it is written and `sorryAx` in the axiom list of everything built on it. A step in **CI**, the automatic checks a project runs on every change, that runs `./prove axioms` on the theorems you ship is the test that catches it.
:::

:::from-math
`sorry` is "left as an exercise", in a text where later pages cite the exercise as a theorem. A result is only as proved as its least-proved lemma. `#print axioms` is the dependency audit a referee would do by hand: follow every cited lemma back to its proof, and list what was assumed along the way.
:::

:::paper
The repaired chain, as you would write it. 10 is even, since 10 = 2 · 5. Adding 2 to an even number gives an even number. So 12, which is 10 + 2, is even.
:::

:::not-proved
`even_ten` and `even_twelve` in `examples/HoleRepaired.lean` are facts about two numbers, and only about the chapter's own `IsEven`. `even_add_two` holds for every `n`, but only by unfolding that definition: nothing here shows that `IsEven n` holds exactly when `n = 2k` for some `k`, the usual meaning of even. That needs induction (chapter 08). The file's axiom list is {{fact 03-statements-are-types/examples/HoleRepaired axioms}}; the definition of `IsEven` and the kernel are still trusted.
:::

## IN YOUR EDITOR

Open `chapters/03-statements-are-types/examples/HoleRepaired.lean` and put the cursor on line {{fact 03-statements-are-types/examples/HoleRepaired#h1 line}}, the `trivial` line of `even_ten`. The Infoview shows the goal before that step:

:::state 03-statements-are-types/examples/HoleRepaired@h1 before

The badge on that line is SAFE ({{lesson 03-01}}). Hover over `_` in `even_twelve`, then replace `trivial` with `sorry` and read every message that changes. Put `trivial` back before you go on.

Check the worked file from the repository root:

```sh
./prove check chapters/03-statements-are-types/examples/HoleRepaired.lean
```

You should see:

:::expected 03-statements-are-types/examples/HoleRepaired

Then check this lesson's exercises:

```sh
./prove check 03-03
```

Before you fill anything in `03-03-ex2`, run `./prove axioms chapters/03-statements-are-types/exercises/03-ex2-status-table/StatusTable.lean` and find the line for `table_ok`. Run it again when you are done, and compare.

## PRACTICE

**Warm-up** (`03-03-ex1`, about 5 minutes): a worked proof with `_`, then two holes to fill. A supplied theorem, `even_eight`, is built on the first hole; the README asks you to run `./prove axioms` before and after you fill it. In the browser: {{live 03-statements-are-types/exercises/03-ex1-fill-the-hole/FillTheHole}}

**Core, code** (`03-03-ex2`): a status table for an HTTP client. Fill the helper, then assemble the whole table from named pieces. In the browser: {{live 03-statements-are-types/exercises/03-ex2-status-table/StatusTable}}

**Core, math** (`03-03-ex2m`): a chain of parity facts from 28 to 34. Fill the helper, then prove a pair from named pieces. In the browser: {{live 03-statements-are-types/exercises/03-ex2m-even-chain/EvenChain}}

Do either Core variant; both count. `trivial` is turned off in the two parity items, because it would close a goal without the move the item teaches. All three items mark a definition irreducible after their base facts (`IsEven` in the parity items, `isSuccess` in the status table), as the fold on numerals describes: from there on Lean does not unfold it by itself, so a proof must take the steps or use the names.

Off the clock: the AI item `03-ai1` (in `ai/1-hidden-sorry/`), the one you judged in LAB. Work through it in your editor, collect the evidence, and repair it.

:::exercises

## EXPLAIN IT

Run `./prove notes 03` once. It writes `chapters/03-statements-are-types/NOTES.md` with the prompts for every lesson of this chapter, and it never overwrites your answers. Open that file and answer the three prompts under 03-03, about the Core exercise you did (`03-03-ex2` or `03-03-ex2m`). In the first one, say what the axiom list of the supplied theorem showed before and after you filled the helper.

Compare your answers with "03-03 check your explanation" in `chapters/03-statements-are-types/HINTS.md`.

## CARDS

```card
id: 03-03-a
q: A file builds with one "declaration uses `sorry`" warning. What does that tell you, and what does it not?
a: The warned declaration has no proof. It does not tell you which other theorems rest on it, because they get no warning of their own. `#print axioms` (or `./prove axioms`) follows a theorem's statement and its proof, and every name they use, so it lists `sorryAx` for every theorem built on the hole.
```

```card
id: 03-03-b
q: What does `_` in a proof term ask Lean to do, and what happens when it cannot?
a: To fill the hole from what it already knows, by matching types piece by piece (unification). When nothing forces the value, Lean reports an error that names the hole and the type it needs, with the context.
```
