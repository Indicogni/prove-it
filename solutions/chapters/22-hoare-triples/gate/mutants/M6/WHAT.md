<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Starts the contract at batches of two timings: a batch of one has no loop pass to verify, so it is not worth a precondition of its own.

Fails: the statement lock on `peak_correct`. The precondition is part of the contract; a stronger one promises less, here nothing about a batch of one timing.

lesson: 22-02
