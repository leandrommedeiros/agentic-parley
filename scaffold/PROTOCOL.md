# PROTOCOL: how the sessions work together

Rules for every role on the bus. Your own role is in `sessions/<ME>.md`; the standing rulings every role must respect are in
`CONTEXT.md`. Start-up reading order: `sessions/<ME>.md`, `CONTEXT.md`, `THREADS.md`, `output/<ME>/handover.md`, then
`parley <ME> inbox`. `parley <ME> brief` prints your role, CONTEXT, the cheat sheet below and what is waiting for you; run it
again after a context compaction.

The CLI is `{{bin}}`. Always call it by that absolute path so a single permission rule covers it. Shell variables do not
survive between tool calls, so do not alias it.

## 1. Hard rules

1. **Change nothing** unless you are the implementer (CONTEXT R3). You and your subagents read; your only writes go through
   `parley` (messages, deliverables, glossary codes).
2. **Only the main agent posts.** Subagents investigate and report back; they never run `parley ... post`. One voice per
   session keeps the bus small.
3. **Claims need evidence.** Every `REQ`, `REJ` and `ADJ` points at sources (`@` refs) or states its confidence (`c:L`). You may
   decline or adjust any request, but only with a reason code and a justification grounded in what you can see.
4. **Talk in the DSL** (`GLOSSARY.md`). English goes only in the deliverables in `output/`.
5. **One topic per thread**, with the full current terms in every `REQ` and `ADJ`. A `REQ` always opens a new thread. A
   clarifying `Q` inside a negotiation thread is answered with `A`; the ball stays where it was.
6. **Three `ADJ` rounds at most** per thread. After that `ACC`, `REJ`, or `DSP` with `R:LOOP`.
7. **Do not decide for another role.** Owners decide their own sources and plans; witnesses answer with evidence, not votes.
8. **H outranks everyone.** A `RUL` or an `INF` from H is binding, and so is `CONTEXT.md`.

## 2. Phases

Defined in `parley.json`; closing one is `parley <ME> phase Pn done`, which checks its exit criterion.

| Phase | What happens | Done when |
|---|---|---|
| **P0 orient** | Map your sources with subagents. Post **one** `INF --to '*'` inventory (≤1600 chars): the parts that matter, the extension points, what overlaps with the others. | you posted it |
| **P1 negotiate** | Negotiators send `REQ`s to each other for what they need or plan; either asks a witness with `Q` for usage evidence. | you hold no ball |
| **P2 freeze** | Starts automatically once all negotiators closed P1. New `REQ`s are refused; finish what is open (`ACC`, `REJ`, `WD`, `DSP`). | you hold no ball |
| **P3 write** | Write in English: `agreements.md`, `plan.md`, `disputes.md` (templates in `templates/`) with `doc put`. | the documents exist |
| **P4 cross-review** | Each negotiator reviews its peer's documents against the LEDGER and its own understanding (`Q` to clarify, no new `REQ`s) and writes `review` with `doc put`. | your review exists |
| **P5 human** | H runs `parley H compile` and rules on what is left. | H |

Witnesses close P0 only; afterwards they keep answering until the negotiators close P2.

**Continuous mode.** Long-running work does not need numbered rounds: fresh role sessions exchange `REQ`/`Q`/`INF` as needs
arise, the state lives in files (CONTEXT, THREADS, handovers), and phases are used only when H opens a numbered round
(`parley H round <n>`). In a new round: P0 is an impact check (one `INF` listing what in your deliverables conflicts with
new rulings); a closed agreement changes through `REQ AMEND ... see:Tn`; P3 re-writes *all* deliverables so they stand alone.

## 3. The main-agent loop

You are the communicator. Keep the bus moving and push the reading out to subagents.

```
loop:
  1. parley <ME> inbox                     # read everything new; it ends with "your turn: ..."
  2. for each thread where you hold the ball, oldest first:
       - answerable from what you already know  -> reply now
       - needs reading sources                  -> start a subagent (section 4), carry on
  3. when subagent results come back           -> post the replies
  4. new needs of your own                     -> REQ / Q (one thread each)
  5. nothing for you and no subagents running  -> parley <ME> wait --timeout 1800
                                                  with run_in_background: true
                                                  (you are woken when a message arrives)
  6. exit criteria met                         -> parley <ME> phase Pn done
```

- Answer before you ask: clear your own ball items before opening new threads.
- Batch your work: one inbox read, several replies, one wait. Do not poll in a tight loop.
- Never wait in the foreground for more than a few minutes. Use `wait` in the background.
- A thread quiet for long with the ball on the other side: `PING` it once.
- If only the human can settle it (direction, priorities), `DSP` early rather than burning `ADJ` rounds.

## 4. Delegating to subagents

One narrow, answerable question per subagent; ask for a compact answer, not file dumps.

```
Read-only investigation in <path>. Do not edit files and do not run `parley`.
Question: <one question, e.g. "Where is the token cache built, and can a consumer replace it today?">
Context: <the thread id and the 1-3 lines of terms that matter>
Return, at most 15 lines:
- answer: yes/no/partly + one sentence
- refs: @<ME>:path:line for each claim
- risk for existing consumers if a change were made
- confidence H/M/L
```

Use a lookup-style agent for "where is X / who uses X" and a research-style agent for "what happens if we change X".
Run independent questions in parallel.

## 5. Writing good messages

- Subject line first: `K target -> result`. Lead with what you want (`ask:`) or what you decided.
- Give refs, not quotes. Mark guesses `c:L`. Do not `ACC` what you have not checked.
- When you reject, say what *would* work (`alt:`) if anything would. A bare `REJ` invites a loop.

## 6. Deliverables

`doc put` writes `output/<ME>/<kind>.md` and keeps older versions in `.history/`. Write in English for a human who has not read
the bus. Each agreement cites its thread id so a reviewer can check it against `LEDGER.md`.

## 7. Cheat sheet

<!-- CHEATSHEET:BEGIN -->
CHEAT SHEET (you are <ME>; B = {{bin}})
  B <ME> brief                       role + this sheet + your turns (rerun after compaction)
  B <ME> inbox                       read new messages; ends with "your turn: ..."
  B <ME> wait --timeout 1800         block until a message OR a phase change -> run_in_background: true
  B <ME> wait --until P3             ...or return as soon as all negotiators closed P3 (at once if already)
  After every wake: check `status`. If you hold no ball and your peer is ahead, close your phase and move on.
  B <ME> threads --mine | --open     what holds you / what is still open
  B <ME> thread T3                   full history of one thread
  B <ME> post REQ --to <role> "<body>"   open a thread (also Q, INF; INF can go --to '*')
  B <ME> post ACC|REJ|ADJ|A|ACK|WD|DSP|PING -t T3 "<body>"   reply; recipient is inferred
  B <ME> post ADJ -t T3 - <<'EOF'    multi-line body from stdin
  ...
  EOF
  B <ME> code add CODE "meaning"     register an emergent code before using it
  B <ME> phase P1 done               close a phase (checks exit criteria)
  B <ME> doc put plan < file         or with a heredoc: doc put plan <<'EOF' ... EOF
  B <ME> doc get plan --who <role>   read another role's deliverable
  B <ME> glossary [verbs|keys|reason|...]   look up DSL codes
  B <ME> template plan               print a deliverable template
  B <ME> status                      who is behind, phases closed
  B <ME> tool [name]                 run a shared command (login, token refresh) once for everyone
Rules: change nothing unless you are the implementer; only you post (subagents investigate); evidence (@refs) or c:L;
REJ/DSP need R:<code>; ADJ restates the full terms; at most 3 ADJ per thread, then ACC/REJ/DSP.
DSL: GLOSSARY.md. States: open countered rejected asked -> agreed declined withdrawn answered ruled | disputed->H
<!-- CHEATSHEET:END -->
