<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Starts the contract at IDs that are in the log: callers only look up requests they have already seen.

Fails: the statement lock on `findIdx_correct`. The precondition is part of the contract; this one says nothing about the lookup of a missing ID, the case `IsFirstMatch` answers with the length.

lesson: 22-02
