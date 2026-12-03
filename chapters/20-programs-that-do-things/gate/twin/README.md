---
id: 20-gate-twin
tier: twin
minutes: 45
lesson: 20-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 20 twin: a log-line validator that reads its own output back

## Requirement

A web service writes one line per request to its access log, such as
`status=200 bytes=512 latency_ms=38`: the HTTP status code (2xx success, 4xx client error, 5xx
server error), the size of the response in bytes, and how long the server took to answer. A
reporting tool reads those lines back. The shell splits each line into tokens and turns each
token into a `Token`, a field and a number; it is tested, not proved. The core is the part in
`LogLineCheck.lean`, and its definitions are supplied.

`collect` walks the tokens with a `for` loop and a `let mut` and records each one, so a field
that appears twice keeps the value of its last token. One kind of token is skipped: the proxy
writes `latency_ms=0` for a request it did not time, so the loop's body is an `if` that records a
token only when it is not a `latency_ms=0` token, and an earlier timing on the same line stands.
`Draft.record` is that body as a function. `check` then looks at the result once: a
missing status, a status outside 100 to 599, or a latency above 60000 milliseconds is refused
with a message, and anything else becomes a `LogLine`. `parse` is `collect` followed by `check`.
`render` writes a `LogLine` back out as three tokens.

Prove six facts about this core. The loop is a left fold of `Draft.record` (20-05). A token added at the end is
applied last. A valid log line survives the round trip: render it, parse the result, and you get
the same line back. Whatever `parse` accepts is valid. A rendered line with a bad status is
refused with the message "status out of range". And the status that `collect` records is the one
on the last `status` token, as the specification `lastStatus` (supplied) says: this one needs the
fold lemma of 20-05, stated for any starting `Draft`, which you write yourself in the `helpers`
region.

The statements are supplied, so you do not choose what to prove; you choose how. Read `check`
before you start. You may add lemmas of your own in the `helpers` region.

## Required interface

File `chapters/20-programs-that-do-things/gate/twin/LogLineCheck.lean`, namespace `LogLineCheck`.

| Kind | Name | Type or statement | Axioms |
|---|---|---|---|
| inductive | `Field` | `status`, `bytes`, `latencyMs` (supplied) | |
| structure | `Token` | `field : Field`, `value : Nat` (supplied) | |
| structure | `LogLine` | `status bytes latencyMs : Nat` (supplied) | |
| def | `LogLine.Valid` | `(l : LogLine) : Prop` (supplied) | |
| structure | `Draft` | `status : Option Nat`, `bytes latencyMs : Nat` (supplied) | |
| def | `Draft.start`, `Draft.set`, `Draft.record` | `Draft`, `(d : Draft) (t : Token) : Draft` (supplied) | |
| def | `collect` | `(ts : List Token) : Draft` (supplied) | |
| def | `check` | `(d : Draft) : Except String LogLine` (supplied) | |
| def | `parse`, `render` | `List Token → Except String LogLine`, `LogLine → List Token` (supplied) | |
| def | `lastStatus` | `List Token → Option Nat`, the value of the last `status` token (supplied) | |
| theorem | `collect_fold` | `(ts : List Token) : collect ts = ts.foldl Draft.record Draft.start` | standard |
| theorem | `collect_append_single` | `(ts : List Token) (t : Token) : collect (ts ++ [t]) = (collect ts).record t` | standard |
| theorem | `parse_render` | `(l : LogLine) (h : l.Valid) : parse (render l) = Except.ok l` | standard |
| theorem | `parse_ok_valid` | `(ts : List Token) (l : LogLine) (h : parse ts = Except.ok l) : l.Valid` | standard |
| theorem | `parse_render_bad_status` | `(l : LogLine) (h : l.status < 100 ∨ 600 ≤ l.status) : parse (render l) = Except.error "status out of range"` | standard |
| theorem | `collect_status` | `(ts : List Token) : (collect ts).status = lastStatus ts` | standard |

"Standard" axioms are `propext`, `Quot.sound` and `Classical.choice`. `=` is read "equals",
`≤` "is at most" (typed `\le`), `≠` "is not equal to" (typed `\ne`), `∨` "or" (typed `\or`),
and `++` "append".

Witnesses: the hidden theorems `parse_render_witness`, `parse_ok_valid_witness` and
`parse_render_bad_status_witness` apply your theorems to the line `200, 512, 38`, to the one-token
line `status=404`, and to a line with status 99, so every hypothesis can hold. You do not write
them.

**Tactic policy.** The same as the primary gate: the tactics and constructs the course has
introduced by lesson 20-05, on every path through it, except `grind`, which this gate refuses.
The `forIn` equations of the 20-05 fold "a route that needs no shape" are for reading only and
refused here. Library facts: as in the primary gate, those the course has introduced by 20-05.

## What the grader checks

`./prove check --gate 20 --twin` grades the file. A pass means the proofs were checked by the
kernel against the locked statement, and in detail:

- Each statement is locked, and the supplied definitions must stay unchanged. Only the GAP
  regions are yours.
- No `sorry` remains, and each theorem's axioms are within the standard list.
- The tactic policy above.
- Hidden checks run `parse` on concrete lines with `#guard`, and apply your theorems to concrete
  log lines.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are
  refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files. Local runs are not a sandbox: elaborating a Lean file runs
code. The course plans a sandboxed rung, `lake comparator`, through `./prove check --sandbox` and a
CI job; both are still being brought up, and until they land no sandboxed verdict is in force
(lesson 12-05).

What a pass does not cover: the shell, which reads the log, splits each line into tokens and
turns text into numbers.

The paper item is `PAPER.md` in this folder; its rubric is "20-gate-twin paper rubric" in
`chapters/20-programs-that-do-things/HINTS.md`.

Done when: `./prove check --gate 20 --twin` prints "goal met: pass".
