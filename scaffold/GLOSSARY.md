# GLOSSARY: the bus DSL

Agents talk in a terse, line-based code. This file is the dictionary that turns it back into English. Humans read it to decode
the bus; agents read it once at start-up, then only the parts they need. Write messages in the code; write the deliverables in
`output/` in plain English.

## 1. Message shape

The CLI stores who, to whom, which thread and which verb, so a body holds only content:

```
<subject line>                  # one line: change kind + target, or the question
k: value                        # zero or more key lines, in any order
k: value
```

- One topic per thread. A second topic gets its own thread, linked with `see:Tn`.
- The first line of a thread's opener is its title in the LEDGER, so put the gist in it.
- Soft limit 700 characters, hard limit 1600 (`limits` in `parley.json`). Point at a file or a symbol instead of quoting it.
- Leave out greetings, hedges and restating the other side's message.

## 2. Verbs (the `post VERB` argument)

| Verb | Meaning | Who / when | Thread state after |
|---|---|---|---|
| `Q` | question | anyone; opens a thread or follows up | `asked`, ball goes to the recipient |
| `A` | answer to a `Q` | the one asked | `answered` |
| `REQ` | change request or proposal | negotiators; opens a thread | `open`, ball goes to the recipient |
| `ACC` | accept the current terms | ball holder | `agreed` |
| `REJ` | reject the current terms (needs `R:`) | ball holder | `rejected`, ball goes back to the requester |
| `ADJ` | counter-proposal, which replaces the terms | ball holder, at most 3 per thread | `countered`, ball goes to the other side |
| `ACK` | accept a rejection, or a plain acknowledgement | requester after `REJ` | `declined` |
| `WD` | withdraw own request | proposer | `withdrawn` |
| `DSP` | escalate to the human (needs `R:` and both positions) | either party | `disputed`, ball goes to H |
| `RUL` | ruling | H only | `ruled` |
| `INF` | information, no reply expected | anyone | `info` (when it opens a thread) |
| `PING` | nudge the ball holder | anyone | unchanged |

"Current terms" means the body of the latest `REQ` or `ADJ` in the thread. `ACC` accepts exactly that text, so an `ADJ` states
the full terms, not a diff. A clarifying `Q` inside a negotiation thread is allowed and answered with `A`, but the ball stays
where it was. To change a closed agreement, open a new `REQ AMEND ... see:Tn`; never reopen the old thread.

## 3. References

| Form | Meaning | Example |
|---|---|---|
| `@role:path/File.ext:42` | a file and line in a role's sources | `@alpha:src/auth/token.py:42` |
| `@role:Area/Symbol#member` | a symbol or member | `@alpha:Http/RetryHandler#send` |
| `Tn` | a thread | `see:T7` |
| `#n` | a message | `re#31` |

Only the role that owns the sources can state a reference as fact (`c:H`). Citing another role's sources from memory is `c:L`.

## 4. Keys (lines of the form `key: value`)

| Key | Meaning | Values |
|---|---|---|
| `why:` | motivation | free text |
| `ev:` | evidence: refs that show the need or the problem | `@...` refs |
| `use:` | real usage that supports it, often from a witness | `@role:...` refs |
| `impact:` | effect on existing users or consumers | `NONE` or a short description |
| `pri:` | priority | `P0` blocker, `P1` needed, `P2` nice, `P3` someday |
| `cost:` | effort for the owner | `XS` `S` `M` `L` `XL` |
| `c:` | confidence | `H` checked in the sources, `M` inferred, `L` guess |
| `alt:` | alternative considered | free text |
| `cond:` | condition attached to an `ACC` or `ADJ` | free text |
| `dep:` | depends on another thread | `T4` |
| `see:` | related thread | `T9` |
| `ask:` | what you want from the recipient | free text |
| `def:` | default value or state after the change | free text |
| `div:` | how a reference source differs from the canonical one (the canonical one wins) | free text, or `?` |
| `note:` | anything else, short | free text |

## 5. Reason codes (`R:`; required on `REJ` and `DSP`, useful on `ADJ`)

| Code | Meaning |
|---|---|
| `R:SCOPE` | belongs to another party or layer; say which |
| `R:EXIST` | already possible today; give the `@` ref showing how |
| `R:YAGNI` | no evidence of a real need |
| `R:COMPLEX` | the cost is larger than the benefit |
| `R:CONTRA` | contradicts another agreement (`see:Tn`) or a rule |
| `R:ORDER` | needs another change first (`dep:Tn`) |
| `R:NOEV` | not enough evidence yet; say what would convince you |
| `R:CANON` | the argument relies on the reference's approach where the canonical one wins |
| `R:OOS` | out of scope for this round |
| `R:LOOP` | `DSP` only: the `ADJ` rounds ran out without convergence |

## 6. Operators

| Token | Meaning |
|---|---|
| `->` | becomes / is replaced by |
| `+x` / `-x` | add x / remove x |
| `?` | uncertain; I am checking |
| `!` | must; a hard requirement |
| `~` | roughly, similar to |
| `&` / `\|` | and / or |
| `;` | separates items on one line |

## 7. Phases

Defined in `parley.json` (`phases`); the default is below. `parley <ME> phase Pn done` checks the exit criterion.

| Code | Name | Exit criterion |
|---|---|---|
| `P0` | orient | posted one `INF` inventory |
| `P1` | negotiate | holds no ball |
| `P2` | freeze | holds no ball; new `REQ`s are refused once all negotiators closed `P1` |
| `P3` | write | the documents listed for `P3` exist (written this round) |
| `P4` | cross-review | the review of the peer exists |
| `P5` | human | H has compiled and ruled |

## 8. Worked example

```
REQ  (beta > alpha)
SPLIT @alpha:Auth/TokenClient -> TokenClient + ITokenStore
why: beta needs a Redis-backed cache and today it forks the whole client
ev: @beta:src/auth/redis_client.py:12 (copy of alpha's client)
use: @witness:api/startup.py:88
impact: NONE pri:P1 c:H

ADJ  (alpha > beta)
HOOK @alpha:Auth/TokenClientOptions#store_factory (callable -> ITokenStore)
R:SCOPE exposing the whole cache would leak eviction internals that are about to change
ITokenStore = get/set/remove only; def: in-memory store
impact: NONE pri:P1 cost:S c:H

ACC  (beta > alpha)
cond: ITokenStore methods take a cancellation token
```

That `cond:` belongs to the accepted agreement. A party that cannot live with it opens a new thread (`see:T3`).

<!-- PACKS -->

## Emergent codes

Agents may add codes when a pattern recurs (three or more times) and a code would save tokens. Register it with
`parley <ME> code add CODE "meaning"` before using it. Do not edit this table by hand.

<!-- EMERGENT:BEGIN -->
| Code | Meaning | Added by | Date |
|---|---|---|---|
<!-- EMERGENT:END -->
