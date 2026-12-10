<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Your own work (Mathlib)

This folder holds your own theorems: a claim from your code, your coursework or your research, stated and proved in Lean. The course asks for one at each milestone (`MILESTONES.md`).

## It is private

`math/my-proofs/` is gitignored, so `git` never commits it. Keep it that way. If you want a history of it, create a **private** repository from an export (below), never a public fork: a fork of a public repository is public. Do not paste its contents, customer data or unpublished research into third-party services.

## Working here

- Write each claim in its own file, for example `Refund.lean`, with one `namespace` named like the file.
- Check a file the way the course checks its own: `./prove check math/my-proofs/Refund.lean`. It prints Lean's messages, including the output of `#print`, `#check` and `#eval` lines, and a verdict.
- See the proof state at a line: `./prove goals math/my-proofs/Refund.lean:12`.
- See what a theorem rests on: `./prove axioms math/my-proofs/Refund.lean`.
- Your editor elaborates these files like chapter files: open the course folder, not this one.

Files here are elaborated with the math package, so they can `import Mathlib` (or narrower Mathlib modules) using the Mathlib build you downloaded in 30-01: there is no second download.

If your milestones 1 to 5 are in `my-proofs/` (the core folder), copy your claim's file, `MILESTONES.md` and `DECISIONS.md` from there into this folder (lesson 31-04). This folder's own `MILESTONES.md` and `DECISIONS.md` came from the template and hold no answers, so copying over them loses nothing.

## Taking it with you

`./prove my-proofs export --math <dir>` writes a standalone Lake project to `<dir>` (outside the course): the course's `lean-toolchain`, the `lakefile.toml` from `export/` (it requires Mathlib at the course's tag), and your `.lean` files under `MyProofs/`. Then:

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
