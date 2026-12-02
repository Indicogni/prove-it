<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Closes `holds_ref` with `decide +kernel`: the kernel checks it directly, which is more trustworthy than plain `decide`.

Fails: the tactic policy. `decide +kernel` is introduced in lesson 23-05, after this gate.

lesson: 22-04
