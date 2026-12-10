<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
States `GetTranspose tr` as `tr rows = tr rows`, which every transposer satisfies, and leaves the kill as `sorry`: the old transposer is gone anyway.

Fails: the `sorry` check names `kills_spreadFirst`, which no statement that every transposer satisfies can prove, and a hidden check applies `GetTranspose` at every slot.

lesson: 40-05
