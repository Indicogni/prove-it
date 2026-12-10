<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-25 The oracle driver of lesson 25-05

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner). Not blocking: the chapter ships the Lean-only fallback that AUTHORING §12.9 names ("25-05 the oracle driver end to end (fallback: Lean-only)"). Recorded 2026-12-01 by the chapter 25 lead.

## Evidence

CURRICULUM 25-05 asks for "a fixture implementation (optional Python, standard library only) … checked against [a compiled Lean model] by a driver the engine runs, with shrinking", and AUTHORING §7.15 says the engine runs a Python fixture "with a minimal environment (`PATH`, a scratch `HOME`)" and that "CI does not run fixtures; it checks committed fixture logs". Nothing in the engine does this today:

- `./prove help` and `./prove dev help` list no command that builds an executable, runs a fixture or compares two programs' outputs;
- `grep -rn -i "oracle\|python" tools/` finds no driver (`tools/ARCHITECTURE.md` mentions Python only in this sense: nowhere);
- `DECISIONS/open-09-06-run-output.md` records the same gap for a single program (a `run.toml` beside an example, deferred by the engine owner at about 60 lines, landing with `dev facts --env`).

## What the chapter does now

`chapters/25-refinement/demos/OracleRun.lean` is the whole oracle inside one Lean file, run by `#eval` and pinned by `#guard_msgs`:

- `Model.handle`: the key-value model of 25-01 and 25-03, answering the line protocol (`put k v`, `del k`, `get k`, `compact`);
- `Imp`: the implementation under test, written imperatively (an `Array` log, `let mut`, `for`), with a compaction that drops tombstones before it removes shadowed entries;
- `genReqs`, `differs`, `failures`, `firstFailure`, `shrink`: the generator, the comparison, the count, the search and a one-request-at-a-time shrinker.

Its facts (`25-refinement/demos/OracleRun#short`, `#long`, `#first`, `#found`, `#shrunk`, `#replies`) carry every number and sequence the lesson quotes. `demos/ParseReq.lean` pins the total parser of the protocol. The Lean model's `main` (reading standard input, printing one reply per line) is an example the 25-05 builder writes in the shape of `09-recursion-and-specs/examples/SortLines.lean`; its pure part is what the demos run. A Python fixture under `chapters/25-refinement/impl/` is optional and is not written until this request lands, so no lesson depends on it and no Python output is quoted.

## Request

A small driver, about the size of the `run.toml` feature of `open-09-06-run-output.md` (estimate: 120 lines including shrinking), for example:

1. `chapters/25-refinement/impl/<name>/oracle.toml`: `model` (a course `.lean` file with `main`, built in a scratch Lake project on the pin, as `run.toml` would), `impl` (`kvstore.py`, run with `python3`, the minimal environment of §7.15, and a timeout), `requests` (a committed request file) or `seeds` and `length` (the engine generates requests with the same generator as `OracleRun.genReqs`, so the two agree on the seeds).
2. For each request sequence, pipe it to both programs, compare outputs line by line, and on the first difference shrink by removing one line at a time while the outputs still differ.
3. `./prove dev facts --env` (or a new `dev oracle`) writes `generated/out/25-refinement/impl/<name>.oracle.txt`: sequences tried, the first difference, the shrunk sequence and both outputs, quotable with `{{output …}}`. CI checks the committed log and never runs Python (§7.15).

When it lands, the 25-05 builder adds `impl/kvstore.py` (standard library only, the Python lint of §7.15) with the same compaction bug as `Imp`, and one `:::expected` block of the recorded log; the Lean-only path stays as the default for learners without Python.

## Scope record (§16.3), fixer round 1 (2026-12-02)

The cross-language oracle that CURRICULUM 25-05 describes is cut for this release under AUTHORING §16.3, in favour of the Lean-only fallback that §12.9 allows. This file stays the engine request. The lesson now says so to the learner: 25-05 REASON states that `Imp` is imperative Lean standing in for code in another language, and that a real driver would send the same request lines to both executables and compare their output. `AUDIT-LOG/25.md` lists the cut among the open items.

## Engine owner resolution (branch fixes, 2026-12-02)

Not resolved in this round: the oracle driver (about 120 lines) was not built; the §16.3 cut record stands.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- **Deferred, later** (about 120 lines). Reason: the §16.3 cut record stands and 25-05 ships the Lean-only fallback that AUTHORING §12.9 names; no Mastery chapter needs an oracle.
