<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Getting set up

<!-- build-phase -->
> **Version 2 is being built.** The setup below is the finished design. Until the first release, `./prove` and its commands are under construction on this branch, and some steps may stop with a message saying a command is not built yet.
<!-- /build-phase -->

You need Lean 4, pinned to one exact build, and the course engine `./prove`. Chapter 00 needs neither: it runs in your browser at [indicogni.com/learn/prove-it/](https://indicogni.com/learn/prove-it/). From chapter 01 on, pick one of three ways in. Each ends with `./prove doctor` printing "Ready."

The course repository is [github.com/Indicogni/prove-it](https://github.com/Indicogni/prove-it).

## What it takes

<!-- build-phase -->
These are the design-time measurements. They are replaced by figures measured on a clean machine (`generated/env.json`) before the first release.
<!-- /build-phase -->

| Part | Disk | Memory | When you need it |
|---|---|---|---|
| Core course: the Lean toolchain, the engine and the chapters | about 3.5 GB (the toolchain alone is about 3.1 GB; the `prove` executable about 238 MB) | a few GB | from chapter 01 |
| Math package: Mathlib's build cache in `math/.lake` | about 7.3 GB more | up to several GB for one file that imports all of Mathlib | from chapter 30 (Mathematics path and the math lens of Mastery) |

The first `./prove` command builds the engine, which takes minutes on a laptop. Later runs start at once. Codespaces and the dev container ship with the engine already built.

## Option 1: GitHub Codespaces (nothing to install)

1. On the repository page, choose **Code > Codespaces > New with options**, and pick the configuration: **Prove It (Lean 4, core)** for chapters 00–26 and 40–45, or **Prove It (Lean 4 + Mathlib)** for the Mathematics chapters.
2. Wait for the container to finish building. It installs elan and the pinned Lean toolchain with `scripts/get-tools.sh`, checks every SHA-256 against `tools.lock`, builds the engine, and runs `./prove doctor`. The math configuration also downloads Mathlib's build cache.
3. In the terminal, run `./prove path` to choose your path, then `./prove next`.

Codespaces usage counts against your GitHub account's free quota; the math configuration asks for a larger machine, which uses the quota faster.

## Option 2: the dev container on your machine

With Docker and VS Code (Dev Containers extension) installed, open the folder and choose **Reopen in Container**. The containers are the same as in Codespaces: `.devcontainer/` (core) and `.devcontainer/math/`. They forward no ports and add no privileges.

This is also the place to elaborate Lean code that an AI assistant or a teammate wrote for you, after reading it: elaborating a Lean file runs code (macros, `#eval`, `initialize`). The container is **not** a sandbox. It does not isolate the network, the repository (including `.git/`), or credentials your editor forwards into it. Lesson 00-05 says more.

One check cannot run in the container: `./prove check … --sandbox` needs a Linux host that allows unprivileged user namespaces, which the container's default security profile blocks. `./prove doctor` reports "sandbox available: no" there, and the sandboxed verdict comes from the course's CI instead.

## Option 3: install on your machine

1. **elan and Lean.** Run `scripts/get-tools.sh` (Linux, macOS) or `scripts\get-tools.ps1` (Windows). It downloads elan's release archive and the Lean 4.36.0 toolchain archive, checks both SHA-256 values against `tools.lock`, discards any download that does not match, installs them under `~/.elan`, and checks the commit that `lean --version` prints. It never pipes a script from the network into a shell. Add `~/.elan/bin` to your `PATH` as it tells you.
2. **The engine.** `./prove doctor` builds it on first use (Windows: `.\prove.cmd doctor` or `.\prove.ps1 doctor`).
3. **Mathlib (Mathematics path only, from chapter 30).** Run `scripts/get-tools.sh --math`, or `cd math && lake exe cache get`. This downloads Mathlib's build cache once. Lesson 30-01 walks through it.

If you already use elan, `get-tools` keeps your elan and adds the pinned toolchain only if it is missing. If a folder for that toolchain exists but prints a different commit, `get-tools` stops and tells you.

## What `./prove doctor` checks

- the commit that `lean --version` prints, against `tools.lock` (the version string is shown, but only the commit counts);
- the Mathlib revision and its build cache, if `math/` is set up;
- free disk space;
- a tiny real elaboration (core, and Mathlib if present);
- whether the sandboxed check is available ("sandbox available: yes" or "no");
- a hint for your editor.

## Your editor

The official Lean 4 extension for VS Code (`leanprover.lean4`) shows the proof state in the Infoview as you type, turns `\forall` into `∀`, and gives hover and go-to-definition into library source. The workspace settings ask the extension to check with you before it installs any Lean version other than the pinned one. **The editor shows you the proof state; verdicts come from `./prove`.** One task comes with the repository (Terminal > Run Task): **Prove: check this file**.

Other editors work too: the Lean community maintains modes for Neovim and Emacs. The course does not test them.

## Telemetry

The course itself sends nothing anywhere: no analytics, no accounts, and your progress stays in your browser and in `.prove-out/`.

- **VS Code** sends usage data to its publisher unless you turn it off: set `telemetry.telemetryLevel` to `off` in your user settings (File > Preferences > Settings, search "telemetry"). A workspace file cannot change this setting, so the course cannot do it for you.
- **The Lean 4 extension** declares no telemetry setting in its `package.json` (checked on release v0.0.242).
- **Codespaces** is a GitHub service and is covered by GitHub's own terms.

## Keep your own work private

Milestones ask you to prove things about your own code or research. Put that in a **private** repository: on GitHub, use **Use this template** to create a private copy of the course, then run `./prove my-proofs init` (or `./prove my-proofs init --math`). Never put it in a fork of the public repository: a fork of a public repository is public. `my-proofs/` and `math/my-proofs/` are gitignored so they are not committed by accident.

The same care applies to AI tools: do not paste proprietary code, unpublished research, customer data or credentials into a third-party AI tool without your organization's approval. Lesson 00-05 states the course's AI-use policy.

## If something goes wrong

- `lake: command not found`: add `~/.elan/bin` to your `PATH`, or open a new terminal after running `get-tools`.
- `SHA-256 mismatch`: the download was damaged or changed upstream. Run `get-tools` again; if it still fails, write to feedback@indicogni.com.
- "imports are out of date" in the editor: use **Lean 4: Server: Restart File** from the command palette.
- Exit codes of `./prove`: 0 means passed or the expected outcome was met, 1 means the file does not do what its header says, 2 means a setup problem.
- Every run keeps its raw log under `.prove-out/`.
