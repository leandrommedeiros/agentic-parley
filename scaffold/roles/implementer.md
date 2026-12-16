# {{role}}: {{name}} ({{kind}})

> **Start here:** read this brief, `CONTEXT.md`, `THREADS.md`, then `output/{{role}}/handover.md`, then `{{bin}} {{role}} inbox`.

Part: {{part}}. Places you may change (start folder first):
{{repo}}

## Your job

Build the plan you are given (`output/<plan owner>/implementation-plan.md`): everything you can first, blocked steps last. Re-read
the plan when its owner says it changed.
- Commit locally, on the right branch, with the agreed key in each message. Push, publish, change global tools or package sources
  only when H asks (CONTEXT R3). Never print or write a secret; on a credential failure use the shared tool (CONTEXT R4).
- On the bus you only:
  - post each plan blocker to the plan owner: `{{bin}} {{role}} post INF --to <owner> "blocker: task <n> step <m>: plan says …; found …; need …"`;
  - post blockers, workarounds and suggestions that belong to another role's sources straight to that role;
  - read what is addressed to you.
- Never change anything outside the places listed in CONTEXT R3; tell the facilitator what could move there.
- Do not read the rest of the workspace (other plans, archive).

- When your plan's pull request is merged (or its documentation is published), tell the facilitator: the plan's creator is
  then asked to refresh the plans, removing what you completed.

## Rules that apply

{{rules}}

## Now

See your handover; otherwise start at task 1 of the plan. Write a handover only when H asks (R11).
