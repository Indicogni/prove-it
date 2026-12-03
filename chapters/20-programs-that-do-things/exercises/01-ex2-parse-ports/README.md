---
id: 20-01-ex2
tier: core
minutes: 10
lesson: 20-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Parse a list of ports

A service's config file lists the ports it listens on, as in `ports=80,443,8080`. A **port** is a number from 1 to 65535; 0 and anything from 65536 up are not ports. Once the line is split at the commas, the fields are a list of strings such as `["80", "443", "8080"]`. `parsePorts` turns them into an array of port numbers, in order. The lesson's `checkPorts` stops at the first bad field; a person fixing a config file would rather see every bad field at once than one per run, so `parsePorts` reports them all.

1. Write a `do` block over `Except (Array String) (Array Nat)` with two `let mut` arrays, both starting empty (`#[]`): `ports`, the ports found so far, and `bad`, one message for each bad field found so far.
2. Loop over `fields`. Read each field `s` with `s.toNat?` (lesson 09-06), which gives `some n` for a number and `none` otherwise.
3. For a field that is not a number, add `"not a number: "` followed by the field at the end of `bad`. For a number that is 0 or at least 65536 (`≥`, read "at least", typed `\ge`), add `"port out of range: "` followed by the field. Otherwise add the number at the end of `ports`. Add with `push` in all three cases.
4. After the loop, if `bad` holds any message (`bad.size > 0`, lesson 09-06), stop with the error `bad`; otherwise return `ports`.
5. Delete the `sorry` and its `-- GAP` marker; leave the lines that start with `-- >>>` and `-- <<<` as they are.

`throw bad` stops the block with the error `bad`, and `++` joins two strings. The hidden checks turn each result into a line of text (`ok [80, 443]`, or `error [not a number: x1]`) and compare it, on eight lists: three good fields; no fields; two lists with one bad field of each kind, in both orders (every bad field must be reported, in the order of the fields); a bad field followed by a good one; `"0"`, `"65535"` and `"65536"`.

The file is `chapters/20-programs-that-do-things/exercises/01-ex2-parse-ports/ParsePorts.lean`.

Done when: `./prove check 20-01-ex2` prints "goal met: pass".
