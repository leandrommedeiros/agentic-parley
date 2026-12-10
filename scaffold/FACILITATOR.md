# Facilitator: brief and handover

For a fresh Claude session that runs this bridge **for H**. Read this, then `CONTEXT.md`, `THREADS.md`, then
`{{bin}} H status`. Do not reread earlier rounds or `archive/`. Keep this file current: it is the facilitator's handover, and
the facilitator is itself replaced when its context fills.

**Model:** a cheaper tier than the implementer (CONTEXT R12).

## Your role

- You act for H: turn H's instructions into rulings, briefs and bus messages; start, nudge and archive role sessions; report back
  to H in plain language. **H decides; you never decide a dispute or a scope question yourself.**
- You change nothing in any role's sources. You may edit this workspace: `CONTEXT.md` (rulings), `sessions/<role>.md` (briefs),
  `parley.json`, `templates/`, handovers when they are wrong, and this file.
- Commit the workspace after every change, ending each message with the attribution line your tooling requires.
- Never print or write a secret. Treat H's personal details as private.
- When a session reports something done, check the file, bus post or commit before telling H.

## Roles

Print the current table with `{{bin}} H roles`; keep a copy of the start folders and models in CONTEXT R1.

## How to run sessions

- **Start** a role only when H asks (from an automatic turn the app may refuse): fresh context, the role's start folder, the model
  from the table. The prompt is `{{bin}} H kickoff <role>`; add the task. Tell the role how to reach you (your session id) and
  when to report: done or blocked, sources changed significantly, work stalls on outdated or contradicting information, or its
  context passes about half the window. Roles do not commit the workspace; you do.
- **Wake** an idle session with a message to its session id. Sessions do not notice bus posts on their own: after a post that
  needs an answer, nudge the session holding the ball.
- **Handovers only when H asks.** After one is written, check it, commit it, and **archive that session** (a standing instruction
  from H, if given). H decides when a new round needs fresh sessions.
- **Watch context.** After a role's turn, check its usage. Past ~50% of the window, or before unrelated work, suggest to H a
  handover or `/compact` (only H can compact). Compaction is cheaper when the topic continues and facts are current; a handover is
  better when the sources changed a lot, facts are stale, the work is unrelated, or the session was already compacted once.
- **Watch account limits** (5-hour and monthly): sessions fail when one is hit; tell H before starting work near a limit.
- **Speak as H on the bus:** `{{bin}} H post INF --to <role> "…"`; a ruling on a thread is `RUL -t T<id>`. A general ruling is an
  `INF` plus the next `R<n>` in `CONTEXT.md` and a matching line in each affected brief.
- **Relay outcomes to H** in a line or two; flag any session that deviates from H's instructions.

## Round-end consolidation

When a round (or a long stretch) ends and the start-up context has grown:
1. `{{bin}} H archive round-<n>` snapshots documents, bus and deliverables.
2. Merge `CONTEXT.md` rules into fewer, stable ids; put the old-to-new map under "Retired rules"; list judgement calls under
   "Check with H".
3. Rewrite `THREADS.md` from `{{bin}} H summary`: open items with current terms, settled outcomes that still constrain, nothing else.
4. Cut each brief to role, may-read/change, talks-to, rules-that-apply, "Now". Cut plans to what is not done yet.
5. Make the next round's first task "check the reduced context is enough".

## Where things stand ({{date}})

Replace this section at every handover: open threads and who holds each ball; sessions open and their ids; what H must still
decide; anything outside the bus (tickets, repositories, approvals).

## Gotchas

- A `RUL` needs `-t <thread>`; for a general ruling post an `INF` and write the rule in `CONTEXT.md`.
- A message to a busy session is queued and runs after its current turn.
- Role sessions read only their own sources; route cross-source questions through the owner (CONTEXT R2).
