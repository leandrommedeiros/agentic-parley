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
3. The facilitator records each session's id with `$P H session <role> --id local_… --model <m> --state running` (and its own
   as `session facilitator`). `status` shows the registry; `post` prints a `nudge:` line with the id of the role that now holds
   the ball; roles read the facilitator's id with `$P <ME> whoami`. Parley only stores the ids; sending messages and archiving
   stay in the harness.

### The implementer stop (model selection)

The implementer is the one role worth the strongest model, and a session's model is chosen when it starts or switched by H
afterwards. So a **fresh implementer stops before it does anything**:

1. The facilitator starts it with `$P H kickoff impl --fresh` (or `"fresh_stop": true` on the role in `parley.json`, which the
   scaffold sets for the implementer). The prompt ends with the stop paragraph.
2. The implementer reads its brief, `CONTEXT.md`, `THREADS.md` and handover, posts nothing, changes nothing, and replies with
   only `ready`.
3. H switches the session to the higher model (and the facilitator records it: `session impl --model …`).
4. The facilitator messages `proceed`; only then does the implementer start the task.

### Which model for which role

Only the implementer runs the stronger model; negotiators, witnesses, the reviewer and the facilitator run the cheaper tier,
and read-only lookup subagents the cheapest, unless H confirms otherwise for a specific role. The facilitator never upgrades a
role by itself: it asks H, and records the answer in CONTEXT (the models rule) so it is not asked again.

### Fresh implementer or the same one?

- **A new plan, or a different code base, once the previous branch is closed or merged**: start a **fresh** implementer (with
  the stop above). Its context then holds only the new plan, and the old one is archived (see "Handovers and archiving").
- **Follow-ups and corrections to a branch that is still open** (review comments, a fix to the same plan, a changed task): stay
  with the **same** session, which already holds the code and the reasoning, and message it. Do not start a new one for these.
- When in doubt, ask whether the new work touches the branch the current session has open.

### When an implementer is done: nudge the plan's creator

An implementation plan is finished only when its result has landed: the pull request is **merged**, or, for documentation
published on a platform (a wiki, a ticket tracker), it is **published**. At that point the facilitator nudges the role that
wrote the plan (the negotiator who owns `implementation-plan.md`) to pull the latest sources, check the plan against them, and
**refresh its plans, removing the completed work**, so the next implementer never reads finished tasks. Merged is the trigger,
not "committed" or "pull request opened": a plan whose branch is still open stays as it is. If the plan's creator is
archived, start a fresh one with its handover for this one task. The implementer is archived at the same time (see above).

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
3. `$P H compile` writes `output/FOR-HUMAN-REVIEW.md`, the one file for H in the root of `output/`: section 0 is the
   facilitator's own list of what only H can decide or do (between `facilitator:start/end` markers, kept by every recompile; the
   facilitator rebuilds it each round and deletes items as H settles them), then unclosed threads with their exchanges, each
   side's disputes, the reviews. H reads it, rules, and the rulings become rules in `CONTEXT.md`.
4. If implementation follows, the plan owner's `implementation-plan.md` goes to the implementer.

## 5. Hand over, archive, retire

### Handovers

A handover is a role's note to its own replacement. The rules:

1. **Only when H asks** ("write your handover", for roles with state worth keeping). Nobody writes one unprompted; the last one
   stays valid until H asks again.
2. **The role writes it itself**, from the template: `$P H handover <role>` prints the request to send; the role runs
   `$P <role> template handover`, fills it in, and saves it with `$P <role> doc put handover` (stdin or `--file`; never a direct
   file write). `doc put` lints the headings and the size, and appends the bus message id and the git head of each repository
   in the role's `repo` list, so a reader can see how old its facts are.
3. **The facilitator checks it**: short, points to files and thread ids instead of copying them, lists the decisions that are not
   written down elsewhere, ends with a next step, no lint warnings it should have fixed.
4. **Commit** the workspace with the handover in it.
5. **Archive the session without asking** H again: H's request for the handover already covers it. `$P H retire <role>` checks
   that the handover is newer than the role's last post, records the session as `archived`, and prints the commit message.

### Archiving finished sessions

A session that has finished its work, written its handover, or been replaced is archived so the sidebar and the usage stay
small. "Finished" for an implementer means its plan has landed (the pull request is merged, or the documentation published),
never that a turn ended or a PR was opened: while the branch is open (review comments, CI, H's extra requests) the same
implementer keeps it, and additions go on that branch, folded or ordered before the release bumps. Versions already merged and
published are immutable, so later changes are a new plan: a new branch, new bumps and, by the rule above, a fresh implementer.
Other reasons to archive an implementer: it is replaced for a new plan or code base after a merge, or its context is past about
half the window and H asked for a handover. Two cases: when the app offers auto-archiving of finished sessions, leave it on for role sessions (their state is in files,
not in the conversation); otherwise the facilitator archives by hand as soon as the step above is done, and may need a second
call if the first reports the session busy. Either way, record it: `$P H session <role> --state archived` (done by `retire`).
Never archive a session that still holds the ball on an open thread: close or hand over the thread first.

### Retiring a role

A role that is no longer needed (typically a silent reviewer whose review is finished) leaves cleanly:

1. `$P H retire <role> --remove`. It refuses while the role holds a ball (resolve the threads, or `$P H close T<n> "reason"`),
   checks the handover if the role ever posted (`--no-handover` for a role that only read), marks the session archived, moves
   `sessions/<role>.md` to `archive/retired/<role>-<date>/brief.md` and `output/<role>/` next to it, and removes the role from
   `parley.json` (`participants`, `review_pairs`, `aliases`). Its old messages stay in the log.
2. By hand: its row in CONTEXT R1 (`$P H roles` prints the table), rules or briefs that name it (`$P H lint-refs`), its
   `settings.local.json` in its start folder; archive the session in the app.
3. Commit with the message `retire` printed.

### Round-end consolidation and continuing

1. The facilitator runs the **round-end consolidation** (MODEL §6): `archive`, merge rules (`rule drop`/`supersede` keep stubs
   so old citations resolve), rewrite the generated part of `THREADS.md` with `$P H summary --write`, trim briefs and plans,
   update `FACILITATOR.md` "Where things stand".
2. `$P H lint-refs` and `$P H doctor` before committing: unknown or superseded ids, template drift, stale tasks.
3. `$P H round <n>` if the next stretch is a numbered round; for continuous work set `"mode": "continuous"` in `parley.json`
   instead (no phases, `round` needs `--force`) and just start fresh role sessions as work appears.
4. Next round's first task, for every role: confirm the reduced context is enough; report gaps to the facilitator.

## 5b. Keep the files honest

- **Rules** live in `rules.json`; `CONTEXT.md` is generated from it (`$P H rule add|drop|supersede`, `rule render`). A new
  rule is one command, not an edit of `CONTEXT.md` plus a line in each brief: briefs and kickoffs print "Rules that apply" from
  each rule's `applies_to`. Existing workspaces migrate with `$P H rule import`.
- **Briefs** do not carry a hand-written "Now": `brief` builds it from the threads the role holds, its handover's next step and
  the `THREADS.md` lines that name it. `kickoff --task "…"` overrides a stale `task` for one start.
- **Threads**: `$P H threads --stale 3` lists open threads nobody touched for three days; `close T<n> "reason"` removes a dead
  one from the ledger without a bus message. `LEDGER.md` is compact (open items in full, settled ones a line each); `ledger
  --full` prints everything.
- **Messages**: over the soft limit `post` refuses unless `--long`; `measure` counts like `post`; `status` shows who is over
  the limit and who posts `REQ`/`ADJ`/`REJ` without evidence.

## 6. Troubleshooting

| Symptom | Fix |
|---|---|
| A session sits idle | it ended a turn without `wait`; message it: continue the loop |
| Two sessions wait on each other | `$P H threads --open` shows who holds each ball; `PING` or message that session |
| Endless back-and-forth | the CLI caps `ADJ` at 3; after that `ACC`, `REJ` or `DSP` |
| Messages too verbose | `post` already refuses over `body_soft` without `--long`; nudge to compress; lower the limits or set `soft_enforce: false` |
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
- [ ] `threads --stale 3`: a thread nobody has touched? Nudge the ball holder or `close` it.
- [ ] A session finished or handed over: archived and recorded (`session`/`retire`)?
- [ ] Workspace committed (after `lint-refs` and `doctor` when rules or templates changed)?
- [ ] `FACILITATOR.md` "Where things stand" still true?
