<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
An `elab` that declares a second `#guard_msgs` command which does nothing, beside a tool that prints nothing: when the fixtures were elaborated with their pins, every `#guard_msgs` of the course read the learner's syntax and no fixture could fail. The engine now removes the pins before the fixture runs and compares the messages from outside (`Prove.stripPins`), so the learner's `#guard_msgs` never runs and each `#audit` that printed nothing fails.

lesson: 43-05
