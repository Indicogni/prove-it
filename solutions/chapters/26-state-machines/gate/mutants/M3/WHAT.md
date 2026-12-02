<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Leaves the `applyAbort` case of `inv_step` as `sorry` for now: it is the same as `abortWorking`, which is done.

Fails: "the proof still contains `sorry`" in `inv_step`, and in `agreement`, which uses it. One open case reaches every theorem built on it.

lesson: 26-03
