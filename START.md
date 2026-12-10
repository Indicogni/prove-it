<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Getting set up

You need Lean 4, pinned to one exact build, and the course engine `./prove`. Chapter 00 needs neither: it runs in your browser at [indicogni.com/learn/prove-it/](https://indicogni.com/learn/prove-it/). From chapter 01 on, pick one of three ways in. Each ends with `./prove doctor` printing "Ready."

The course repository is [github.com/Indicogni/prove-it](https://github.com/Indicogni/prove-it). Its front page, [README.md](https://github.com/Indicogni/prove-it/blob/main/README.md), says what the course covers, who it is for and how its files are licensed.

## What it takes

Measured on Linux on 2026-12-09, on the pinned Lean 4.36.0 and the Mathlib release `v4.36.0`:

| Part | Download | Disk | Memory | When you need it |
|---|---|---|---|---|
| Core course: the Lean toolchain, the engine and the chapters | the toolchain archive, then the course | about 4 GB: the toolchain about 3.1 GB; the engine's build folder `.lake/` about 0.7 GB, with its two programs `prove` (about 247 MB) and `prove-worker` (about 244 MB); the course files about 0.2 GB | under 1 GB for one check; allow a few GB with the editor open | from chapter 01 |
| Math package: Mathlib's build cache in `math/.lake` | about 0.5 GB, compressed | about 7.4 GB more | about 7.4 GB at the peak of one check of a Mathlib exercise, most of it Mathlib's files mapped into memory; the editor's Lean server needs about 4 GB more for an open Mathlib file, so 16 GB of memory is enough | from chapter 30 (Mathematics path and the math lens of Mastery) |

The first `./prove` command builds the engine, which takes minutes on a laptop. Later runs start at once. Codespaces and the dev container ship with the engine already built.

## Option 1: GitHub Codespaces (nothing to install)

You need a GitHub account and a browser. A codespace is a Linux machine that GitHub runs for you, with VS Code in your browser. Your edits live in the codespace until you commit and push them, so make the codespace from your own private copy of the course, never from the course's public repository: from there you could not push your work anywhere private.

1. **Make your private copy.** Follow "Make a private copy" in [Where your work is saved](#where-your-work-is-saved), below.
2. **Create the codespace on your copy.** On your copy's page (not the course's), choose **Code > Codespaces > New with options**, and pick the configuration: **Prove It (Lean 4, core)** for chapters 00–26 and 40–45, or **Prove It (Lean 4 + Mathlib)** for the Mathematics chapters.
3. **Wait** for the container to finish building. It installs elan and the pinned Lean toolchain with `scripts/get-tools.sh`, checks every SHA-256 against `tools.lock`, builds the engine, and runs `./prove doctor`. The math configuration also downloads Mathlib's build cache.
4. In the terminal at the bottom of the window, which opens at the repository root, run `./prove path` to see the paths and lenses, choose one (for example `./prove path math-express --lens math` if you already write proofs), then run `./prove next`.
5. **Commit and push** at the end of every session (the Source Control panel, or `git add -A`, `git commit -m "…"`, `git push` in the terminal).

Codespaces usage counts against your GitHub account's free quota; the math configuration asks for a larger machine, which uses the quota faster. A codespace you leave stopped is deleted after a period without use (30 days unless you change it in your GitHub settings), and with it every change you did not push.

## Option 2: the dev container on your machine

You need Docker, and VS Code with its Dev Containers extension.

0. **Get the course onto your machine and open a terminal in it**, as [Step 0](#step-0-get-the-course-and-open-a-terminal-in-it) below says.
1. In VS Code, choose **File > Open Folder** and open the `prove-it` folder (the one that holds `START.md`). Choose **Reopen in Container** when VS Code offers it, or run **Dev Containers: Reopen in Container** from the command palette (Ctrl+Shift+P, or Cmd+Shift+P on a Mac).
2. Wait for the container to build. It runs the same steps as a codespace, ending with `./prove doctor`. The containers are the same as in Codespaces: `.devcontainer/` (core) and `.devcontainer/math/`. They forward no ports and add no privileges.
3. In VS Code's terminal (**Terminal > New Terminal**), which opens at the repository root, run `./prove path`: it lists the six paths and three lenses. Choose one, for example `./prove path math-express --lens math` if you already write proofs, then run `./prove next`.

This is also the place to elaborate Lean code that an AI assistant or a teammate wrote for you, after reading it: elaborating a Lean file runs code (macros, `#eval`, `initialize`). The container is **not** a sandbox. It does not isolate the network, the repository (including `.git/`), or credentials your editor forwards into it. Lesson 00-05 says more.

One check cannot run here: `./prove check … --sandbox` needs a Linux host that allows unprivileged user namespaces.

## Option 3: install on your machine

You need a terminal and about 4 GB of disk (more for Mathlib, see the table above).

0. **Get the course onto your machine and open a terminal in it**, as [Step 0](#step-0-get-the-course-and-open-a-terminal-in-it) below says. Every command from here on runs in that terminal, at the repository root.
1. **elan and Lean.** On Linux or macOS, run `scripts/get-tools.sh`. On Windows, run

   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\get-tools.ps1
   ```

   Windows refuses to run a downloaded script by default ("running scripts is disabled on this system"); `-ExecutionPolicy Bypass` allows this one run and changes no setting. The script downloads elan's release archive and the Lean 4.36.0 toolchain archive, checks both SHA-256 values against `tools.lock`, discards any download that does not match, installs them under `.elan` in your home folder, and checks the commit that `lean --version` prints. It never pipes a script from the network into a shell.
2. **Put Lean on your `PATH`**, so that every new terminal finds `lean` and `lake` (the `PATH` is the list of folders a terminal searches for commands). Do it once. On macOS (zsh, the default shell), run `echo 'export PATH="$HOME/.elan/bin:$PATH"' >> ~/.zprofile`. On Linux (bash), run `echo 'export PATH="$HOME/.elan/bin:$PATH"' >> ~/.bashrc`. On Windows, `get-tools.ps1` adds `%USERPROFILE%\.elan\bin` to your user `PATH` for you; to check it, or to add it by hand, press Start, type "environment variables", open **Edit environment variables for your account**, select **Path**, choose **Edit**, then **New**, type `%USERPROFILE%\.elan\bin`, and choose **OK** twice. Then **close the terminal, open a new one**, and `cd prove-it` again.
3. **The engine.** Run `./prove doctor` (Windows: `.\prove.cmd doctor`). It builds the engine on first use, then prints one line per check and "Ready." On Windows, write `.\prove.cmd` wherever a page writes `./prove`: `.\prove.cmd check 05-02-ex1`.
4. **Mathlib (Mathematics path only, from chapter 30).** On Windows, first run `git config --global core.longpaths true`: Mathlib has file paths longer than Windows allows by default. Then run `scripts/get-tools.sh --math` (Windows: `powershell -ExecutionPolicy Bypass -File scripts\get-tools.ps1 -Math`), or `cd math`, `lake exe cache get`, `cd ..`. This downloads Mathlib's build cache once. Lesson 30-01 walks through it.

If you already use elan, `get-tools` keeps your elan and adds the pinned toolchain only if it is missing. If a folder for that toolchain exists but prints a different commit, `get-tools` stops and tells you.

## Step 0: get the course and open a terminal in it

Options 2 and 3 start here. A **terminal** is the window where you type commands; the **repository root** is the course's top folder, the one that holds `START.md`.

1. **Open a terminal.** On Windows: press Start, type PowerShell, and open **Windows PowerShell**. On macOS: open **Terminal** (Applications > Utilities, or Cmd+Space and type Terminal). On Linux: your distribution's terminal. A new terminal starts in your home folder.
2. **Get the course with Git** (recommended: you can save your work and take course fixes). Install Git first if you do not have it: on Windows, install **Git for Windows** from [git-scm.com](https://git-scm.com/download/win), accept its defaults, then close and reopen PowerShell; on macOS, run `xcode-select --install` and accept the prompt; on Linux, use your package manager (for example `sudo apt install git`). Then clone your private copy (see [Where your work is saved](#where-your-work-is-saved)), or, to look around first, the course itself:

   ```sh
   git clone https://github.com/Indicogni/prove-it.git
   ```

   This makes the folder `prove-it` in your home folder.
3. **Or get the course without Git**: on [the course's page](https://github.com/Indicogni/prove-it), choose **Code > Download ZIP**, unzip it, rename the folder it makes (`prove-it-main`) to `prove-it`, and move it into your home folder, so that it is `%USERPROFILE%\prove-it` on Windows and `~/prove-it` on macOS and Linux. A ZIP copy cannot take course fixes or push your work; you can switch to Git later.
4. **Go into the course folder**: `cd prove-it`.
5. **Check that you are at the repository root**: `dir START.md` on Windows, `ls START.md` on macOS and Linux. It prints the file's name. If it says the file is not found, you are in the wrong folder: `cd` into the folder that holds `START.md`.

Every command in the course runs there, at the repository root. When you open a new terminal, `cd prove-it` again first.

## What `./prove doctor` checks

- the commit that `lean --version` prints, against `tools.lock` (the version string is shown, but only the commit counts);
- the Mathlib revision and its build cache, if `math/` is set up;
- free disk space;
- a tiny real elaboration (core, and Mathlib if present);
- whether the sandboxed check is available ("sandbox available: yes" or "no");
- a hint for your editor.

Two lines are expected before chapter 30: Mathlib's cache is not downloaded yet, and "sandbox available: no". The second is expected on macOS, on Windows, in Codespaces and in the dev container; only a local install on Linux can run `./prove check … --sandbox`, and the course's CI gives the sandboxed verdict for everyone else.

## Your editor

The official Lean 4 extension for VS Code (`leanprover.lean4`) shows the proof state in the Infoview as you type, turns `\forall` into `∀`, and gives hover and go-to-definition into library source. Open the `prove-it` folder itself (**File > Open Folder**), not a chapter folder, so that the extension finds the pinned Lean. The workspace settings ask the extension to check with you before it installs any Lean version other than the pinned one. **The editor shows you the proof state; verdicts come from `./prove`.** One task comes with the repository (Terminal > Run Task): **Prove: check this file**.

Other editors work too: the Lean community maintains modes for Neovim and Emacs. The course does not test them.

## Telemetry

The course itself sends nothing anywhere: no analytics, no accounts, and your progress stays in your browser and in `.prove-out/`.

- **VS Code** sends usage data to its publisher unless you turn it off: set `telemetry.telemetryLevel` to `off` in your user settings (File > Preferences > Settings, search "telemetry"). A workspace file cannot change this setting, so the course cannot do it for you.
- **The Lean 4 extension** declares no telemetry setting in its `package.json` (checked on release v0.0.242).
- **Codespaces** is a GitHub service and is covered by GitHub's own terms.

## Where your work is saved

Milestones ask you to prove things about your own code or research, and every exercise you fill in is your work. Keep all of it in a **private** repository: one that only you, and people you invite, can read. Never put it in a fork of the public course repository: a fork of a public repository is public.

| What | Where it lives | How it is saved |
|---|---|---|
| Exercise, gate and checkpoint files you edit | the course folder (`chapters/`, `math/`, `checkpoints/`, …) | commit and push them to your private copy |
| Your own theorems | `my-proofs/` (and `math/my-proofs/`), made by `./prove my-proofs init` | gitignored, so never committed to the course copy; back them up with `./prove my-proofs export <dir>` into their own private repository (below) |
| Your EXPLAIN IT notes | `NOTES.md` in each chapter folder, made by `./prove notes NN` | gitignored; copy them into `my-proofs/notes/` before you export (below) |
| Your progress, hints opened, logs | `.prove-out/` on your machine, and your browser | not saved anywhere else |

**Make a private copy** (once):

1. On [the course's page](https://github.com/Indicogni/prove-it), choose **Use this template > Create a new repository**, pick **Private**, and create it. If the page shows no **Use this template** button, use the fallback: on GitHub, create a new, empty, **private** repository (no README), then, in a terminal ([Step 0](#step-0-get-the-course-and-open-a-terminal-in-it)):

   ```sh
   git clone https://github.com/Indicogni/prove-it.git
   cd prove-it
   git remote set-url origin https://github.com/<you>/<your-private-repo>.git
   git push -u origin main
   ```

2. From then on, work in a clone of your private copy (or a codespace on it), and push to it.

**Back up your own work** (whenever you like). `my-proofs/` is gitignored, so that it can never land in the course copy by accident. Give it its own private repository:

1. Copy your notes into it: put each chapter's `NOTES.md` into `my-proofs/notes/`, named by its chapter (for example `my-proofs/notes/05.md`).
2. Run `./prove my-proofs export ../my-proofs-backup` (Windows: `.\prove.cmd my-proofs export ..\my-proofs-backup`). It writes your `.lean` and `.md` files to a new folder next to the course, as a Lake project that builds on its own.
3. Create a new, empty, private repository on GitHub, then: `cd ../my-proofs-backup`, `git init`, `git add -A`, `git commit -m "My proofs"`, `git remote add origin https://github.com/<you>/<backup-repo>.git`, `git push -u origin main`.
4. For a later backup, export again into a new, empty folder, copy its files over your backup's folder, then commit and push there.

The same care applies to AI tools: do not paste proprietary code, unpublished research, customer data or credentials into a third-party AI tool without your organization's approval. Lesson 00-05 states the course's AI-use policy.

## Updating the course

The course gets fixes. To take them into your copy (you need Git, Step 0):

1. Commit your work first, on your own branch: `git switch -c my-work` the first time (then `git switch my-work`), `git add -A`, `git commit -m "My work"`.
2. Once: `git remote add upstream https://github.com/Indicogni/prove-it.git`.
3. Each time: `git fetch upstream`, then `git merge upstream/main`. If git reports a conflict in a file you edited, keep your lines inside the GAP regions and the course's lines outside them.
4. If `tools.lock` changed, run `get-tools` again (Option 3, step 1), then `./prove doctor`.

A Download ZIP copy cannot be updated: download the new ZIP into a new folder and copy your edited files across.

## If something goes wrong

- "running scripts is disabled on this system" (Windows): run the script as `powershell -ExecutionPolicy Bypass -File scripts\get-tools.ps1`, and run every course command through `.\prove.cmd`, which this policy does not block.
- `lake: command not found` (macOS, Linux) or "'lake' is not recognized as an internal or external command" or "The term 'lake' is not recognized" (Windows): Lean is not on your `PATH` in this terminal. Do Option 3, step 2, then close the terminal, open a new one, and `cd prove-it`.
- "No such file or directory" or "is not recognized" for `./prove` or `scripts/get-tools.sh`: you are not at the repository root. Do Step 0, items 4 and 5.
- `SHA-256 mismatch`: the download was damaged or changed upstream. Run `get-tools` again; if it still fails, write to feedback@indicogni.com.
- "Filename too long" during the Mathlib download (Windows): run `git config --global core.longpaths true`, then the download again.
- "imports are out of date" in the editor: use **Lean 4: Server: Restart File** from the command palette.
- Exit codes of `./prove`: 0 means passed or the expected outcome was met, 1 means the file does not do what its header says, 2 means a setup problem.
- Every run keeps its raw log under `.prove-out/`.
