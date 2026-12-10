<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Your own work (core)

This folder holds your own theorems: a claim from your code, your coursework or your research, stated and proved in Lean. The course asks for one at each milestone (`MILESTONES.md`).

## It is private, and how to back it up

`my-proofs/` is gitignored, so `git` never commits it to your copy of the course, and it cannot land in a public repository by accident. Keep it that way. Do not paste its contents, customer data or unpublished research into third-party services.

Where each part of your work is saved (the same table as `START.md`, "Where your work is saved"):

| What | Where it lives | How it is saved |
|---|---|---|
| Exercise, gate and checkpoint files you edit | the course folder | commit and push them to your private copy of the course |
| Your own theorems | this folder | gitignored; back it up with `./prove my-proofs export <dir>` into its own private repository (below) |
| Your EXPLAIN IT notes | `NOTES.md` in each chapter folder | gitignored; copy them into `my-proofs/notes/` before you export |
| Your progress and logs | `.prove-out/` and your browser | not saved anywhere else |

To back this folder up: copy each chapter's `NOTES.md` into `my-proofs/notes/` (for example `my-proofs/notes/05.md`); run `./prove my-proofs export ../my-proofs-backup`, which writes your `.lean` and `.md` files to a new folder outside the course; create a new, empty, **private** repository on GitHub; then, in the new folder, `git init`, `git add -A`, `git commit -m "My proofs"`, `git remote add origin <your private repository's URL>` and `git push -u origin main`. For a later backup, export into a new, empty folder, copy its files over the backup's folder, then commit and push there. Never use a public fork: a fork of a public repository is public.

## Working here

- Write each claim in its own file, for example `Refund.lean`, with one `namespace` named like the file.
- Check a file the way the course checks its own: `./prove check my-proofs/Refund.lean`. It prints Lean's messages, including the output of `#print`, `#check` and `#eval` lines, and a verdict.
- See the proof state at a line: `./prove goals my-proofs/Refund.lean:12`.
- See what a theorem rests on: `./prove axioms my-proofs/Refund.lean`.
- Your editor elaborates these files like chapter files: open the course folder, not this one.

Files here are elaborated with the core package: Lean's own library (`Init`, `Std`), no Mathlib. For Mathlib, use `./prove my-proofs init --math`, which sets up `math/my-proofs/`.

## Taking it with you

`./prove my-proofs export <dir>` writes a standalone Lake project to `<dir>` (outside the course): the course's `lean-toolchain`, the `lakefile.toml` from `export/`, and your `.lean` files under `MyProofs/`, and a `.gitignore` that keeps Lake's build folder `.lake/` out of git, so `git add .` after `lake build` commits only your files. Then:

```sh
cd <dir>
lake build
```

`./prove doctor --project <dir>` checks that the project's toolchain still equals the course pin. Lesson 09-06 walks through this, and adds an executable to `export/lakefile.toml`.

`DECISIONS.md` is where you record modelling choices: what each definition models, what it leaves out, and what a proof about it does not establish.

## Milestone 8: the capstone

The own-work thread ends in the capstone `capstones/your-theorem/`, which turns this folder into a finished project: your claim proved and tested against wrong versions, a blueprint, a contract, four short documents and the export above. Its `templates/` go into this folder, next to your files: copy `BLUEPRINT.md`, `STATEMENTS.md` and `MEMO.md` (and `CONTRACT.lean` with its `CONTRACT.check.toml` if you have none), and add the three sections of its `DECISIONS.md` to the end of yours instead of copying it over. `capstones/your-theorem/worked/` shows two finished capstones, one per branch.
