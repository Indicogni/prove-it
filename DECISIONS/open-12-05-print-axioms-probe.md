<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-12-05 Two engine observations from building lesson 12-05

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine owner). Not blocking: the lesson ships with the workarounds below. Recorded 2026-12-01 by the 12-05 lesson builder.

## 1. A Spot the Plausible Proof probe cannot be `#print axioms`

**Evidence.** `labs/models/plausible-proof/12-honest-statements/LadderClaim.json` with the probe `{ "tool": "Lean (#print axioms of the main theorem)", "code": "#print axioms insertionSort_length" }`; `./prove dev labs 12-honest-statements/LadderClaim`:

```text
problem: labs/models/plausible-proof/12-honest-statements/LadderClaim.json: probe `#print axioms insertionSort_length` printed nothing
```

`plausibleData` (`tools/Prove/Dev/Labs.lean`) keeps a probe's non-information messages and its `#eval` outputs; `#print axioms` replies with an information message that is not an `#eval`, so it is dropped.

**What the chapter does now.** The model's probe is `#eval (insertionSort [3, 1, 2, 1]).length == [3, 1, 2, 1].length` (the claim on one input, which prints `true`: a test that passes beside a proof that rests on `sorryAx` and a declared axiom). The axiom lists reach the learner through the lab's own `./prove axioms` verdict, which is generated.

**Request.** Keep the information messages of `#print axioms`, `#check` and `#print` probes as the probe's output (flag when the axiom list holds a name outside the standard three). The 12-05 brief asked for a `#print axioms` probe; the lesson would switch back when it lands.

## 2. A demo's file-level `axioms` fact leaves out `sorryAx`

**Evidence.** `generated/facts/12.json`, key `12-honest-statements/demos/SorryInHelper`: `"axioms": ["propext"]`, while the demo pins `'SorryInHelper.insertionSort_length' depends on axioms: [propext, sorryAx]` under `#guard_msgs`. Same for `examples/LadderSteps` (`["propext"]`).

**What the chapter does now.** 12-05 does not quote `{{fact 12-honest-statements/demos/SorryInHelper axioms}}` (it would read as "only propext"). Reveal a quotes the pinned `#print axioms` lines of the demo as a verbatim fence instead.

**Request.** Either include `sorryAx` in the file-level `axioms` field when a declaration uses `sorry`, or document in `tools/ARCHITECTURE.md` that the field excludes it, so that builders do not quote it as a theorem's full axiom list.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1:** **Resolved.** A Spot the Plausible Proof probe keeps the information replies of `#print axioms`, `#check` and `#print` as its output, and flags an axiom list with a name outside the standard three (`Prove.Dev.Labs`).
- **§2:** **Resolved by documentation.** The file-level `axioms` fact is the union of the axioms other than `sorryAx`; a `sorry` shows in the fact's verdict (`sorry`) and `sorry` names. `tools/ARCHITECTURE.md` §5 says so.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
