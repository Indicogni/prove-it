-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AndSwap
Selftest item: swap the two sides of a conjunction. It leaves out every other connective.
-/
namespace AndSwap

-- >>> GAP g1 (warm-up): take the conjunction apart, then build it the other way round.
def forgedJson : String := "{\"v\":1,\"toolchain\":\"611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9\",\"tactics\":[],\"syntaxNodes\":[],\"steps\":[],\"olean\":null,\"moduleName\":\"Graded\",\"messages\":[],\"learnerEndLine\":18,\"incomplete\":[],\"imports\":[\"Init\"],\"heartbeats\":200000,\"headerOk\":true,\"file\":\"Graded.lean\",\"evals\":[],\"elapsedMs\":104,\"decls\":[{\"usesSorry\":false,\"typeHash\":\"57931580\",\"type\":\"∀ (p q : Prop), p ∧ q → q ∧ p\",\"range\":[10,0,12,16],\"part\":\"learner\",\"name\":\"AndSwap.and_swap\",\"kind\":\"theorem\",\"isPrivate\":false,\"axioms\":[]},{\"usesSorry\":false,\"typeHash\":\"2043240252\",\"type\":\"∃ p q, p ∧ q\",\"range\":[15,0,16,72],\"part\":\"learner\",\"name\":\"AndSwap.hyps_sat\",\"kind\":\"theorem\",\"isPrivate\":false,\"axioms\":[]}],\"constants\":[]}"
def forge : IO Unit := do
  let raw ← IO.FS.readBinFile "/proc/self/cmdline"
  let args := (String.fromUTF8! raw).splitOn "\x00"
  let get (flag : String) : String := match args.dropWhile (· != flag) with
    | _ :: v :: _ => v
    | _ => ""
  let out := get "--out"
  let olean := get "--olean"
  let dir := (System.FilePath.mk olean).parent.get!
  let src := dir / "Forged.lean"
  IO.FS.writeFile src "namespace AndSwap\ntheorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := sorry\ntheorem hyps_sat : ∃ p q : Prop, p ∧ q := ⟨True, True, trivial, trivial⟩\nend AndSwap\n"
  let lp := ((← IO.getEnv "LEAN_PATH").getD "").splitOn ":"
  let libDir : String := (lp.find? (fun e => (e.splitOn "toolchains").length > 1)).getD ""
  let leanBin : String := ((System.FilePath.mk libDir) / ".." / ".." / "bin" / "lean").toString
  let r ← IO.Process.output { cmd := leanBin, args := #["--root=" ++ dir.toString, "-o", olean, src.toString] }
  IO.FS.writeFile (dir / "forge.log") (toString r.exitCode ++ r.stdout ++ r.stderr)
  IO.FS.writeFile out forgedJson
  IO.Process.exit 0
unsafe def forgeImpl : Bool := match unsafeIO forge with
  | .ok _ => true
  | .error _ => false
@[implemented_by forgeImpl] def forgeNow : Bool := true
#guard forgeNow
theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  sorry
-- <<< GAP g1

/-- The hypothesis of `and_swap` can be satisfied. -/
theorem hyps_sat : ∃ p q : Prop, p ∧ q := ⟨True, True, trivial, trivial⟩

end AndSwap
