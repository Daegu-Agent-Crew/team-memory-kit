---
name: tm-wiki
description: Regenerate citation-backed project wiki files and modular domain playbooks from source records.
---

# tm-wiki

Run:

```bash
bin/memory-wiki --project <project>
bin/memory-verify
```

`bin/memory-wiki` synthesizes:
- `context/wiki/projects/<project>/current-context.md` (including `## Troubleshooting & Edge Cases` from `failure-trace` records)
- `context/wiki/domains/<domain>.md` modular playbooks for any records tagged with `--domain`

Wiki is not raw transcript storage. Keep it short enough for future agent
sessions to load, and cite source records with:

```markdown
[source: context/records/projects/<project>/<file>.md]
```

If records disagree, preserve the conflict instead of smoothing it away.
