<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-02 Constructs and constants chapter 02 needs registered

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); **resolved** 2026-12-01: the rows landed, all 22 references pass on the real tree, and the restore table is applied (chapter 02 fixer, round 3; "Chapter applied", below). History: **BLOCKING** at round 2 (chapter 02 fixer, 2026-12-01), when the schedule rows had not landed: on the real tree only 4 of the chapter's 22 graded items pass `./prove check <ID> --reference` (`02-02-ex1`, `02-02-ex2m`, `02-04-ex2`, `02-06-ex1`); the other 18 fail with `policy:` findings and nothing else, so a correct learner answer is graded "goal not met". `02-00-ex2` passed before round 1 and regressed when round 1 added the `MyNat.pred` GAP: it needs the `Option.some` and `Option.none` rows below (its `check.toml` says so). Round 2 adds two rows to the request, `Option.bind` and `do-doMatch`, for honest alternatives that the lesson teaches (below, "Round 2 walk"). The engine owner registered the construct kinds (below, "Engine half"), but the rows listed in "Still missing on 2026-12-01" have no registry entry at the lessons chapter 02 needs. Owner: integrator (schedule rows, `generated/schedule.constructs.json`) and engine owner (registry entries, `generated/constructs.core.json`). Recorded 2026-11-30 by the chapter 02 lead. The rows marked 01-0x duplicate `open-01-construct-rows.md` (chapter 01 lead, same day), which is the reference for them: where the two disagree (it introduces `+` and `*` at 01-01, `!=` at 01-02, and adds `=` and the term `rfl` at 01-05), take its lessons. Chapter 02 needs those rows by 02-00 and 02-01 at the latest.

## Still missing on 2026-12-01 (chapter 02 fixer, round 1)

Computed by matching each row of the request below against `generated/constructs.core.json` by kind or constant: 36 rows have no entry at all, and one has the wrong lesson.

- **Lesson 01-02 (fast lane 01-00):** `false` (`Bool.false`), `true` (`Bool.true`), `&&`, `!`, `||`, `≥`, `>`, `≤`, `<`, `%`, unary `-x`, `+`, string literals (`str`), `*`.
- **Lesson 01-05 (fast lane 01-00):** `!=` (`«term_!=_»`), and the move of `==` (`beq`): it is registered at 03-01 only, and `#guard` needs it from 01-05 (both `==` and `!=` with `#guard`).
- **Lesson 02-01 (fast lane 02-00):** `α × β` (`«term_×_»`), tuples `(a, b)` (`Lean.Parser.Term.tuple`), `{ s with x := … }` (registered reading-only; the request's `structInstWith` kind does not occur on this pin).
- **Lesson 02-02 (fast lane 02-00):** `List.cons`, `List.nil`, `Nat.succ`, `Nat.zero`, `none` (`Option.none`), `some` (`Option.some`).
- **Lesson 02-03 (fast lane 02-00):** `List.length`, `List.map`, `.c` (`Lean.Parser.Term.dotIdent`).
- **Lesson 02-06:** `Except.error`, `Except.ok`, `pure` (`Pure.pure`), `get` (`MonadState.get`), `set` (`MonadStateOf.set`), `modify`, `throw` (`MonadExcept.throw`), `Option.bind` (round 2), and the `do` kinds `doNested`, `doPatDecl` (the pattern `let (k, v) ← …`) and `doMatch` (a `match` inside `do`; round 2); `doIfProp` is registered. The tuple and `α × β` rows above are also needed here.

The real-tree findings, per item, on 2026-12-01: `02-00-ex1` `*`, `+`; `02-00-ex2` `none`, `some`; `02-01-ex1` `true`; `02-01-ex2` `||` (then `&&`, `!`); `02-01-ex2m` `*`; `02-02-ex2` `==` at 02-02, `some`, `none`; `02-03-ex1` `true`, `false`; `02-03-ex2` `+`; `02-03-ex2m` `+`; `02-03-ex3` `+`, `*`; `02-04-ex1` `none`, `some`, `<`; `02-05-ex1` `+`; `02-05-ex2` string literals; `02-05-ex2m` `%`, unary `-`, `+`; `02-06-ex2` `doPatDecl`, `throw`; `02-06-ex2m` `pure`, `+`, `modify`; `02-review` `true`, `false`; `02-ai1` `true`, `false`. On a scratch copy patched with the recipe at the end of this file, all 22 pass.

## Round 2 walk (chapter 02 fixer, 2026-12-01)

On `.prove-out/scratch/02-fixer-r2/course`, patched with the 61 rows of the request below by the recipe at the end of this file (45 of them were not yet in the copy's registry):

- All 22 references print "goal met: pass (no sorry; axioms: none; definitions unchanged; hidden checks pass; constructs within the 02-0N policy)", and each of the 21 exercise and review solutions, copied over its starter, passes `./prove check <ID>` the same way.
- **Honest alternatives that need the two new rows.** `02-06-ex1` written as an `Option.bind` chain, `Option.bind (safeDiv a b) (fun x => Option.bind (safeDiv c d) (fun y => safeDiv x y))`, and as `(safeDiv a b).bind fun x => …`, passes; without the `Option.bind` row it fails with "`Option.bind` is not introduced in the course yet". `02-06-ex2m` written with the `match` inside the `do` block (`do match fuel with | 0 => pure a | k + 1 => modify …; if b == 0 then return a else gcdSteps k b (a % b)`) passes; without the `do-doMatch` row it fails with "`match fuel with` is not part of the course yet … (construct `Lean.Parser.Term.doMatch`)". Lesson 02-06 shows `Option.bind` before `do`, and 02-03 teaches `match`, so both answers are ones a learner of the lesson writes.
- **Shortcuts that now fail.** `02-06-ex1` as a two-value `match` on the two `safeDiv` results: "`match safeDiv a b, safeDiv c d with` (`match`) is not allowed in this exercise" (round 2 added `match` to `constructs_deny`). `02-06-ex2` with the key checked after `parsePort`: the new hidden check `describe (parseLine "=80x") == "error empty key"` fails. `02-00-ex2` with `some MyNat.zero` at zero: "`MyNat.zero.pred.isNone` is false for your answer". `02-06-ex1` with the GAP marker left: "g1 still has its GAP marker".
- **Shortcuts that still pass** (recorded in `open-02-requests.md`): `02-03-ex1` with a named catch-all row `| other => false` passes with an unused-variable warning (§12); `02-03-ex2m` with `nodes` as `match t.leaves with | 0 => 0 | k + 1 => k` passes (§9).

## Restore table: names the prose writes as code spans until they are registered

`{{name …}}` resolves only for registered constants, so the lessons write these as plain code spans. Once each is registered (with its `#check` card in the lesson named), turn the spans into `{{name …}}`:

| Constant | Lesson and place |
|---|---|
| `List.cons`, `List.nil` | 02-02 COMMIT and "Constructors that hold the same type"; 02-00 "Inductive types are freely generated" |
| `Nat.zero`, `Nat.succ` | 02-02 "Constructors that hold the same type"; 02-00 same section; 02-06 Euclid example (`Nat.succ k`) |
| `Option.some`, `Option.none` | 02-02 "Constructors that hold data" (its `#check` cards are there) |
| `Option.bind` | 02-06 "Failure is a value" (its `#check` card is there) |
| `Except.ok`, `Except.error` | 02-06 COMMIT and REASON |
| `Id.run` | 02-06 deeper fold "the smallest monad" |
| `Int.ofNat`, `Int.negSucc` | 02-04 "the two-zeros example" (its `#check` cards are there); 02-00 "Choosing a type without junk" |
| `StateT.run` | 02-06 deeper fold on layering (`four.run`) |

## Evidence

A policy spike on a scratch copy (`.prove-out/scratch/ch02-lead/course`): a planted exercise `02-03-ex1` whose reference holds one construct per GAP, graded with `./prove --root <scratch> check 02-03-ex1 --reference`. On the committed registry it fails with 38 policy findings, for example:

```text
policy: `3 + 4` is not part of the course yet, so it cannot be used here (construct `«term_+_»`)
policy: `Bool.true` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced
policy: `[1, 2]` is not part of the course yet, so it cannot be used here (construct `«term[_]»`)
policy: `Option.some` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced
policy: `{ x := 1, y := 2 }` is not part of the course yet, so it cannot be used here (construct `Lean.Parser.Term.structInst`)
policy: `3 == 4` (`beq`) is not available yet at lesson 02-03: it is introduced in 03-01
policy: `.active` is not part of the course yet, so it cannot be used here (construct `Lean.Parser.Term.dotIdent`); write the full name `Probe.Phase.active` instead of `.active`
```

A second battery at 02-06 (`do`, `←`, `return`, `Except.ok`, `get`, `modify`, `>>=`, tuples) fails the same way. `./prove dev constructs --check` lists 93 schedule tokens as "not registered yet", among them every 02 row (`structure`, `{ x := … }`, `s.f`, `inductive`, `Option`, `List`, `[a, b]`, `::`, `++`, `class`, `instance`, `deriving …`, `[C α]`, `#synth`, `OfNat`, `do`, `←`, `return`, `Id.run`, `Except`, `StateM`, `StateT σ (Except ε)`, `>>=`). Tokens that are in no schedule row at all: `+`, `*`, `%`, `<`, `≤`, `>`, `≥`, unary `-`, string literals, `true`, `false`, `&&`, `||`, `!`, `!=`, tuples `(a, b)` and `α × β`.

With the rows below added to the scratch copy's `generated/constructs.core.json` (the fast-lane lesson listed beside each main lesson, as `introsOf` does for real rows), both batteries pass: "goal met: pass (no sorry; axioms: none; definitions unchanged; tactics within the 02-03 policy)". The same patch made a full exercise spike pass: `02-03-ex2` (count the active phases in a list, by recursion, graded by hidden `rfl` checks) passed with the reference, failed with a wrong answer ("hidden-checks: a hidden check failed …", "revisit 02-03"), reported the GAP marker when it was left, and reported "Redundant alternative" when the wildcard row came first.

## Two schedule conflicts

1. **`==` is scheduled at 03-01**, but `#guard` (01-05) needs it: CURRICULUM's 01-05 writes `#guard` tests, and chapter 01's demo `GuardTests.lean` uses `#guard double 3 == 6`. Chapter 02's hidden checks and exercises compare numbers, strings and lists with `==`. Proposal: introduce `==` and `!=` with `#guard` at 01-05 (01-00 on the fast lane); 03-01 keeps its comparison of `=` and `==` as the point where `Prop` and `Bool` meet.
2. **Leading-dot constructor names (`.active`) have no row.** BUILDER-NOTES says "write `Or.inl`, never `.inl`", and the engine refuses `dotIdent`. Real Lean code uses them in nearly every `match`. Proposal: a row at 02-03 ("`.c`: a constructor of the expected type, written without its type's name"), which is where pattern matching is taught. Until it exists, chapter 02 writes every constructor with its type's name (`Phase.active`).

## What the chapter does now

- Demos and examples are not policed by the engine, so they use the constructs of their lesson as planned; demos that use something from a later lesson are `-- @readonly` (`CountSessions`, `InstanceSearchTrace`, `MutualTrees`, `UniverseGlimpse`, `FourFlags`).
- Exercise references are written to this proposal and verified on a scratch copy patched with the rows below (recipe at the end). Each AUDIT-LOG entry records the remaining policy findings on the real registry; every one of them must name a row of this file.
- Constructors are written with their type's name; no `.c` in any learner-facing file.

## Request

Register these rows (kind or constant, introducing lesson, fast-lane twin). The `name` is the text prose would use.

```json
[
 {"id": "Bool.false", "name": "false", "constant": "Bool.false", "lessons": ["01-02", "01-00"]},
 {"id": "Bool.true", "name": "true", "constant": "Bool.true", "lessons": ["01-02", "01-00"]},
 {"id": "band", "name": "&&", "kind": "«term_&&_»", "lessons": ["01-02", "01-00"]},
 {"id": "bnot", "name": "!", "kind": "term!_", "lessons": ["01-02", "01-00"]},
 {"id": "bor", "name": "||", "kind": "«term_||_»", "lessons": ["01-02", "01-00"]},
 {"id": "ge", "name": "≥", "kind": "«term_≥_»", "lessons": ["01-02", "01-00"]},
 {"id": "gt", "name": ">", "kind": "«term_>_»", "lessons": ["01-02", "01-00"]},
 {"id": "le", "name": "≤", "kind": "«term_≤_»", "lessons": ["01-02", "01-00"]},
 {"id": "lt", "name": "<", "kind": "«term_<_»", "lessons": ["01-02", "01-00"]},
 {"id": "mod", "name": "%", "kind": "«term_%_»", "lessons": ["01-02", "01-00"]},
 {"id": "neg", "name": "-x", "kind": "«term-_»", "lessons": ["01-02", "01-00"]},
 {"id": "plus", "name": "+", "kind": "«term_+_»", "lessons": ["01-02", "01-00"]},
 {"id": "str-lit", "name": "\"…\"", "kind": "str", "lessons": ["01-02", "01-00"]},
 {"id": "times", "name": "*", "kind": "«term_*_»", "lessons": ["01-02", "01-00"]},
 {"id": "beq-early", "name": "==", "kind": "«term_==_»", "lessons": ["01-05", "01-00"]},
 {"id": "bne", "name": "!=", "kind": "«term_!=_»", "lessons": ["01-05", "01-00"]},
 {"id": "prod", "name": "α × β", "kind": "«term_×_»", "lessons": ["02-01", "02-00"]},
 {"id": "struct-inst", "name": "{ x := … }", "kind": "Lean.Parser.Term.structInst", "lessons": ["02-01", "02-00"]},
 {"id": "struct-inst-field", "name": "{ x := … }", "kind": "Lean.Parser.Term.structInstLVal", "lessons": ["02-01", "02-00"]},
 {"id": "struct-inst-field-def", "name": "{ x := … }", "kind": "Lean.Parser.Term.structInstFieldDef", "lessons": ["02-01", "02-00"]},
 {"id": "struct-inst-field-structInstField", "name": "{ x := … }", "kind": "Lean.Parser.Term.structInstField", "lessons": ["02-01", "02-00"]},
 {"id": "struct-inst-fields", "name": "{ x := … }", "kind": "Lean.Parser.Term.structInstFields", "lessons": ["02-01", "02-00"]},
 {"id": "struct-inst-with", "name": "{ s with x := … }", "kind": "Lean.Parser.Term.structInstWith", "lessons": ["02-01", "02-00"]},
 {"id": "tuple", "name": "(a, b)", "kind": "Lean.Parser.Term.tuple", "lessons": ["02-01", "02-00"]},
 {"id": "List", "name": "List", "constant": "List", "lessons": ["02-02", "02-00"]},
 {"id": "List.cons", "name": "List.cons", "constant": "List.cons", "lessons": ["02-02", "02-00"]},
 {"id": "List.nil", "name": "List.nil", "constant": "List.nil", "lessons": ["02-02", "02-00"]},
 {"id": "Nat.succ", "name": "Nat.succ", "constant": "Nat.succ", "lessons": ["02-02", "02-00"]},
 {"id": "Nat.zero", "name": "Nat.zero", "constant": "Nat.zero", "lessons": ["02-02", "02-00"]},
 {"id": "Option", "name": "Option", "constant": "Option", "lessons": ["02-02", "02-00"]},
 {"id": "Option.none", "name": "none", "constant": "Option.none", "lessons": ["02-02", "02-00"]},
 {"id": "Option.some", "name": "some", "constant": "Option.some", "lessons": ["02-02", "02-00"]},
 {"id": "append", "name": "++", "kind": "«term_++_»", "lessons": ["02-02", "02-00"]},
 {"id": "cons", "name": "::", "kind": "«term_::_»", "lessons": ["02-02", "02-00"]},
 {"id": "list-lit", "name": "[a, b]", "kind": "«term[_]»", "lessons": ["02-02", "02-00"]},
 {"id": "List.length", "name": "List.length", "constant": "List.length", "lessons": ["02-03", "02-00"]},
 {"id": "List.map", "name": "List.map", "constant": "List.map", "lessons": ["02-03", "02-00"]},
 {"id": "dot-ctor", "name": ".c", "kind": "Lean.Parser.Term.dotIdent", "lessons": ["02-03", "02-00"]},
 {"id": "Except", "name": "Except", "constant": "Except", "lessons": ["02-06"]},
 {"id": "Except.error", "name": "Except.error", "constant": "Except.error", "lessons": ["02-06"]},
 {"id": "Except.ok", "name": "Except.ok", "constant": "Except.ok", "lessons": ["02-06"]},
 {"id": "Id.run", "name": "Id.run", "constant": "Id.run", "lessons": ["02-06"]},
 {"id": "Option.bind", "name": "Option.bind", "constant": "Option.bind", "lessons": ["02-06"]},
 {"id": "Pure.pure", "name": "pure", "constant": "Pure.pure", "lessons": ["02-06"]},
 {"id": "bind-op", "name": ">>=", "kind": "«term_>>=_»", "lessons": ["02-06"]},
 {"id": "do", "name": "do", "kind": "Lean.Parser.Term.do", "lessons": ["02-06"]},
 {"id": "do-doExpr", "name": "do", "kind": "Lean.Parser.Term.doExpr", "lessons": ["02-06"]},
 {"id": "do-doIdDecl", "name": "do", "kind": "Lean.Parser.Term.doIdDecl", "lessons": ["02-06"]},
 {"id": "do-doIf", "name": "do", "kind": "Lean.Parser.Term.doIf", "lessons": ["02-06"]},
 {"id": "do-doLet", "name": "do", "kind": "Lean.Parser.Term.doLet", "lessons": ["02-06"]},
 {"id": "do-doLetArrow", "name": "do", "kind": "Lean.Parser.Term.doLetArrow", "lessons": ["02-06"]},
 {"id": "do-doMatch", "name": "do", "kind": "Lean.Parser.Term.doMatch", "lessons": ["02-06"]},
 {"id": "do-doNested", "name": "do", "kind": "Lean.Parser.Term.doNested", "lessons": ["02-06"]},
 {"id": "do-doPatDecl", "name": "do", "kind": "Lean.Parser.Term.doPatDecl", "lessons": ["02-06"]},
 {"id": "do-return", "name": "return", "kind": "Lean.Parser.Term.doReturn", "lessons": ["02-06"]},
 {"id": "do-seq-indent", "name": "do", "kind": "Lean.Parser.Term.doSeqIndent", "lessons": ["02-06"]},
 {"id": "do-seq-item", "name": "do", "kind": "Lean.Parser.Term.doSeqItem", "lessons": ["02-06"]},
 {"id": "get", "name": "get", "constant": "MonadState.get", "lessons": ["02-06"]},
 {"id": "modify", "name": "modify", "constant": "modify", "lessons": ["02-06"]},
 {"id": "set", "name": "set", "constant": "MonadStateOf.set", "lessons": ["02-06"]},
 {"id": "throw", "name": "throw", "constant": "MonadExcept.throw", "lessons": ["02-06"]}
]
```

Also register the schedule rows that already exist for 02 (`structure`, `inductive`, `class`, `instance`, `deriving Repr, BEq, DecidableEq, Hashable`, `[C α]`, `#synth`, `OfNat`, `StateM`, `StateT σ (Except ε)`), and add rows for the library constants chapter 02's examples show with a `#check` card: `Int.ofNat`, `Int.negSucc` (02-04), `Add`, `Mul`, `BEq`, `Repr`, `ToString`, `Hashable` (02-05). `Option.bind` (02-06) is now in the JSON block, because a learner answer uses it.

## Recipe for builders (scratch copies only)

Save the JSON block above as `<scratch>/registry-patch.json`, then run from the repository root:

```sh
python3 - <scratch> <scratch>/registry-patch.json <<'PY'
import json, sys, os
root, patch = sys.argv[1], sys.argv[2]
assert ".prove-out/scratch" in os.path.abspath(root), "scratch copies only"
p = os.path.join(root, "generated/constructs.core.json")
d = json.load(open(p))
have = {e["id"] for e in d["entries"]}
for r in json.load(open(patch)):
    if r["id"] not in have:
        d["entries"].append({"reading": None, "name": r["name"], "meaning": "chapter 02 proposal (scratch only)",
            "kind": r.get("kind"), "introducedBy": [{"path": "*", "lesson": l} for l in r["lessons"]],
            "id": r["id"], "demo": "", "counts": True, "constant": r.get("constant")})
json.dump(d, open(p, "w"), ensure_ascii=False, indent=2)
PY
```

Never apply it to the repository's own `generated/`.

## Engine half, resolved (engine owner, 2026-12-01)

Registered in `tools/registry/constructs.core.json`, each with a demo region checked by `./prove dev constructs`:

- **The 02 schedule rows that had no registry entry:** `structure` (with `structureTk`, `structFields`, `structSimpleBinder`), `{ x := … }` (`structInst` and its parts, including `optEllipsis`), `s.f` (reading only: a field projection is an identifier), `inductive`, `Option`, `List`, `[a, b]`, `::`, `++`, `mutual`, `|` (reading only: match alternatives are structural), `class` (`classTk`), `instance` (with `whereStructInst`), `deriving Repr, BEq, DecidableEq, Hashable` (`optDeriving`, `derivingClass`), `[C α]` (`instBinder`), `#synth`, `OfNat`, `do` (with `doSeqIndent`, `doSeqItem`, `doExpr`, `doLet`, `doIf`, `doIfProp`), `←` (`doLetArrow`, `doIdDecl`), `return` (`doReturn`), `Id.run`, `Except`, `StateM`, `StateT σ (Except ε)` (constant `StateT`) and `>>=`. These are in the generated registry now, at the lessons the schedule names.
- **The proposals above that have no schedule row yet** wait for one (they are left out of the generated registry, and `dev constructs` lists them): `α × β`, `(a, b)`, `.c`, `none`, `some`, `List.nil`, `List.cons`, `Nat.zero`, `Nat.succ`, `List.length`, `List.map`, `pure`, `Except.ok`, `Except.error`, `get`, `set`, `modify`, `throw`, and `{ s with x := … }`. The registry keys are those tokens.
- **One correction:** `Lean.Parser.Term.structInstWith` does not occur on this pin: `{ s with x := 3 }` parses with the same kinds as `{ x := … }` (checked on a demo). `{ s with x := … }` is registered as a reading-only entry.

Integrator: add the schedule rows (and the `==` at 01-05 conflict), then run `./prove dev constructs`.

## Chapter 09 waits on these rows too (chapter 09 fixer, round 2, 2026-12-01)

Still **blocking** for chapter 09 as well. On the real tree, these chapter 09 references fail only on rows requested here: `09-04-ex2` (`n + 1`, `«term_+_»`), `09-ai1` (`Option.some`, `«term_%_»`, `«term_+_»`), `--gate 09 --reference` (`2 * n`, `«term_*_»`) and `--gate 09 --twin --reference` (`10 * n`, `«term_*_»`). The full chapter 09 list is in `open-09-registry.md`, "Every policy message on the real tree".

## Integrator resolution (2026-12-01)

- **Integrator rows: resolved.** 02-01: `{ s with x := … }`, `α × β`, `&&`, `||`, `!` (the Boolean operators are first glossed in 02-01). 02-02: `none`, `some`, `List.nil`, `List.cons`, `Nat.zero`, `Nat.succ`. 02-03: `List.length`, `List.map`. 02-04: `Int.ofNat`, `Int.negSucc`. 02-05: `Add`, `Mul`, `BEq`, `Repr`, `ToString`, `Hashable`. 02-06: `(a, b)`, `pure`, `Option.bind`, `Except.ok`, `Except.error`, `get`, `set`, `modify`, `throw` (the engine registered `do-doMatch`, `do-doNested`, `do-doPatDecl` under the `do` key). 02-00 lists the union of 02-01 to 02-04. The 01 rows are as `open-01-construct-rows.md` places them, except `&&`, `||`, `!` (02-01) and `!=` (not scheduled).
- **`==` at 01-05: resolved.** `=` and `==` are introduced at 01-05 (with `#guard`); 03-01 keeps its row as the lesson that explains the difference.
- **`.c`: not scheduled.** No built lesson teaches a leading-dot constructor, and chapter 02 writes full names; a row would make `.inl` legal from 02-03 without a lesson. It stays "waiting for a schedule row" until a lesson teaches it.
- **Chapter 09: resolved.** `./prove check chapters/09-recursion-and-specs --reference` and `--gate 09 [--twin] --reference` pass on the real tree.
- Verified: `./prove check chapters/02-data-you-define --reference` reports 0 not met. The chapter may now turn the restore table's code spans into `{{name …}}`.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Engine entries:** **Resolved.** Registered in `tools/registry/constructs.core.json` with a `#check` demo region each: `Option.bind`, `Int.ofNat`, `Int.negSucc`, `Add`, `Mul`, `BEq`, `Repr`, `ToString`, `Hashable` (keys = the constant names), and the `do` kinds `do-doMatch` (`Lean.Parser.Term.doMatch`), `do-doNested`, `do-doPatDecl` (key `do`, demo regions confirmed by `./prove dev constructs`). Each waits for its schedule row ("registered, waiting for a schedule row"); the `do` kinds are introduced with the existing `do` row.

## Chapter applied (2026-12-01, chapter 02 fixer, round 3)

**Restore table: resolved.** On the real tree every constant of the table is registered at the lesson the table names, except `StateT.run`, which has no registry entry (only `StateT`, at 02-06). The lessons' prose code spans are now `{{name …}}`: `List.nil`, `List.cons`, `Nat.zero`, `Nat.succ`, `Option.some`, `Option.none` in 02-00 and 02-02 (and `List.cons` in 02-05's universes fold); `Option.bind`, `Except.ok`, `Except.error` in 02-06 (COMMIT, LAB, REASON including "Failure is a value", PRACTICE); `Int.ofNat`, `Int.negSucc` in 02-04 and 02-00, where the sentence now names the two constructors before the applications `Int.ofNat n` and `Int.negSucc n`; `Id.run` in 02-06's deeper fold. Left as code: applications such as `Nat.succ k`, `Int.ofNat 0` and `four.run 0` (expressions, not names), everything inside fenced code blocks and directive headers, and `StateT.run` (no entry; it appears only as `four.run` in code). Exercise READMEs, `HINTS.md` and `CONCEPTS.md` keep code spans: no chapter's files of those kinds use `{{name …}}`. `node site/build.mjs` reports no chapter 02 error or warning, so each `{{name …}}` resolves and is introduced on every path through its lesson.

**All 22 references on the real tree** (`./prove check <ID> --reference`, 2026-12-01, after the integrator's and engine owner's rounds): each prints "goal met: pass (no sorry; definitions unchanged; hidden checks pass; constructs within the 02-0N policy)", with N the item's lesson (02-ai1 at 02-01, 02-review at 02-06): `02-00-ex1`, `02-00-ex2`, `02-01-ex1`, `02-01-ex2`, `02-01-ex2m`, `02-02-ex1`, `02-02-ex2`, `02-02-ex2m`, `02-03-ex1`, `02-03-ex2`, `02-03-ex2m`, `02-03-ex3`, `02-04-ex1`, `02-04-ex2`, `02-05-ex1`, `02-05-ex2`, `02-05-ex2m`, `02-06-ex1`, `02-06-ex2`, `02-06-ex2m`, `02-review`, `02-ai1`. The folder runs: `./prove check chapters/02-data-you-define` → "22 in starter state, 43 passed, 4 as expected, 0 not met"; with `--reference` → "0 in starter state, 65 passed, 4 as expected, 0 not met".

**The two honest alternatives of the round 2 walk**, on a scratch copy of the real tree (`.prove-out/scratch/02-fixer-r3/course`, no registry patch): `02-06-ex1` as `Option.bind (safeDiv a b) (fun x => Option.bind (safeDiv c d) (fun y => safeDiv x y))` and `02-06-ex2m` with `match fuel with` inside the `do` block both print "goal met: pass … constructs within the 02-06 policy". So the `Option.bind` and `do-doMatch` rows are live at 02-06.
