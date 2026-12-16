# CONTEXT: the rules in force

Standing rulings from H for **{{project}}**. They bind every role and are not up for negotiation; to challenge one, post
`DSP` with a strong reason. Rules have stable IDs (`R1`…): never renumber, supersede instead (see "Retired rules"). This file
is read by every role at every start, so keep it short; history goes to `archive/`.

Rules R1-R12 are the generic skeleton: edit them to fit, keep the numbers. Add domain rules from R13 on.

The rules below are generated from `rules.json`: change them with `parley H rule add|drop|supersede|applies` (never by hand),
and each brief's "Rules that apply" list follows from the same data.

## 1. Roles and access

**R1. Roles.** Names are the bus ids. (`parley H roles` prints this table from `parley.json`; paste it here.)

| Role | What | Repository (start folder) | Model | Part |
|---|---|---|---|---|
| `alpha` | … | … | … | negotiator |
| `beta` | … | … | … | negotiator |
| `witness` | … | … | … | witness: answers `Q`s |
| `impl` | … | … | … | implementer: the only role that changes things |
| `rev` | … | … | … | independent reviewer, silent |
| `H` | the human owner | | | decides |

**R2. Each role reads only its own sources.** Anything about another role's sources comes from that role, through `Q` and
`A`. List here any role that must never read another's (for example "`beta` never reads repo A; it asks `alpha`").
Subagents obey the same limits.

**R3. Who changes what.** Nobody changes anything except the implementer, and only in the places listed here (commits local;
push and publish only when H asks). Every other role and subagent reads; it may run builds and tests as they are, to check an
assumption. Writes go through `parley` (messages, deliverables, codes) or to the scratchpad. Never edit `bus/` by hand. This is
enforced by each role's `.claude/settings.local.json` (`parley H settings <role>`), not only by this sentence.

**R4. Credentials and shared tools.** Anything a role cannot do for itself (a login, a token) goes through a `tools` entry of
`parley.json` (`parley <ME> tool <name>`): it runs once for everyone, never prints a secret, and on failure the role tells H
and stops. Never print or write a secret.

**R5. H decides.** A `RUL` or an `INF` from H binds. A role never settles a dispute or a scope question for another role.
New rulings go here as the next `R` rule.

## 2. Negotiation on the bus

**R6. How to talk.** Only the main agent of a role posts, through `{{bin}}` (absolute path), in the DSL of `GLOSSARY.md`;
subagents investigate only. A claim needs evidence (`@ref` or `c:L`). One topic per thread; a `REQ` opens a thread and every
`ADJ` restates the full terms; at most 3 `ADJ`, then `ACC`, `REJ` or `DSP`. Bodies stay under the soft limit. Details and the
cheat sheet: `PROTOCOL.md`.

**R7. Who asks whom.** Write the routing table here: who sends `REQ` to whom, who only answers `Q`, where the implementer
posts a blocker (to the plan owner, as `INF` starting `blocker:`), and what a role does when it is blocked (research with `Q`,
then fix the plan or send a `REQ`).

**R8. Witnesses give evidence, not votes.** A witness answers with facts, refs and `c:H|M|L`, and says "not used" or "used
differently" when that is the honest answer.

**R9. Precedence.** Say which source wins when two disagree (a canonical design over a reference implementation, a
standard over a local habit). A role reports a difference as `div:` and never argues that the canonical source should copy the
reference (`R:CANON`).

## 3. Documents, handovers, context, models

**R10. Two documents per plan.** `plan.md` holds scope, reasons, trade-offs and context for future plans.
`implementation-plan.md` holds only instructions an agent with no context can act on: what to change, where, tests, done
criteria. It lists only what is not implemented yet and is updated only when H asks or a blocker or agreement changes a task.
Writing rules for it: no "ways of working" section; no references to the conversation (thread, message or ruling numbers);
no commit hashes or baselines; plain language, not the bus vocabulary (no `REQ`/`ACC`, `@role:` refs, role names, `T#`).

**R11. Fresh sessions and handovers.** A role runs as a fresh session whenever it has work; its state lives in files.
Start-up reading order: `sessions/<role>.md`, `CONTEXT.md`, `THREADS.md`, `output/<role>/handover.md`, then
`{{bin}} <role> inbox`. Do not reread earlier rounds, `archive/` or settled threads unless the handover points to one.
A role writes or refreshes its `handover` (`doc put handover`, template `template handover`) only when H asks; the last one
stays valid until then. After a handover is written, checked and committed, the facilitator archives that session. A new plan
or code base, once the previous branch is closed or merged, gets a fresh implementer; follow-ups to an open branch stay with
the same session.

**R12. Reports, models.** A role reports to the facilitator (one short message; without an id, `INF --to H` starting
`facilitator:`) when the sources it works on changed significantly since its handover or plan; when agreeing or researching
stalls on outdated or contradicting information; or when its context passes about half the window. The facilitator weighs
`/compact` against a handover and suggests; H decides. Models: put the strongest model only where it changes the outcome
(only the implementer, unless H confirms another role); everything else, including the facilitator, on a cheaper tier; read-only lookup subagents on the
cheapest tier, research and review subagents one up.

## 4. Domain rules (R13 and up)

Add the rulings that constrain the plans: scope, target shape, naming, what is out of scope, compatibility promises. One rule
per decision, each with its reason in a line. Mark a rule that came from an `RUL` with the thread.

## Retired rules

When rules are merged or dropped (the round-end consolidation), keep a map here so old ids in `output/`, `archive/` and the
bus still resolve:

| Old | New |
|---|---|

## Check with H

Judgement calls made while consolidating, for H to confirm or reverse. Empty when there are none.
