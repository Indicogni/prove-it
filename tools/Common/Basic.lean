-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Common.Basic
Errors, exit codes and small helpers shared by every engine component.
FROZEN: changing anything here needs a request in tools/ARCHITECTURE.md.
-/

namespace Common

/-- The course-wide fixed heartbeat cap. A `check.toml` may lower it, never raise it (§7.8). -/
def heartbeatCap : Nat := 200000

/-- Default and maximum wall-clock timeout per graded item, in seconds (§7.8). -/
def defaultTimeout : Nat := 60
def maxTimeout : Nat := 120
/-- The timeout an item may declare with a `timeout_reason` (kernel evaluations over `2 ^ 16`
cases on a slow laptop, open-23-engine-requests §4 b). -/
def maxTimeoutWithReason : Nat := 600

/-- The pretty-printer width the worker fixes for every file (§8.10). -/
def ppWidth : Nat := 100

/-- The site base URL; every terminal failure prints a short URL under it (§10.1). -/
def siteBase : String := "https://indicogni.com/learn/prove-it/"

/-- The two Lake packages of the course (§6): the dependency-free root package and `math/`. -/
inductive Package where
  | core
  | math
  deriving Repr, BEq, Inhabited

def Package.toString : Package → String
  | .core => "core"
  | .math => "math"

instance : ToString Package := ⟨Package.toString⟩

/-- Default import roots per package (§7.5, §8.5 check 5). -/
def Package.defaultImports : Package → Array String
  | .core => #["Init", "Std"]
  | .math => #["Init", "Std", "Mathlib"]

/-- Import roots that are never allowed unless a `check.toml` lists them (§7.5). -/
def neverImportedUnlessListed : Array String := #["Archive", "Counterexamples", "Lean", "Lake"]

/-- The axiom allow-lists (§8.5 check 9). -/
def standardAxioms : Array String := #["propext", "Quot.sound", "Classical.choice"]
def constructiveAxioms : Array String := #["propext", "Quot.sound"]

/-- The entry of an allow-list (`axioms = "bv_decide"`) that admits the certificate axiom
`bv_decide` adds for a theorem, `<thm>._native.bv_decide.ax_<n>`, for that theorem only. It is
not an axiom name, so no declared axiom can match it (open-23-engine-requests §1). -/
def bvDecideCertificate : String := "@bv_decide-certificate"

/-- Is axiom `a` one `bv_decide` added for the proof of `thm` itself? -/
def isOwnBvDecideAxiom (thm a : String) : Bool :=
  match a.splitOn "._native.bv_decide.ax_" with
  | [pre, n] => pre == thm && !n.isEmpty && n.all fun ch => ch.isDigit || ch == '_'
  | _ => false

/-- May theorem `thm` depend on axiom `a` under `allowed`? -/
def axiomAllowed (allowed : Array String) (thm a : String) : Bool :=
  allowed.contains a || (allowed.contains bvDecideCertificate && isOwnBvDecideAxiom thm a)

#guard isOwnBvDecideAxiom "M.t" "M.t._native.bv_decide.ax_1" && isOwnBvDecideAxiom "M.t" "M.t._native.bv_decide.ax_1_5"
#guard !isOwnBvDecideAxiom "M.t" "M.u._native.bv_decide.ax_1" && !isOwnBvDecideAxiom "M.t" "M.t._native.native_decide.ax_1"
#guard axiomAllowed #["propext", bvDecideCertificate] "M.t" "M.t._native.bv_decide.ax_2" &&
  !axiomAllowed #["propext"] "M.t" "M.t._native.bv_decide.ax_2"

/-- This process's peak resident memory in kB (`VmHWM` of `/proc/self/status`); 0 where the
system does not report it. The grader and the worker put it in their reports (Phase 5: a grader
that held four `import Mathlib` environments peaked at 22 GB). -/
def peakRssKb : IO Nat := do
  try
    let t ← IO.FS.readFile "/proc/self/status"
    for l in t.splitOn "\n" do
      if l.startsWith "VmHWM:" then
        return (String.ofList ((l.toList.drop 6).filter Char.isDigit)).toNat?.getD 0
    return 0
  catch _ => return 0

/-- Exit codes of every engine command (§8.2). -/
def exitPass : UInt32 := 0
def exitFail : UInt32 := 1
def exitSetup : UInt32 := 2

/-- What went wrong, when it is not a verdict about the learner's file. -/
inductive ErrorKind where
  /-- The command line was wrong. -/
  | usage
  /-- The machine or the checkout is not set up (missing toolchain, missing file, lock held). -/
  | setup
  /-- A course authoring bug (malformed `check.toml`, missing solution). -/
  | course
  /-- A planned engine component that is still a stub. -/
  | notImplemented
  deriving Repr, BEq, Inhabited

structure ProveError where
  kind : ErrorKind
  msg : String
  deriving Repr, BEq, Inhabited

namespace ProveError

def exitCode (_ : ProveError) : UInt32 := exitSetup

protected def toString (e : ProveError) : String :=
  match e.kind with
  | .usage => s!"usage: {e.msg}"
  | .setup => s!"setup problem: {e.msg}"
  | .course => s!"course problem: {e.msg}"
  | .notImplemented => s!"not implemented yet: {e.msg}"

instance : ToString ProveError := ⟨ProveError.toString⟩

end ProveError

/-- The message every stub returns. `component` is the fully qualified function name. -/
def notImplementedMsg (component : String) : String :=
  s!"not implemented yet: {component} (a Phase 0 stub; see tools/ARCHITECTURE.md)"

/-- Stub body for an `IO` function. -/
def notImplementedIO {α : Type} (component : String) : IO α :=
  throw <| IO.userError (notImplementedMsg component)

/-- Stub body for a pure function returning `Except ProveError`. -/
def notImplemented {α : Type} (component : String) : Except ProveError α :=
  .error { kind := .notImplemented, msg := component }

/-- Lift an `Except ProveError` into `IO`, as a user error with the error's text. -/
def liftExcept {α : Type} : Except ProveError α → IO α
  | .ok a => pure a
  | .error e => throw <| IO.userError e.toString

/-- Lift an `Except String` into `IO` with a context prefix. -/
def liftExceptStr {α : Type} (ctx : String) : Except String α → IO α
  | .ok a => pure a
  | .error e => throw <| IO.userError s!"{ctx}: {e}"

/-- A header name `n` (as written in `check.toml`) names declaration `d` when they are equal or
`d` ends with `.n`, so `and_swap` names `AndSwap.and_swap`. -/
def nameMatches (n d : String) : Bool :=
  d == n || d.endsWith ("." ++ n)

#guard nameMatches "and_swap" "AndSwap.and_swap"
#guard nameMatches "AndSwap.and_swap" "AndSwap.and_swap"
#guard !nameMatches "swap" "AndSwap.and_swap"

/-- Same elements, ignoring order and duplicates. -/
def sameSet (xs ys : Array String) : Bool :=
  xs.all ys.contains && ys.all xs.contains

#guard sameSet #["a", "b"] #["b", "a", "a"]
#guard !sameSet #["a"] #["a", "b"]

/-- Structural equality on results, for `#guard` tests. -/
instance instBEqExcept {ε α : Type} [BEq ε] [BEq α] : BEq (Except ε α) where
  beq
    | .ok a, .ok b => a == b
    | .error e, .error f => e == f
    | _, _ => false

/-- Zero-padded two-digit rendering of a chapter or lesson number. -/
def pad2 (n : Nat) : String :=
  if n < 10 then s!"0{n}" else toString n

#guard pad2 5 == "05"
#guard pad2 42 == "42"

end Common
