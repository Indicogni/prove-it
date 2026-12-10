---
id: 44-04
title: Proof by reflection
minutes: 45
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [Lean.ToExpr, Lean.Expr.sort, Lean.Meta.mkEqRefl, Lean.Meta.mkListLit, Lean.Expr.hasLooseBVars, Array.findIdxM?, StateT.run, Lean.Level.zero, Lean.mkApp3, List.getD, Lean.Meta.check, Lean.MVarId.intro, Lean.MVarId.withContext, Lean.ToExpr.toExpr, Array.size, Array.toList]
requires: []
lens: both
lab: none
figures: [I129, I4404, I4408]
recall: [44-03-a, 10-02-b, 12-05-b]
skills: [evidence, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: how a tactic closes a goal ({{lesson 44-03}}), what a `Decidable` instance carries ({{lesson 10-02}}), and what you trust when `native_decide` closes a goal ({{lesson 12-05}}). The second is this lesson in small: a `Bool` that runs, and evidence that it tells the truth.

## COMMIT

The chapter opened with `decide` refusing `∀ p q : Prop, p ∧ q → q ∧ p`, and {{lesson 44-03}} answered it by search. This lesson answers it with `decide_prop`, which reads the goal as a formula over atoms, checks every row of its truth table with a `Bool` function, and finishes with a theorem, `sound`: a formula true in every row holds for all propositions.

```commit
id: a
kind: choice
prompt: `decide_prop` proves `p ∧ q → q ∧ p`, which you proved in chapter 05 from the rules of `∧` and `→` alone. Which axioms does `#print axioms` list for the `decide_prop` proof?
choice: w | None, the same as the proof by hand. | misc=reflection-same-axioms
choice: x | `propext` alone, as for many `simp` proofs. | misc=reflection-propext-only
choice: y | The axioms of `sound`, `Classical.choice` among them. | correct
choice: z | An extra axiom that records the run of the `Bool` function, as with `native_decide`. | misc=reflection-skips-kernel
feedback: w | A proof's axioms are those of every constant its term uses. The term `decide_prop` builds is not your chapter 05 term: it applies `sound`, and `sound` reads each proposition as true or false. The reveal shows both lists side by side.
feedback: x | `propext` is there, but it is not alone. `sound` turns each proposition into a `Bool` by deciding it, and for an arbitrary proposition only a classical principle can do that ({{lesson 05-06}}). The reveal shows the full list.
feedback: y | Right. The axioms are those of `sound`, which decides each proposition classically. The reveal shows the list next to that of a proof by hand.
feedback: z | `native_decide` adds such an axiom because compiled code computes its answer and the kernel never sees that run ({{lesson 12-05}}). Here the kernel computes the `Bool` function itself when it checks the term, so there is no run to record. REASON shows where.
```

A truth table has one row per assignment of truth values to the atoms; `Formula.taut` checks every row.

```commit
id: b
kind: number
prompt: `chain (p q r s : Prop) : (p → q) → (q → r) → (r → s) → p → s` has four atoms. How many rows of the truth table does `Formula.taut` check for it?
answer: {{fact 44-writing-tactics/demos/ReflectAxioms#rows4 eval}}
exact: true
band: exact | Right. Each atom is true or false, so each atom doubles the rows.
band: low | Too low. If you said 4, you gave each atom one row. A row is a whole assignment: a truth value for every atom at once. | misc=rows-per-atom
band: high | Too high. Each atom has two truth values, and nothing else varies between rows. | misc=rows-per-atom
band: other | Not the count. If you said 8, you added two rows per atom, or doubled one time too few; if you said 32, you doubled one time too many; a near guess is still wrong, because the count is a power of two. Choices multiply: two for `p`, and for each of those two for `q`, and so on, one doubling per atom. | misc=rows-per-atom
```

## LAB

**What you're looking at:** this lesson's development in one file, then a copy of it followed by questions to Lean about the proofs it builds.

**1.** Open `chapters/44-writing-tactics/examples/DecideProp.lean`: the data, the decider, the soundness theorem, the reader and, at the end, the tactic, which closes `and_swap`, `peirce` (Peirce's law) and `chain`.

**2.** Open `chapters/44-writing-tactics/demos/ReflectAxioms.lean`. Predict the length of the term `decide_prop` built for `chain`, next to `chain_by_hand`; then read both `#print`s and their axiom lists.

:::reveal a
The axioms of `sound` (`demos/ReflectAxioms.lean`):

```lean
/-- info: 'ReflectAxioms.and_swap' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms and_swap

/-- info: 'ReflectAxioms.chain_by_hand' does not depend on any axioms -/
#guard_msgs in
#print axioms chain_by_hand
```

Chapter 05's proof of the swap (`examples/AndSwap.lean`) has {{fact 05-connectives/examples/AndSwap axioms}}. Axioms belong to a proof's route, not its statement; {{lesson 05-06}} showed why this route costs `Classical.choice`: truth tables for propositions rest on excluded middle.
:::

:::reveal b
{{fact 44-writing-tactics/demos/ReflectAxioms#rows4 eval}}; for two atoms, {{fact 44-writing-tactics/demos/ReflectAxioms#rows2 eval}}. Each new atom can be true or false in each old row, so the rows double.
:::

## REASON

### The proof is a call to a theorem

If you picked "none", you expected the axioms of a proof like yours. Here is the proof `decide_prop` built for `chain`, next to one written by hand (`demos/ReflectAxioms.lean`):

```lean
set_option format.width 100 in
/--
info: theorem ReflectAxioms.chain : ∀ (p q r s : Prop), (p → q) → (q → r) → (r → s) → p → s :=
fun p q r s =>
  sound [p, q, r, s]
    (((Formula.atom 0).imp (Formula.atom 1)).imp
      (((Formula.atom 1).imp (Formula.atom 2)).imp
        (((Formula.atom 2).imp (Formula.atom 3)).imp ((Formula.atom 0).imp (Formula.atom 3)))))
    (Eq.refl true)
-/
#guard_msgs in
#print chain

-- The term written by hand.
set_option format.width 100 in
/--
info: theorem ReflectAxioms.chain_by_hand : ∀ (p q r s : Prop), (p → q) → (q → r) → (r → s) → p → s :=
fun p q r s hpq hqr hrs hp => hrs (hqr (hpq hp))
-/
#guard_msgs in
#print chain_by_hand
```

The hand term applies hypotheses to each other. The other applies one theorem, `sound`, to a list of propositions, a data value, and `Eq.refl true` ("the proof that `true` equals `true`"), so its axioms are those of `sound`, which reads each proposition as a truth value with `Classical.propDecidable` ({{lesson 05-06}}). This is **proof by reflection**: the goal becomes data, a program decides it, and one theorem turns the answer into a proof.

:::figure I129 caption="What you're looking at: the four parts of a proof by reflection, top to bottom. The reader is untrusted; the decider runs in the tactic and again in the kernel; the soundness theorem was checked once." misread="reflection skips the kernel"

### The goal as data

The data (`examples/DecideProp.lean`): a **formula** is built from numbered **atoms**, propositions the reader does not take apart, with `∧` and `→`.

```lean
/-- A statement built from numbered atoms with `∧` and `→`. -/
inductive Formula where
  | atom (i : Nat)
  | and (a b : Formula)
  | imp (a b : Formula)
  deriving Repr, ToExpr

/-- What a formula says, given a proposition for each atom (atoms past the end mean `False`). -/
def Formula.eval (env : List Prop) : Formula → Prop
  | Formula.atom i => env.getD i False
  | Formula.and a b => a.eval env ∧ b.eval env
  | Formula.imp a b => a.eval env → b.eval env

/-- The same reading with a truth value for each atom: a function that runs. -/
def Formula.evalB (v : List Bool) : Formula → Bool
  | Formula.atom i => v.getD i false
  | Formula.and a b => a.evalB v && b.evalB v
  | Formula.imp a b => !a.evalB v || b.evalB v
```

`Formula.eval` gives the `Prop` a formula stands for, given a proposition per atom (`env.getD i False`: the `i`-th entry, or `False` past the end); `Formula.evalB` gives a `Bool`, given a truth value per atom. You prove things about the first and run the second, on every row:

```lean
/-- Every list of `n` truth values. -/
def assignments : Nat → List (List Bool)
  | 0 => [[]]
  | n + 1 => (assignments n).flatMap fun v => [true :: v, false :: v]

/-- Is the formula true under every assignment to its first `n` atoms? -/
def Formula.taut (n : Nat) (f : Formula) : Bool :=
  (assignments n).all fun v => f.evalB v
```

`assignments (n + 1)` puts `true` and then `false` in front of each row for `n` atoms: the doubling. Two truth tables as `evalB` computes them (`demos/ReflectAxioms.lean`), for `p → q` and Peirce's law, with `p` as atom 0 and `q` as atom 1; in bold, the row where `p → q` is false:

| `p` | `q` | `p → q` | `((p → q) → p) → p` |
|---|---|---|---|
| true | true | {{fact 44-writing-tactics/demos/ReflectAxioms#imp_tt eval}} | {{fact 44-writing-tactics/demos/ReflectAxioms#peirce_tt eval}} |
| **true** | **false** | **{{fact 44-writing-tactics/demos/ReflectAxioms#imp_tf eval}}** | {{fact 44-writing-tactics/demos/ReflectAxioms#peirce_tf eval}} |
| false | true | {{fact 44-writing-tactics/demos/ReflectAxioms#imp_ft eval}} | {{fact 44-writing-tactics/demos/ReflectAxioms#peirce_ft eval}} |
| false | false | {{fact 44-writing-tactics/demos/ReflectAxioms#imp_ff eval}} | {{fact 44-writing-tactics/demos/ReflectAxioms#peirce_ff eval}} |

`evalB` reads `→` as `!a || b`: a false premise gives true, as in {{lesson 05-05}}. Peirce's law is true in every row. Classically: if `p` holds, so does the conclusion; if `p` fails, then `p → q` holds vacuously, so the hypothesis `(p → q) → p` gives `p`, contradicting the case assumption, so this case cannot occur. Splitting on `p` is excluded middle; Peirce's law has no intuitionistic proof ({{lesson 44-03}}).

Now reflection by hand: you read the goal, Lean evaluates.

```lean
/-- The hook's statement: the formula `(0 ∧ 1) → (1 ∧ 0)` with atoms `p` and `q`. -/
theorem and_swap_by_hand (p q : Prop) : p ∧ q → q ∧ p :=
  sound [p, q]
    (Formula.imp (Formula.and (Formula.atom 0) (Formula.atom 1))
      (Formula.and (Formula.atom 1) (Formula.atom 0)))
    rfl
```

`sound [p, q] f h` has type `f.eval [p, q]`, which unfolds to the statement; `rfl` proves `f.taut [p, q].length = true` only if `taut` computes `true`. `demos/ReflectNotTaut.lean` tries `p → q`:

:::read-the-error 44-writing-tactics/demos/ReflectNotTaut
- Lean underlines `rfl`, on line {{fact 44-writing-tactics/demos/ReflectNotTaut first_error_line}}; the rest of the term is fine.
- "has type `?m.1 = ?m.1`": `rfl` before Lean knows its sides, `?m.1` a hole for one value used on both sides.
- "expected to have type `Formula.taut … = true`": Lean computes the left side, gets `false` (the bold row), and no single value fills both sides of `false = true`.
- The fix is not in the term: with `p` true and `q` false the formula is false, so no proof exists.
:::

### Soundness, checked once

Why does "`taut` said `true`" mean "the statement holds"? That is `sound` (`demos/ReflectAxioms.lean`):

```lean
-- The soundness theorem: what does it ask for, and what does it give?
/--
info: ReflectAxioms.sound (env : List Prop) (f : Formula) (h : Formula.taut env.length f = true) : Formula.eval env f
-/
#guard_msgs in
#check sound
```

Given propositions, a formula, and evidence that the decider says `true`, it gives the statement. It is proved once, for every formula and list, from three lemmas (deeper fold "Soundness, lemma by lemma"): each proposition, read as a truth value, agrees with its atom; that lifts to every formula; and that row of truth values is one `taut` checked.

:::figure I4408 caption="What you're looking at: the three lemmas sound is built from. The classical step sits in getD_decide only; eval_iff lifts it to every formula, and mem_assignments says the row is listed." misread="the classical step runs when the tactic runs"

The computation runs on lists of `Bool`, which the kernel evaluates; `Classical.propDecidable` appears only inside the proof of `sound`, which is checked, never run. That is how this lesson uses the instance `decide` could not run in {{lesson 44-01}}.

:::paper
Claim: if a formula is true in every row of its truth table, it holds for any propositions put in for its atoms. Take propositions P₀, …, Pₙ₋₁. Read each one as a truth value: true if it holds, false if not. This step is excluded middle: without it, nothing says that each proposition is true or false. That list of truth values has length n, so it is one of the rows, and the formula is true in that row. By induction on the formula, its truth value in this row agrees with the statement it makes about P₀, …, Pₙ₋₁: an atom agrees by the choice of truth values, and each connective preserves agreement. So the statement holds.
:::

### Reading the goal: `reify`

**Reify** ("make into a thing") turns the goal into a `Formula` and a table of atoms. Each step may extend the table, so it runs in `StateT (Array Expr) MetaM` ({{lesson 02-06}}); `.run #[]` starts from an empty table.

```lean
/-- The index of `e` in the table of atoms seen so far, adding it if it is new. -/
def atomIndex (e : Expr) : StateT (Array Expr) MetaM Nat := do
  let atoms ← get
  match ← atoms.findIdxM? (fun a => isDefEq a e) with
  | some i => return i
  | none =>
    set (atoms.push e)
    return atoms.size

/-- Read a proposition built from `∧` and `→` as a `Formula`; anything else is an atom. -/
def reify : Expr → StateT (Array Expr) MetaM Formula
  | Expr.app (Expr.app (Expr.const ``And _) a) b => do
    return Formula.and (← reify a) (← reify b)
  | Expr.forallE n a b bi =>
    if b.hasLooseBVars then
      return Formula.atom (← atomIndex (Expr.forallE n a b bi))
    else
      return Formula.imp (← reify a) (← reify b)
  | e => return Formula.atom (← atomIndex e)
```

`atomIndex` compares entries with `isDefEq` ({{lesson 44-02}}), so `p` written twice gets one index. `And` of two arguments becomes `Formula.and`; anything else, `n = 1` included, is an atom, and without `whnf`, `Both p q` stays one. The `forallE` row tells `→` from `∀`: an arrow's body never mentions its bound variable. Cut out on its own, a body's `bvar` that pointed at the binder points outside it: it is **loose**, and `hasLooseBVars` asks for one (`demos/ReifyReadings.lean`):

```lean
-- Both statements are `forallE` nodes. Which body mentions the binder?
/--
info: body: #0 = #0; loose bvar: true
---
info: body: False; loose bvar: false
-/
#guard_msgs in
#eval show MetaM Unit from do
  bodyReport (← getConstInfo ``allSelf).value!
  bodyReport (← getConstInfo ``trueToFalse).value!
```

`allSelf` is `∀ n : Nat, n = n`: its body prints as `#0 = #0`, `bvar 0` cut off from its binder (figure I127 draws that arrow back). `trueToFalse` is `True → False`: its body has no `bvar`, as the body `q` of `p → q` has none. The first is one atom, the second an implication.

### The tactic

```lean
/-- `decide_prop`: prove a goal built from `∧` and `→` by reflection. -/
elab "decide_prop" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← goal.getType
  let (f, atoms) ← (reify target).run #[]
  if f.taut atoms.size then
    let env ← mkListLit (Expr.sort Level.zero) atoms.toList
    let proof := mkApp3 (mkConst ``sound) env (toExpr f) (← mkEqRefl (toExpr true))
    check proof
    if ← isDefEq (← inferType proof) target then
      goal.assign proof
      replaceMainGoal []
    else
      throwError m!"decide_prop: the formula read does not match the goal:{indentExpr target}"
  else
    throwError m!"decide_prop: the formula read from this goal (only ∧ and → are taken apart) is false for some truth values of its atoms:{indentExpr target}\natoms: {atoms.toList}"
```

| Name | Plain reading | Type, shortened |
|---|---|---|
| `atoms.findIdxM? t` | the index of the first entry that passes the test `t` | `(α → m Bool) → Array α → m (Option Nat)` |
| `atoms.size` | the number of entries of the array | `Array α → Nat` |
| `atoms.toList` | the same entries, in the same order, as a list | `Array α → List α` |
| `b.hasLooseBVars` | does `b` hold a `bvar` that points outside it? | `Expr → Bool` |
| `x.run s` | run a `StateT` program from the state `s`; get its value and the final state | `StateT σ m α → σ → m (α × σ)` |
| `l.getD i d` | the `i`-th entry of `l`, or `d` past the end | `List α → Nat → α → α` |
| `mkListLit t xs` | the list term `[x₀, x₁, …]` with entries of type `t` | `Expr → List Expr → MetaM Expr` |
| `toExpr v` | a term that denotes the value `v` | `α → Expr`, for `[ToExpr α]` |
| `mkEqRefl e` | the term `Eq.refl e` | `Expr → MetaM Expr` |
| `mkApp3 f a b c` | `f a b c`, raw: nothing filled in, nothing checked | `Expr → Expr → Expr → Expr → Expr` |
| `check e` | type-check the whole term `e`, argument by argument | `Expr → MetaM Unit` |

Line by line, after the reading:

1. `f.taut atoms.size` runs the decider in the tactic, unseen by the kernel; it only picks the message.
2. `mkListLit` builds `[p, q]`; `Expr.sort Level.zero`, `Sort` at level zero, is `Prop` ({{lesson 41-01}}).
3. `toExpr f` denotes the formula (`deriving ToExpr` wrote it). `mkApp3` applies `sound` raw, not with `mkAppM` ({{lesson 44-02}}): all three arguments are explicit and built with known types, so nothing needs filling, and the next step checks the whole term.
4. Check, then assign ({{lesson 44-03}}). `check proof` type-checks every argument; `inferType` reads a type off the term without checking it, so `isDefEq` compares only `f.eval env` with the goal. On `Nat → True → True`, whose first atom is a type, the comparison succeeds and `check` stops the tactic on its own line (`demos/ReflectAxioms.lean`). Then `assign` and `replaceMainGoal []` close the goal.

When `taut` says `false`, nothing is built (`demos/ReflectAxioms.lean`):

```lean
/--
error: decide_prop: the formula read from this goal (only ∧ and → are taken apart) is false for some truth values of its atoms:
  p → q
atoms: [p, q]
-/
#guard_msgs in
example (p q : Prop) : p → q := by
  decide_prop
```

The closed hook `∀ p q : Prop, …` is refused too: its body uses its variables, so it is one atom. Opening those binders is the Stretch (deeper fold "Opening binders inside a tactic").

The tactic's own run of `taut` is not what makes the proof safe: the kernel runs `taut` again when it checks `Eq.refl true`, and checks that `f.eval env` unfolds to the goal (deeper fold "The kernel runs the decider"). A reader with a bug gives a term the kernel refuses, never a false theorem. You trust the kernel, the definitions and the statement of `sound`.

:::two-handed code name="the swap formula"
The hook as data, from `and_swap_by_hand`: the atom list `[p, q]` and a formula over atoms 0 and 1, what a compiler's front end produces: a syntax tree whose variables are numbers, and a symbol table. `taut` is an interpreter run on every input; `sound` proves, once for every tree, that the interpreter agrees with the meaning.
:::

:::two-handed math name="the product formula"
Multiplication of natural numbers is associative and commutative, so a product depends only on its **multiset** of factors: which occur, and how often. In algebra's words, products of a fixed set of atoms form the **free commutative monoid** on them, and a sorted list of atom indices is a normal form. As data (`demos/ProductFormula.lean`), with `ρ` (read "rho") the list of numbers the atoms stand for:

```lean src=chapters/44-writing-tactics/demos/ProductFormula.lean lines=14-23
```

The normal form, built with `insertIdx`, which puts an index into a sorted list:

```lean src=chapters/44-writing-tactics/demos/ProductFormula.lean lines=32-35
```

And soundness, proved in one line from lemmas in the same file:

```lean src=chapters/44-writing-tactics/demos/ProductFormula.lean lines=67-70
```

In `a * (b * c) = c * (a * b)` the normal forms are {{fact 44-writing-tactics/demos/ProductFormula#lhs eval}} and {{fact 44-writing-tactics/demos/ProductFormula#rhs eval}}, so `sound [a, b, c]`, the two products and `rfl` prove it, resting on {{fact 44-writing-tactics/demos/ProductFormula axioms}}: nothing is decided classically. The math Core writes the tactic.
:::

### Search or reflection

Both kinds of tactic leave a term for the kernel. They differ in where the work sits.

:::figure I4404 caption="What you're looking at: two proofs of one statement. A searched proof is a long term the kernel checks step by step; a reflective proof is a short term the kernel accepts only after it computes the decider." misread="a short proof term means little was checked"

A searched term has a step per inference and its steps' axioms; a reflective term is one call with the axioms of `sound`, its work moved into a computation that doubles with each atom. No intuitionistic search proves Peirce's law ({{lesson 44-03}}); `decide_prop` does, for `Classical.choice`.

:::not-proved
The kernel checked `sound` once, and this formula's run of `taut` when it accepted `Eq.refl true`. Nothing establishes that the reader understands every goal: `∨`, `¬` and everything but `∧` and `→` are atoms, so the true `p → p ∨ q` and `p ∨ ¬p` are refused (`demos/ReflectAxioms.lean`). A misreading costs a refusal, never a false theorem. Nor is the result constructive: every proof rests on {{fact 44-writing-tactics/examples/DecideProp axioms}} through `sound`, even for `chain`, which has an axiom-free proof.
:::

:::deeper Soundness, lemma by lemma
The three lemmas of `examples/DecideProp.lean`, with their proofs. `getD_decide`, atom by atom: turn each proposition into a truth value with `Classical.propDecidable`; then the `i`-th truth value is `true` exactly when the `i`-th proposition holds.

```lean src=chapters/44-writing-tactics/examples/DecideProp.lean lines=50-59
```

`eval_iff` lifts that to every formula, by induction on the formula: the `Bool` reading under those truth values is `true` exactly when the statement holds.

```lean src=chapters/44-writing-tactics/examples/DecideProp.lean lines=61-71
```

`mem_assignments`: every list of truth values is one of the rows `assignments` lists for its length.

```lean src=chapters/44-writing-tactics/examples/DecideProp.lean lines=73-78
```

`sound` puts them together: if `taut` found the formula true in every row, it was true in the row that reads the actual propositions, and by `eval_iff` the statement holds.

```lean src=chapters/44-writing-tactics/examples/DecideProp.lean lines=80-87
```

Every function here is structurally recursive, or built from library functions on lists, so the kernel unfolds it step by step ({{lesson 07-01}}); a function defined by well-founded recursion would not reduce reliably under `rfl`.
:::

:::deeper The kernel runs the decider
`demos/KernelRunsTaut.lean` removes the tactic's own run: `trust_taut` builds the term for any goal, true or not.

```lean
-- Not a tautology: the tactic builds the term anyway.
set_option format.width 100 in
/--
error: (kernel) application type mismatch
  sound [p, q] ((Formula.atom 0).imp (Formula.atom 1)) (Eq.refl true)
argument has type
  true = true
but function has type
  Formula.taut [p, q].length ((Formula.atom 0).imp (Formula.atom 1)) = true →
    Formula.eval [p, q] ((Formula.atom 0).imp (Formula.atom 1))
-/
#guard_msgs in
theorem claim (p q : Prop) : p → q := by
  trust_taut
```

"(kernel)" names who refused. It computed `taut` on this formula, did not get `true`, and so `true = true` is not the argument `sound` needs.
:::

:::deeper Opening binders inside a tactic
The closed hook `∀ p q : Prop, p ∧ q → q ∧ p` needs its two binders opened before the reader sees `p ∧ q → q ∧ p`. Inside a tactic, `goal.intro n` does what the `intro` tactic does: `let (h, next) ← goal.intro n` fills `goal` with a `fun`, and returns `h`, the id of the new hypothesis, and `next`, the new goal. The hypothesis exists only in `next`'s own local context, the context figure I4403 drew for `intro`; so code that reads it runs inside `next.withContext do …`. And `next` must go onto the goal list with `replaceMainGoal [next]`, or no later tactic can reach it ({{lesson 44-03}}). `demos/OpenBinders.lean` opens one binder per call and reports what the new goal holds:

```lean src=chapters/44-writing-tactics/demos/OpenBinders.lean lines=14-38
```

| Name | Plain reading | Type, shortened |
|---|---|---|
| `goal.intro n` | open the first binder as a hypothesis named `n`; return its id and the new goal | `MVarId → Name → MetaM (FVarId × MVarId)` |
| `next.withContext x` | run `x` in the local context of the goal `next` | `MVarId → m α → m α` |

Repeat the step once per leading `Prop` binder, with a `fuel` counter so the recursion is structural, and `decide_prop` proves the closed form: that is the Stretch, `44-04-ex3`.
:::

:::deeper
Samuel Boutin, "Using reflection to build efficient and certified decision procedures" (TACS 1997, LNCS 1281), is an early and influential account of reflection for certified decision procedures in Coq, the system's `ring` tactic; John Harrison's 1995 survey "Metatheory and reflection in theorem proving" traces the longer history. <!-- lint-allow: number reason=a publication year and series number, not a count --> You have used reflection since {{lesson 10-02}}: a `Decidable` instance is a `Bool` with evidence that it tells the truth, and the proof the `decide` tactic writes applies `of_decide_eq_true`, a theorem built on that evidence, to `Eq.refl true`. For `2 + 2 = 4` the term is (`chapters/41-under-the-hood/demos/TacticTerm.lean`):

```lean src=chapters/41-under-the-hood/demos/TacticTerm.lean
/--
info: theorem TacticTerm.four : 2 + 2 = 4 :=
of_decide_eq_true (id (Eq.refl true))
-/
```

`decide_prop` is the same idea with a soundness theorem you wrote. `native_decide` ({{lesson 12-05}}) keeps the shape and changes who computes: compiled code instead of the kernel, so the kernel never sees the computation and Lean records an axiom for it.
:::

:::from-code
Reflection is "trust the checker, not the result". A type checker for a small language, proved sound once, accepts each program on its own; nobody re-proves soundness per program. Here the checker is `taut` and the soundness proof is `sound`. The reader is a front end whose bugs cost you a rejected program, never a wrong acceptance, because the kernel checks the output against the goal.
:::

:::from-math
Read classically, every proposition is true or false, so putting propositions in for the atoms is the same as choosing a row of the truth table, and a tautology holds for every choice. `sound` is that sentence, proved; excluded middle is the "read classically", which is why `Classical.choice` appears. The math Core exercise has no such cost: over `Nat`, equality of normal forms is decided by computation. If you took the Mathematics path, `ring` ({{lesson 31-03}}) and `abel` ({{lesson 36-03}}) will look familiar: they too put both sides into a normal form and compare. Read that as an analogy, not as a description of their code: this lesson's design proves one soundness theorem once and lets the kernel recompute the normal forms.
:::

:::deeper The atom table at work
A proposition written twice gets one index (`demos/ReifyReadings.lean`):

```lean
set_option format.width 100 in
/--
info: theorem ReifyReadings.twice : ∀ (p q : Prop), q ∧ p → p ∧ q ∧ q :=
fun p q =>
  sound [q, p]
    (((Formula.atom 0).and (Formula.atom 1)).imp ((Formula.atom 1).and ((Formula.atom 0).and (Formula.atom 0))))
    (Eq.refl true)
-/
#guard_msgs in
#print twice
```

`q` is atom 0 because the reader met it first. And `.run` takes the table to start from, which need not be empty. Run from a table that already holds `True`, the reader gives `False` the next index:

```lean
-- The reader run from a table that already holds one atom, `True`: which index does `False` get?
/-- info: formula: (Formula.atom 1).imp (Formula.atom 0), table: [True, False] -/
#guard_msgs in
#eval show MetaM Unit from do
  let goal ← mkArrow (mkConst ``False) (mkConst ``True)
  let (f, atoms) ← (reify goal).run #[mkConst ``True]
  logInfo m!"formula: {toExpr f}, table: {atoms.toList}"
```

That is how two readings share one table: run the second on the table the first returned. The math Core exercise's `reifySides` does exactly this.
:::

## IN YOUR EDITOR

In `chapters/44-writing-tactics/demos/ReifyReadings.lean`, put the cursor at the start of line {{fact 44-writing-tactics/demos/ReifyReadings#r1 line}}, the `decide_prop` of `and_swap`, to see the goal it reads:

:::state 44-writing-tactics/demos/ReifyReadings@r1 before

At the end of the line, {{fact 44-writing-tactics/demos/ReifyReadings#r1 goals_after}} goals are left. The pinned message of the example with `intro h` first shows that the tactic reads only the goal, `q ∧ p`. Check this lesson's exercises:

```sh
./prove check 44-04
```

Each reports "starter state" until you fill its GAPs; the Core, for example:

:::expected 44-writing-tactics/exercises/04-ex2-the-decide-prop-tactic/DecidePropTactic

## PRACTICE

**Warm-up** (`44-04-ex1`, about 5 minutes): reflection by hand, with `sound`, an atom list, a formula you write, and `rfl`.

**Core, code** (`44-04-ex2`, about 18 minutes): your own `decide_prop` over the supplied development, checking before it assigns, and going one step past the version above: it refuses a goal or an atom that is not a proposition with its own message, naming the term.

**Core, math** (`44-04-ex2m`, about 18 minutes): `mul_ac`, which proves an equation between two products by comparing normal forms.

Do either Core variant; both count.

**Stretch** (`44-04-ex3`, off the clock): `decide_prop` for the closed hook, with a refusal that names a falsifying row.

**Read the proof state** (`44-04-st`, off the clock): atom tables, rows, and what the kernel runs, in the terms `decide_prop` built.

:::exercises

## EXPLAIN IT

Open `chapters/44-writing-tactics/NOTES.md` (run `./prove notes 44` first if it does not exist yet) and answer the three prompts under 44-04, about the Core exercise you did:

- **What I proved, and why the statement says what I meant.** Why does the kernel's acceptance of `sound` applied to the atoms, the data and `Eq.refl true` mean each locked theorem holds?
- **Which hypothesis or definition, if changed, breaks it.** Which change to `evalB`, `eval` or the atom table makes the kernel refuse, and which makes `sound` unprovable?
- **What this proof does not establish.** Which axioms, and what happens to a goal the reader does not take apart?

Compare your answers with "44-04 check your explanation" in `chapters/44-writing-tactics/HINTS.md`.

## CARDS

```card
id: 44-04-a
q: Name the four parts of a proof by reflection, and say which ones the kernel checks.
a: Reify (a program reads the goal into data; not checked, and it needs no trust, because a wrong reading gives a term the kernel refuses), decide (a `Bool` function; the kernel runs it again when it checks `Eq.refl true`), soundness (a theorem, checked once for every input), and the kernel's check of the finished term against the goal.
```

```card
id: 44-04-b
q: Why does `decide_prop`'s proof of `p ∧ q → q ∧ p` use `Classical.choice`, when a proof by hand uses no axiom?
a: A proof's axioms are those of the constants its term uses. The term is `sound env f (Eq.refl true)`, and `sound` reads each proposition as a truth value with `Classical.propDecidable`, which rests on `Classical.choice` (`demos/ReflectAxioms.lean`).
```
