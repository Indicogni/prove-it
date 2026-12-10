<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
States `TwiceIsOnce` as `f e = f e`, which nobody can get wrong, and leaves `kills_padZero` as `sorry`: it tests the earlier attempt, not our folder.

Fails: the `sorry` check names `kills_padZero`, which no statement that holds for every folder can prove, and a hidden check applies `TwiceIsOnce` to every term.

lesson: 40-05
