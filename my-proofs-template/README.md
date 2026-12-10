<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Own-work templates

Two templates for your own theorems (AUTHORING §5.4), copied by `./prove`:

| Command | Copies | To (gitignored) | Elaborated with |
|---|---|---|---|
| `./prove my-proofs init` | `core/` | `my-proofs/` | the core package (no Mathlib) |
| `./prove my-proofs init --math` | `mathlib/` | `math/my-proofs/` | the math package (its Mathlib, no second download) |

`./prove my-proofs export [--math] <dir>` turns the copy into a standalone Lake project outside the course, pinned to the course toolchain; `./prove doctor --project <dir>` checks that project's pins. Each template's `TEMPLATE.md` says how to work in it.

The own-work thread has eight milestones (`MILESTONES.md` in each template); the eighth is the capstone `capstones/your-theorem/`, whose own `templates/` are copied into the same folder.

Do not edit these templates for your own work: edit the copy. `init` never overwrites a file you already have.
