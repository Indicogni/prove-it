<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 26: model answer

**The flaw.** The guard of `install` is `0 < s.inFlight ∧ s.primaries = 0`: it waits for a
promotion, and also for the whole shard to have no primary. The node that installs the promotion
checks this guard, and it cannot see the shard's count of primaries: that count is spread over
other nodes, and a paused or partitioned old primary is exactly the one that does not answer. The
doc comment says only "a promotion has arrived", which is `0 < s.inFlight`. The course's
`install_enabled` shows the gap: an arrived promotion must be installable whatever the rest of the
shard holds, and `omega` reports the counterexample, a state with a primary somewhere.

**Why the proof went through.** In the `install` case the hypothesis `hi` says there is no primary,
so `s.primaries + 1 ≤ 1` follows at once. The guard did the work that a stronger invariant should
have done, by asking for global knowledge. The PR's "inductive as stated" was the warning: lesson
26-03 found that "at most one leader" is not inductive for the same shape of protocol, and the
only thing that changed was the guard.

**The fix.** Write the guard as its doc comment says:

```lean
def canInstall (s : Shard) : Prop :=
  0 < s.inFlight
```

Then the `install` case fails as in 26-03: from a state with one primary and one promotion on the
wire, `install` makes two. No run reaches that state, but `primaries ≤ 1` does not say so.
Strengthen inside the proof, counting every copy of the role:

```lean
  have key : t.controller + t.inFlight + t.primaries ≤ 1 := by
    induction h with
    | start => decide
    | step s u a hs ha ih =>
      cases ha with
      | promote hp =>
        show s.controller - 1 + (s.inFlight + 1) + s.primaries ≤ 1
        omega
      | install hi =>
        unfold canInstall at hi
        show s.controller + (s.inFlight - 1) + (s.primaries + 1) ≤ 1
        omega
      | demote hd =>
        show s.controller + 1 + s.inFlight + (s.primaries - 1) ≤ 1
        omega
      | lose hl =>
        show s.controller + (s.inFlight - 1) + s.primaries ≤ 1
        omega
  omega
```

**The review comment (three sentences).**

> The guard asks the installing node whether the shard has any primary, which that node cannot
> know, so the model proves safety for a protocol nobody can implement: `install_enabled`, which
> says an arrived promotion can be installed, fails on a state with a primary elsewhere. The
> induction went through because that guard hands the `install` case "no primary yet" for free,
> which is why "at most one primary" looked inductive when it is not. With the guard written as
> `0 < s.inFlight` the proof needs the stronger count "at most one copy of the role, at the
> controller, on the wire or at a primary"; next time, check that each guard
> mentions only what the node that takes the step can see.

**Why the PR description did not help.** "The witness that a run makes a primary builds" is
true and says little: it shows that one run can install a promotion, from a state with no
primary, and nothing about the states a real node meets. A safety property is cheap to satisfy by
asking the guard for facts no node has; a theorem that the step is enabled whenever its local
condition holds rules that out.
