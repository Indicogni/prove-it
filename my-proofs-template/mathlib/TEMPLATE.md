<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Your own work (Mathlib)

This folder holds your own theorems: a claim from your code, your coursework or your research, stated and proved in Lean. The course asks for one at each milestone (`MILESTONES.md`).

## It is private, and how to back it up

`math/my-proofs/` is gitignored, so `git` never commits it to your copy of the course, and it cannot land in a public repository by accident. Keep it that way. Do not paste its contents, customer data or unpublished research into third-party services.

Where each part of your work is saved (the same table as `START.md`, "Where your work is saved"):

| What | Where it lives | How it is saved |
|---|---|---|
| Exercise, gate and checkpoint files you edit | the course folder | commit and push them to your private copy of the course |
| Your own theorems | this folder | gitignored; back it up with `./prove my-proofs export --math <dir>` into its own private repository (below) |
| Your EXPLAIN IT notes | `NOTES.md` in each chapter folder | gitignored; copy them into `math/my-proofs/notes/` before you export |
| Your progress and logs | `.prove-out/` and your browser | not saved anywhere else |

To back this folder up: copy each chapter's `NOTES.md` into `math/my-proofs/notes/` (for example `math/my-proofs/notes/05.md`); run `./prove my-proofs export --math ../my-proofs-backup`, which writes your `.lean` and `.md` files to a new folder outside the course; create a new, empty, **private** repository on GitHub; then, in the new folder, `git init`, `git add -A`, `git commit -m "My proofs"`, `git remote add origin <your private repository's URL>` and `git push -u origin main`. For a later backup, export into a new, empty folder, copy its files over the backup's folder, then commit and push there. Never use a public fork: a fork of a public repository is public.

## Working here

- Write each claim in its own file, for example `Refund.lean`, with one `namespace` named like the file.
- Check a file the way the course checks its own: `./prove check math/my-proofs/Refund.lean`. It prints Lean's messages, including the output of `#print`, `#check` and `#eval` lines, and a verdict.
- See the proof state at a line: `./prove goals math/my-proofs/Refund.lean:12`.
- See what a theorem rests on: `./prove axioms math/my-proofs/Refund.lean`.
- Your editor elaborates these files like chapter files: open the course folder, not this one.

Files here are elaborated with the math package, so they can `import Mathlib` (or narrower Mathlib modules) using the Mathlib build you downloaded in 30-01: there is no second download.

If your milestones 1 to 5 are in `my-proofs/` (the core folder), copy your claim's file, `MILESTONES.md` and `DECISIONS.md` from there into this folder (lesson 31-04). This folder's own `MILESTONES.md` and `DECISIONS.md` came from the template and hold no answers, so copying over them loses nothing.

## Taking it with you

`./prove my-proofs export --math <dir>` writes a standalone Lake project to `<dir>` (outside the course): the course's `lean-toolchain`, the `lakefile.toml` from `export/` (it requires Mathlib at the course's tag), your `.lean` files under `MyProofs/`, and a `.gitignore` that keeps Lake's build folder `.lake/` (several GB with Mathlib) out of git, so `git add .` after `lake build` commits only your files. Then:

```sh
cd <dir>
lake exe cache get
lake build
```

`lake exe cache get` downloads Mathlib's build for the pinned revision; after any `lake update`, run it again before `lake build`.

`./prove doctor --project <dir>` checks that the project's toolchain and Mathlib revision still equal the course pins. Lesson 30-01 walks through this setup.

`DECISIONS.md` is where you record modelling choices: what each definition models, what it leaves out, and what a proof about it does not establish.

## Milestone 8: the capstone

The own-work thread ends in the capstone `capstones/your-theorem/`, which turns this folder into a finished project: your claim proved and tested against wrong versions, a blueprint, a contract, four short documents and the export above. Its `templates/` go into this folder, next to your files: copy `BLUEPRINT.md`, `STATEMENTS.md` and `MEMO.md` (and `CONTRACT.lean` with its `CONTRACT.check.toml` if you have none), and add the three sections of its `DECISIONS.md` to the end of yours instead of copying it over. `capstones/your-theorem/worked/` shows two finished capstones, one per branch.
