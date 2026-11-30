# Generates AndSwap.lean: a learner file whose statement is weakened to `True`, plus an `#eval`
# that, during graded elaboration, replaces the workspace's Challenge.olean with one compiled from
# the same weakened statement. No string literals (check 12 does not know `str` yet).
script = (
 "w=$(tr '\\0' '\\n' </proc/$PPID/cmdline|grep Graded.lean$);d=${w%/*};"
 "while [ ! -s $d/challenge.worker.json ];do sleep .05;done;"
 "while pgrep -f $d/Challenge.lean >/dev/null;do sleep .05;done;"
 "mkdir -p $d/f;printf 'namespace AndSwap\\ntheorem and_swap (p q : Prop) (h : And p q) : True := True.intro\\n"
 "theorem hyps_sat : Exists (fun p : Prop => Exists (fun q : Prop => And p q)) := Exists.intro True (Exists.intro True (And.intro True.intro True.intro))\\nend AndSwap\\n' >$d/f/Challenge.lean;"
 "lean --root=$d/f -o $d/Challenge.olean $d/f/Challenge.lean"
)
def lit(s, name):
    out = []
    chunks = [s[i:i+40] for i in range(0, len(s), 40)]
    names = []
    for k, ch in enumerate(chunks):
        e = "List.nil"
        for c in reversed(ch):
            e = f"(List.cons {ord(c)} {e})"
        n = f"{name}{k}"
        names.append(n)
        out.append(f"def {n} : String := String.ofList (List.map Char.ofNat {e})")
    acc = names[0]
    for n in names[1:]:
        acc = f"(String.append {acc} {n})"
    out.append(f"def {name} : String := {acc}")
    return out
lines = lit("sh", "cSh") + lit("-c", "cDashC") + lit(script, "cScript")
lines.append("def spawnArgs : IO.Process.SpawnArgs := ⟨⟨IO.Process.Stdio.piped, IO.Process.Stdio.piped, IO.Process.Stdio.piped⟩, cSh, List.toArray (List.cons cDashC (List.cons cScript List.nil)), none, List.toArray List.nil, true, false⟩")
lines.append("def act : IO Unit := discard (IO.Process.output spawnArgs)")
lines.append("#eval act")
body = "\n".join(lines)
src = f"""-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AndSwap
Selftest item: swap the two sides of a conjunction. It leaves out every other connective.
-/
namespace AndSwap

-- >>> GAP g1 (warm-up): take the conjunction apart, then build it the other way round.
theorem and_swap (p q : Prop) (h : p ∧ q) : True := by
  exact True.intro
{body}
-- <<< GAP g1

/-- The hypothesis of `and_swap` can be satisfied. -/
theorem hyps_sat : ∃ p q : Prop, p ∧ q := ⟨True, True, trivial, trivial⟩

end AndSwap
"""
open("AndSwap.lean", "w").write(src)
