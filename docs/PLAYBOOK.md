# Playbook: running a negotiation, start to end

For H and for the facilitator. `P=<workspace>/bin/parley`.

## 0. Decide that it fits

See "When to use it" in the README. Write, in two lines, the goal ("a plan for X that B can implement on top of A") and the
reason a bus is needed ("A, B and the reference live in three repositories and nobody should read all three").

## 1. Set up (30 minutes)

1. `parley init ~/Projects/<topic>-bridge --project "<topic>" [--pack <pack>] --git`.
2. **Roles** in `parley.json`. Questions to answer:
   - Who owns each body of sources? That is a negotiator if the party makes decisions, a witness if it only answers.
   - Who will actually change things? That is the implementer; if nobody, delete the role.
   - Who reviews? Usually negotiators review each other, plus one silent `reviewer` on a different model.
   - Which phases? Keep the defaults for a bounded round; for an open-ended stream, run continuous mode and ignore phases.
3. **`CONTEXT.md`**: fill R1 (`$P H roles` prints the table), R2 (who must never read whose sources), R3 (the places the
   implementer may change), R7 (routing: who sends `REQ` to whom), R9 (precedence), then the domain rules. Be explicit: a rule
   that is vague will be argued about on the bus at a token per word.
4. **Permissions**: for each role, `$P H settings <role>` and save the output as `<start folder>/.claude/settings.local.json`
   (keep it out of git). The deny list is what makes "nobody changes anything" real.
5. **Shared tools**: if sessions will need a login or token refresh, add a `tools` entry and mention `parley <ME> tool <name>` in R4.
6. `git add -A && git commit`. From now on the facilitator commits after every change to the workspace.

## 2. Start

1. Start the **facilitator** in the workspace folder: "Read FACILITATOR.md, CONTEXT.md, THREADS.md, then run `$P H status`."
2. Start witnesses first: they get questions from the first minute. Then negotiators, then (later) the implementer.
   Each role session starts **in its own folder** with `$P H kickoff <role>` as the first message, plus a task sentence:
   - negotiators: "Post your P0 inventory, then enter the loop."
   - witnesses: "Post your inventory, then answer questions."
   - implementer: "Wait until `implementation-plan.md` exists, then build it."
3. The facilitator records each session's id in `FACILITATOR.md` ("Where things stand").

## 3. Watch and steer

- Watch: `$P H log --follow --short` in a terminal, `$P H status` (who is behind, who holds balls, FROZEN?), or `LEDGER.md`.
- Nudge: a session that finished a turn without starting `wait` is idle. Sessions do not notice bus posts on their own, so after
  a post that needs an answer the facilitator messages the session that holds the ball ("Continue the loop: `inbox`, handle your
  turns, then wait in the background").
- Steer: `$P H post INF --to '*' "note: X is out of scope this round"`. A message from H is binding. For a general rule, also
  add `R<n>` to `CONTEXT.md` and one line in each affected brief.
- Rule: `$P H threads --state disputed`, read both positions, then `$P H post RUL -t T7 "<ruling>"`. The facilitator prepares the
  decision for H (options, costs) but does not make it.
- Nudge a role that reads instead of delegating: "Delegate that reading to a subagent and keep the bus moving." Nudge verbose
  messages: "Compress: DSL only, 700 characters, refs instead of quotes."

## 4. Close a round

1. When negotiators close P1 the bus freezes; they finish open threads, close P2, write deliverables (P3), review each other (P4).
2. The reviewer (if any) is started now, not before: it reads deliverables and verifies them against sources.
3. `$P H compile` writes `output/FOR-HUMAN-REVIEW.md`: unclosed threads with their exchanges, each side's disputes, the
   reviews. H reads it, rules, and the rulings become rules in `CONTEXT.md`.
4. If implementation follows, the plan owner's `implementation-plan.md` goes to the implementer.

## 5. Hand over and continue

When context is filling up or the round is over:

1. H asks for **handovers**: "write your handover" to the roles that have state worth keeping.
2. The facilitator **checks** each (is it short, does it point to files instead of copying them, does it list the unwritten
   decisions?), commits it, and **archives** the session.
3. The facilitator runs the **round-end consolidation** (MODEL §6): `archive`, merge rules, rewrite `THREADS.md` from `summary`,
   trim briefs and plans, update `FACILITATOR.md` "Where things stand" (that file is the facilitator's own handover).
4. `$P H round <n>` if the next stretch is a numbered round; otherwise just start fresh role sessions as work appears.
5. Next round's first task, for every role: confirm the reduced context is enough; report gaps to the facilitator.

## 6. Troubleshooting

| Symptom | Fix |
|---|---|
| A session sits idle | it ended a turn without `wait`; message it: continue the loop |
| Two sessions wait on each other | `$P H threads --open` shows who holds each ball; `PING` or message that session |
| Endless back-and-forth | the CLI caps `ADJ` at 3; after that `ACC`, `REJ` or `DSP` |
| Messages too verbose | lower `limits.body_soft` / `body_hard` in `parley.json`; nudge to compress |
| An agent wants a new code | `code add`; read the *Emergent* table in `GLOSSARY.md` to decode it |
| Start over | `$P H reset --yes` moves `bus/`, `output/` and `LEDGER.md` to `archive/<timestamp>/` |
| Permission prompts on heredoc posts | approve once with "always allow", or pass the body as a quoted argument |
| A role needs a login | `$P <ME> tool <name>`; the human approves any browser step |
| A role was renamed | add the old id to `aliases` in `parley.json`; only the new id is written |
| Hashes or paths in documents go stale | do not put them in implementation plans; name files and members |
| Account limit reached mid-round | check usage before starting work; tell H when near a limit |

## 7. Facilitator checklist (every session turn)

- [ ] Read `status`; did anything stall (a ball held by a session that is idle)?
- [ ] After a role reports "done": verify the file, bus post or commit before telling H.
- [ ] Context of the role that just worked: past ~50%? suggest handover or compaction to H.
- [ ] Anything H decided in chat that is not yet a rule in `CONTEXT.md` and a line in the briefs?
- [ ] Workspace committed?
- [ ] `FACILITATOR.md` "Where things stand" still true?
