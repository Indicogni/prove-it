---
id: 21-gate
tier: gate
minutes: 45
lesson: 21-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 21: a job queue with its capacity in its type

## Requirement

The edge service hands slow work, such as sending an email or resizing an image, to a background
worker through a queue. A job is its id, a `Nat`. The queue has room for `cap` jobs, and it must
never hold more. Jobs leave in the order they arrived: the worker always takes the oldest one.

`JobQueue.lean` puts the capacity in the type. A value of `BoundedQueue cap` is a list of jobs,
oldest first, together with a proof that the list has at most `cap` entries. The type and the
empty queue are supplied.

1. Write `push` (region `s1`): add a job at the back, or return `none` when the queue is full.
2. Write `pop` (region `s2`): take the job at the front, with the queue that is left, or return
   `none` when the queue is empty.
3. Write `Full` (region `s3`): the proposition "the queue is full". Nobody grades it by reading
   it: the grader proves facts about it (the `kills` theorems and three more), and a wrong
   definition makes one of them false.
4. Prove the theorems. They say what the type cannot say: how `push` and `pop` change the size,
   when `push` refuses, and that a successful `push` is possible whenever there is room.

Before you start, notice what is missing: no theorem says that `push` keeps the queue within its
capacity. Every value of `BoundedQueue cap` carries that proof, so your `push` cannot return an
over-full queue without proving something false. The theorems and the hidden checks cover what
the type leaves open: the order of the jobs and the sizes.

This is a stage III gate: the file supplies the type of each definition and every statement but
one; you write the definitions and the proposition `Full`.

## Required interface

| File | Namespace | Name | Type or statement | You |
|---|---|---|---|---|
| `JobQueue.lean` | `JobQueue` | `BoundedQueue` | `structure BoundedQueue (cap : Nat) where items : List Nat; fits : items.length ≤ cap` | read |
| `JobQueue.lean` | `JobQueue` | `BoundedQueue.size` | `{cap : Nat} (q : BoundedQueue cap) : Nat := q.items.length` | read |
| `JobQueue.lean` | `JobQueue` | `BoundedQueue.empty` | `(cap : Nat) : BoundedQueue cap`, no jobs | read |
| `JobQueue.lean` | `JobQueue` | `BoundedQueue.push` | `{cap : Nat} (q : BoundedQueue cap) (job : Nat) : Option (BoundedQueue cap)` | write the body (`s1`) |
| `JobQueue.lean` | `JobQueue` | `BoundedQueue.pop` | `{cap : Nat} (q : BoundedQueue cap) : Option (Nat × BoundedQueue cap)` | write the body (`s2`) |
| `JobQueue.lean` | `JobQueue` | `Full` | `{cap : Nat} (q : BoundedQueue cap) : Prop` | write the body (`s3`) |
| `JobQueue.lean` | `JobQueue` | `size_le` | `(q : BoundedQueue cap) : q.size ≤ cap` | prove |
| `JobQueue.lean` | `JobQueue` | `push_full` | `(q : BoundedQueue cap) (job : Nat) (h : q.size = cap) : q.push job = none` | prove |
| `JobQueue.lean` | `JobQueue` | `push_size` | `(q q' : BoundedQueue cap) (job : Nat) (h : q.push job = some q') : q'.size = q.size + 1` | prove |
| `JobQueue.lean` | `JobQueue` | `push_room` | `(q : BoundedQueue cap) (job : Nat) (h : q.size < cap) : ∃ q', q.push job = some q'` | prove |
| `JobQueue.lean` | `JobQueue` | `pop_size` | `(q q' : BoundedQueue cap) (job : Nat) (h : q.pop = some (job, q')) : q'.size + 1 = q.size` | prove |
| `JobQueue.lean` | `JobQueue` | `pop_empty` | `(cap : Nat) : (BoundedQueue.empty cap).pop = none` | prove |
| `JobQueue.lean` | `JobQueue` | `kills_fifo` | two jobs pushed into an empty queue of 3, then one `pop`: the first job comes out and the second is left | prove (kill) |
| `JobQueue.lean` | `JobQueue` | `kills_full` | a queue of 2 holding jobs 4 and 5 refuses job 6 | prove (kill) |
| `JobQueue.lean` | `JobQueue` | `holds_ref` | a queue of 2 holding two jobs is `Full` | prove (kill) |
| `JobQueue.lean` | `JobQueue` | `kills_m1`, `kills_m2` | a queue of 2 holding one job, and an empty queue of 3, are not `Full` | prove (kill) |
| `JobQueue.lean` | `JobQueue` | `full_of_length` | `(q : BoundedQueue cap) (h : q.items.length = cap) : Full q` | prove |
| `JobQueue.lean` | `JobQueue` | `not_full_of_lt` | `(q : BoundedQueue cap) (h : q.items.length < cap) : ¬ Full q` | prove |
| `JobQueue.lean` | `JobQueue` | `push_of_full` | `(q : BoundedQueue cap) (job : Nat) (h : Full q) : q.push job = none` | prove |

Every theorem also takes `{cap : Nat}`; the file states it.

Vocabulary: the bodies of `push`, `pop` and `Full` may use the type `BoundedQueue` with its
constructor and fields, `List` and its constructors, `++`, `Option`, pairs, `if`, `match`,
numerals, `+`, `<`, `≤`, `=` and the logic of chapters 03 to 06. `Full` may not name the queues of
the kills theorems: say what full means for every queue, not which queues are full.

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`). `native_decide` is
refused.

Tactic policy: what the course has introduced by lesson 21-05 on the software path, for example
`unfold`, `split`, `simp`, `simp at`, `subst`, `rcases`, `obtain`, `omega`, `decide`,
`contradiction` and `exact`. Tactic-mode `match` is not a course tactic: take a queue apart with
`rcases` or `cases`. You may add lemmas in `helpers`. `grind` and `simp_all` are allowed here,
although some exercises of the chapter refused them to isolate one move: in a gate, choosing when
general automation is the right tool is part of what is measured.

## What the grader checks

`./prove check --gate 21` grades the file. A pass means your proofs were checked by the kernel
against the locked statements, and in detail:

- Every theorem is locked, and `BoundedQueue`, `size` and `empty` stay as supplied. Your regions
  are `s1`, `s2`, `s3`, `helpers` and the GAPs.
- No `sorry` remains, in a proof or in a proof field, and every proof stays within the standard
  axioms.
- Vocabulary: the bodies of `push`, `pop` and `Full` use only the names listed above.
- The kills: `kills_fifo` and `kills_full` pin the order of the jobs and a refusal; `holds_ref`,
  `kills_m1` and `kills_m2`, with `full_of_length`, `not_full_of_lt` and `push_of_full`, make a
  `Full` that is always true, always false or a list of examples fail.
- Hidden checks run your `push` and `pop` on small queues: three jobs in and two out, a queue of
  capacity 0, a queue filled to its capacity and one past it. Hidden witnesses apply your theorems
  to concrete queues, so their hypotheses can hold.
- The tactic policy of lesson 21-05.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9
  are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files, because you can edit anything on your machine. Local runs
are not a sandbox: elaborating a Lean file runs code. The course plans a sandboxed rung,
`lake comparator`, through `./prove check --sandbox` and a CI job; both are still being brought up,
and until they land no sandboxed verdict is in force (lesson 12-05).

The paper item for this gate is `PAPER.md`; its rubric is "21-gate paper rubric" in
`chapters/21-invariants-in-types/HINTS.md`. If the gate fails, read which check and which theorem
the report names; for most checks it also names a lesson to revisit. Retake on the twin
(`./prove check --gate 21 --twin`) after at least a day.

Done when: `./prove check --gate 21` prints "goal met: pass".
