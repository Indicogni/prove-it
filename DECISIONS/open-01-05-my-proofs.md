<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-01-05 Milestone 1 waits on `./prove my-proofs init`

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open, engine/integrator. Not blocking (01-05 ships a workaround). Same root cause as `DECISIONS/open-04-my-proofs-template.md`; recorded 2026-12-01 by the 01-05 lesson builder.

## Evidence

On a scratch copy of the course (`.prove-out/scratch/b0105/`):

```text
$ ./prove --root .prove-out/scratch/b0105 my-proofs init
course problem: my-proofs-template/core is missing, so there is nothing to copy
```

The manual route works: a file `my-proofs/MyTests.lean` (one `def`, three tests proved by `decide` and `rfl`, one `#guard` sweep), checked from the scratch root with `./prove check my-proofs/MyTests.lean`, printed `elaborated: no errors` and `goal met: pass  (no sorry; axioms: none)`.

## What the chapter does now

01-05 YOUR THEOREM (milestone 1, AUTHORING §5.4) tells the learner that `./prove my-proofs init` is not ready yet, to run `mkdir my-proofs`, to create `my-proofs/MyTests.lean` with a namespace of the same name, and to run `./prove check my-proofs/MyTests.lean`. This matches the wording 03-04 uses for milestone 2.

## Request

Ship `my-proofs-template/core/` (open-04). When it lands, replace step 1 of 01-05 YOUR THEOREM with "Run `./prove my-proofs init`" and drop the sentence that says it is not ready.

## Note from chapter 03 (fixer round 1, 2026-12-01)

`my-proofs-template/core/` now ships (`open-04-my-proofs-template.md`, resolved), and `./prove my-proofs init` copies it to `my-proofs/` (tried on a scratch copy: "copied 5 files from my-proofs-template/core/ to my-proofs/"; a `sorry` theorem added to `my-proofs/MyProofs.lean` then gave "goal not met: expected pass, got a proof that still has `sorry` (my_claim)" and `./prove axioms` listed "axioms: sorryAx (uses sorry)"). 03-04 YOUR THEOREM (milestone 2) now says "If you have no `my-proofs/` folder yet, run `./prove my-proofs init`" and refers to "your file from milestone 1 (`MyProofs.lean` from the template, or the file you made in lesson 01-05)". The 01-05 text is left to its owner; the request above still applies to it.

## Chapter applied (2026-12-01, chapter 01 fixer)

`my-proofs-template/core/` now exists. On a scratch copy, `./prove my-proofs init` printed "copied 5 files from my-proofs-template/core/ to my-proofs/: DECISIONS.md, MILESTONES.md, MyProofs.lean, TEMPLATE.md, export/lakefile.toml", and `./prove check my-proofs/MyProofs.lean` printed "goal met: pass". 01-05 YOUR THEOREM now starts with `./prove my-proofs init`, has the learner replace the example in `my-proofs/MyProofs.lean` (keeping `namespace MyProofs`), checks that file, and asks for the notes under "1 · 01-05: a test" in `my-proofs/MILESTONES.md`. The sentence saying the command was not ready is gone.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (verified): `my-proofs-template/core/` ships and `./prove my-proofs init` copies it (selftest rows 133, 134, 148 to 153); the chapter applied it. No engine item open.
