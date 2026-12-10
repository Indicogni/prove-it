---
id: 26-00
title: Distributed systems words from zero
minutes: 38
track: core
branch: software
lane: first-time
for_paths: []
experimental: false
explain: program
introduces: []
constructs: []
requires: []
lens: math
lab: none
figures: [I93, I2601, I2602]
recall: [09-04-b, 12-05-a, 05-05-a]
skills: [abstraction, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back, and each one returns in this lesson in a new costume. The fuel card from {{lesson 09-04}}: a result that could mean "no answer" or "ran out of budget" hides why it stopped; today a silence could mean three different things. The trust ladder from {{lesson 12-05}}: every check covers something and leaves something out; today a protection covers the data and leaves the question of who is in charge open. Vacuous truth from {{lesson 05-05}}: a statement can be true because nothing ever happens; today a storage service that refuses every write is "safe", and useless.

This lesson has no Lean. It teaches the words that the rest of chapter 26 turns into Lean, for readers who have never run a service.

<!-- lint-allow: read-the-error reason=first-time lesson without Lean (CURRICULUM §4.5) -->

## COMMIT

This chapter follows one small system from start to finish. A service, say a job scheduler, keeps its configuration in a storage service, the *storage* for short: how many copies of each job to run, which machines to use. Two machines, A and B, run the service. At any moment one of them is in charge, and only the one in charge may change the configuration. If both changed it at once, each could overwrite the other, and the service would run with a configuration nobody chose. A third program, the lock service, decides which of A and B is in charge.

The lock service gives permission to be in charge for a limited time, like a hotel room booked until a fixed checkout time: the permission is called a lease. Before the lesson defines anything, predict from everyday intuition.

```commit
id: a
kind: choice
prompt: A holds the lease for ten seconds. Three seconds in, it stops answering the lock service. Twelve seconds in, the lock service gives the lease to B. What do you know about A at that moment?
choice: y | A may have crashed, or be paused or slow; if it is only paused, it still believes it holds the lease. | correct
choice: x | Most likely A has crashed, so it will probably not write again. | misc=no-reply-means-crashed
choice: z | A knows that its lease ran out, because its own clock has passed ten seconds since the grant. | misc=lease-expiry-stops-holder
feedback: x | Silence is all the lock service saw, and it says nothing about which cause is likely. A crashed machine is silent, but so is a running program that the system has paused for a few seconds, and so is a machine whose replies the network lost. From outside, the three look the same, and a paused A will write again.
feedback: z | A paused program runs no code, so it reads no clock. When it resumes, the next thing it does may be the write it was about to make, not a look at the time. And A's clock is A's own: it is not the lock service's clock, and the two drift apart.
```

Each lease also carries a number, its token, and the lock service counts up: the first lease it hands out has token 1, the next token 2.

```commit
id: b
kind: choice
prompt: A got the lease with token 1 and paused before its write reached the storage. The lease ended; B got token 2 and wrote. Now A wakes, and its write, carrying token 1, arrives. Which storage service refuses A's write?
choice: x | Any storage service: A's lease ended before the write arrived, so the write no longer counts. | misc=lease-prevents-stale-writes
choice: y | A storage service that remembers the highest token it has accepted and refuses any lower one. | correct
choice: w | A storage service that keeps, for each setting, the write with the latest timestamp from the sender's clock. | misc=timestamps-order-writes
choice: z | None needs to: with leases, two machines never act as the one in charge at once. | misc=lease-expiry-stops-holder
feedback: x | The storage knows nothing about leases. It sees bytes arrive, and nothing in a plain write says when the lease behind it ended. Unless the write carries something the storage can compare, the storage stores it.
feedback: w | A stamps its write when it sends it, after it wakes, so its timestamp can be later than B's; and A's clock is not B's, and the two drift. The storage would keep A's stale write and drop B's. A timestamp says when by one machine's clock, not under which lease.
feedback: z | Commit a is the reason this fails: A slept through the end of its lease and woke up still believing it was in charge. For a few seconds two machines both act as the one in charge, and a lease cannot prevent it.
```

The two predictions double as a placement check. The reveals, inside REASON, say what to do with your result.

## LAB

### Step through the timeline

Figure I2602 shows the story of commit a as a timeline in four frames. Time runs left to right; each horizontal line is one machine. Use the Next button under the figure to move between frames (without scripts, the frames are stacked). Before you move to the next frame, write an answer to that frame's question in your notes, then open its fold.

:::figure I2602 caption="What you're looking at: the lock service, A and B on one time axis, in four frames: A gets a lease, A pauses, the lease passes to B, A wakes. Thick lines show who believes it is in charge." misread="the node that holds the lease is the only node acting as leader"

:::fold Write something before opening: frame 1. A has a lease for ten seconds. Until when does A think it may write?
Until ten seconds after the grant, as measured by A's own clock. A writes whenever it wants to change the configuration, and before each write it may check the clock. Nothing is wrong yet.
:::

:::fold Write something before opening: frame 2. A pauses at three seconds. While it is paused, does A know that time is passing? What does the lock service see?
No. A paused program runs no code at all, so it reads no clock and notices nothing. Its memory is kept as it was, including the fact "I hold the lease". The lock service sees only that A has stopped answering.
:::

:::fold Write something before opening: frame 3. At twelve seconds the lease goes to B. Which machines believe they are in charge now?
Both. B believes it because it was told. A believes it because nothing changed its memory: the end of the lease happened at the lock service, and no message reached A, which could not have read one anyway.
:::

:::fold Write something before opening: frame 4. A wakes at fifteen seconds. What might A do first, and what could stop it?
A continues at the instruction where it stopped. If that instruction was "send my write", it sends it, believing it is in charge. Nothing on A's side stops it: A could read its clock first, but a pause can fall between that check and the write. Only a machine that receives the write is in a position to refuse it. REASON shows how.
:::

## REASON

### Nodes and messages

If you picked "A has crashed" in commit a, you treated silence as a fact about A. It is only a fact about what reached the lock service.

:::familiar code
A *node* is a running program on its own machine: a server, a virtual machine, a phone. In the story, A, B, the lock service and the storage are all nodes. Nodes share no memory. What one node knows, another learns only from a *message*: some bytes sent over the network. A system of nodes that cooperate by messages is a *distributed system*.

The network delivers most messages within milliseconds, but it promises nothing. A message can be:

- **delayed**: it waits for seconds in the queue of a busy router, a machine that passes messages on between networks;
- **reordered**: two messages arrive in the opposite order to the one they were sent in;
- **duplicated**: the sender heard nothing back and sent again, but the first copy had arrived;
- **lost**: an overloaded router drops it, and nobody is told.
:::

### Crashes, pauses and timeouts

A *crash* stops a node for good: the power fails, or the program is killed. A *pause* stops a node and later lets it continue, and the node does not notice. Pauses are common, and can last several seconds. After a pause, the program continues at the next instruction, with its memory as it was and no sense that time passed.

:::deeper Where pauses come from
A garbage collector, the part of a language's runtime that frees memory the program no longer uses, can stop every thread (each line of execution inside the program) while it works. A virtual machine, a computer simulated in software, can be frozen while it is copied to another physical machine. Pauses of several seconds have been observed in production systems (Martin Kleppmann, *Designing Data-Intensive Applications*, chapter 8).
:::

How does the lock service tell whether A is alive? It sends A a message and waits for a reply. A *timeout* is the length of that wait: if no reply arrives in time, the lock service treats A as gone. It is the only tool one node has to judge another, and it cannot tell three situations apart:

:::figure I2601 caption="What you're looking at: three situations, crashed, paused and message lost, each as two timelines; in all three the lock service sees the same thing, no reply by the timeout." misread="no reply before the timeout means the node crashed"

:::reveal a
"A may have crashed, or be paused or slow; if it is only paused, it still believes it holds the lease." The lock service saw only silence, which a crash, a pause and a lost message all produce (figure I2601). A paused A still holds the lease in its memory. If you picked "A knows that its lease ran out", you gave A a clock that runs while A does not.
:::

:::fold Write something before opening: could a longer timeout tell a crashed node from a paused one?
No. Whatever the timeout, a pause can last longer, and so can a delay in the network. A longer timeout makes a wrong guess rarer, and makes the system slower to react when a node really has crashed. It never makes the guess certain.
:::

### Why two nodes can both believe they lead

The node in charge is the *leader*. Suppose the lock service never replaced a leader that stops answering. If that leader really had crashed, nobody could change the configuration again. So the lock service must hand the job over on a timeout, knowing it might be wrong.

When it is wrong, the old leader was only paused. It wakes still believing it leads, and acts on that belief: frame 4 of figure I2602. The lock service cannot prevent it, because a paused node reads no messages.

### Leases

A *lease* is permission to lead until an expiry time, granted by the lock service: "A may lead for ten seconds from now". If the holder crashes, the others wait at most until the lease expires. A holder that is alive renews its lease before it runs out.

What a lease cannot give is certainty, at the holder, that its time is up. Clocks drift: each machine has its own clock, and "ten seconds" at A is not quite ten seconds at the lock service. And pauses hide time: A can read its clock, see two seconds left, and then pause for twenty seconds before the instruction that sends the write. A check followed by an action is safe only if nothing happens in between, and a pause can happen anywhere.

### Fencing tokens

If you picked "any storage service" in commit b, you gave the storage knowledge of leases. If you picked the latest timestamp, you trusted A's clock to order A's write against B's, and the pause is what breaks that order. It has none: it sees only writes. So the protection has to travel with the write.

A *fencing token*, "token" for short, is a number attached to every lease, and each new lease gets a larger token than every lease before it. A leader attaches its token to every write it sends. The storage keeps one more number, the *fence*: the highest token it has accepted so far, 0 at first. For each write that arrives:

- if the write's token is lower than the fence, refuse the write;
- otherwise, accept it, and set the fence to the write's token.

A token equal to the fence comes from the latest lease the storage has seen, so it is accepted: a leader may write more than once. Here is commit b's story with this storage:

:::figure I93 caption="What you're looking at: the story on one time axis. B's write with token 2 sets the fence to 2, so A's late write with token 1 is refused. The dotted line is a storage service without the check." misread="a lease alone prevents stale writes"

:::reveal b
"A storage service that remembers the highest token it has accepted and refuses any lower one." In figure I93, B's write sets the fence to 2 and A's late write carries 1, so the storage refuses it; a storage service without the check accepts it and loses B's write. A write from an older lease that arrives after the storage has accepted a write from a newer one is a *stale write*: storing it would undo newer work.

Placement: if you chose the correct answer in both commits, and set the confidence control beside each answer to one of its two highest levels, the rest of this lesson reviews words you already have, and you may go on to {{lesson 26-01}}.
:::

Notice what fencing does not do. After A wakes, A and B still both believe they lead. Fencing protects the data, not the leadership. A late write from A that arrives before B has written anything is still accepted, since the storage has seen no larger token yet; B's writes then land after it, so nothing newer is undone.

:::fold Write something before opening: B's lease ends too, and A gets a new lease with token 3. A copy of A's old write, token 1, is still in the network, and arrives now. What happens?
The storage refuses it. The fence is at least 2 (B's write), and it is 3 once A writes under its new lease; 1 is lower than either. A token belongs to a lease, not to a node, so A's old write is as stale as anyone's.
:::

### Safety and liveness

A *safety property* says that nothing bad ever happens: "the storage never accepts a write whose token is lower than one it accepted before". If it fails, it fails at a moment you can point to, and a timeline that ends there is the evidence.

A *liveness property* says that something good eventually happens: "if the leader crashes, another node eventually gets the lease". No finite timeline shows that it fails, because the good thing might still happen later.

A storage service that refuses every write never accepts a stale one: safe, and useless, the way a theorem with impossible hypotheses is true and says nothing ({{lesson 05-05}}). This chapter proves safety.

### Two-phase commit, in one timeline

The gate and `26-ai1` need a few more words. A *replica* is one of several copies of the same data, each on its own machine, so the data survives a failed machine. A change must reach every replica, and the replicas must agree on it.

*Two-phase commit* makes such a change all or nothing. One node, the *coordinator*, decides for all the replicas. In the *prepare* phase, each replica answers yes (it is *prepared*: it stored the change) or no (it *refuses*). In the *decide* phase, the coordinator decides *commit* only if every replica said yes, and *abort* otherwise; it may abort without waiting, after a timeout, since a silent replica may have crashed. Each prepared replica then switches on commit, and drops the change on abort. One run with two replicas:

| Time | Coordinator | Replica 1 | Replica 2 |
|---|---|---|---|
| 1 | asks both to prepare | | |
| 2 | | prepares, answers yes | |
| 3 | | | refuses, answers no |
| 4 | decides abort | | |
| 5 | | drops the change | dropped it at 3 |

The safety property is *agreement*: no replica switched while another dropped the change. Deciding commit at time 2, on one yes, would break it.

A *config service* publishes each configuration change as a numbered *version*. A replica that was paused or cut off may *resync*: catch up several versions at once. A replica *rolls back* when it runs a version older than one it already applied; like a stale write, that undoes newer work.

### The words, and where they go

The next five lessons turn these words into Lean. Each model keeps what the safety argument needs and leaves the rest out on purpose:

| Word | Meaning | In Lean |
|---|---|---|
| node | a running program on its own machine | not named: `Lease` counts copies of the lease in each place ({{lesson 26-01}}) |
| message | bytes one node sends another | a grant on its way, counted in `inFlight` ({{lesson 26-01}}); every write ever sent, kept in `sent` ({{lesson 26-04}}) |
| lost or late message | what the network may do | the event `drop` ({{lesson 26-01}}); a write in `sent` is delivered late, many times or never ({{lesson 26-04}}) |
| crash, pause | a node stops for good, or for a while | an event that never happens, or happens late; `expire` ends a lease and tells nobody ({{lesson 26-02}}) |
| lease, leader | permission to lead; a node that believes it holds one | copies counted in `server`, `inFlight` and `leaders` ({{lesson 26-01}}) |
| token, fence | a growing number per lease; the highest one accepted | `issued`, `sent` and `fence` ({{lesson 26-04}}) |
| safety property | nothing bad ever happens | at most one leader ({{lesson 26-03}}); no stale write accepted ({{lesson 26-04}}) |
| replica, coordinator | a copy of the data; the node that decides for all | counted per phase in the gate's `Txn`, which keeps the coordinator's `decision` |
| prepare, commit, abort | each replica's yes or no; the coordinator's decision | the gate's events (`Act`); agreement is its `Agreement` |
| version, resync, roll back | a numbered change; catching up at once; running an older version | `current`, `history` and the event `batch` in `26-ai1` ({{lesson 26-04}}) |

:::from-math
Read a distributed system as a nondeterministic process: from each state, several events may come next, and nothing chooses among them for you. The network then plays the part of an adversary that picks the order of events, the delays and the losses, like the player who chooses for "for all" (`∀`) in a quantifier game. A safety claim must hold whatever the adversary picks, and a counterexample is one finite play in which the adversary wins. The indistinguishability in figure I2601 is also the root of a famous result: Fischer, Lynch and Paterson (1985) proved that when delays have no bound, no deterministic protocol can always reach agreement if even one node may crash.
:::

:::from-code
Leases and fencing sit under many systems you have used: a coordination service (a small service that other services ask who leads) that elects one leader among a database's replicas, a scheduler that lets one instance run a nightly job, a distributed file system's lock on a file. The pauses are real: stop-the-world garbage collection, a virtual machine moved to another host, or a program's memory swapped to disk (moved out of fast memory, and read back slowly when the program next touches it) can stop a process for seconds. Fencing tokens appear under other names, such as epoch, term or generation number, that a storage or a replica compares before it accepts a request.
:::

## IN YOUR EDITOR

This lesson has no Lean file. Its two exercises are answer files: open each item's `ANSWERS.toml` beside its `README.md`, under `chapters/26-state-machines/exercises/`, and write your answers between the quotes. Then check them from the repository root:

```sh
./prove check 26-00
```

Until every answer is in, the command reports each item as not started and names the questions still open. After that it reports, for each item, whether every answer is right; for a wrong answer it names the question and this lesson, and never prints the answer.

## PRACTICE

**Warm-up** (`26-00-ex1`): read a timeline of nine moments, written as a table, and say when two nodes first both believe they lead, whose write the configuration ends with, and whether any node crashed.

**Core** (`26-00-ex2`): run the fencing rule by hand on six write arrivals, some late and one duplicated, and give the fence at the end.

This lesson has no read-the-proof-state item: there is no proof to read.

:::exercises

## EXPLAIN IT

Open `chapters/26-state-machines/NOTES.md` (run `./prove notes 26` first if it does not exist yet) and answer the three prompts under 26-00, about the fencing protocol of figure I93. In this lesson, read "this code" in each prompt as "this protocol":

1. What this protocol does, in my own words.
2. On which timelines it might surprise me.
3. What a test (a few timelines) can and cannot tell me.

Compare your answers with "26-00 check your explanation" in `chapters/26-state-machines/HINTS.md`.

## CARDS

```card
id: 26-00-a
q: Why can a timeout not tell you that a node crashed?
a: A crashed node, a paused node and a lost message all look the same from outside: no reply before the timeout. Whatever the timeout, a pause or a delay can last longer.
```

```card
id: 26-00-b
q: What does a fencing token protect, and what does it not?
a: It protects the data: a storage service that remembers the highest token it accepted refuses writes from older leases. It does not protect leadership: two nodes may still both believe they lead.
```
