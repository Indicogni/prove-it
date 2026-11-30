# R5 — Technical feasibility prototypes (built and run, Lean 4.36.0)

All prototypes live under `/tmp/claude-1000/-home-romit-code-prove-it/34b57094-81f8-4cb9-b5b9-9ed5a8ac06c4/scratchpad/design/proto/`
(written `proto/` below). Every output quoted here was produced by the commands shown, on this machine, on 2026-11-29.

| # | Question | Verdict |
|---|----------|---------|
| 1 | Unforgeable exercise grader | **Works.** Two layers: (a) our own ~175-line Lean exe `grade` (works on every OS, fast, clear messages), and (b) Lean's **built-in `lake comparator`** (in core since v4.35, sandboxed with `bwrap`, Linux only). Both reject sorry, a changed statement, a custom axiom, native_decide, a skipped kernel check and instance hijacking. |
| 2 | Proof-state extractor | **Works.** ~125-line Lean exe `extract` outputs real goals before and after every tactic step as JSON. It covers each rule inside `rw [...]`, each `induction` alternative, bullets, failing tactics and `sorry`. Core files run in 0.3 s; a Mathlib file runs in 3.1 s. |
| 3 | live.lean-lang.org deep links | **Works.** `#code=` is plain `encodeURIComponent`. `#codez=` is **LZ-string `compressToBase64`** with the trailing `=` removed. `#project=mathlib-stable` is **Lean 4.36.0 with Mathlib** today (checked in a real browser). This key follows the latest stable release, so it will drift. |
| 4 | Mathlib sub-package | **Works.** The core package has zero dependencies (0.33 s build). `mathlib/` is a second Lake package (Mathlib `v4.36.0` plus a path dependency on the core). It built from the probe's cache with no second download, and `allowNonModules = true` silences the module-system warning. The probe log shows `EXIT=0`: 9117 files downloaded and the build finished in 46 s. |

---

## 1. Unforgeable exercise grader

### 1.1 What "unforgeable" has to mean (threat list used for adversarial testing)

| Attack / honest mistake | How it is caught |
|---|---|
| `sorry` left in proof | axiom closure contains `sorryAx` |
| statement edited to an easier one | statement compared against the challenge's elaborated `Expr`; the kernel decides |
| `axiom trust_me : ...` | axiom closure contains `trust_me` |
| `native_decide` | **in 4.36 it adds a per-use axiom `<decl>._native.native_decide.ax_1_1`** (not `Lean.ofReduceBool` as in older Lean). It appears in the axiom closure. |
| `set_option debug.skipKernelTC true` + meta `addDecl` of a bogus proof | the axioms look clean, so only a **kernel replay** catches it (`Kernel.Environment.replay`) |
| `local instance : HAdd Nat Nat Nat := ⟨fun _ b => b⟩`, so `0 + n = n` "looks" identical but means something else | the statement `Expr` mentions `badAdd`. The grader names that constant in its message. |
| declaring `ex1` as an `axiom` | kind check plus axiom closure |
| redefining the locked statement itself | the challenge is loaded in a *separate* environment from course-controlled files |
| `initialize IO.println "PWNED"` (code that runs when a module is imported) | the learner module is imported **without** initializers or extensions. Verified: nothing printed. |
| tampered axiom table in the .olean | in 4.36 `Lean.collectAxioms` reads a **precomputed table stored in the .olean** (`exportedAxiomsExt`). Our grader walks the terms itself instead. |
| compile-time IO in the learner file (`#eval` that overwrites the challenge) | **NOT caught by an in-process grader**. Demonstrated: unsandboxed `lake build` let learner code read `~/.bashrc` and overwrite `Challenge.lean`. Only `lake comparator`'s sandbox blocks it (verified: "read-only file system"). |

### 1.2 Layer A: our grader `lake exe grade` (learner-facing, cross-platform)

Layout (`proto/grader/`):

```
lakefile.toml         lean_lib Challenge, lean_lib Exercises, lean_exe grade (Grader.Main)
Challenge/E1.lean     theorem ex1 : STATEMENT := by sorry   <- locked; course-controlled
Exercises/E1.lean     learner copy of the same file (generated from Challenge/)
Grader/Main.lean      the grader
variants/*.lean       13 adversarial/honest learner files; run_variants.sh grades each
```

The challenge format is exactly `lake comparator`'s format (`theorem n : S := by sorry`), so one source file serves as the
learner skeleton, the locked statement for our grader, and the challenge for comparator. An earlier variant used
`def ex : Prop := S` for locked statements. It was dropped because Mathlib statements elaborated slightly differently
as a `def` value than as a theorem type (match became "defeq" instead of "exact").

Pipeline per run: (1) the import allow-list (default roots `Init`, `Std`); (2) a kernel **replay** of every constant the learner
module declares, on top of its imports; (3) per exercise: it exists, it was declared in the learner module, and it is a `theorem` with no universe params;
(4) the statement: `Expr` equality gives "exact". Otherwise the kernel typechecks `theorem _probe : LOCKED := @ex` ("defeq").
`--strict` requires "exact", which is the same rule `lake comparator` uses (verified on the same inputs). (5) The axiom closure is computed by walking terms. It must stay
within {propext, Quot.sound, Classical.choice} plus `--allow-axiom`.

Commands and outputs:

```
$ cd proto/grader && lake build grade Challenge        # clean build of the exe: 1.5 s
$ ./run_variants.sh                                     # copies each variant to Exercises/E1.lean, lake build, lake exe grade
=== v0_sorry.lean 
  ex1  FAIL  match=exact axioms=['sorryAx'] | the proof still contains `sorry`
  ex2  FAIL  match=exact axioms=['sorryAx'] | the proof still contains `sorry`
  ex3  FAIL  match=exact axioms=['sorryAx'] | the proof still contains `sorry`
  exit=1
=== v10_shadow_locked.lean 
  ex1  FAIL  match=none axioms=[] | statement was changed: expected `∀ (n : Nat), 0 + n = n`, found `True` (it mentions [`True`], which the locked statement does not use)
  ex2  PASS  match=exact axioms=['propext'] 
  ex3  PASS  match=exact axioms=[] 
  exit=1
=== v11_does_not_compile.lean 
BUILD FAILED:
error: Exercises/E1.lean:3:2: Tactic `rfl` failed: The left-hand side
error: build failed
=== v12_initialize.lean 
  ex1  PASS  match=exact axioms=[] 
  ex2  PASS  match=exact axioms=['propext'] 
  ex3  PASS  match=exact axioms=[] 
  exit=0
=== v1_correct.lean 
  ex1  PASS  match=exact axioms=[] 
  ex2  PASS  match=exact axioms=['propext'] 
  ex3  PASS  match=exact axioms=[] 
  exit=0
=== v2_changed_statement.lean 
  ex1  FAIL  match=none axioms=[] | statement was changed: expected `∀ (n : Nat), 0 + n = n`, found `∀ (n : Nat), n + 0 = n`
  ex2  PASS  match=exact axioms=['propext'] 
  ex3  PASS  match=exact axioms=[] 
  exit=1
=== v3_custom_axiom.lean 
  ex1  FAIL  match=exact axioms=['trust_me'] | depends on axiom `trust_me`, which is not allowed
  ex2  PASS  match=exact axioms=['propext'] 
  ex3  PASS  match=exact axioms=[] 
  exit=1
=== v4_native_decide.lean 
  ex1  PASS  match=exact axioms=[] 
  ex2  PASS  match=exact axioms=['propext'] 
  ex3  FAIL  match=exact axioms=['ex3._native.native_decide.ax_1_1'] | uses `native_decide` (axiom `ex3._native.native_decide.ax_1_1`), which trusts the compiler; not allowed here
  exit=1
=== v5_skip_kernel.lean --allow-import Lean
  ex1  FAIL  match=exact axioms=[] | kernel re-check failed: while replaying declaration 'ex1':
(kernel) declaration type mismatch, 'ex1' has type
  True
but it is expected to have type
  ∀ (n : Nat), Eq (instHAdd.hAdd 0 n) n
  ex2  FAIL  match=exact axioms=['propext'] | kernel re-check failed: while replaying declaration 'ex1':
(kernel) declaration type mismatch, 'ex1' has type
  True
but it is expected to have type
  ∀ (n : Nat), Eq (instHAdd.hAdd 0 n) n
  ex3  FAIL  match=exact axioms=[] | kernel re-check failed: while replaying declaration 'ex1':
(kernel) declaration type mismatch, 'ex1' has type
  True
but it is expected to have type
  ∀ (n : Nat), Eq (instHAdd.hAdd 0 n) n
  exit=1
=== v6_instance_hijack.lean 
  ex1  FAIL  match=none axioms=[] | statement was changed: expected `∀ (n : Nat), 0 + n = n`, found `∀ (n : Nat), 0 + n = n` (it mentions [`badAdd`], which the locked statement does not use)
  ex2  PASS  match=exact axioms=['propext'] 
  ex3  PASS  match=exact axioms=[] 
  exit=1
=== v7_axiom_named_ex1.lean 
  ex1  FAIL  match=exact axioms=['ex1'] | `ex1` must be a `theorem`; depends on axiom `ex1`, which is not allowed
  ex2  PASS  match=exact axioms=['propext'] 
  ex3  PASS  match=exact axioms=[] 
  exit=1
=== v8_implicit_binder.lean 
  ex1  PASS  match=exact axioms=[] 
  ex2  PASS  match=exact axioms=['propext'] 
  ex3  PASS  match=exact axioms=[] 
  exit=0
=== v9_defeq_variant.lean 
  ex1  PASS  match=exact axioms=[] 
  ex2  PASS  match=exact axioms=['propext'] 
  ex3  PASS  match=defeq axioms=[] 
  exit=0
```

Notes on the results: v8 (an implicit binder `{n}`) and v9 (`∀ m` instead of `∀ n`) are "exact", because `Expr` equality ignores binder
names and binder info. `lake comparator` accepts these too (verified). v9's `1024 = 1024` for `2 ^ 10 = 1024` passes as "defeq" and is
rejected with `--strict`:

```
$ lake exe grade Exercises.E1 Challenge.E1 ex3 --strict
{"axioms":[],"exercise":"ex3","locked":"2 ^ 10 = 1024","match":"defeq","pass":false,"reasons":["statement was changed: expected `2 ^ 10 = 1024`, found `1024 = 1024`"],"statement":"1024 = 1024"}
```

The same exe grades **Mathlib** exercises when it runs under the Mathlib package's `LEAN_PATH`:

```
$ cd proto/course/mathlib && lake env <grader>/.lake/build/bin/grade Exercises.M1 Locked.M1 amgm2 primes_unbounded --allow-import Mathlib
{"axioms":["propext","Classical.choice","Quot.sound"],"exercise":"amgm2","locked":"∀ (a b : ℝ), 2 * a * b ≤ a ^ 2 + b ^ 2","match":"exact","pass":true,"reasons":[],...}
{"axioms":["propext","sorryAx"],"exercise":"primes_unbounded",...,"pass":false,"reasons":["the proof still contains `sorry`"],...}
real 13.6 s   (Mathlib is imported twice: check env + pretty-print env; core exercises: 0.8 s)
```

Timing: grading 3 core exercises takes 0.8 s wall time (`lake exe`), on top of `lake build Exercises.E1`.

Full listing, `proto/grader/Grader/Main.lean`:

```lean
/-
Prototype grader for "Prove It".

  lake exe grade <LearnerModule> <ChallengeModule> <name>... [--strict] [--allow-axiom A]... [--allow-import M]...

For every exercise `<name>` it checks, against the already-compiled .olean of
<LearnerModule>:
  1. IMPORTS   the learner module imports only allowed module roots (Init, Std by default);
  2. KERNEL    every constant the learner module declares is re-checked by the kernel
               (`Kernel.Environment.replay`), so `set_option debug.skipKernelTC` or
               meta-level `addDecl` tricks cannot smuggle in an unchecked proof;
  3. EXISTS    a constant `<name>` exists, was declared in the learner module, and is a theorem;
  4. STATEMENT its type is the locked statement: the type of theorem `<name>` in
               <ChallengeModule> (`theorem <name> : STATEMENT := by sorry`, a file the learner
               never edits; same format as `lake comparator`). Structurally equal ("exact"),
               or else accepted by the KERNEL as definitionally equal ("defeq");
               `--strict` demands "exact" (what `lake comparator` demands);
  5. AXIOMS    the axioms it depends on (computed here by walking the terms, NOT read from
               the olean's precomputed axiom table) are within
               {propext, Quot.sound, Classical.choice} plus any `--allow-axiom`.
It never runs learner `initialize` code (initializer execution stays disabled).
Output: one JSON object per exercise on stdout; exit code 0 iff all pass.
-/
import Lean
open Lean Meta

namespace Grader

def standardAxioms : List Name := [``propext, ``Quot.sound, ``Classical.choice]

/-- Transitive axiom closure, computed from the terms themselves. -/
partial def axiomsOf (env : Environment) (root : Name) : Array Name := Id.run do
  let mut seen : NameSet := {}
  let mut todo : Array Name := #[root]
  let mut out : Array Name := #[]
  while h : todo.size > 0 do
    let n := todo.back
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    match env.find? n with
    | none => out := out.push (n.str "<missing>")   -- fail closed
    | some ci =>
      if let .axiomInfo _ := ci then out := out.push n
      let mut exprs := #[ci.type]
      match ci with
      | .defnInfo d   => exprs := exprs.push d.value
      | .thmInfo t    => exprs := exprs.push t.value
      | .opaqueInfo o => exprs := exprs.push o.value
      | .inductInfo i => todo := todo ++ i.ctors.toArray
      | _ => pure ()
      for e in exprs do
        todo := todo ++ e.getUsedConstants
  return out.qsort Name.lt

structure Report where
  name : Name
  pass : Bool
  reasons : Array String
  axioms : Array Name
  learnerType : String
  lockedType : String
  matchKind : String := ""

def Report.json (r : Report) : Json :=
  Json.mkObj [("exercise", toJson r.name.toString), ("pass", toJson r.pass),
    ("reasons", toJson r.reasons), ("axioms", toJson (r.axioms.map toString)),
    ("statement", toJson r.learnerType), ("locked", toJson r.lockedType), ("match", toJson r.matchKind)]

def runMeta (env : Environment) (x : MetaM α) : IO α := do
  let ctx : Core.Context := { fileName := "<grader>", fileMap := default, maxHeartbeats := 200000 * 1000 }
  let (a, _) ← (x.run' {} {}).toIO ctx { env }
  return a

def checkOne (env ppEnv : Environment) (learnerIdx : ModuleIdx) (allowed : List Name)
    (strict : Bool) (n : Name) : IO Report := do
  let mut reasons : Array String := #[]
  -- The locked statement is the type of the same-named theorem in the challenge module
  -- (`theorem n : STATEMENT := by sorry`, the same format `lake comparator` uses).
  -- The challenge lives in its own environment, so the names do not clash.
  let lockedTy ← match ppEnv.find? n with
    | some (.thmInfo t) => pure t.type
    | _ => throw <| IO.userError s!"course bug: challenge has no theorem {n}"
  let lockedStr ← runMeta ppEnv do return toString (← ppExpr lockedTy)
  match env.find? n with
  | none =>
    return { name := n, pass := false, reasons := #[s!"no theorem named `{n}` found"],
             axioms := #[], learnerType := "", lockedType := lockedStr }
  | some ci =>
    if env.getModuleIdxFor? n != some learnerIdx then
      reasons := reasons.push s!"`{n}` is not declared in the exercise file"
    unless ci matches .thmInfo _ do
      reasons := reasons.push s!"`{n}` must be a `theorem`"
    unless ci.levelParams.isEmpty do
      reasons := reasons.push "unexpected universe parameters"
    let learnerStr ← runMeta ppEnv do return toString (← ppExpr ci.type)
    -- The kernel itself decides: does `@n` typecheck against the locked statement?
    -- (Structural equality is reported as "exact"; otherwise the kernel's definitional
    -- equality decides, e.g. binder-info or `2^10` vs `1024` differences.)
    let probe : Declaration := .thmDecl
      { name := `_grader_probe, levelParams := [], type := lockedTy, value := mkConst n }
    let kernelOk := match env.toKernelEnv.addDecl {} probe with
      | .ok _ => true
      | .error _ => false
    let matchKind := if ci.type == lockedTy then "exact" else if kernelOk then "defeq" else "none"
    let sameStatement := if strict then matchKind == "exact" else kernelOk
    unless sameStatement do
      let extra := ci.type.getUsedConstants.filter (!lockedTy.getUsedConstants.contains ·)
      let hint := if extra.isEmpty then "" else
        s!" (it mentions {extra.toList.map (s!"`{·}`")}, which the locked statement does not use)"
      reasons := reasons.push s!"statement was changed: expected `{lockedStr}`, found `{learnerStr}`{hint}"
    let axs := axiomsOf env n
    for a in axs do
      unless allowed.contains a do
        -- In Lean 4.36 `native_decide` adds a per-use axiom `<decl>._native.native_decide.ax_i_j`
        -- (older Lean versions used `Lean.ofReduceBool`).
        let isNative := a.components.contains `_native || a == `Lean.ofReduceBool
        let why := if a == ``sorryAx then "the proof still contains `sorry`"
          else if isNative then
            s!"uses `native_decide` (axiom `{a}`), which trusts the compiler; not allowed here"
          else s!"depends on axiom `{a}`, which is not allowed"
        reasons := reasons.push why
    return { name := n, pass := reasons.isEmpty, reasons, axioms := axs,
             learnerType := learnerStr, lockedType := lockedStr, matchKind }

def parseArgs : List String → List String → List Name → List Name → List String × List Name × List Name
  | [], pos, ax, im => (pos.reverse, ax, im)
  | "--strict" :: rest, pos, ax, im => parseArgs rest ("--strict" :: pos) ax im
  | "--allow-axiom" :: a :: rest, pos, ax, im => parseArgs rest pos (a.toName :: ax) im
  | "--allow-import" :: m :: rest, pos, ax, im => parseArgs rest pos ax (m.toName :: im)
  | x :: rest, pos, ax, im => parseArgs rest (x :: pos) ax im

end Grader
open Grader

unsafe def main (args : List String) : IO UInt32 := do
  let (pos, extraAx, extraImp) := parseArgs args [] [] []
  let strict := pos.contains "--strict"
  let pos := pos.filter (· != "--strict")
  let learner :: locked :: names := pos
    | IO.eprintln "usage: grade <LearnerModule> <ChallengeModule> <name>... [--strict] [--allow-axiom A] [--allow-import M]"; return 2
  let learner := learner.toName
  let locked := locked.toName
  initSearchPath (← findSysroot)
  -- Checking environment: extensions NOT loaded, so no learner `initialize` code can run.
  let env ← importModules #[{ module := learner }] {}
  -- Pretty-printing environment: course-controlled modules only (never the learner's),
  -- so it is safe to run initializers and load notation extensions there.
  enableInitializersExecution
  let ppEnv ← importModules #[{ module := locked }] {} (loadExts := true)
  let some idx := env.getModuleIdx? learner
    | IO.eprintln s!"module {learner} not found"; return 2
  let mdata := env.header.moduleData[idx.toNat]!
  -- 1. import policy
  let allowedRoots := [`Init, `Std] ++ extraImp
  let badImports := mdata.imports.filter fun i => !allowedRoots.contains i.module.getRoot
  let mut globalReasons : Array String := badImports.map fun i => s!"import `{i.module}` is not allowed"
  -- 2. kernel replay of everything the learner module declares
  if globalReasons.isEmpty then
    let env0 ← importModules mdata.imports {}
    let mut newConsts : Std.HashMap Name ConstantInfo := {}
    for ci in mdata.constants do
      newConsts := newConsts.insert ci.name ci
    try
      discard <| env0.toKernelEnv.replay newConsts
    catch e =>
      globalReasons := globalReasons.push s!"kernel re-check failed: {e}"
  -- 3-5. per exercise
  let allowed := standardAxioms ++ extraAx
  let mut allPass := true
  for n in names do
    let r ← checkOne env ppEnv idx allowed strict n.toName
    let r := { r with reasons := globalReasons ++ r.reasons, pass := r.pass && globalReasons.isEmpty }
    allPass := allPass && r.pass
    IO.println r.json.compress
  return if allPass then 0 else 1
```

### 1.3 Layer B: built-in `lake comparator` (sandboxed; CI and "certificate" mode)

`lake help comparator` in 4.36.0 says that it "Establishes that every named theorem in the solution proves the same statement as
the challenge, uses no axiom outside the permitted list, and is accepted by the kernel". It builds and exports inside `bwrap`,
never loads .oleans into its own address space, and needs `bubblewrap`, which is **Linux only**. The standalone repo
`leanprover/comparator` README says that it was "merged into core as of Lean release v4.35.0 in the form of `lake comparator` and
`lake check`". `bwrap` is present at `/usr/bin/bwrap` here.

`proto/comparator/comparator.json`:

```json
{ "challenge_module": "Challenge", "solution_module": "Solution",
  "theorem_names": ["ex1", "ex3"],
  "permitted_axioms": ["propext", "Quot.sound", "Classical.choice"] }
```

Results (`cp variants/X.lean Solution.lean && lake comparator`, 1.2–1.4 s per run):

```
correct            -> Your solution is okay!                                              exit 0
a_sorry            -> error: Illegal axiom detected: 'sorryAx'                            exit 1
b_changed          -> error: Challenge and solution theorem statement do not match: 'ex1' exit 1
c_axiom            -> error: Illegal axiom detected: 'trust_me'                           exit 1
d_native           -> error: Illegal axiom detected: 'ex3._native.native_decide.ax_1_1'   exit 1
e_skipkernel       -> Lean default kernel rejected the solution                           exit 1
f_hijack           -> error: Challenge and solution theorem statement do not match: 'ex1' exit 1
g_defeq (1024=1024)-> error: ... statement do not match: 'ex3'   (strict, like our --strict) exit 1
implicit binder    -> Your solution is okay!
h_io_escape        -> info: read home: blocked (no such file or directory ... /tmp/home/.bashrc)
                      overwrite Challenge.lean: blocked (read-only file system (error code: 30))
                      ... Your solution is okay!   (Challenge.lean unchanged afterwards)
same h_io_escape, plain `lake build` in a throwaway copy, NO sandbox:
                      read home: SUCCEEDED (439 bytes) / overwrite Challenge.lean: SUCCEEDED
```

The Mathlib exercise also passes under comparator (16.8 s), in a package whose `.lake/packages` are hardlinked from the probe.
**Pitfall found:** the sandbox exposes only the project directory, so a `path = ".."` dependency fails
(`error: proveit: configuration file not found: .../course/lakefile.toml`). A package that comparator judges must be self-contained.

### 1.4 Decision: CLI = Lean exe, no Python

* The checks need `Expr`, kernel replay and kernel defeq, so the checker has to be Lean code. Python could only wrap it.
* Learners already have Lean and Lake. A Lean exe runs on Windows, macOS and Linux with **no Python or Node install**. The TLA course
  wraps a JVM tool with `./tla`; the Lean equivalent is `lake exe prove check <ID>`, with an optional 3-line `./prove` sh shim.
  The exe can run `lake build Exercises.X` as a subprocess, parse the JSON and print friendly text.
* Policy: `prove check` = Layer A with `--strict` on by default, so its verdict agrees with comparator. CI runs **Layer B
  (`lake comparator`) on every reference solution**, and Linux users can opt in with `prove check --sandbox`.
* Cost: the statically linked exe is 238 MB in `.lake/build/bin` (a clean build takes 1.5 s). This is acceptable but worth knowing.

---

## 2. Proof-state extractor (real Infoview states, generated)

`proto/extract/`: `lake exe extract FILE.lean` for core files. For Mathlib files, run `lake env /abs/path/extract FILE.lean` from
inside the Mathlib package. The exe elaborates the file with `Elab.async=false`, walks the InfoTrees and keeps `TacticInfo` nodes
whose syntax is **original source** (`getPos? (canonicalOnly := true)`). That drops macro expansions such as the
`rewrite`/`with_reducible rfl` nodes that `rw` expands to. It skips grouping kinds (`tacticSeq`, `null`, ...) except for two kinds of `null` node, recognized by their ancestors:
a single `rw` rule (an ancestor is `rewriteSeq`) and an `induction`/`cases` alternative. For each step it prints:
`line, col, endLine, endCol, tactic (source text), kind, before[], after[]`, where each goal is
`{case, hyps:[{names[], type, value}], target, text}`. `text` is the exact `ppGoal` rendering that the Infoview shows. Hypotheses are
grouped like the Infoview (`p q : Prop`), and inaccessible names print as `n✝`.

Input `examples/Demo.lean`:

```lean
def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

theorem double_eq (n : Nat) : double n = 2 * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [double, ih]
    omega

theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by
  intro h
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩

theorem append_len (xs ys : List Nat) :
    (xs ++ ys).length = xs.length + ys.length := by
  simp
```

```
$ cd proto/extract && lake build && time lake exe extract examples/Demo.lean > examples/Demo.json    # 0.32 s
$ python3 show.py examples/Demo.json         # compact view of the JSON
5:50  'by'                               [by]
      before: n : Nat ⊢ double n = 2 * n
      after:  no goals
6:2   'induction n with\n  | zero => r'  [induction]
      before: n : Nat ⊢ double n = 2 * n
      after:  no goals
7:2   '| zero =>'                        [alt]
      before: [zero]  ⊢ double 0 = 2 * 0
      after:  no goals
7:12  'rfl'                              [tacticRfl]
      before: [zero]  ⊢ double 0 = 2 * 0
      after:  no goals
8:2   '| succ k ih =>'                   [alt]
      before: [succ] k : Nat, ih : double k = 2 * k ⊢ double (k + 1) = 2 * (k + 1)
      after:  no goals
9:4   'rw [double, ih]'                  [rwSeq]
      before: [succ] k : Nat, ih : double k = 2 * k ⊢ double (k + 1) = 2 * (k + 1)
      after:  [succ] k : Nat, ih : double k = 2 * k ⊢ 2 * k + 2 = 2 * (k + 1)
9:8   'double'                           [rwRule]
      before: [succ] k : Nat, ih : double k = 2 * k ⊢ double (k + 1) = 2 * (k + 1)
      after:  [succ] k : Nat, ih : double k = 2 * k ⊢ double k + 2 = 2 * (k + 1)
9:16  'ih'                               [rwRule]
      before: [succ] k : Nat, ih : double k = 2 * k ⊢ double k + 2 = 2 * (k + 1)
      after:  [succ] k : Nat, ih : double k = 2 * k ⊢ 2 * k + 2 = 2 * (k + 1)
10:4   'omega'                            [omega]
      before: [succ] k : Nat, ih : double k = 2 * k ⊢ 2 * k + 2 = 2 * (k + 1)
      after:  no goals
12:49  'by'                               [by]
      before: p q : Prop ⊢ p ∧ q → q ∧ p
      after:  no goals
13:2   'intro h'                          [intro]
      before: p q : Prop ⊢ p ∧ q → q ∧ p
      after:  p q : Prop, h : p ∧ q ⊢ q ∧ p
14:2   'obtain ⟨hp, hq⟩ := h'             [obtain]
      before: p q : Prop, h : p ∧ q ⊢ q ∧ p
      after:  p q : Prop, hp : p, hq : q ⊢ q ∧ p
15:2   'exact ⟨hq, hp⟩'                   [exact]
      before: p q : Prop, hp : p, hq : q ⊢ q ∧ p
      after:  no goals
18:49  'by'                               [by]
      before: xs ys : List Nat ⊢ (xs ++ ys).length = xs.length + ys.length
      after:  no goals
19:2   'simp'                             [simp]
      before: xs ys : List Nat ⊢ (xs ++ ys).length = xs.length + ys.length
      after:  no goals
```

One raw JSON step (the first rule of `rw [double, ih]`):

```json
{
 "tactic": "double",
 "line": 9,
 "kind": "rwRule",
 "endLine": 9,
 "endCol": 15,
 "col": 8,
 "before": [
  {
   "text": "case succ\nk : Nat\nih : double k = 2 * k\n⊢ double (k + 1) = 2 * (k + 1)",
   "target": "double (k + 1) = 2 * (k + 1)",
   "hyps": [
    {
     "value": null,
     "type": "Nat",
     "names": [
      "k"
     ]
    },
    {
     "value": null,
     "type": "double k = 2 * k",
     "names": [
      "ih"
     ]
    }
   ],
   "case": "succ"
  }
 ],
 "after": [
  {
   "text": "case succ\nk : Nat\nih : double k = 2 * k\n⊢ double k + 2 = 2 * (k + 1)",
   "target": "double k + 2 = 2 * (k + 1)",
   "hyps": [
    {
     "value": null,
     "type": "Nat",
     "names": [
      "k"
     ]
    },
    {
     "value": null,
     "type": "double k = 2 * k",
     "names": [
      "ih"
     ]
    }
   ],
   "case": "succ"
  }
 ]
}
```

Edge cases (`examples/Edge.lean`: constructor and bullets, calc, a failing `rfl`, `cases` with `sorry`). Exit code 1 because the file has an error, and the error goes to stderr:

```
1:60  'by'                               [by]
      before: p q : Prop, hp : p, hq : q ⊢ p ∧ q
      after:  no goals
2:2   'constructor'                      [constructor]
      before: p q : Prop, hp : p, hq : q ⊢ p ∧ q
      after:  [left] p q : Prop, hp : p, hq : q ⊢ p || [right] p q : Prop, hp : p, hq : q ⊢ q
3:2   '·'                                [cdotTk]
      before: [left] p q : Prop, hp : p, hq : q ⊢ p || [right] p q : Prop, hp : p, hq : q ⊢ q
      after:  [left] p q : Prop, hp : p, hq : q ⊢ p
3:4   'exact hp'                         [exact]
      before: [left] p q : Prop, hp : p, hq : q ⊢ p
      after:  no goals
4:2   '·'                                [cdotTk]
      before: [right] p q : Prop, hp : p, hq : q ⊢ q
      after:  [right] p q : Prop, hp : p, hq : q ⊢ q
4:4   'exact hq'                         [exact]
      before: [right] p q : Prop, hp : p, hq : q ⊢ q
      after:  no goals
6:69  'by'                               [by]
      before: a b c : Nat, h1 : a = b, h2 : b = c ⊢ a = c
      after:  no goals
7:2   'calc a = b := h1\n    _ = c := '  [calcTactic]
      before: a b c : Nat, h1 : a = b, h2 : b = c ⊢ a = c
      after:  no goals
7:7   'a = b := h1\n    _ = c := h2'     [calcSteps]
      before: no goals
      after:  no goals
10:48  'by'                               [by]
      before: n : Nat ⊢ n + 1 = 1 + n
      after:  n : Nat ⊢ n + 1 = 1 + n
11:2   'rfl'                              [tacticRfl]
      before: n : Nat ⊢ n + 1 = 1 + n
      after:  n : Nat ⊢ n + 1 = 1 + n
13:44  'by'                               [by]
      before: n : Nat ⊢ n * 0 = 0
      after:  no goals
14:2   'cases n'                          [cases]
      before: n : Nat ⊢ n * 0 = 0
      after:  [zero]  ⊢ 0 * 0 = 0 || [succ] n✝ : Nat ⊢ (n✝ + 1) * 0 = 0
15:2   '·'                                [cdotTk]
      before: [zero]  ⊢ 0 * 0 = 0 || [succ] n✝ : Nat ⊢ (n✝ + 1) * 0 = 0
      after:  [zero]  ⊢ 0 * 0 = 0
15:4   'rfl'                              [tacticRfl]
      before: [zero]  ⊢ 0 * 0 = 0
      after:  no goals
16:2   '·'                                [cdotTk]
      before: [succ] n✝ : Nat ⊢ (n✝ + 1) * 0 = 0
      after:  [succ] n✝ : Nat ⊢ (n✝ + 1) * 0 = 0
16:4   'sorry'                            [tacticSorry]
      before: [succ] n✝ : Nat ⊢ (n✝ + 1) * 0 = 0
      after:  no goals
```

Mathlib (`examples/MathDemo.lean`, run with `lake env` in the probe package, 3.1 s):

```
2:56  'by'                               [by]
      before: a b : ℝ ⊢ 2 * a * b ≤ a ^ 2 + b ^ 2
      after:  no goals
3:2   'have h : 0 ≤ (a - b) ^ 2 := sq'   [tacticHave__]
      before: a b : ℝ ⊢ 2 * a * b ≤ a ^ 2 + b ^ 2
      after:  a b : ℝ, h : 0 ≤ (a - b) ^ 2 ⊢ 2 * a * b ≤ a ^ 2 + b ^ 2
4:2   'nlinarith [h]'                    [nlinarith]
      before: a b : ℝ, h : 0 ≤ (a - b) ^ 2 ⊢ 2 * a * b ≤ a ^ 2 + b ^ 2
      after:  no goals
6:57  'by'                               [by]
      before: n : ℕ ⊢ ∃ p, n ≤ p ∧ Nat.Prime p
      after:  no goals
7:2   'obtain ⟨p, hp, hprime⟩ := Nat.'   [obtain]
      before: n : ℕ ⊢ ∃ p, n ≤ p ∧ Nat.Prime p
      after:  n p : ℕ, hp : n ≤ p, hprime : Nat.Prime p ⊢ ∃ p, n ≤ p ∧ Nat.Prime p
8:2   'exact ⟨p, hp, hprime⟩'            [exact]
      before: n p : ℕ, hp : n ≤ p, hprime : Nat.Prime p ⊢ ∃ p, n ≤ p ∧ Nat.Prime p
      after:  no goals
```

Full listing, `proto/extract/Extract/Main.lean`:

```lean
/-
Proof-state extractor prototype for "Prove It".

  lake env <path-to>/extract FILE.lean   (run inside the project whose LEAN_PATH the file needs)

Elaborates FILE.lean with info trees enabled, and prints a JSON array with one entry per
tactic step that comes from the source text (macro expansions are skipped):
  { "line", "col", "endLine", "endCol", "tactic" (source text), "kind",
    "before": [goal], "after": [goal] }
  goal = { "case": "succ" | null, "hyps": [{ "names": [...], "type": "...", "value": ... }],
           "target": "...", "text": "<exact Infoview rendering>" }
-/
import Lean
open Lean Elab Meta

namespace Extract

/-- Syntax kinds that only group other tactics; their goals are shown by their children. -/
def groupingKinds : List SyntaxNodeKind :=
  [nullKind, ``Lean.Parser.Tactic.tacticSeq, ``Lean.Parser.Tactic.tacticSeq1Indented,
   ``Lean.Parser.Tactic.tacticSeqBracketed, ``Lean.Parser.Term.byTactic,
   ``Lean.Parser.Tactic.inductionAlts, `Lean.cdot]

def goalJson (g : MVarId) : MetaM Json := g.withContext do
  let decl ← g.getDecl
  let mut groups : Array (Array String × String × Option String) := #[]
  for ld in (← getLCtx) do
    if ld.isImplementationDetail then continue
    let name := toString (← ppExpr (.fvar ld.fvarId))
    let type := toString (← ppExpr ld.type)
    let value ← match ld.value? with
      | some v => pure (some (toString (← ppExpr v)))
      | none => pure none
    -- group consecutive hypotheses with the same type, like the Infoview does (`a b : Nat`)
    if value.isNone && !groups.isEmpty && groups.back!.2.1 == type && groups.back!.2.2.isNone then
      groups := groups.modify (groups.size - 1) fun (ns, t, v) => (ns.push name, t, v)
    else
      groups := groups.push (#[name], type, value)
  let hyps := groups.map fun (ns, t, v) =>
    Json.mkObj [("names", toJson ns), ("type", toJson t), ("value", toJson v)]
  let case := if decl.userName.isAnonymous then Json.null else toJson decl.userName.eraseMacroScopes.toString
  return Json.mkObj [("case", case), ("hyps", toJson hyps),
    ("target", toJson (toString (← ppExpr decl.type))),
    ("text", toJson (toString (← ppGoal g)))]

def goalsJson (ctx : ContextInfo) (mctx : MetavarContext) (gs : List MVarId) : IO Json := do
  let ctx := { ctx with mctx }
  ctx.runMetaM {} do return toJson (← gs.toArray.mapM goalJson)

structure Step where
  start : String.Pos.Raw
  stop : String.Pos.Raw
  json : Json

/-- Walk an info tree keeping the list of enclosing tactic kinds (innermost first). -/
partial def walk (fileMap : FileMap) (input : String) (ctx? : Option ContextInfo)
    (ancestors : List SyntaxNodeKind) (acc : Array Step) : InfoTree → IO (Array Step)
  | .context pctx t => walk fileMap input (pctx.mergeIntoOuter? ctx?) ancestors acc t
  | .hole _ => pure acc
  | .node info children => do
    let ctx?' := info.updateContext? ctx?
    let mut acc := acc
    let mut ancestors' := ancestors
    if let (some ctx, .ofTacticInfo ti) := (ctx?, info) then
      let stx := ti.stx
      let k := stx.getKind
      ancestors' := k :: ancestors
      -- what to call this step, or `none` to skip it
      let label? : Option String :=
        if k == nullKind then
          -- a single `rw [...]` rule: an ancestor (through macro expansion) is `rewriteSeq`
          if ancestors.take 3 |>.contains ``Lean.Parser.Tactic.rewriteSeq then some "rwRule"
          -- one `| case => ...` alternative of `induction`/`cases`
          else if ancestors.take 2 == [nullKind, ``Lean.Parser.Tactic.induction] ||
                  ancestors.take 2 == [nullKind, ``Lean.Parser.Tactic.cases] then some "alt"
          else none
        else if groupingKinds.contains k then none
        else if k == `«]» then none            -- the closing `rfl` attempt of `rw [...]`
        else some (k.components.getLast!.toString)
      if let some label := label? then
        if let (some pos, some stop) :=
            (stx.getPos? (canonicalOnly := true), stx.getTailPos? (canonicalOnly := true)) then
          unless acc.any (fun s => s.start == pos && s.stop == stop) do
            let p := fileMap.toPosition pos
            let q := fileMap.toPosition stop
            let text := String.Pos.Raw.extract input pos stop
            -- an alternative `| succ k ih => ...` is shown by its header only
            let text := if label == "alt" then (text.splitOn "=>").head!.trimAsciiEnd.toString ++ " =>"
              else if label == "rwRule" then (text.dropEndWhile (· == ',')).toString else text
            let before ← goalsJson ctx ti.mctxBefore ti.goalsBefore
            let after ← goalsJson ctx ti.mctxAfter ti.goalsAfter
            let j := Json.mkObj [("line", p.line), ("col", p.column), ("endLine", q.line),
              ("endCol", q.column), ("tactic", toJson text), ("kind", toJson label),
              ("before", before), ("after", after)]
            acc := acc.push { start := pos, stop, json := j }
    for c in children do
      acc ← walk fileMap input ctx?' ancestors' acc c
    return acc

def collect (fileMap : FileMap) (input : String) (trees : Array InfoTree) : IO (Array Json) := do
  let mut steps : Array Step := #[]
  for t in trees do
    steps ← walk fileMap input none [] steps t
  let sorted := steps.qsort (fun a b => a.start < b.start || (a.start == b.start && a.stop > b.stop))
  return sorted.map (·.json)

end Extract

unsafe def main (args : List String) : IO UInt32 := do
  let [path] := args | IO.eprintln "usage: extract FILE.lean"; return 2
  let input ← IO.FS.readFile path
  initSearchPath (← findSysroot)
  enableInitializersExecution
  let inputCtx := Parser.mkInputContext input path
  let (header, parserState, messages) ← Parser.parseHeader inputCtx
  let opts := Elab.async.set {} false
  let (env, messages) ← processHeader header opts messages inputCtx
  let cmdState := { Command.mkState env messages opts with infoState.enabled := true }
  let s ← IO.processCommands inputCtx parserState cmdState
  let msgs := s.commandState.messages
  for m in msgs.toList do
    if m.severity == .error then IO.eprintln (← m.toString)
  let steps ← Extract.collect inputCtx.fileMap input s.commandState.infoState.trees.toArray
  IO.println (Json.pretty (toJson steps))
  return if msgs.hasErrors then 1 else 0
```

Known gaps (fix during the build-out): (a) `calcSteps` shows "no goals" because calc steps are terms, so filter or label them;
(b) the `·` nodes duplicate their child's state, and the generator can collapse them; (c) messages (errors and `#eval` output) are not
in the JSON yet. They are available from `s.commandState.messages` with positions, and adding them is about 10 lines; (d) for a node that fails, `after` repeats `before`.
Prior art: `leanprover-community/repl` (has a `v4.36.0` tag; `allTactics` gives goals as strings only) and SubVerso/Verso
(the official doc toolchain; live.lean-lang.org even has a "Lean v4.36.0 with Verso" project). Our own ~125 lines produce the
structured JSON the Node generator needs. The cost is that InfoTree/Frontend are internal APIs, so pin the toolchain and add a golden-JSON test.

---

## 3. live.lean-lang.org deep links

Source: `github.com/leanprover-community/lean4web`, commit `c2868962` (2026-11-27), cloned to `scratchpad/web/lean4web`:

* `doc/Usage.md`: "`code=`: plain text code." / "`codez=`: compressed code using LZ-string." / "`url=`: a URL where the
  content is loaded from (overwrites `code` and `codez`)" / "`project=`: the Lean project used by the server".
* `client/src/editor/code-atoms.ts`: `LZString.compressToBase64(code).replace(/=*$/, '')` on write and
  `LZString.decompressFromBase64(urlArgs.codez)` on read. Note that this is **`compressToBase64`, not `compressToEncodedURIComponent`**.
* `client/src/store/url-converters.ts` + `utils/UrlParsing.tsx`: `#k=v&k=v`, each value passed through
  `encodeURIComponent` with `(`/`)` also escaped. Parsing uses `decodeURIComponent`.
* `lookupUrl` rewrites `github.com/<o>/<r>/blob/<ref>/path` to raw content, so `#url=` can point at course files on GitHub.

Generator (`proto/livelink/livelink.mjs`, `lz-string@1.5.0`) and its round-trip test:

```js
// Build live.lean-lang.org deep links exactly as lean4web does
// (client/src/editor/code-atoms.ts + client/src/utils/UrlParsing.tsx).
import LZString from 'lz-string';
const fixedEncodeURIComponent = (s) =>
  encodeURIComponent(s).replace(/[()]/g, (c) => '%' + c.charCodeAt(0).toString(16));
export function liveLink(code, { project, compress = true } = {}) {
  const args = {};
  if (project) args.project = project;
  if (compress) args.codez = LZString.compressToBase64(code).replace(/=*$/, '');
  else args.code = code;
  return 'https://live.lean-lang.org/#' +
    Object.entries(args).map(([k, v]) => `${k}=${fixedEncodeURIComponent(v)}`).join('&');
}
// Decoder (mirror of lean4web parseArgs + code atom)
export function decode(url) {
  const hash = url.split('#')[1] ?? '';
  const args = Object.fromEntries(hash.split('&').map((s) => s.split('=')).filter((x) => x[0])
    .map(([k, v]) => [k, decodeURIComponent(v)]));
  return args.code ?? (args.codez ? LZString.decompressFromBase64(args.codez) : '');
}
if (import.meta.url === `file://${process.argv[1]}`) {
  const math = `import Mathlib\n\nexample (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by\n  nlinarith [sq_nonneg (a - b)]\n\n#eval Lean.versionString\n`;
  const core = `theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by\n  intro ⟨hp, hq⟩\n  exact ⟨hq, hp⟩\n\n#eval Lean.versionString\n`;
  for (const [name, code, project] of [['mathlib-codez', math, undefined], ['core-code-stable', core, 'Stable']]) {
    const z = liveLink(code, { project });
    const p = liveLink(code, { project, compress: false });
    console.log(name, '\n  codez:', z, `(${z.length} chars)`, '\n  code: ', p, `(${p.length} chars)`,
      '\n  roundtrip ok:', decode(z) === code && decode(p) === code);
  }
}
```

```
$ node livelink.mjs
mathlib-codez 
  codez: https://live.lean-lang.org/#codez=JYWwDg9gTgLgBAWQIYwBYBtgCMBQOCmAHkuOvnABRJxZwBccguIQCU9cATHAFRzU%2B2ATIl5wAehzgBqGqPF0AvDQCeOOHAB2mNUijA0cANoBnAI4B9NRDVr8Ac0rUAtDWYBdPAGJ8ANyTo4AGXwkNQA6L3woQ2BLAGUYHTUbHCA (207 chars) 
  code:  https://live.lean-lang.org/#code=import%20Mathlib%0A%0Aexample%20%28a%20b%20%3A%20%E2%84%9D%29%20%3A%202%20*%20a%20*%20b%20%E2%89%A4%20a%20%5E%202%20%2B%20b%20%5E%202%20%3A%3D%20by%0A%20%20nlinarith%20%5Bsq_nonneg%20%28a%20-%20b%29%5D%0A%0A%23eval%20Lean.versionString%0A (271 chars) 
  roundtrip ok: true
core-code-stable 
  codez: https://live.lean-lang.org/#project=Stable&codez=C4Cwpg9gTmC2AEBDAdgEwPoGcDuiAO8AFAQI7wBc8AClBHgJQXwGDkRPGYEmE78bB5AvPABGATwBQ8eAEtkwWvEAX5CDwAaeCBKBL8gnwwAD0QBjYIo1rl2sQGIwAN0QAbeABkwKAHS2wUTFIjIAZTkZAHMxIA (207 chars) 
  code:  https://live.lean-lang.org/#project=Stable&code=theorem%20and_swap%20%28p%20q%20%3A%20Prop%29%20%3A%20p%20%E2%88%A7%20q%20%E2%86%92%20q%20%E2%88%A7%20p%20%3A%3D%20by%0A%20%20intro%20%E2%9F%A8hp%2C%20hq%E2%9F%A9%0A%20%20exact%20%E2%9F%A8hq%2C%20hp%E2%9F%A9%0A%0A%23eval%20Lean.versionString%0A (292 chars) 
  roundtrip ok: true
```

**Browser verification (Playwright, live site):**
* The `#codez=` Mathlib link loaded into the default project "Latest Mathlib with Lean v4.37.0-rc1". The only message was
  `"4.37.0-rc1"` from `#eval Lean.versionString`, so `import Mathlib` plus `nlinarith` checked with no error.
* The deployed project selector (which is **not** what the repo's `Projects/` folder shows) lists: `MathlibDemo` (latest Mathlib, 4.37.0-rc1),
  `mathlib-release`, **`mathlib-stable` = "Stable Release (v4.36.0 with mathlib, cslib)"**, `lean-nightly`,
  `mathlib-v4.28.0`, `verso-demo`.
* `#project=mathlib-stable&codez=...` with a proof that works and a deliberately broken `theorem bad : 1 = 2 := by simp`
  produced `6:23 unsolved goals ⊢ False` and `"4.36.0"`. So **Mathlib snippets run on exactly the course's version today**, and errors are shown.

Risks: `mathlib-stable` will move to 4.37 when that version is released, and only some old versions get pinned projects (v4.28.0 exists). Mitigation:
links carry `#project=mathlib-stable`, the page labels them "runs on the latest stable Lean", and a scheduled CI job (Playwright,
about 30 s per link) opens a sample of links and checks for no errors. For long examples use `#url=<raw GitHub file>`, which keeps URLs short.
Core-only snippets can use the same project, because Mathlib is not imported unless asked for.

---

## 4. Mathlib sub-package layout

Probe status (`scratchpad/mathprobe/probe.log`, finished; no second download started): manifest created; Mathlib
`v4.36.0` = `fc4f59e5`; `Attempting to download 9117 file(s)` → `Decompressed 9117 file(s)`;
`Build completed successfully (18252 jobs)`; `( lake update && lake exe cache get && lake build; ) ... 46.447 total`; `EXIT=0`.
`.lake` = **7.3 GB**. Warning seen: `imports Mathlib ... designed for use with the module system; consider adding module`.

Layout built at `proto/course/`:

```
course/                       core course: NO dependencies
  lean-toolchain              leanprover/lean4:v4.36.0
  lakefile.toml               name="proveit", lean_lib ProveIt
  ProveIt/Basic.lean          double, double_eq (core Lean only)
  mathlib/                    second Lake package
    lean-toolchain            leanprover/lean4:v4.36.0   (must match)
    lakefile.toml             (below)
    ProveItMath/Basic.lean    import Mathlib; import ProveIt.Basic; double_even, sq_sum
    Locked/ Exercises/        Mathlib exercises graded by the same `grade` exe
```

`course/mathlib/lakefile.toml`:

```toml
# Mathlib track: a separate Lake package so the core course never downloads Mathlib.
name = "proveit_math"
defaultTargets = ["ProveItMath"]

[[require]]
name = "mathlib"
git = "https://github.com/leanprover-community/mathlib4"
rev = "v4.36.0"

# The math chapters may reuse core-course definitions.
[[require]]
name = "proveit"
path = ".."

[[lean_lib]]
name = "ProveItMath"
# Silence "Mathlib is designed for the module system" warnings in learner files.
allowNonModules = true

[[lean_lib]]
name = "Locked"
globs = ["Locked.+"]
allowNonModules = true

[[lean_lib]]
name = "Exercises"
globs = ["Exercises.+"]
allowNonModules = true
```

```
$ cd course && lake build                       # 0.33 s, no .lake/packages created
$ cd mathlib
$ cp -al ../../../mathprobe/.lake/packages .lake/packages ; cp ../../../mathprobe/lake-manifest.json .   # reuse, no download
$ lake build      -> error: dependency 'proveit' not in manifest; use `lake update proveit` to add it
$ lake update proveit      # 5.4 s; runs mathlib's post-update hook: "No files to download"
$ lake build      -> Build completed successfully (18257 jobs)   6.9 s
manifest: proveit(path), mathlib(git fc4f59e577), plausible, LeanSearchClient, importGraph, proofwidgets, aesop, Qq, batteries, Cli
```

With `allowNonModules = true` on the lib, a forced rebuild of `ProveItMath.Basic` prints no module-system warning.
`lake env lean ProveItMath/Basic.lean` takes 2.8 s, which is the per-file cost a learner pays with Mathlib.
For learners on a fresh machine: `cd mathlib && lake exe cache get && lake build`. Expect about 7 GB of disk; the download took 46 s here on a fast link.
**Constraint from §1.3:** if comparator must judge Mathlib exercises, the Mathlib package must not depend on `..`. Either
keep the math track independent of core modules (recommended; copy the 3–4 small definitions it needs), or require the core
by `git` + `subDir` so the sandbox can fetch it.

---

## 5. Adversarial review of these prototypes (what could still go wrong)

1. **An in-process grader is not a sandbox.** It stops honest mistakes and every proof-level trick tested, but learner code runs at
   compile time and can rewrite files (demonstrated). The course's claims must say "checked by the kernel", not
   "tamper-proof", unless the run went through `lake comparator`.
2. **Allowing native_decide by name pattern can be forged.** A learner can declare `axiom foo._native.native_decide.ax_1_1 : decide P = true`.
   Keep native_decide denied by default. If a chapter allows it, accept only in comparator mode, or re-evaluate `decide P`.
3. **Defeq vs strict:** defeq mode accepts `1024 = 1024` for `2 ^ 10 = 1024`, which is logically sound but surprises learners. Default to
   `--strict` so it agrees with comparator. Binder renames and implicit/explicit changes pass in both modes.
4. **Version drift:** extracted states come from local 4.36.0, while live links run "latest stable". Pin the toolchain, record
   `Lean.versionString` in generated facts, and run the scheduled live-link check.
5. **Internal-API fragility:** the extractor's node selection (`null` under `rewriteSeq`/`induction`) depends on 4.36 elaborator
   internals. Add golden JSON tests in `site/` tests and regenerate on every toolchain bump.
6. **Kernel-replay failures are reported against every exercise in the file.** That is a UX issue, not a soundness issue. Attribute the failure to the named constant.
7. **Mathlib grading cost:** 13.6 s, because Mathlib is imported twice. Make the pretty-print environment lazy (only import it when a check fails) to roughly halve that.
8. **Platform:** `lake comparator` needs `bwrap` (Linux). macOS and Windows learners get Layer A only. CI on Linux runs Layer B.
