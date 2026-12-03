<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions

Every formal statement rests on choices made before any proof: how a pack is represented, what a condition does with a missing attribute, which policies count as dead. Name each choice, give the reason, and give one alternative you did not take. Then say, as precisely as you can, what your theorems do **not** say. The `RUBRIC.md` skills this file shows: **abstraction**, **adversarial-inputs**, and part of **evidence**.

## Modelling choices

| Choice | Why | An alternative, and what it would change |
|---|---|---|
| A pack is a `List Policy` | | |
| A condition evaluates to `Bool` and a comparison with a missing attribute is `false` | | |
| Attributes are a list of key-value pairs, and the first pair with a key wins | | |
| A policy is dead when its simplified condition is `never` | | |
| `spec` asks for these clauses: … | | |
| `SliceOk` asks for these clauses: … | | |
| The gateway is three lists of tokens; `login` needs a fresh token and `revoke` a token that was handed out | | |
| `Inv` says, beyond `Safe`: … | | |
| … | | |

## Edge cases

For each input where something could go wrong, write what your statements say there and whether that is what a security reviewer would want (lesson 12-03).

| Input | What the statements say there | Wanted? |
|---|---|---|
| an empty pack | | |
| the same policy twice | | |
| a request with no risk score | | |
| `x == x` where `x` is a missing attribute | | |
| a permit whose condition is "not (suspended)", for an account with no `suspended` flag | | |
| a policy with action scope `ActionScope.any` | | |
| a token revoked before it is handed out | | |
| a token that logs in again after a logout | | |
| | | |

## Not proved

What your theorems leave open. Be specific: name the property, and say why it matters or why it does not. Some places to look: whether a compiled engine behaves like the Lean definitions; whether Cedar, or any real engine, behaves like this one; how fast the optimized pack or the slice runs; packs that come from a parser; tokens that expire with time; two gateways that share the revoked list over a network; what a policy author meant; anything the kernel and `./prove` are trusted for.

-
-
-
