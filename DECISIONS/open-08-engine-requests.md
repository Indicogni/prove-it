<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-08 Engine requests from fixer round 1: stale outputs, and a way to require that `ih` is used

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open (engine owner). Not blocking. Recorded 2026-12-01 by the chapter 08 fixer, round 1.

## 1. `./prove dev facts` keeps outputs whose source is gone

**Evidence.** After the demo `demos/EarlyIntro.lean` was renamed to `demos/EarlyIntroAttempt.lean`, `generated/out/08-induction/demos/EarlyIntro.txt` and `generated/states/08-induction/demos/EarlyIntro.json` stayed in the tree, untracked, through several runs of `./prove dev facts --only 08`. A lesson could still quote them by key, and nothing would flag the missing source. The same happened in this round for the renamed exercises (`01-st-the-step-rfl-refused`, `02-ex1-append-nil`, `02-ex3-gauss-and-odd-squares`, `04-ex2m-odd-numbers-in-a-loop`), whose `generated/out/…` files the fixer deleted by hand.

**What the chapter does now.** The fixer deleted the stale files by hand.

**Request.** Have `./prove dev facts` (for the chapters it runs on) delete, or `--check` report, any file under `generated/out/<chapter>/` and `generated/states/<chapter>/` that has no source `.lean` file.

## 2. No way to refuse a library constant, or to require that `ih` is used

**Evidence.** `08-01-ex2m` (`succ_add'`) requires `induction`, but a step that never uses `ih` still passes: on a scratch copy with the §1 rows of `open-08-integrator-requests.md`, the learner proof

```lean
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [Nat.add_comm (m + 1) (k + 1), Nat.add_comm m (k + 1)]
    rfl
```

printed "goal met: pass". Two existing keys were tried. `constructs_deny = ["Nat.add_comm", "Nat.zero_add", "Nat.succ_eq_add_one"]` refuses nothing: `Grade.skillProblems` matches `constructs_deny` against syntax kinds, and a library constant has none (`tools/Grade/Policy.lean`). `names_used = { "succ_add'" = ["ih"] }` is met by the binder `| succ k ih` itself.

**What the chapter does now.** `08-01-ex2m/check.toml` keeps `tactics_deny = ["omega"]` and `tactics_require = { "succ_add'" = ["induction"] }` and records the gap in a comment; the item's README and hints teach the `show` route.

**Request.** Either (a) let `constructs_deny` (or a new key, `constants_deny`) refuse library constants by name, matched against the constants an identifier in the learner's region resolved to; or (b) a semantic check, `hypotheses_used = { "succ_add'" = ["ih"] }`, that the named local hypothesis occurs in the elaborated proof term of the learner's part (the term walk of check 13 already does this for theorem hypotheses).

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1:** **Resolved.** `./prove dev facts` deletes, for the chapters it runs on, each file under `generated/out/<chapter>/` and `generated/states/<chapter>/` whose source `.lean` file is gone, and `--check` reports it as STALE.
- **§2:** **Resolved (option a).** `constructs_deny` (and `constructs_deny_by_name`) may name a library constant: an identifier of the learner's lines that resolved to it is refused, "`Nat.add_comm` is not allowed in this exercise" (selftest row 233).

## Chapter 08 fixer, round 3 (2026-12-01)

- **§2 adopted.** `08-01-ex2m/check.toml` now has `constructs_deny = ["Nat.add_comm", "Nat.add_assoc"]` with a `constructs_deny_reason`, and the comment that recorded the gap is gone. The README names the two denied facts. On a scratch copy, the two step proofs that skip `ih` are refused, each with only a `policy:` finding. One rewrites with `Nat.add_comm (m + 1) (k + 1), Nat.add_comm m (k + 1)` and closes with `rfl`; the output is "`Nat.add_comm` is not allowed in this exercise: prove the step from the definition of + and ih, the way zero_add' is proved". The other rewrites with `Nat.add_assoc, Nat.add_comm 1 (k + 1), ← Nat.add_assoc` and gets the same refusal, naming `Nat.add_assoc`. The reference still passes.
- **For the engine owner:** while `math/chapters/08-induction/` (the §2.7 live file) existed, a `./prove dev facts` run on the binary from before 18:11 deleted every `generated/out/08-induction/…` and `generated/states/08-induction/…` file. It looked for each source under `math/chapters/` only. The same happened in each chapter that had a math folder. The `Facts.lean` change of 18:11, which puts a core chapter and its math folder in one shard, removes the cause. The outputs were regenerated with the new binary (`AUDIT-LOG/08.md`).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
