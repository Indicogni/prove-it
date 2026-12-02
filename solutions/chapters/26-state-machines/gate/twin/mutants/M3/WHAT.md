<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Counts the token where the writers are, holders and appenders, and leaves the wire out: a token on the wire cannot append anything.

Fails: `ringInv_step` does not build. In the `receive` case `omega` describes a state with a token on the wire and another at a writer; the invariant says nothing about the wire, so it allows that state, and `receive` makes two holders. Copies on the wire are copies too.

lesson: 26-03
