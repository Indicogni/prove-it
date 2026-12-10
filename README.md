<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Prove It: Hands-On Mastery of Theorem Proving in Lean 4

*Lean checks the proof. You own the statement.*

A statement is a type, a proof is a value of that type, and Lean's small kernel checks only that the value fits the type. Whether the statement says what you meant is your job. This free course teaches you to state precisely what you mean as a theorem, to build a proof that a machine checks, and to say exactly what that proof does and does not establish.

> **Version 2 is released.** The course runs at [indicogni.com/learn/prove-it/](https://indicogni.com/learn/prove-it/); [Getting set up](https://indicogni.com/learn/prove-it/start/) is the first step.

The course lives in this repository: [github.com/Indicogni/prove-it](https://github.com/Indicogni/prove-it). Lean runs on your machine or in GitHub Codespaces, proof states and labs appear in your browser at [indicogni.com/learn/prove-it/](https://indicogni.com/learn/prove-it/), and every solution is included.

## Who it is for

You need comfort with some programming in any language, **or** comfort with some proof-based mathematics. Not both. New to both? Take Essentials on the Both lens: chapters 01 and 02 teach programming from zero, and [Your computer](https://indicogni.com/learn/prove-it/computer/) explains files, folders and the terminal. No logic, type theory or functional programming is assumed: all of it is taught from zero, and every lesson explains its ideas for both backgrounds.

- **You write software.** You start from programs you can run, see a test pass beside a proof that covers every input, and learn logic as a type system. The Software branch takes you to verified functions, data structures, codecs and state machines, and to checking what a proof about AI-written code does and does not establish.
- **You do mathematics.** You are treated as an expert in proof and a beginner in type theory. A fast lane takes you through the programming chapters, graded math-lens exercises start in chapter 03, and the Mathematics branch uses Mathlib for number theory, combinatorics, limits and algebra, ending with a formalization you plan yourself.
- **You are a student.** Chapter 00 runs in your browser with nothing to install. Small wins come every few minutes, paper proofs sit beside Lean proofs, and each worked step is labelled as a safe step or a choice.
- **You are curious.** You have read about AI provers or the Fermat formalization and want to understand what was checked. Essentials is a complete short course with a real ending, and chapter 45 gives an honest account of what Lean, Mathlib and AI can and cannot do.

## Paths

Every learner takes the spine (chapters 00–12), then one branch, then Mastery if they want it:

| Path | What it covers |
|---|---|
| Essentials | 55 lessons of the spine and a capstone: statements as types, proof states, connectives, quantifiers, equality, induction, automation, and auditing a proof |
| Software | the whole spine, then chapters 20–26 and a software capstone |
| Mathematics | the whole spine (or the express list), then chapters 30–36 with Mathlib and a formalization capstone |
| Mastery | dependent types, the kernel and its axioms, proof engineering, macros and tactics, proofs in an AI world, and (math lens) Mathlib in depth |

`site/paths.json` holds the exact lesson lists. The curriculum is described in [`CURRICULUM.md`](CURRICULUM.md).

## Start

Chapter 00 runs in your browser with nothing installed. From chapter 01 on you need Lean, an editor and the course engine `./prove`: [START.md](START.md) (also at [/start/](https://indicogni.com/learn/prove-it/start/)) walks through Codespaces, the dev container or a local install, from getting the course onto your machine (Git, or **Code > Download ZIP**) and opening a terminal, to `./prove doctor` printing "Ready.", with disk and memory needs and editor telemetry.

On Linux or macOS, with Git installed (macOS: `xcode-select --install`), a terminal and about 4 GB of disk:

```sh
git clone https://github.com/Indicogni/prove-it.git
cd prove-it                   # every command runs here, at the repository root
scripts/get-tools.sh          # installs elan and the pinned Lean, checking every SHA-256
./prove doctor                # ends with "Ready."
./prove path                  # choose your path and lens
./prove next                  # the next lesson's folder and link
```

On Windows, install Git for Windows, open PowerShell, and run:

```powershell
git clone https://github.com/Indicogni/prove-it.git
cd prove-it
powershell -ExecutionPolicy Bypass -File scripts\get-tools.ps1
```

Then close PowerShell, open it again, `cd prove-it`, and run `.\prove.cmd doctor`. On Windows, `.\prove.cmd` is the course command wherever a page writes `./prove`.

To keep your work, clone your own private copy instead of the course itself: see "Your own work" below.

## How it works

Each lesson opens with a prediction, settles it with a lab or a real Lean run, and only then explains. Every exercise is one command:

```sh
./prove check 05-02-ex1       # one exercise: starter state, or goal met
./prove check 05-02           # every exercise of a lesson
./prove goals <file>:<line>   # the real proof state at a line
./prove axioms <file>         # which axioms each theorem depends on
./prove check --gate 05       # grade a chapter gate
```

`./prove` is the course engine, a Lean program in `tools/`. It checks your file against the statement the exercise fixed, the axioms it allows and the tactics introduced so far, and prints the hints link and the raw log. Run `./prove help` for every command.

## Your own work

Every exercise you fill in and every theorem you prove about your own code or mathematics is yours. Keep it in a **private** repository, never in a fork of this one: a fork of a public repository is public. [START.md, "Where your work is saved"](START.md#where-your-work-is-saved) has the steps:

| What | Where it lives | How it is saved |
|---|---|---|
| Exercise, gate and checkpoint files you edit | the course folder | commit and push them to your private copy, made with **Use this template** or, without that button, by pushing a clone to a new empty private repository |
| Your own theorems | `my-proofs/` (and `math/my-proofs/`), made by `./prove my-proofs init` | gitignored; back them up with `./prove my-proofs export <dir>`, then `git init` there and push to a new private repository |
| Your EXPLAIN IT notes | `NOTES.md` in each chapter folder | gitignored; copy them into `my-proofs/notes/` before you export |
| Your progress and logs | `.prove-out/` and your browser | not saved anywhere else |

## Updating the course

Commit your work on your own branch first. Then, once, `git remote add upstream https://github.com/Indicogni/prove-it.git`; and each time, `git fetch upstream` and `git merge upstream/main`. If `tools.lock` changed, run `get-tools` again and `./prove doctor`. [START.md](START.md#updating-the-course) has the details.

## Licences

Lean files, scripts, the engine and data files are MIT ([LICENSE](LICENSE)); you may reuse every proof, including the solutions, commercially. Prose and figures are CC BY-NC-SA 4.0 ([LICENSE-TEXT](LICENSE-TEXT)). Details and third-party notices: [NOTICE.md](NOTICE.md).

## Disclaimer

Indicogni LLC provides this course as is, for education, without warranty of any kind. A machine-checked proof shows that the stated theorem follows from the definitions and axioms used. It does not show that the definitions match a real system, or that compiled code behaves like the model. Readers should not rely on course material for production or safety-critical systems without independent verification.

AI tools were used to help build this course, including drafting text, writing proofs and creating exercises. Indicogni LLC reviews and tests the material, but mistakes can slip through.

The course is not affiliated with the Lean FRO, Microsoft, the Mathlib community, or any AI vendor.

## Contact

Corrections, questions and security reports: feedback@indicogni.com (see [SECURITY.md](SECURITY.md) for security issues). Contributions: [CONTRIBUTING.md](CONTRIBUTING.md).
