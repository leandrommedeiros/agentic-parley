# Reviewer home folder

Start the independent reviewer session (`rev`) in this folder. Give its `.claude/settings.local.json` read access to every
codebase under review (`parley H settings rev`, then add the `Read(...)` lines) and the read-only denies. Its brief:
`{{bin}} rev brief`. Output: `output/rev/review-of-ALL.md`.
