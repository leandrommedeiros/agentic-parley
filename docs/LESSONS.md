# Lessons from thirteen rounds

The pattern was built by running it. This is what the runs showed, in the order you will meet it. Each entry is a rule or a
default in the tool; the "because" is the incident.

## Setup

- **Enforce read-only with permissions, not with prose.** Roles told "do not change code" still tried; a `deny` for edits and
  state-changing git commands removed the question. Deliverables still get written because they go through `doc put`.
- **Name the reading boundaries explicitly.** "Each role reads only its own sources" prevented a negotiator from quietly
  reading the reference implementation and then arguing from half-remembered code. The rule needs the *pairs* spelled out.
- **Give witnesses the first start.** They get questions from minute one; starting them last stalls the negotiators.
- **Make precedence a rule before the first disagreement.** "The canonical design wins over the reference implementation" saved
  dozens of threads (`R:CANON`, `div:`).
- **Pick short role ids early.** Renames later cost a migration (the original ran `S1..S4` → names, with aliases and a bus backup).
  Meaningful ids are worth the few minutes.

## On the bus

- **Evidence or `c:L`.** Without it, agents accepted each other's guesses. With it, a `c:L` becomes a `Q` to the witness.
- **Bound the exchange.** Three `ADJ` and then decide. Unbounded threads burned tokens on style.
- **A bare `REJ` loops.** Require a reason code, and train `alt:` ("what would work").
- **Restate full terms in every `ADJ`.** Diff-style counters made it unclear what `ACC` accepted.
- **One topic per thread; amend, never reopen.** Reopened threads had unreadable histories; `AMEND ... see:Tn` kept ledger and
  agreements aligned.
- **A clarifying `Q` must not move the ball.** Otherwise a question stole the turn.
- **Subagents never post.** One voice per session; otherwise attribution and the 700-character discipline both collapse.
- **Default to yes when the result is generic.** A downstream-friendly rule ("decline only for forced migration, wrong layer, or
  truly local; 'more work' is not a reason") stopped reflexive rejections.
- **Escalate early.** `DSP` with both positions as soon as it is a priority or direction question, not after three rounds.
- **Terse DSL, but keep it decodable.** Emergent codes are allowed (`code add`) and land in a table the human can read.

## Documents

- **Reasons and instructions are different documents.** The implementation plan, written for a cold reader and trimmed to what
  is not done, was the single biggest quality jump for the implementer.
- **Four rules for implementation plans:** no ways-of-working section; no conversation references; no hashes or baselines; plain
  language. Each came from a real defect (an implementer chasing a "thread 14" it could not see; a stale hash).
- **Re-put deliverables only when needed.** Constant rewrites made reviews chase moving targets; `doc put` keeps `.history/`.
- **Agreements cite thread ids.** The reviewer can then check each against the ledger.

## Sessions and context

- **Fresh sessions beat long ones.** State in `CONTEXT.md`, `THREADS.md`, briefs and handovers; a fresh session starts small and
  is better informed than a session on its fourth compaction.
- **Handovers only on request, then archive the session.** Unrequested handovers produced churn; unarchived sessions produced
  confusion about who was current.
- **The facilitator checks, not just relays.** "Done" reports were sometimes optimistic; verify the file, the post, the commit.
- **Compact vs handover:** compaction while the topic continues and facts are current; handover when sources changed a lot, facts
  are stale, the work is unrelated, or the session already compacted once.
- **Roles report unprompted** at about half a window, when sources changed, or when they stall on contradicting information.
  Roles noticing is cheaper than the facilitator polling.
- **Consolidate at round end.** 46 numbered rulings grew into a start-up burden; merging them into 24 stable rules with an old→new
  map, a one-page `THREADS.md`, short briefs and plans reduced to open work cut the start-up reading, and the
  originals stayed in `archive/`. Do it every round, not once.
- **Keep a "Check with H" list.** Consolidation involves judgement ("this old ruling dropped as history; still wanted?"); list
  those so H can reverse them.
- **Sessions do not notice bus posts.** The facilitator nudges the ball holder after a post that needs an answer.

## Models and cost

- **Strongest model only for the implementer.** Negotiators on a cheaper tier were fine; the facilitator too.
- **Cheap subagents for lookups, mid-tier for research and review.**
- **The reviewer must differ from the authors** (model and context) or it inherits their blind spots. It forms its view from
  sources first and reads the authors' reviews last.
- **Watch account limits.** Sessions fail abruptly when the 5-hour or monthly limit is hit; tell the human before starting work
  near one.

## Shared resources

- **One refresher for everyone.** Concurrent logins raced and leaked tokens into output; a locked, cooled-down, redacting
  `tool` command fixed both.
- **Never print a secret; stop on failure.** "Do not retry in a loop" is part of the output on purpose.

## Things to avoid

- A server or daemon for the bus: it adds a process to keep alive and buys nothing a CLI cannot do.
- Unlimited phases or free-form rounds: the original ran numbered rounds with phases early and a continuous exchange in round 13; both work, but pick on
  purpose and say which in `CONTEXT.md`.
- Pasting source code into messages: refs only; readers who lack access ask a `Q`.
- A facilitator that decides: it speaks for H only when H has said so, and prepares decisions otherwise.
- Letting rule files grow by append: merge, map, archive.
