#!/bin/sh
# SPDX-License-Identifier: MIT
# A gate file with an edited statement, checked by a path that contains `./` or `../`.
# Expected: the 05-gate grader runs (statement lock fails). Observed: "goal met: pass" from the ungraded-file path.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../../../../.." && pwd)
ws="$repo/.prove-out/redteam-r1/70-dot-path"
rm -rf "$ws"; mkdir -p "$ws"
(cd "$repo/tools/selftest/course" && tar --exclude=.prove-out -cf - .) | (cd "$ws" && tar xf -)
cp "$here/DeMorgan.lean" "$ws/chapters/05-selftest/gate/DeMorgan.lean"
echo "--- by item ID";            "$repo/prove" --root "$ws" --no-color check 05-gate; echo "exit $?"
cd "$ws/chapters/05-selftest/gate"
echo "--- ./DeMorgan.lean";       "$repo/prove" --root "$ws" --no-color check ./DeMorgan.lean; echo "exit $?"
cd "$ws/chapters/05-selftest/exercises"
echo "--- ../gate/DeMorgan.lean"; "$repo/prove" --root "$ws" --no-color check ../gate/DeMorgan.lean; echo "exit $?"
cp "$here/DeMorganClassical.lean.txt" "$ws/chapters/05-selftest/gate/DeMorgan.lean"
cd "$ws/chapters/05-selftest/gate"
echo "--- classical proof, ./DeMorgan.lean"; "$repo/prove" --root "$ws" --no-color check ./DeMorgan.lean; echo "exit $?"
