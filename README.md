# parley

A small, file-based message bus and a set of working rules that let several Claude Code sessions, each holding a different
codebase or body of knowledge, **negotiate an agreement and produce a plan without anyone copy-pasting between them**, with a
human in charge.

It was extracted from a bridge that ran thirteen rounds of a real multi-repository negotiation (close to 400 messages, six roles, plans
handed to an implementer). What survived those rounds is here: the roles, the turn-taking state machine, the evidence and
reading rules, the handover and archiving discipline. The domain that produced it (a .NET toolkit revamp) is gone; what is left
fits any "several parties, separate contexts, one outcome" problem.

```
                          ┌──────────── H (human) ────────────┐
                          │ rules, steers, decides rounds     │
                          └───────┬───────────────────────────┘
                                  │ acts for H
                          ┌───────▼───────┐   starts / nudges / archives sessions,
                          │  facilitator  │   watches context and usage, keeps the rules current
                          └───────┬───────┘
        ┌──────────── bus (bus/messages.jsonl, one CLI) ────────────────┐
        │                                                               │
 negotiator A ◀── REQ / ADJ / ACC / REJ / DSP ──▶ negotiator B     witnesses (answer Q with evidence)
        │                                                               │
        └──▶ agreements · plan · implementation-plan · disputes ◀───────┘
                                  │
              reviewer (silent, independent)  ·  implementer (the only one who changes things)
```

## When to use it

Use it when **all** of these hold:

- two or more parties own different sources (repositories, documents, systems) and none should read everything;
- the result is a decision or a plan (an API shape, a migration, a contract, a rewrite), not just an answer;
- the parties will disagree and the disagreement must be settled with evidence, then by a human;
- the work outlives one context window.

Do not use it for work one session can do alone, or where the parties never disagree (use plain subagents).

## Quick start

```bash
git clone <this repo> ~/Projects/parley          # or keep it where it is
~/Projects/parley/bin/parley init ~/Projects/my-topic-bridge --project "my topic" --pack software-change --git
cd ~/Projects/my-topic-bridge
```

1. Edit `parley.json`: the roles (`kind` is `negotiator`, `witness`, `implementer`, `reviewer`), their start folders, the
   review pairs. Add roles with `bin/parley H role add ID --kind witness --repo /path`.
2. Edit `CONTEXT.md`: fill the generic skeleton R1-R12 and add the domain rules from R13.
3. For every role: `bin/parley H settings <role>` prints the `.claude/settings.local.json` snippet for its start folder. It
   allows the CLI and takes away edits, so "nobody changes anything except the implementer" is enforced by the tool, not by hope.
4. Start the facilitator (a Claude session in the workspace, reading `FACILITATOR.md`). It starts each role with
   `bin/parley H kickoff <role>` as the first prompt.
5. Watch: `bin/parley H log --follow --short`, `bin/parley H status`, or open `LEDGER.md`. Steer with
   `bin/parley H post INF --to '*' "…"`; settle disputes with `bin/parley H post RUL -t T7 "…"`.

Then read [docs/PLAYBOOK.md](docs/PLAYBOOK.md) (how to run it, start to end) and [docs/MODEL.md](docs/MODEL.md) (why it is built
this way).

## What is in the box

| Path | What |
|---|---|
| `bin/parley` | the CLI (Python 3, standard library only): bus, threads, phases, deliverables, shared tools, workspace tooling |
| `scaffold/` | what `parley init` copies: `parley.json`, `CONTEXT.md`, `PROTOCOL.md`, `GLOSSARY.md`, `FACILITATOR.md`, `THREADS.md`, `templates/`, `reviewer/` |
| `scaffold/roles/` | one brief per role kind, filled in per role by `init` and `role add` |
| `packs/` | optional glossary packs merged by `init --pack` (`software-change`: change kinds and reason codes for code negotiations) |
| `examples/` | role layouts for three different problems |
| `docs/MODEL.md` | the pattern: roles, rights, state machine, phases, documents, handover and archiving rules |
| `docs/PLAYBOOK.md` | a run, step by step, for H and the facilitator |
| `docs/LESSONS.md` | what thirteen rounds taught, including what to avoid |
| `tests/smoke.sh` | end-to-end test: scaffolds a workspace and walks a negotiation through every phase |

## The design in six lines

1. **A CLI over a shared folder**, not a server: every session already has a shell; the log is an append-only `jsonl` you can
   read, grep and replay. One permission rule per workspace covers it.
2. **Waiting costs nothing**: `parley <ME> wait` blocks in the background and wakes the session when something arrives.
3. **Threads with a state machine**: state and ball holder come from the log; the CLI refuses illegal moves (out of turn, a `REJ`
   without a reason, a fourth counter-proposal, new requests after the freeze).
4. **A terse DSL** on the bus, plain English only in deliverables; evidence (`@role:path:line`) or an honest `c:L` on every claim.
5. **Reading and writing boundaries**: each role reads only its own sources and asks the owner; only the implementer changes
   anything; only the main agent of a role posts, subagents investigate.
6. **State lives in files, sessions are disposable**: rules (`CONTEXT.md`), threads summary (`THREADS.md`), briefs, handovers.
   A fresh session reads five short files and is productive.

## Commands

`parley help` lists everything. For roles: `brief`, `inbox`, `wait`, `post` (`--long` over the soft limit), `measure`, `threads`
(`--stale`, `--json`), `thread`, `status`, `phase`, `doc put|get|diff|patch`, `code add`, `glossary`, `template`, `tool`, `whoami`.
For H and the facilitator: `compile`, `summary [--write]`, `ledger [--full]`, `close`, `roles`, `role add`, `rule …`, `lint-refs`,
`doctor`, `settings`, `kickoff [--fresh] [--task]`, `session`, `handover`, `retire [--remove]`, `archive`, `round`, `reset`,
`log --follow`. A workspace can set `"mode": "continuous"` (no rounds or phases). `--force` on `post` and `phase` skips the turn, freeze and exit checks; it
exists for H.

## Working practices the tool supports

- **Handovers** only when H asks; the role writes its own (`handover` prints the request, `doc put handover` stamps repository
  heads), the facilitator checks and commits it, then archives the session without asking (`retire`).
- **Auto-archive**: finished and handed-over role sessions are archived (by the app's setting, or by hand) and recorded.
- **One file for H**: `compile` writes `output/FOR-HUMAN-REVIEW.md`; its section 0 is the facilitator's list of what waits on H, kept across recompiles and cleaned as H settles items.
- **Fresh implementer stop**: `kickoff --fresh` makes a new implementer reply only `ready` and wait for `proceed`, so H can
  switch its model first.
- **Fresh implementer per new plan or code base** once the previous branch is closed or merged; follow-ups to an open branch
  stay with the same session.
- **Implementer done = landed**: once the pull request is merged (or documentation is published), the facilitator nudges the
  plan's creator to pull the latest and refresh its plans, removing completed work.
- **Only the implementer runs the stronger model**; every other role and the facilitator the cheaper one, unless H confirms.
- **Retire a role cleanly** (`retire --remove`): brief and output to `archive/retired/`, removed from `parley.json`.
- **Rules are data** (`rules.json` generates `CONTEXT.md` and each brief's rule list); `lint-refs` and `doctor` catch stale ids and
  template drift.

[docs/PLAYBOOK.md](docs/PLAYBOOK.md) has each of these step by step.

## Requirements

Python 3.8+, a Unix-like system (`fcntl` locking), and Claude Code sessions with a shell. Run `tests/smoke.sh` to check an install.
