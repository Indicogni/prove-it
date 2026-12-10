<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-21 Registry entries chapter 21 needs, and one reading-only row

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open, **BLOCKING** (engine owner: registry entries; integrator: one schedule row). Escalated to the engine owner as blocking for the third time by the chapter 21 fixer after review round 2 (2026-12-02): the chapter is not shippable until the five rows of "Round 2: the rows that block, exactly" land. Until the entries exist, every graded item whose learner regions write `if h :`, `.val`, `.property` or `Fin.ext` fails check 12 on the real tree (10 of 22). Recorded 2026-12-01 by the chapter 21 lead.

## Round 2: the rows that block, exactly

Five registry rows, each at the lesson the schedule already names. Each one is the only finding that keeps the items listed beside it from passing on the real tree (`./prove check <ID> --reference`, 2026-12-02, after the round 2 fixes):

| Row (`id`) | Kind or constant | Introducing lesson | Items that fail only on it |
|---|---|---|---|
| `dite` | syntax kind `termDepIfThenElse` (`if h : … then … else`) | 21-01 | `21-01-ex1`, `21-03-ex1`, `21-04-ex1`, `21-review`, `21-gate`, `21-gate-twin` |
| `Subtype.val` | constant `Subtype.val` (`.val` on a subtype) | 21-02 | `21-02-ex1`, `21-02-ex2` |
| `Subtype.property` | constant `Subtype.property` (`.property`) | 21-02 | `21-02-ex1`, `21-02-ex2`, `21-02-st` |
| `Fin.val` | constant `Fin.val` (`.val` on a `Fin`) | 21-03 | `21-03-ex1` |
| `Fin.ext` | constant `Fin.ext` | 21-03 | `21-03-ex2` |

The 10 failing item ids: `21-01-ex1`, `21-02-ex1`, `21-02-ex2`, `21-02-st`, `21-03-ex1`, `21-03-ex2`, `21-04-ex1`, `21-review`, `21-gate`, `21-gate-twin`. The other 12 graded items pass on the real tree. `./prove dev constructs --check` on the real tree after the round 2 schedule edit: "core: not registered yet (18 tokens): … xs[i] if h : … then … else {x : α // p x} .val .property Fin n ↑ Coe Fin.ext Fin.val_inj …". On a scratch copy patched with the JSON block of "Request" (recipe at the end), all 22 references pass, the gate and twin included.

The rest of the JSON block (`xs[i]`, `{x : α // p x}`, `Fin n`, `Fin.isLt`, `↑`, `Coe`, `Fin.val_inj`) is needed for `./prove dev constructs --check` to report the chapter's tokens as registered and for the prose to cite them with `{{name …}}`; no item fails on them today. `CoeFun` and `CoeSort` are no longer constructs of 21-03 (review round 2: they live only in a `:::deeper` fold, as the curriculum's "note"), so their rows are withdrawn, and the 21-03 schedule row was edited to match (`generated/schedule.constructs.json`, items and text; the integrator may confirm or redo that edit).

Once the rows land, run, in order: `./prove check chapters/21-invariants-in-types --reference` until it reports 0 not met; `./prove check --gate 21 --reference` and `./prove check --gate 21 --twin --reference`; `node scripts/ci/gate-attacks.mjs --only 21-gate`; `./prove dev constructs --check`; then apply the restore table.

## Evidence

`./prove dev constructs --check` on the real tree, 2026-12-01:

```text
core: not registered yet (20 tokens): Nat.gcd_comm let mut for … in … do xs[i] if h : … then … else {x : α // p x} .val .property Fin n ↑ Coe CoeFun CoeSort Fin.ext Fin.val_inj Setoid Quotient Quotient.mk Quotient.lift Quotient.sound
```

The schedule rows for 21-01, 21-02 and 21-03 exist (`generated/schedule.constructs.json`); the registry entries do not. The tactics `ext`, `subst`, `push_cast`, `norm_cast` and `exact_mod_cast` are registered at their 21-0N lessons.

Syntax kinds, read on the pin with a parser probe (an `elab` command that prints the node kinds of a term; run on a scratch copy, not committed): `xs[i]` is `«term__[_]»`; `xs[i]'h` is `«term__[_]'_»`; `if h : c then t else e` is `termDepIfThenElse` (its binder `Lean.binderIdent` is structural); `{x : Nat // x > 0}` is `«term{_:_//_}»`; `↑i` is `coeNotation`; `p.val` and `p.property` are identifiers that resolve to the constants `Subtype.val` and `Subtype.property` (and `i.val`, `i.isLt` to `Fin.val`, `Fin.isLt`).

Policy spikes on a scratch copy of the repository (since deleted) patched with the rows below by the recipe at the end; one planted exercise per lesson, graded with `./prove --root <scratch> check 21-0N-ex9 --reference`:

| Spike | What its reference writes in learner regions | Verdict |
|---|---|---|
| 21-01-ex9 | `if h : i < fields.size then fields[i] else fallback`; `backends[n % backends.size]'(Nat.mod_lt n h)`; `unfold`, `split`, `omega`, `simp [h]` | "goal met: pass … vocabulary respected; tactics within the 21-01 policy" |
| 21-02-ex9 | `.val`, `.property`, `ext`, `subst`, `split at`, `simp at`, `contradiction`, `Nat.mod_lt key shards.property` | "goal met: pass … tactics within the 21-02 policy" |
| 21-03-ex9 | `cur.isLt`, `Fin.ext`, `Fin.val_inj.mp`, `ext` on `Fin`, `exact_mod_cast` under `∀`, `norm_cast`, `push_cast [← h]` | "goal met: pass … tactics within the 21-03 policy" |
| 21-04-ex9 | a structure with a proof field, a learner `Split.shift` and `NonEmptyList.append` | "goal met: pass … vocabulary respected; tactics within the 21-04 policy" |
| 21-05-ex9 | the Gate 21 shape: learner `empty`, `push`, `pop` on `BoundedQueue cap`, a hidden fragment with `#guard`s and a witness | "goal met: pass … hidden checks pass; tactics within the 21-05 policy" |

## What the chapter does now

- Demos and examples are not policed, so they use the constructs of their lesson as planned. `abbrev` appears only in supplied text (definitions outside learner regions), which check 12 does not police.
- Exercise references are written to the rows below and verified on a scratch copy patched with them. Each AUDIT-LOG entry records the remaining policy findings on the real registry; every one must name a row of this file.
- Prose writes `Subtype.val`, `Subtype.property`, `Fin.ext`, `Fin.val_inj`, `Coe`, `CoeFun`, `CoeSort` as code spans until they are registered; the restore table below lists where to turn them into `{{name …}}`.

## Request

**Engine owner.** Register these entries in `tools/registry/constructs.core.json`, each with a demo region, at the lessons the schedule already names (the `name` is the schedule token):

```json
[
 {"id": "get-proof", "name": "xs[i]", "kind": "«term__[_]»", "lessons": ["21-01"]},
 {"id": "get-proof-explicit", "name": "xs[i]", "kind": "«term__[_]'_»", "lessons": ["21-01"]},
 {"id": "dite", "name": "if h : … then … else", "kind": "termDepIfThenElse", "lessons": ["21-01"]},
 {"id": "subtype", "name": "{x : α // p x}", "kind": "«term{_:_//_}»", "lessons": ["21-02"]},
 {"id": "Subtype", "name": "{x : α // p x}", "constant": "Subtype", "lessons": ["21-02"]},
 {"id": "Subtype.val", "name": ".val", "constant": "Subtype.val", "lessons": ["21-02"]},
 {"id": "Subtype.property", "name": ".property", "constant": "Subtype.property", "lessons": ["21-02"]},
 {"id": "Fin", "name": "Fin n", "constant": "Fin", "lessons": ["21-03"]},
 {"id": "Fin.val", "name": "Fin n", "constant": "Fin.val", "lessons": ["21-03"]},
 {"id": "Fin.isLt", "name": "Fin n", "constant": "Fin.isLt", "lessons": ["21-03"]},
 {"id": "coe", "name": "↑", "kind": "coeNotation", "lessons": ["21-03"]},
 {"id": "Coe", "name": "Coe", "constant": "Coe", "lessons": ["21-03"]},
 {"id": "Fin.ext", "name": "Fin.ext", "constant": "Fin.ext", "lessons": ["21-03"]},
 {"id": "Fin.val_inj", "name": "Fin.val_inj", "constant": "Fin.val_inj", "lessons": ["21-03"]}
]
```

`xs[i]'h` is the explicit form of the same construct (a proof written in place of the automatic one), so it shares the `xs[i]` key and should not count separately. `Fin.val`, `Fin.isLt` and `Subtype` are the constants a learner reaches by writing `i.val`, `i.isLt` and the type in full; they share the keys of their rows. The `40-00` row (`Fin n` on the mastery-math bridge) needs the same `Fin`, `Fin.val`, `Fin.isLt` entries at 40-00 for that path.

**Integrator.** One proposal, reading-only: `abbrev` at 21-02 ("`abbrev` names a type and lets Lean see through the name"). Lesson 21-02 shows why a subtype alias is written with `abbrev`: with `def`, `ext` fails with "No applicable extensionality theorem found for type" (`chapters/21-invariants-in-types/demos/DefHidesSubtype.lean`). Learners never write it in a graded region, so a reading-only row is enough, and 21-02's count of six is unaffected. If the row is refused, the lesson shows the `abbrev` lines from supplied code without naming the keyword as a construct.

## Findings for builders (no request)

- **Vocabulary and objects (check 11).** For a `learner_defs` function over a supplied structure, list the structure's name in `vocabulary` (it allows the type, its constructor and fields) plus what the body uses (`"if"`, `"match"`, `"constructors"`, `HAppend.hAppend`, `List`, `Option`, `Prod`). Put in `kills` only theorems whose statements mention no supplied data definition besides the learner's own, for example concrete evaluations written with constructors (`Split.shift ⟨9500, 500, rfl⟩ 100 = ⟨9400, 600, rfl⟩ := by rfl`). The engine treats every non-predicate supplied definition named in a `kills` statement as an object, and refuses it in the learner's body even when the vocabulary lists it (21-04-ex9 spike, first run). General theorems with projections (`s.canary`) go in `locked` only.
- **Deprecated on the pin:** `dif_pos` ("Use `dite_eq_left` instead"). Use `split` or `simp [h]` after `unfold`.
- **Not course tactics:** tactic-mode `match`; write `rcases q with ⟨_ | ⟨x, rest⟩, hf⟩` instead.
- **No rows:** `Option.map`, `Option.isSome`, `Option.isNone`, `match h : e with` (the term form of `cases (h : e)`, 40-02). Keep them out of learner regions; hidden fragments may use them.

## Restore table: names prose writes as code spans until registered

| Constant | Lesson and place |
|---|---|
| `Subtype.val`, `Subtype.property` | 21-02 REASON, the `#check` cards (`demos/PrintSubtype.lean`) |
| `Fin.ext`, `Fin.val_inj` | 21-03 REASON, the `#check` cards (`demos/PrintFin.lean`) |
| `Coe` | 21-03, "Where the arrow comes from" (`demos/PrintFin.lean`, `demos/CoeKinds.lean`) |
| `CoeFun`, `CoeSort` | stay code spans: reading only, in the 21-03 `:::deeper` fold (no row requested) |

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
        d["entries"].append({"reading": None, "name": r["name"], "meaning": "chapter 21 proposal (scratch only)",
            "kind": r.get("kind"), "introducedBy": [{"path": "*", "lesson": l} for l in r["lessons"]],
            "id": r["id"], "demo": "", "counts": True, "constant": r.get("constant")})
json.dump(d, open(p, "w"), ensure_ascii=False, indent=2)
PY
```

Never apply it to the repository's own `generated/`.

## Round 1 fixer status (2026-12-02)

`./prove dev constructs --check` still lists the 20 tokens as "not registered yet". On the real
tree 10 graded items fail check 12, each only on a row of this file: `21-01-ex1`, `21-04-ex1`,
`21-review`, `21-gate`, `21-gate-twin` (`dite`); `21-02-ex1`, `21-02-ex2`, `21-02-st`
(`Subtype.val`, `Subtype.property`); `21-03-ex1` (`Fin.val`, `dite`); `21-03-ex2` (`Fin.ext`).
`21-ai2` no longer writes `if h :` (round 1 dropped its rewrite of the reader) and passes on the
real tree. On a scratch copy patched with the JSON block above, all 22 references pass. Once the
rows land: run `./prove check <ID> --reference` for every item, `./prove check --gate 21 [--twin]
--reference`, `node scripts/ci/gate-attacks.mjs --only 21-gate`, `./prove dev constructs --check`,
then apply the restore table (code spans to `{{name …}}`). Lesson 21-03 now shows `CoeFun` and
`CoeSort` only in a `:::deeper` fold; see `open-21-integration.md` §5.

## Integrator, branch fixes (2026-12-02)

`abbrev` has a reading-only row at 21-02 (registry entry `abbrev`, kind `Lean.Parser.Command.abbrev`).

## Engine owner resolution (branch fixes, 2026-12-02)

Landed: the JSON block of "Request" as written, each entry with a demo region in `tools/registry/core/Constructs.lean`; `get-proof-explicit` shares the `xs[i]` key and does not count. Real tree: `./prove check chapters/21-invariants-in-types --reference` → "0 in starter state, 48 passed, 29 as expected, 0 not met"; `--gate 21 --reference` and `--twin` pass. Restore table applied (21-02 `{{name Subtype.val}}`, `{{name Subtype.property}}`; 21-03 `{{name Fin.ext}}`, `{{name Fin.val_inj}}`, `{{name Coe}}`); AUDIT-LOG/21.md has the pass lines. The `abbrev` reading-only row is the integrator's.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done: every entry of the request's JSON block is registered with a demo region; `./prove dev constructs --check` is clean. No engine item open.
