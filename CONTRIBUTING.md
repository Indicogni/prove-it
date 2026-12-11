<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contributing

Thank you for helping. Corrections to prose, proofs and the engine are welcome as pull requests, or by email to feedback@indicogni.com. Security problems go through [SECURITY.md](SECURITY.md), not public issues.

Version 2 of the course is released, and `main` holds it. Open pull requests against `main`. CI runs the same checks on every pull request, and changes to protected paths need a maintainer's review (below).

[`AUTHORING.md`](AUTHORING.md) is the binding specification for everything in this repository; [`CURRICULUM.md`](CURRICULUM.md) describes each chapter. If a rule looks wrong, do not work around it: add a file under [`DECISIONS/`](DECISIONS/) marked "open question", with the evidence (a Lean message from a committed demo file, a timing, a failing `./prove` run), run `node scripts/ci/decisions-index.mjs` to update [`DECISIONS.md`](DECISIONS.md), and carry on with the rest.

## Ground rules

- **Machine-checked or absent.** Every `.lean` file elaborates and meets the outcome its `check.toml` declares; every solution meets its starter's goal. Run `./prove check --all`.
- **No hand-typed results.** Goals, Lean messages, axiom lists, counts, versions and sizes in prose come from `generated/` through `{{…}}` directives, `:::state`, `:::expected` or `:::read-the-error` (AUTHORING §9.7). Run `./prove dev facts` after changing any Lean file, and commit `generated/`.
- **Data before prose.** Lessons, paths, tactic and construct schedules, misconception and figure placements live in data files (`chapters/*/chapter.json`, `math/chapters/*/chapter.json`, `site/paths.json`, `site/misconceptions/`, `*/figures/figures.json`, `generated/schedule.*.json`). After changing one, run `node scripts/ci/split-check.mjs`.
- **Check a file only with `./prove`, the editor, or `lake lean`.** Plain `lake env lean <file>` ignores the package options the course relies on (AUTHORING §6).
- **Original writing only.** Never paste someone else's text or examples into an AI tool and ask for a rewrite.
- **No personal data.** No personal names, handles, home paths or personal emails anywhere, including commit messages. The author is Indicogni LLC (`Indicogni LLC <noreply@indicogni.com>`); the contact is feedback@indicogni.com.
- **Licences by path** are in [NOTICE.md](NOTICE.md). Every new file whose format allows a comment starts with its SPDX header.
- **Protected paths.** Changes to `**/check.toml`, `solutions/**`, `math/solutions/**`, `**/Hidden.lean`, gate skeleton statements, `tools/**`, `scripts/**`, `.github/**`, the shims (`prove`, `prove.ps1`, `prove.cmd`), `AGENTS.md`, `site/**`, `labs/**`, `generated/lean-kinds.json`, `generated/tactics.*.json`, `tools.lock`, `lean-toolchain`, `lakefile.toml`, `math/lakefile.toml`, `lake-manifest.json` and `.devcontainer/**` need a maintainer's review (`.github/CODEOWNERS`). CI re-runs witnesses, kills and hidden checks on them.

## Who edits what

- A **chapter builder** edits only its chapter folder, its `solutions/` mirror, its `chapter.json` and `figures/figures.json`, its fact shard `generated/facts/<NN>.json` and its states, its `AUDIT-LOG/<NN>.md`, and new files it creates under `DECISIONS/`. New construct rows, misconception rows and path changes go into its `chapter.json` as proposals.
- The **integrator** owns the global files: `site/paths.json`, `site/misconceptions/`, the registry schedules in `generated/schedule.*.json`, `generated/lean-kinds.json`, `DECISIONS.md` and `CURRICULUM.md`. It promotes proposals and regenerates global artefacts.
- The **engine owner** owns `tools/`, the root `lakefile.toml` and the selftest. Builders never edit the engine, the site generator or another chapter's files.

## Commands contributors use most

```sh
./prove check 05-02-ex1            # an exercise as a learner sees it
./prove check chapters/05-connectives/examples/OrSwap.lean
./prove check --gate 05            # grade the gate folder as a learner would
./prove check --all                # everything CI checks
./prove goals <file> --json        # proof states, as the site reads them
./prove axioms <file>              # each theorem's axiom closure
./prove dev facts [--check]        # generated/facts/, out/, states/
./prove dev gen [--check]          # PREDICT.md, CARDS.md, short URLs, chapter.json
./prove dev tactics [--check]      # the tactic registry
./prove dev constructs [--check]   # the construct registry
./prove dev selftest               # the engine's own tests
node scripts/ci/split-check.mjs    # the data files agree with each other
```

Exit codes: 0 passed or expected outcome met, 1 the file does not do what its header says, 2 a setup or authoring problem.

## Repository settings checklist (for the owner, at publish)

- [x] Private vulnerability reporting on.
- [x] Secret scanning with push protection on (Dependabot alerts on too).
- [x] Branch protection on `main`, requiring the `integrity`, `site`, `proofs` and `math package` checks (`proofs` and `math package` are the aggregate jobs over the shards of `proofs.yml`); no force pushes or deletion.
- [x] Branch protection on `main`: "Require review from Code Owners" on. Without it, `.github/CODEOWNERS` does not bind.
- [x] The `@Indicogni/maintainers` team exists and owns the protected paths in `.github/CODEOWNERS`.
- [x] Dependabot version updates for GitHub Actions (`.github/dependabot.yml`, monthly, grouped).
- [ ] Environment `name-denylist` created, with deployment branches limited to `main`, holding the secret `NAME_DENYLIST` for the weekly scan. No repository secret of that name (any branch could read it). The list is never committed.
- [x] Tag protection (ruleset "protect release tags" on `v*`) and immutable releases on.
- [x] "Template repository" on (Settings > General), so that the repository page offers **Use this template**, which `START.md` tells learners to use for their private copy. Until then, `START.md` gives the clone-and-push fallback.
