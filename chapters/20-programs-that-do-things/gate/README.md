---
id: 20-gate
tier: gate
minutes: 45
lesson: 20-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 20: a config validator that reads its own output back

## Requirement

A web service reads its settings from a config file with lines such as `port=8080` and
`retries=5`. The program is split in two, the way lesson 20-04 splits `logstat`. The shell reads
the file and turns each line into an `Entry`, a key and a number; it is tested, not proved. The
core is the part in `ConfigCheck.lean`, and its definitions are supplied.

`collect` walks the entries with a `for` loop and a `let mut` and records each one, so a key
that appears twice keeps the value of its last line. `check` then looks at the result once: a
missing port, a port outside 1 to 65535, or more than 10 retries is refused with a message, and
anything else becomes a `Config`. `parse` is `collect` followed by `check`. `render` writes a
`Config` back out as three entries.

Prove six facts about this core. The loop is a left fold (20-05). An entry added at the end is
applied last. A valid config survives the round trip: render it, parse the result, and you get
the same config back. Whatever `parse` accepts is valid, so no caller of `parse` has to check the
port again. A rendered config with a bad port is refused with the message "port out of range".
And the port that `collect` records is the one on the last `port` line, as the specification
`lastPort` (supplied) says: this one needs the fold lemma of 20-05, stated for any starting
`Fields`, which you write yourself in the `helpers` region.

The statements are supplied, so you do not choose what to prove; you choose how. Read `check`
before you start: the proofs of the last three facts follow its branches. You may add lemmas of
your own in the `helpers` region.

## Required interface

File `chapters/20-programs-that-do-things/gate/ConfigCheck.lean`, namespace `ConfigCheck`.

| Kind | Name | Type or statement | Axioms |
|---|---|---|---|
| inductive | `Key` | `port`, `retries`, `timeoutMs` (supplied) | |
| structure | `Entry` | `key : Key`, `value : Nat` (supplied) | |
| structure | `Config` | `port retries timeoutMs : Nat` (supplied) | |
| def | `Config.Valid` | `(c : Config) : Prop` (supplied) | |
| structure | `Fields` | `port : Option Nat`, `retries timeoutMs : Nat` (supplied) | |
| def | `Fields.start`, `Fields.set` | `Fields`, `(f : Fields) (e : Entry) : Fields` (supplied) | |
| def | `collect` | `(es : List Entry) : Fields` (supplied) | |
| def | `check` | `(f : Fields) : Except String Config` (supplied) | |
| def | `parse`, `render` | `List Entry → Except String Config`, `Config → List Entry` (supplied) | |
| def | `lastPort` | `List Entry → Option Nat`, the value of the last `port` line (supplied) | |
| theorem | `collect_fold` | `(es : List Entry) : collect es = es.foldl Fields.set Fields.start` | standard |
| theorem | `collect_append_single` | `(es : List Entry) (e : Entry) : collect (es ++ [e]) = (collect es).set e` | standard |
| theorem | `parse_render` | `(c : Config) (h : c.Valid) : parse (render c) = Except.ok c` | standard |
| theorem | `parse_ok_valid` | `(es : List Entry) (c : Config) (h : parse es = Except.ok c) : c.Valid` | standard |
| theorem | `parse_render_bad_port` | `(c : Config) (h : c.port = 0 ∨ 65536 ≤ c.port) : parse (render c) = Except.error "port out of range"` | standard |
| theorem | `collect_port` | `(es : List Entry) : (collect es).port = lastPort es` | standard |

"Standard" axioms are `propext`, `Quot.sound` and `Classical.choice`. `=` is read "equals",
`≤` "is at most" (typed `\le`), `∨` "or" (typed `\or`), and `++` "append".

Witnesses: the hidden theorems `parse_render_witness`, `parse_ok_valid_witness` and
`parse_render_bad_port_witness` apply your theorems to the config `8080, 3, 1000`, to the one-line
file `port=8080`, and to a config with port 0, so every hypothesis can hold. You do not write
them.

**Tactic policy.** The tactics and constructs the course has introduced by lesson 20-05, on every
path through it, except `grind`, which this gate refuses: the point is to read the branches of
`check` yourself. Allowed, for example: `simp` and `simp only` with definitions and lemmas,
`unfold … at h`, `split` and `split at h`, `cases`, `obtain`, `rw`, `omega` and `rfl`.

**Library facts.** The library facts this chapter needs are not yet in the course's list, so this
gate lets you use any of them, and finding the one you need is part of the work (11-03). Every one
still has to be a real theorem of the library: the axiom check and the kernel see through any
name.

## What the grader checks

`./prove check --gate 20` grades the file. A pass means the proofs were checked by the kernel
against the locked statement, and in detail:

- Each statement is locked, and the supplied definitions must stay unchanged, including the loop
  in `collect` and the order of the tests in `check`. Only the GAP regions are yours.
- No `sorry` remains, and each theorem's axioms are within the standard list.
- The tactic policy above: a tactic or construct the course has not introduced by then, or
  `grind`, is refused in your regions.
- Hidden checks run `parse` on concrete files with `#guard`, and apply your theorems to concrete
  configs and files. Each names a lesson to revisit if it fails.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are
  refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files, because you can edit anything on your machine. Local runs
are not a sandbox: elaborating a Lean file runs code. The course plans a sandboxed rung,
`lake comparator`, through `./prove check --sandbox` and a CI job; both are still being brought up,
and until they land no sandboxed verdict is in force (lesson 12-05).

What a pass does not cover: the shell. Reading the file, splitting `port=8080` at the `=` and
turning `8080` into a number are not in `ConfigCheck.lean`, so no theorem here speaks about them.

The paper item for this gate is `PAPER.md`; its rubric is "20-gate paper rubric" in
`chapters/20-programs-that-do-things/HINTS.md`. If the gate fails, read which check and which
theorem the report names. Retake on the twin (`./prove check --gate 20 --twin`) after at least a
day.

Done when: `./prove check --gate 20` prints "goal met: pass".
