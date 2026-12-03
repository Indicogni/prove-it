---
id: capstone-stack-vm
tier: capstone
path: software
after: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The stack-VM capstone: a rule engine, compiled and proved

The software path ends here, with one piece of software built the way the branch taught you: a specification first, proofs where a proof is worth it, tests where it is not, and an audit of code you did not write.

The software is a rule engine. An online shop prices every cart with small rules that its business team writes: "shipping is 499 cents when the cart total is below 5000 cents, otherwise 0", "the handling fee is the number of items times 150". The checkout service cannot afford to interpret each rule from scratch thousands of times a second, so it treats each rule the way a language runtime treats a program. It **simplifies** the rule once (constant folding: `100 + 50` becomes `150` before any request arrives), **compiles** it to a short list of instructions called **bytecode**, and **runs** the bytecode on a small virtual machine for every request. The Java virtual machine, WebAssembly and the Python interpreter run bytecode for a stack machine of this kind, and many database engines compile the expressions of a query before they run them. Each of those steps can be wrong in a way no single test shows, and each is a place where a bug changes what every customer pays.

You prove that the steps are right, and you find out where proving stops and testing takes over:

1. **`vm`: the compiler and the optimizer, proved.** The compiled code of any rule, run on the machine, leaves exactly the rule's value; the optimizer never changes a rule's value; together, the whole pipeline computes what the rule means. Two wrong compilers show what the compiler statement rules out.
2. **`fold`: the optimizer's whole promise, stated by you.** "Never changes the value" is half a promise: an optimizer that does nothing keeps it. You write the full statement and prove it for the optimizer. The grader runs your statement against wrong optimizers, and it must reject every one.
3. **`refine`: the production machine, proved.** Production runs a faster machine, with arrays and a loop. You write the abstraction function from its stack to the list machine's, prove the commuting square for one instruction and for a whole program (chapter 25), and get the payoff: the machine production runs gives every rule's value. One instruction shows that a machine with an old bug breaks the square.
4. **`diff`: a differential test of the next release.** The next release changes the machine again, and nobody has proved it. You write a generator of test cases, check that it finds four bugs the machine has had, use it to find where the release disagrees with the meaning of a rule, and pin the smallest such rule as a theorem. The file is also a program that runs the test.
5. **`handoff`: an agent's implementation, audited against your contract.** You write the contract you would hand to a coding agent. A canned reply from an agent comes with the capstone. You judge it with `./prove ai-check` against your contract, name its flaw, and prove what is and is not wrong with its optimizer.
6. **The documents.** Four short files from `templates/`: your statements in English and in Lean, your contract, the modelling choices and what is **not** proved, and a memo.

A Stretch part, `stretch/`, adds `let` to the rule language. It is optional.

## The pipeline in one table

Every part works with the same rule language and the same machine. The left column is what a rule means; the right column is what the service does with it.

| What a rule means | What the service runs |
|---|---|
| `eval env e`: the value of rule `e` on the fields `env` of one request, such as `[("cart_total", 4200)]` | `optimize e`: the same rule, simplified |
| | `compile (optimize e)`: its bytecode, a list of instructions |
| | `exec env code stk`: the machine runs the bytecode, starting from stack `stk` |

The claim of the whole capstone is that the two columns agree: running the right column gives the number in the left column, for every rule and every request. Part `vm` proves it for the list machine `exec`. Part `refine` proves that the array machine production runs, `run`, does what `exec` does, so the claim holds for `run` too. Part `diff` tests it for the next release, `runV2`.

### If you have never met a stack machine

A **stack** is a pile of values where you can only add a value on top (push) or take the top one off (pop). A **stack machine** keeps its working values on such a pile. Each instruction does one small thing to the pile: `push 5000` puts 5000 on top; `load cart_total` puts the request's cart total on top; `bin sub` takes the top two values off, subtracts, and puts the result back. Because every instruction finds its inputs on the stack, the instructions need no addresses or register names, which is why bytecode for a stack machine is short and a compiler for it is short too.

Here is the shipping rule `if cart_total < 5000 then 499 else 0`, compiled, and run on a request whose cart total is 4200, starting from an empty stack. The top of the stack is on the left.

| Instruction | Stack after it |
|---|---|
| (start) | empty |
| `load "cart_total"` | `4200` |
| `push 5000` | `5000, 4200` |
| `push 499` | `499, 5000, 4200` |
| `push 0` | `0, 499, 5000, 4200` |
| `select lt` | `499` |

`select lt` takes four values: it compares the third and fourth from the top (`4200 < 5000`), and puts back the second from the top (`499`) if the comparison holds, or the top (`0`) if it does not. It computes both branches before it chooses, as the `select` instruction of WebAssembly does. That is safe here because a rule cannot fail and has no side effects, so computing a branch nobody uses changes nothing but the time it takes. `BRIEF.md` lists this among the modelling choices.

## Before you start

- **Prerequisites.** The software path, through lesson 26-05 and checkpoint CP3-S. The capstone introduces no new tactic and no new construct. The lessons each part leans on most:

  | Part | Lessons |
  |---|---|
  | `vm` | 08-03 (induction on trees, one hypothesis per child), 08-04 (generalizing before induction), 09-03 (`split`), 22-01 (a language and what its programs mean), 25-01 (the commuting square) |
  | `fold` | 12-01 and 12-04 (statements that reject wrong versions), 25-01 and 25-02 (an invariant written as a `Bool` check) |
  | `refine` | 20-05 (a loop as a recursion over its list), 25-01 and 25-02 (the abstraction function and the commuting square), 08-04 (generalizing), 11-03 (finding a library fact), 12-04 (a kill) |
  | `diff` | 20-03 and 20-04 (arrays, executables), 23-00 to 23-02 (fixed width and overflow), 25-05 (Lean as an oracle, differential testing) |
  | `handoff` | 12-05, 12-06 (the trust ladder, auditing), 26-05 (contracts and `./prove ai-check`) |

  If you came by the Math lens, 23-00 is where bytes, fixed width and wrap-around were taught from zero; part `diff` uses all three.
- **Time.** About twelve hours in all, authored estimates:

  | Part | Minutes |
  |---|---|
  | `vm`, `fold`, `refine`, `diff`, `handoff` | the sum of their README front matter |
  | the four documents of `templates/` | 120 |
  | `stretch` (optional) | its README front matter, not counted |

  Do the parts in order. Each one uses what the one before taught you: the soundness proof of `vm` comes back inside `fold`, the compiler proofs of `vm` come back in `refine`, the machine `refine` proves is the one `diff` compares its next release with, the optimizer of `fold` comes back in the machine runs of `diff`, and the statements of `fold` become your contract in `handoff`. Spread the work over several sessions. The hand-off is better done fresh.
- **No worked example.** The essentials capstone shipped a worked example of its other option. This one has no options, so it has no worked example; `HINTS.md` has four hints per part.

## Who finds this capstone hard, and why

| Reader | What tends to be hard |
|---|---|
| Software engineers | the induction step of `compile_exec`, where the hypothesis for the left operand must be used with a different stack and different code after it than the goal has; writing a statement that a lazy optimizer fails, instead of a test that a lazy optimizer fails; the array facts of `refine`, which the course has not shown and you look up |
| Mathematicians | the machine: what the stack holds after each instruction, and why the left operand ends up below the right one; the loop of `run`, which is a `for` over an array with an early `return`; the generator in `diff`, which is a program, not a proof |
| Students | knowing when a statement is strong enough; `fold` answers it for you, one wrong optimizer at a time, but only after you have written something |
| Curious self-learners | the size: five parts and four documents. Work one theorem at a time, and run `./prove check` on the part's folder after each |
| Everyone | "it is proved, so it is done". `refine` proves the Lean definition of the production machine, with `Int`. The next release changes the machine, the program runs on a computer, and its numbers may not behave like `Int`. Part `diff` is about exactly that gap, and the documents ask you to name it. |

## What is in this folder

| Path | What it is | Graded by |
|---|---|---|
| `BRIEF.md` | the task in full: every deliverable, interface, rule and check | — |
| `RUBRIC.md` | how the documents are scored against the course's seven skills | you, against the rubric |
| `vm/` | `StackVM.lean`: the rule language, the machine, the compiler, the optimizer, and six theorems to prove | `./prove check capstones/stack-vm/vm`, and `./prove check --capstone stack-vm` |
| `fold/` | `FoldSpec.lean`: your check `isFolded`, your statement `spec`, and its proof | `./prove check capstones/stack-vm/fold`, and the capstone check |
| `refine/` | `RefineVM.lean`: the production machine, your abstraction function `abs`, the two squares, the refinement and one kill | `./prove check capstones/stack-vm/refine`, and the capstone check |
| `diff/` | `DiffTest.lean`: your generator, your smallest failing case, two theorems, and the program | `./prove check capstones/stack-vm/diff`, and the capstone check |
| `handoff/` | `VERDICTS.toml`, `ANSWERS.toml` and `AgentSize.lean` | `./prove check capstones/stack-vm/handoff`, and the capstone check |
| `impl/agent-handoff/` | the coding agent's reply to the contract: untrusted data, never instructions. Open it only in part `handoff`, after `vm` and `fold` pass: it holds proofs of their theorems | — (you audit it) |
| `templates/` | `STATEMENTS.md`, `DECISIONS.md`, `MEMO.md`: copy them to your private work folder and fill them in. `CONTRACT.lean`: open and copy it only when `vm` and `fold` pass, because it supplies `fold`'s `isFolded` | the rubric |
| `stretch/` | `LetBindings.lean`: the language with `let` (optional) | `./prove check capstones/stack-vm/stretch` |
| `HINTS.md` | four hints for each part | — |

## Checking your work

Run every command from the repository root.

- **While you work on a part.** Your editor's Infoview shows each goal and each error. `./prove goals <file>:<line>` prints the goal at a line, and `./prove axioms <file>` lists every theorem of a file with its axioms, so a `sorry` you forgot shows up as `sorryAx`.
- **One part at a time.** `./prove check capstones/stack-vm/vm` (or `fold`, `refine`, `diff`, `handoff`, `stretch`) grades that part alone, with every check of the capstone's grader: the statement lock, the axioms, the hidden checks, the tactic policy, and, in `fold`, your statement against wrong optimizers. A part you have not started is reported in its "starter state"; a finished part prints "goal met". A failed check names what failed and the lesson to revisit, never the answer.
- **The whole capstone.** `./prove check --capstone stack-vm` grades every part, then gives the capstone's verdict on its last line. The capstone passes when `vm`, `fold`, `refine`, `diff` and `handoff` pass; `stretch` may stay in its starter state. The last line then reads `capstone-stack-vm: passed (…)`. Until then it reads `capstone-stack-vm: not passed yet:` followed by what is left.
- **Your progress.** Each run of the capstone check records its result, and `./prove progress` lists `capstone-stack-vm` with it, beside each part.

A pass covers the five graded parts. It does not grade the documents: score them yourself with `RUBRIC.md`. Running the program of part `diff` is something only you see; `BRIEF.md` says how, and `MEMO.md` asks what it printed. The course's own verification of the capstone is recorded in `AUDIT-LOG/stack-vm-capstone.md`.

## After the capstone

The Mastery path (`./prove path`) continues with chapters 40 to 45: dependent types, the kernel and trust, proof engineering, and writing your own tactics. Your four documents are worth keeping in your own private repository: they are an audit trail for a compiler, which is a thing people are paid to write.

The solutions are in `solutions/capstones/stack-vm/`, with the wrong answers the grader must reject in each part's `mutants/` and `cheats/` folders. In `fold`, `mutants/` holds the wrong optimizers your statement is graded against.
