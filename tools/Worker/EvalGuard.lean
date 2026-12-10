-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
/-!
# Worker.EvalGuard
Keeps learner code from doing I/O while the graded worker elaborates it (AUTHORING §7.9, §8.6).
Elaborators installed before the builtin ones, for the learner part only:

* `#eval`, `#eval!`: refused (`--deny-io`, gates) or skipped with a warning (`--skip-io`, every
  other item) when the code they would run can do I/O (`ioReach?`): their type mentions
  `IO.RealWorld` once type formers are unfolded, or their term reaches an `unsafe` constant of the
  toolchain (`unsafeBaseIO`, `unsafeIO`, `unsafeEIO`, `unsafeCast`), `IO.RealWorld`, an `@[extern]`
  declaration of the file, or such a constant through the file's own declarations and their
  `@[implemented_by]` targets (red-team round 3: `#eval unsafeBaseIO act.toBaseIO` has the pure
  type `Except IO.Error Unit`). Other `#eval`s fall through to the builtin.
* `run_cmd`, `run_elab`, `run_meta` (commands), `run_tac` (tactic), `by_elab` and the term
  `unsafe e` (terms) run meta-level or unchecked code: refused (gates) or not run, with a message.
* Declarations and `attribute` commands: `@[implemented_by]` and `@[extern]` make compiled code
  (which `#guard`, `native_decide`, tactic configurations and `Lean.reduceBool` run) differ from
  the definition. Gates refuse them and every attribute that registers elaborator code
  (`@[term_elab]`, `@[tactic]`, `@[command_elab]`, `@[simproc]`, …) with an error and add the
  declaration without them, and refuse `unsafe` declarations; other items drop the two attributes
  with a warning. Either way the compiled code is the definition as written. With these gone, no compiled learner code can reach I/O except through
  an `#eval` (checked above) or an elaborator of an ungated item (documented limit, §8.6).

The guard's error text starts with `Grade.evalGuardPrefix` for `#eval`; `Grade.lintNodes` turns it
into a check 3 finding. Owner: WORKER builder.
-/

namespace Worker
open Lean Elab Command Meta

/-- Is `t` a type former (`Type`, `Type → Type`, …) once its binders are stripped? -/
private def isTypeFormer : Expr → Bool
  | .forallE _ _ b _ => isTypeFormer b
  | .sort _ => true
  | _ => false

/-- Does type `e` mention `IO.RealWorld` once the type-former definitions it uses are unfolded?
Fails closed (true) when the walk is longer than `fuel` constants. -/
def mentionsRealWorld (env : Environment) (e : Expr) (fuel : Nat := 2000) : Bool := Id.run do
  let mut seen : NameSet := {}
  let mut todo := e.getUsedConstants
  let mut left := fuel
  while h : todo.size > 0 do
    let n := todo.back
    todo := todo.pop
    if n == ``IO.RealWorld then return true
    if seen.contains n then continue
    if left == 0 then return true
    seen := seen.insert n
    left := left - 1
    if let some (.defnInfo d) := env.find? n then
      if isTypeFormer d.type then todo := todo ++ d.value.getUsedConstants
  return false

/-- `unsafe` toolchain primitives that read a value and do no I/O. -/
def pureUnsafePrimitives : Array Name := #[``getObjTagNat]

/-- The first constant through which compiled code for `roots` can do I/O, if any. Declarations
of this file are entered (their values and `@[implemented_by]` targets, which is what compiled
code runs); an `@[extern]` one stops the walk. A toolchain constant stops it when it is `unsafe`
or its type mentions `IO.RealWorld`; its value is not entered, since toolchain code does no I/O
behind a pure type except through those `unsafe` constants. Fails closed after `fuel` constants. -/
def ioReach? (env : Environment) (roots : Array Name) (fuel : Nat := 20000) : Option Name := Id.run do
  let mut seen : NameSet := {}
  let mut todo := roots
  let mut left := fuel
  while h : todo.size > 0 do
    let n := todo.back
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    if n == ``IO.RealWorld || left == 0 then return some n
    left := left - 1
    let some ci := env.find? n | continue
    if mentionsRealWorld env ci.type then return some n
    if (env.getModuleIdxFor? n).isSome then
      -- reading a constructor's tag (the compiled `T.ctorIdx` of an enumeration) does no I/O
      -- (open-26-02-requests §1: a pure model checker's `#eval` was flagged and not run)
      if ci.isUnsafe && !pureUnsafePrimitives.contains n then return some n
      continue
    if isExtern env n then return some n
    if let some impl := Compiler.getImplementedBy? env n then todo := todo.push impl
    if let some v := ci.value? (allowOpaque := true) then todo := todo ++ v.getUsedConstants
  return none

/-- The term the builtin `#eval` would evaluate and its type (Lean's `elabTermForEval`: when the
type is not determined, hint `CommandElabM`, `TermElabM` and `IO` in turn). Throws when it does
not elaborate (the builtin then reports the same error and runs nothing). -/
def evalTermOf (term : Syntax) : TermElabM (Expr × Expr) := do
  let ty ← mkFreshTypeMVar
  let e ← Term.elabTermEnsuringType term ty
  Term.synthesizeSyntheticMVarsUsingDefault
  let s ← saveState
  try
    Term.synthesizeSyntheticMVarsNoPostponing
  catch ex =>
    let mut hinted := false
    for m in #[``CommandElabM, ``TermElabM, ``IO] do
      s.restore true
      try
        let c ← mkConstWithFreshMVarLevels m
        let (args, _, _) ← forallMetaBoundedTelescope (← inferType c) 1
        if ← isDefEq ty (mkAppN c args) then
          Term.synthesizeSyntheticMVarsNoPostponing
          hinted := true
          break
      catch _ => pure ()
    unless hinted do throw ex
  let e ← instantiateMVars e
  return (e, ← instantiateMVars (← inferType e))

/-- The first words of the guard's warning (`--skip-io`); `Grade.lintNodes` turns it into
advice. -/
def skipIOPrefix : String := "this `#eval` was not run while your file was checked"

/-- Is the command or term at `stx` in the learner part (lines `1..learnerEnd`)? -/
def inLearner (learnerEnd : Nat) (stx : Syntax) : CoreM Bool := do
  let some pos := stx.getPos? | return false
  return ((← getFileMap).toPosition pos).line ≤ learnerEnd

/-- `#eval`/`#eval!` and the `run_*` commands. -/
def evalGuard (learnerEnd : Nat) (strict : Bool) : CommandElab := fun stx => do
  unless ← liftCoreM (inLearner learnerEnd stx) do throwUnsupportedSyntax
  let k := stx.getKind
  if k == ``Parser.Command.eval || k == ``Parser.Command.evalBang then
    let saved ← get
    let reach ← try
        liftTermElabM do
          let (e, ty) ← evalTermOf stx[1]
          let env ← getEnv
          if mentionsRealWorld env ty then return some none
          return (ioReach? env (e.getUsedConstants ++ ty.getUsedConstants)).map some
      catch _ => pure none
    set saved
    let some via := reach | throwUnsupportedSyntax
    let how := match via with
      | none => "it does `IO`"
      | some n => s!"it runs `{n}`, which can do `IO`"
    if strict then
      throwError "`#eval` is not allowed in this exercise: an `#eval` with `IO` runs code with side effects, \
        so gates refuse it before it runs ({how}); remove it (an `#eval` of a value, such as `#eval f 3`, is fine)"
    logWarning m!"{skipIOPrefix}: {how} (it could read or write files), so the course's checker \
      does not run it; your editor still does. It does not affect the verdict"
  else
    let word := match stx[0].getAtomVal with | "" => "this command" | w => s!"`{w}`"
    if strict then
      throwError "{word} is not allowed in this exercise: it runs code while the file is checked; remove it"
    logWarning m!"{word} was not run while your file was checked: it runs code with side effects, so the course's checker does not run it"

/-! ## Declarations: attributes that replace compiled code, `unsafe`, elaborator code -/

/-- The name an attribute instance gives (`implemented_by`, `simp`, `term_elab`, …). -/
partial def attrNameOf (stx : Syntax) : String :=
  match stx with
  | .ident _ _ n _ => n.toString
  | .atom _ v => v
  | .node _ _ args => (args.toList.map attrNameOf).find? (!·.isEmpty) |>.getD ""
  | .missing => ""

/-- The attribute names in `stx` (`@[…]` lists and `attribute […]` commands), with `local` and
`scoped` skipped. -/
partial def attrNamesIn (stx : Syntax) : Array String :=
  if stx.getKind == ``Parser.Term.attrInstance then #[attrNameOf stx[1]]
  else stx.getArgs.flatMap attrNamesIn

/-- Attributes that make compiled code differ from the definition (both modes). -/
def replacesCode (a : String) : Bool := a == "implemented_by" || a == "extern"

/-- Attributes that register code the elaborator runs (refused in gates only; ungated items with
`meta` need them). -/
def registersCode (a : String) : Bool :=
  ["tactic", "term_elab", "command_elab", "macro", "delab", "app_unexpander", "simproc",
   "sevalproc", "simprocs", "env_linter", "init", "builtin_init", "derive_handler", "export",
   "command_parser", "term_parser", "tactic_parser", "csimp"].contains a ||
  (["_elab", "_parser", "_delab", "_unexpander"].any fun (e : String) => a.endsWith e) ||
  a.startsWith "builtin_"

/-- Does `stx` hold the `unsafe` declaration modifier? -/
partial def hasUnsafeModifier (stx : Syntax) : Bool :=
  stx.getKind == ``Parser.Command.unsafe || stx.getArgs.any hasUnsafeModifier

/-- `stx` with every `@[…]` attribute instance named by `drop` removed (an emptied list is
removed too). -/
partial def stripAttrs (drop : String → Bool) (stx : Syntax) : Syntax :=
  match stx with
  | .node info k args =>
    let args := args.map (stripAttrs drop)
    if k == ``Parser.Command.declModifiers then
      match args[1]? with
      | some opt =>
        match opt.getArgs[0]? with
        | some attrs =>
          -- `@[`, then `a₁ , a₂ , …` as one node, then `]`
          let items := attrs[1].getArgs
          let kept := (List.range items.size).filter fun i =>
            i % 2 == 0 && !drop (attrNameOf (items[i]!)[1])
          let rebuilt := kept.foldl (fun (acc : Array Syntax) i =>
            (if acc.isEmpty then acc else acc.push (mkAtom ",")).push items[i]!) #[]
          let opt' := if rebuilt.isEmpty then mkNullNode
            else mkNullNode #[attrs.setArg 1 (mkNullNode rebuilt)]
          .node info k (args.set! 1 opt')
        | none => .node info k args
      | none => .node info k args
    else .node info k args
  | s => s

/-- Declarations, `mutual` blocks and `attribute` commands. -/
def declGuard (learnerEnd : Nat) (strict : Bool) : CommandElab := fun stx => do
  unless ← liftCoreM (inLearner learnerEnd stx) do throwUnsupportedSyntax
  let names := attrNamesIn stx
  let bad := names.filter fun a => replacesCode a || (strict && registersCode a)
  let unsafe_ := strict && hasUnsafeModifier stx
  if bad.isEmpty && !unsafe_ then throwUnsupportedSyntax
  if unsafe_ then
    throwError "`unsafe` is not allowed in this exercise: unsafe code is not checked by the kernel, so gates refuse it before it runs; remove it"
  let a := bad[0]!
  -- the declaration is still added without the attribute, so the checks after it read the
  -- learner's definition and not a cascade of "missing" findings
  let drop := fun (x : String) => replacesCode x || (strict && registersCode x)
  if stx.getKind == ``Parser.Command.attribute then
    if strict then
      throwError "`@[{a}]` is not allowed in this exercise: it adds code that runs without the kernel checking it, so gates refuse it before it runs; remove it"
    logWarning m!"this `attribute [{a} …]` was not run while your file was checked: it replaces compiled code, so the course's checker does not apply it"
    return
  if strict then
    logError m!"`@[{a}]` is not allowed in this exercise: it adds code that runs without the kernel checking it, so gates refuse it before it runs; remove it"
  else
    logWarning m!"`@[{a}]` was ignored while your file was checked: the course's checker compiles the definition as written, not the code the attribute names"
  elabCommand (stripAttrs drop stx)

/-! ## Tactics and terms that run meta-level or unchecked code -/

/-- `run_tac`: an error, and the goals are closed so the tactic framework does not fall back to the
builtin (which it does after an error, not after a success). -/
def runTacGuard (learnerEnd : Nat) (strict : Bool) : Tactic.Tactic := fun stx => do
  unless ← inLearner learnerEnd stx do throwUnsupportedSyntax
  let why := if strict then "it is not allowed in this exercise: it runs code while the file is checked; remove it"
    else "it was not run while your file was checked: it runs code with side effects, so the course's checker does not run it"
  logError m!"`run_tac` {why}"
  for g in ← Tactic.getGoals do g.admit
  Tactic.setGoals []

/-- `by_elab` and the term `unsafe e`. -/
def termGuard (learnerEnd : Nat) (strict : Bool) : Term.TermElab := fun stx _ => do
  unless ← inLearner learnerEnd stx do throwUnsupportedSyntax
  let word := if stx.getKind == ``Lean.byElab then "by_elab" else "unsafe"
  let why := if strict then "is not allowed in this exercise" else "was not run while your file was checked"
  throwError "`{word}` {why}: it runs code the kernel does not check, so the course's checker does not run it; remove it"

/-! ## Appended checks after a learner error -/

/-- The message of an appended `#guard` or `#eval` that was not run (`installAppendedGuard`). -/
def appendedSkipMessage : String :=
  "this check was not run: your file has an error above, and running it would evaluate code that Lean did not accept"

/-- A linter that records whether a learner-part command logged an error (the worker runs with
`Elab.async = false`, so linters run right after their command, with its messages). -/
def learnerErrorLinter (learnerEnd : Nat) (seen : IO.Ref Bool) : Linter where
  name := `Worker.learnerErrorLinter
  run := fun stx => do
    unless ← liftCoreM (inLearner learnerEnd stx) do return
    if (← get).messages.hasErrors then seen.set true

/-- What `#eval e` prints, at most 200 characters, with the command's messages kept out of the log
(the value of a side of a failed hidden `#guard a == b`). -/
def evalText (e : Term) : CommandElabM String := do
  let saved := (← get).messages
  modify fun s => { s with messages := {} }
  try
    elabCommand (← `(command| #eval $e))
    let msgs := (← get).messages.toList
    let t ← match msgs.find? (·.severity == .information) with
      | some m => pure (← m.data.toString).trimAscii.toString
      | none => pure "?"
    return if t.length ≤ 200 then t else (t.take 200).toString ++ " …"
  catch _ => return "?"
  finally modify fun s => { s with messages := saved }

/-- An appended `#guard a == b` (a hidden check): Lean's own `#guard`, and when it fails, its error
with what each side evaluated to, as two lines `left side `a` evaluated to `v``, `right side …`
(Phase 5: "triangle 4 evaluated to 16; expected 10" in place of the check's source alone). Any
other `#guard` falls through to Lean's. -/
def guardSides : CommandElab := fun stx => do
  let `(command| #guard $a:term == $b:term) := stx | throwUnsupportedSyntax
  try Tactic.GuardExpr.evalGuardCmd stx
  catch e =>
    let (va, vb) := (← evalText a, ← evalText b)
    throwErrorAt stx m!"{e.toMessageData}\nleft side `{a}` evaluated to `{va}`\nright side `{b}` evaluated to `{vb}`"

/-- `#guard`, `#eval`, `#eval!` and `#reduce` of the appended part (hidden checks, mutation
probes) are not run once a learner command had an error: Lean may still compile a declaration it
rejected (a definition whose termination failed is added with its unchecked recursive code), and
evaluating it can loop or overflow the stack (open-00-self-ref-def-crash). The verdict already
fails on the learner's error; the skipped check logs one error that the CLI folds. -/
def appendedGuard (learnerEnd : Nat) (seen : IO.Ref Bool) : CommandElab := fun stx => do
  if ← liftCoreM (inLearner learnerEnd stx) then throwUnsupportedSyntax
  unless ← seen.get do return ← guardSides stx
  logError appendedSkipMessage

/-- Install the appended-part guard (graded files only: `learnerEnd > 0`). -/
def installAppendedGuard (learnerEnd : Nat) : IO Unit := do
  let seen ← IO.mkRef false
  addLinter (learnerErrorLinter learnerEnd seen)
  for k in [``Parser.Command.guardCmd, ``Parser.Command.eval, ``Parser.Command.evalBang,
            ``Lean.reduceCmd] do
    commandElabAttribute.addBuiltin k `Worker.appendedGuard (appendedGuard learnerEnd seen)

/-- Install the guards before the file's header is processed (each new environment copies the
builtin elaborator tables). -/
def installEvalGuard (learnerEnd : Nat) (strict : Bool := true) : IO Unit := do
  for k in [``Parser.Command.eval, ``Parser.Command.evalBang, ``Lean.runCmd, ``Lean.runElab,
            ``Lean.runMeta] do
    commandElabAttribute.addBuiltin k `Worker.evalGuard (evalGuard learnerEnd strict)
  for k in [``Parser.Command.declaration, ``Parser.Command.mutual, ``Parser.Command.attribute] do
    commandElabAttribute.addBuiltin k `Worker.declGuard (declGuard learnerEnd strict)
  Tactic.tacticElabAttribute.addBuiltin ``Parser.Tactic.runTac `Worker.runTacGuard (runTacGuard learnerEnd strict)
  for k in [``Lean.byElab, ``Parser.Term.unsafe] do
    Term.termElabAttribute.addBuiltin k `Worker.termGuard (termGuard learnerEnd strict)

end Worker
