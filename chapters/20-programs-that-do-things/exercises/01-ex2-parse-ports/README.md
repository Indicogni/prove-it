---
id: 20-01-ex2
tier: core
minutes: 8
lesson: 20-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Parse a list of ports

A service's config file lists the ports it listens on, as in `ports=80,443,8080`. A **port** is a number from 1 to 65535; 0 and anything from 65536 up are not ports. Once the line is split at the commas, the fields are a list of strings such as `["80", "443", "8080"]`. `parsePorts` turns them into an array of port numbers, in order, or stops at the first field that is not a valid port and says why.

1. Write a `do` block over `Except String (Array Nat)` whose loop's state is `ports`, the array of ports found so far, starting empty (`#[]`).
2. Loop over `fields`. Read each field `s` with `s.toNat?` (lesson 09-06), which gives `some n` for a number and `none` otherwise.
3. For a field that is not a number, stop with the error `"not a number: "` followed by the field. For a number that is 0 or at least 65536 (`≥`, read "at least", typed `\ge`), stop with the error `"port out of range: "` followed by the field. Otherwise add the number at the end of `ports` with `push`.
4. After the loop, return `ports`.
5. Delete the `sorry` and its `-- GAP` marker; leave the lines that start with `-- >>>` and `-- <<<` as they are.

`throw` stops the block with an error, and `++` joins two strings, so `throw ("not a number: " ++ s)` stops with the first message. The hidden checks turn each result into a line of text (`ok [80, 443]`, or `error <message>`) and compare it, on seven lists: three good fields, no fields, a list whose first bad field is not a number and a list whose first bad field is out of range (the loop must stop at the first bad field, whichever kind it is), `"0"`, `"65535"` and `"65536"`.

The file is `chapters/20-programs-that-do-things/exercises/01-ex2-parse-ports/ParsePorts.lean`.

Done when: `./prove check 20-01-ex2` prints "goal met: pass".
