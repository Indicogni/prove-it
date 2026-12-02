---
id: 26-00-ex1
tier: warm-up
minutes: 5
lesson: 26-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read the timeline

The lock service, nodes A and B, and the storage that holds the service's configuration, as in the lesson. This time the storage checks no tokens: it stores every write that reaches it. The table is what an outside observer with a perfect clock would see. No node sees all of it.

| Moment | Time | What happens |
|---|---|---|
| M1 | 0 s | The lock service grants A a lease for 10 seconds. A now believes it leads. |
| M2 | 1 s | A sends the write `replicas = 3`. The storage stores it. |
| M3 | 4 s | A's process pauses for garbage collection. Its memory is kept; none of its code runs. |
| M4 | 6 s | The lock service sends A the message "are you there?". No reply comes back. |
| M5 | 10 s | A's lease ends at the lock service. Nobody tells A. |
| M6 | 11 s | The lock service grants B a lease. B now believes it leads. |
| M7 | 12 s | B sends the write `replicas = 5`. The storage stores it. |
| M8 | 15 s | A resumes at the instruction where it stopped, and sends the write `replicas = 4`. |
| M9 | 16 s | A's write reaches the storage, which stores it. |

Answer three questions in `ANSWERS.toml`, next to this README. Write each answer between the quotes, in the form the question asks for.

1. `two_believers`: at which moment do two nodes first both believe they lead? Write the moment's label, for example `M2`.
2. `config_at_end`: after M9, whose write does the configuration hold? Write `A` or `B`.
3. `any_crash`: did any node crash in this timeline? Write `yes` or `no`, in lower case.

The file is `chapters/26-state-machines/exercises/00-ex1-read-the-timeline/ANSWERS.toml`.

Done when: `./prove check 26-00-ex1` prints "goal met".
