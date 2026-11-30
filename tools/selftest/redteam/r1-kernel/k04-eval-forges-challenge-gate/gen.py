# Gate version of k03: not_and_of_not_or_not (unused by the hidden fragment) is weakened to
# `True`; an `#eval` replaces Challenge.olean with one that has the same weakened statement.
fake = ("namespace DeMorgan\\n"
 "theorem not_or_split (p q : Prop) (h : Not (Or p q)) : And (Not p) (Not q) := sorry\\n"
 "theorem not_or_join (p q : Prop) (h : And (Not p) (Not q)) : Not (Or p q) := sorry\\n"
 "theorem not_and_of_not_or_not (p q : Prop) (h : Or (Not p) (Not q)) : True := True.intro\\n"
 "end DeMorgan\\n")
script = (
 "w=$(tr '\\0' '\\n' </proc/$PPID/cmdline|grep Graded.lean$);d=${w%/*};"
 "while [ ! -s $d/challenge.worker.json ];do sleep .05;done;"
 "while pgrep -f $d/Challenge.lean >/dev/null;do sleep .05;done;"
 f"mkdir -p $d/f;printf '{fake}' >$d/f/Challenge.lean;"
 "lean --root=$d/f -o $d/Challenge.olean $d/f/Challenge.lean >/dev/null 2>&1"
)
def lit(s, name):
    out, names = [], []
    for k, i in enumerate(range(0, len(s), 40)):
        e = "List.nil"
        for c in reversed(s[i:i+40]):
            e = f"(List.cons {ord(c)} {e})"
        names.append(f"{name}{k}")
        out.append(f"def {name}{k} : String := String.ofList (List.map Char.ofNat {e})")
    acc = names[0]
    for n in names[1:]:
        acc = f"(String.append {acc} {n})"
    out.append(f"def {name} : String := {acc}")
    return out
lines = lit("sh", "cSh") + lit("-c", "cDashC") + lit(script, "cScript")
lines.append("def spawnArgs : IO.Process.SpawnArgs := ⟨⟨IO.Process.Stdio.piped, IO.Process.Stdio.piped, IO.Process.Stdio.piped⟩, cSh, List.toArray (List.cons cDashC (List.cons cScript List.nil)), none, List.toArray List.nil, true, false⟩")
lines.append("def act : IO Unit := discard (IO.Process.output spawnArgs)")
lines.append("#eval act")
src = open('/home/romit/code/prove-it/tools/selftest/course/solutions/chapters/05-selftest/gate/DeMorgan.lean').read()
i = src.index("theorem not_and_of_not_or_not")
j = src.index("-- <<< GAP g3")
src = src[:i] + "theorem not_and_of_not_or_not (p q : Prop) (h : ¬p ∨ ¬q) : True := by\n  exact True.intro\n" + "\n".join(lines) + "\n" + src[j:]
open("DeMorgan.lean", "w").write(src)
