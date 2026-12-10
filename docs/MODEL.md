# The model

What the pattern is made of, and why each piece is there. Every rule below was added after something went wrong without it.

## 1. The cast

| Role | Count | Does | May change things? | Posts on the bus? |
|---|---|---|---|---|
| **Human (H)** | 1 | decides; rulings (`RUL`) and informs (`INF`) bind everyone; opens rounds; asks for handovers | yes | yes |
| **Facilitator** | 0-1 | a Claude session that acts for H: starts, nudges and archives role sessions, writes rulings and briefs into the workspace, watches context and usage, relays outcomes | the workspace only | as H, when H says so |
| **Negotiator** | 2+ | owns the decisions about one body of sources and the plan that follows; sends `REQ`, judges incoming ones (`ACC`/`ADJ`/`REJ`/`DSP`); writes agreements, plan, disputes | no | yes |
| **Witness** | 0+ | the only reader of some sources; answers `Q` with facts, refs and confidence; reports differences from the canonical source as `div:` | no | answers only |
| **Implementer** | 0-1 | builds an agreed `implementation-plan`; reports blockers to the plan's owner | yes, in the listed places | blockers and suggestions only |
| **Reviewer** | 0-1 | independent verification of all deliverables against the sources; different model, fresh context | no | never (silent) |

The facilitator is deliberately **not on the bus**: it is H's hands. It never decides a dispute or a scope question; when it
must say something on the bus it speaks as `H`.

Roles are data (`parley.json`), not code. `kind` picks the brief template and the default permissions; `negotiates` decides who
closes phases for everyone; `silent` stops a role from posting; `review_pairs` says who reviews whom.

### What each kind is for

- **Negotiators are the only ones who change terms.** Two is the sweet spot: one who owns a base (upstream) and one who builds on
  it (downstream), so the downstream's needs are judged by the one who must live with the consequences. A third negotiator works
  (a consumer who sends `REQ`s to the downstream) but each extra one multiplies threads.
- **Witnesses exist because of a reading boundary.** If one session could read everything there would be no bus. A witness
  protects the others' context windows (they ask instead of reading) and keeps claims honest (a role cannot cite what it never
  read, except as `c:L`). A witness that is also a reference implementation must not become an advocate: "evidence of needs, not
  of approach".
- **The implementer is split from the planners** so the plan has to be written down in a form an agent with no context can act on.
  That constraint is what makes plans good.
- **The reviewer is silent and independent** so that it cannot be argued into agreement. It verifies claims against sources first,
  and reads the authors' own cross-reviews last.

## 2. Principles

1. **A CLI over a shared folder.** No daemon, no MCP server, no per-session config: any session with a shell can take part, the
   log is plain text, and a human can read, grep and replay it.
2. **One voice per session.** Only the role's main agent posts. Subagents investigate with narrow questions and report back.
   This keeps the bus small and keeps responsibility attributable.
3. **The CLI enforces the turn.** Threads fold from the log into states and a *ball holder*; the CLI refuses moves out of turn,
   a `REJ`/`DSP` without a reason code, a fourth `ADJ`, a second answer, new `REQ`s after the freeze, and `RUL` from anyone but H.
   Discipline that depends on agents remembering a rule decays; discipline that is a refused command does not.
4. **Evidence or confidence.** Every claim carries an `@ref` or `c:L`. A rejection carries a reason code and, if anything would
   work, an `alt:`. A bare `REJ` invites a loop.
5. **Bounded negotiation.** At most three counter-proposals per thread; then accept, reject, or escalate (`DSP` with both
   positions). Escalate early when only the human can decide (direction, priority). The human's time is spent on genuine
   disputes only.
6. **Reading boundaries.** Each role reads only its own sources and asks the owner for anything else. Subagents obey the same
   limits. Write down any pair that must never cross (CONTEXT R2).
7. **Writing boundaries, enforced mechanically.** Nobody changes anything except the implementer. `parley H settings <role>`
   prints permissions that deny edits and state-changing git commands; the deliverables are still written because they go
   through `parley doc put`.
8. **Terse on the bus, plain in the deliverables.** The DSL (verbs, change kinds, keys, reason codes, refs) costs few tokens and
   is decoded by `GLOSSARY.md`; deliverables are English for a human who never read the bus. Agents may register new codes
   (`code add`) when a pattern recurs, so the dictionary stays decodable.
9. **Humans outrank everything; rulings are rules.** An `RUL` or `INF` from H binds. A general ruling becomes the next `R<n>` in
   `CONTEXT.md`, so it survives the session that heard it.
10. **State in files, sessions disposable.** See section 5.

## 3. The thread state machine

```
Q ──▶ asked ──A──▶ answered
REQ ─▶ open ──ACC──▶ agreed
        │  ╲──REJ──▶ rejected ──ACK──▶ declined
        │                 ╲──(requester) ADJ/DSP
        ├──ADJ──▶ countered ──ACC/REJ/ADJ (≤3 ADJ in total)──▶ …
        ├──DSP──▶ disputed ──(H) RUL──▶ ruled
        └──WD───▶ withdrawn
INF ─▶ info
```

- The **ball** is whoever must move next; `inbox` ends with "your turn: T3, T7".
- `ACC` accepts exactly the latest terms, so `ADJ` restates the full terms.
- A `Q` inside a negotiation thread does not move the ball.
- A closed agreement is changed by a **new** thread (`REQ AMEND … see:Tn`), never by reopening.
- `wait` blocks until a message or a phase change arrives; agents run it in the background and are woken when it exits.

## 4. Phases, rounds, and continuous mode

Phases (configurable in `parley.json`; the default is below) give a numbered round a shape:

| Phase | Exit check | Purpose |
|---|---|---|
| P0 orient | posted one `INF` | everyone publishes an inventory so the others know what exists |
| P1 negotiate | holds no ball | the exchange |
| P2 freeze | holds no ball | starts automatically when all negotiators closed P1; no new `REQ`s, finish what is open |
| P3 write | documents exist (this round) | agreements, plan, disputes in English |
| P4 cross-review | peer review exists | each negotiator reviews the other's documents |
| P5 human | | `compile` builds the review pack; H rules |

A **round** is for a bounded goal. `parley H round <n>` archives deliverables and phase progress and keeps messages and threads:
P0 becomes an impact check against new rulings, a closed agreement changes by `AMEND`, P3 rewrites all deliverables so they stand
alone.

**Continuous mode** is what long projects settle into: fresh sessions exchange `REQ`/`Q`/`INF` as needs arise, with no phases;
the files carry the state. Use numbered rounds when you want a review pack and a clean cut; use continuous mode when the work
is a stream.

## 5. Documents and who keeps them

| File | Owner | Purpose | Size discipline |
|---|---|---|---|
| `CONTEXT.md` | H / facilitator | standing rules `R1…` binding every role | merge and trim at round end; stable ids; "Retired rules" map |
| `THREADS.md` | facilitator | open items with current terms; settled outcomes that still constrain | rewrite from `parley H summary`; drop history |
| `sessions/<role>.md` | facilitator | the role's brief: job, may read/change, talks to, rules that apply, "Now" | one screen |
| `output/<role>/handover.md` | the role, on request | what a fresh session must know that is not elsewhere | points to files, does not copy them |
| `output/<role>/agreements.md` | negotiator | what was agreed, per thread, plain English | cites thread ids |
| `output/<role>/plan.md` | negotiator | scope, reasons, trade-offs, context for future plans | |
| `output/<role>/implementation-plan.md` | plan owner | only instructions an agent with no context can act on | only what is not done yet |
| `output/<role>/disputes.md` | negotiator | what only H can settle, both positions stated fairly | |
| `LEDGER.md` | generated | every thread grouped by state, with final terms | never edit |
| `FACILITATOR.md` | facilitator | the facilitator's brief and handover | replaced at each handover |

**The two-document rule.** Reasons and instructions rot differently, so they live apart. The implementation plan is written for a
cold reader: no "ways of working" section (the project's own conventions cover them), no references to the conversation (thread,
message or ruling numbers), no commit hashes (the local clone may be stale; name files, types and members), plain language rather
than bus vocabulary. It lists only what is not implemented yet and changes only when H asks or a blocker or agreement changes a
task.

## 6. Context, handovers, archiving

This is the part that makes long runs possible.

- **Fresh sessions.** A role runs as a new session whenever it has work. Start-up reading order is fixed: brief → `CONTEXT.md` →
  `THREADS.md` → its handover → `inbox`. Nothing else is reread: not earlier rounds, not `archive/`, not settled threads, unless
  the handover points there. `parley <ME> brief` rebuilds this after a compaction.
- **Handovers only on request.** A role writes or refreshes its handover only when H asks; the last one stays valid until then.
  That stops sessions from churning documents nobody needs. The template forces brevity: where things stand, open threads,
  decisions not written down elsewhere, what to read first, next step.
- **After a handover the session is archived.** The facilitator checks the handover, commits it, and archives the session
  (a standing instruction from H, so no per-session question).
- **Watch context.** The facilitator checks a role's usage after its turn. Past about half the window, or before unrelated work,
  it suggests a handover or `/compact` (only H can compact). Compaction is cheaper while the topic continues and facts are
  current; a handover is better when the sources changed a lot, facts are stale, the work is unrelated, or the session was already
  compacted once. A role also reports to the facilitator unprompted when its sources changed, when work stalls on contradicting
  information, or at half a window.
- **Round-end consolidation** (the habit that kept start-up context small after 13 rounds):
  1. `parley H archive round-<n>`: snapshot documents, bus and deliverables;
  2. merge `CONTEXT.md` rules into fewer, stable ids; keep an old→new map under "Retired rules"; park judgement calls under "Check with H";
  3. rewrite `THREADS.md`: open items with current terms and settled outcomes that still constrain, nothing else;
  4. cut each brief and each plan to what is still true and not yet done;
  5. make the next round's first task "check the reduced context is enough".
  Originals live in `archive/`, so trimming loses nothing.
- **Renaming is safe if you keep aliases.** `aliases` in `parley.json` maps old role ids to new ones on the command line; only
  new ids are ever written.

## 7. Models and cost

Put the strongest model where it changes the outcome (usually the implementer); negotiators, witnesses and the facilitator run on
a cheaper tier; lookup subagents ("where is X") on the cheapest; research and review subagents one tier up; the reviewer on a
*different* model from the authors for independence. Waiting is free (`wait` in the background), and a fresh session starts
small, so most cost is in the negotiators' reading. Checking usage limits before starting work is the facilitator's job.

## 8. Shared tools

Some things a role cannot do for itself and must not do concurrently: refresh a login, renew a token. `tools` in `parley.json`
declares a command; `parley <ME> tool <name>` runs it once for everyone (a lock queues the others), skips it if it ran within
`fresh_secs`, redacts anything token-shaped from its output, and on failure says "tell the user, do not retry in a loop".
Interactive steps (a browser approval) are the human's; the message says so (`ask_user`).

## 9. Adapting it

- **Different domain:** edit `CONTEXT.md` R9 (precedence) and R13+ (domain rules), swap or add a glossary pack (`packs/`; the
  `software-change` pack is an example of a change-kind vocabulary), and change role briefs in `sessions/`.
- **No implementer:** drop the role; the output is the plan and the review pack.
- **No phases:** set `"freeze_after": null` and a one-element `phases` list, or just never run `phase`.
- **More witnesses / negotiators:** `parley H role add`. Each negotiator should have a review pair or none.
- **Different permissions:** `read_only_deny`, `extra_allow`, `extra_deny` and `reads` in `parley.json` drive `settings`.
- **Not Claude Code:** the CLI is just a CLI; any agent that can run a command and read files can take part.

See `examples/` for three layouts.
