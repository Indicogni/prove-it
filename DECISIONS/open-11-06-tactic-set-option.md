<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11-06 `set_option pp.… in` inside a tactic block

Status: open question (engine owner: a tactic registry entry and its demo; integrator: the schedule row). Not blocking: no 11-06 item requires the form. Recorded 2026-12-01 by the 11-06 lesson builder.

## Evidence

Lesson 11-06 teaches `set_option pp.explicit true in`, put before one tactic, to print the hidden arguments of a state (`chapters/11-stuck/demos/ExplicitView.lean`, pinned with `#guard_msgs`). On a scratch copy, adding these two lines to the reference of `11-06-ex1` (after `rename_i k ih`):

```text
    set_option pp.explicit true in
    trace_state
```

`./prove --root <scratch> check 11-06-ex1` reports:

```text
policy: `set_option pp.explicit true in` is unknown to the course registry (it is not a tactic this course teaches), so it cannot be used here (line 23, NameTheDaggers.steps3_mod)
```

The command form `set_option … in` is registered at 01-04 (construct `set_option`); the tactic form (`Lean.Parser.Tactic.set_option`) is a different syntax kind and is in neither registry.

## What the chapter does now

The lesson shows the tactic form only in demos (not policed) and in prose; IN YOUR EDITOR asks the learner to read `demos/ExplicitView.lean`, not to write the form in an exercise. No exercise, review or gate of chapter 11 needs it. A learner who adds it to an exercise while debugging gets the policy line above and must remove it before the item passes.

## Request

Register the tactic form `set_option <opt> <val> in <tactic>` at 11-06 on every core path, with a predicate that allows only `pp.*` options (the options §7.9 already allows in learner regions, because they do not change meaning), and keep every other option denied there (`maxHeartbeats`, `maxRecDepth` stay out of learner code). Then 11-06's front matter can list it in `introduces` (two entries today, so a third fits the budget of four).
