---
id: 24-04-ex1
tier: warm-up
minutes: 6
lesson: 24-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A ping is not data

A small protocol sends every message as one frame. Some protocols keep a quiet connection open with an empty message; here the empty frame is a keepalive, `Msg.ping`, and a frame with a payload is `Msg.data p`. `decodeMsg` reads one frame from the front of a stream, calls an empty payload a ping and any other payload data, and hands back the bytes after it. Its two stream round trips, `decodeMsg_ping` and `decodeMsg_data`, are supplied and proved. Prove that a ping, followed by any bytes, never writes the same stream as a data message with a nonempty payload that fits, followed by any bytes.

1. In GAP `g1`, prove `ping_ne_data`. The goal is a `≠`, so start with `intro h`: you now have two equal streams and must reach a contradiction. Both streams start with a length byte, so comparing first bytes by eye settles nothing; the decoder is what tells the two messages apart.
2. Apply the decoder to both sides, as `encodeFrame_append_inj` does in the lesson, and rewrite each side with its round trip; `decodeMsg_data` needs both hypotheses. Then take the equation of the two answers apart, one constructor at a time, until two different constructors of `Msg` meet.
3. Run `./prove check 24-04-ex1`.

Each hypothesis is needed. Without `hne`, `Msg.data []` is written as the empty frame, the same bytes as a ping. Without the cap, a payload long enough to wrap its length byte to 0 starts like a ping too. The check refuses `fun_induction`, `grind` and `simp_all` here.

File: `chapters/24-round-trips/exercises/04-ex1-a-ping-is-not-data/PingNotData.lean`

Done when: `./prove check 24-04-ex1` prints "goal met: pass".
