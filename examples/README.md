# Examples

Role layouts for three different problems. Copy the JSON into a workspace's `parley.json` (keep `project`), then
`parley H role brief <id>` for each role to regenerate its brief.

| File | Problem | Shape |
|---|---|---|
| `library-extension.json` | a downstream team needs extension points in an upstream library, then builds on it (the original use) | 2 negotiators, 2 witnesses, implementer, reviewer |
| `api-contract.json` | two services agree an API contract and a migration plan | 2 negotiators, 1 witness (the current consumer), no implementer |
| `migration-plan.json` | one team plans a migration off a legacy system that three other teams depend on | 1 negotiator, 3 witnesses, implementer, reviewer |
