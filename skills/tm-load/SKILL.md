---
name: tm-load
description: Load project memory, domain playbooks, and episodic preferences just-in-time for the current repository.
---

# tm-load

Load the smallest useful project memory before related work.

Run:

```bash
bin/memory-load
```

For Just-in-Time (JIT) injection of a specific domain playbook and member
episodic memory:

```bash
bin/memory-search "task keyword"
bin/memory-load --domain <domain-slug> --member <github> --jit
```

Then read the listed project registry, current wiki, domain playbook, episodic
file, and recent source records. If project resolution fails, ask which project
applies instead of silently using `misc`.
`memory-load` inlines the short core policy when present and limits oversized
domain or episode files; inspect a large file selectively rather than loading
it wholesale. On Termux, use `bin/memory-run load` or `bin/memory-run search`.

For a fuller preflight view, run:

```bash
bin/memory-status
```

When browsing context in the Codex app would help, create or refresh the local
mirror:

```bash
bin/memory-link-context --project <project>
```

Read in this order:

- `context/registry/projects/<project>.yml`
- repository and messenger registry entries for the project
- `context/wiki/projects/<project>/current-context.md`
- `context/wiki/domains/<domain>.md` (only for the active domain)
- `context/episodes/projects/<project>/<member>.md` (if present)
- recent or keyword-matched records under `context/records/projects/<project>/`

Files under `team-memory-context/<project>/` are live symlinks to the original
team memory context. Treat them as editable source paths, not detached copies.
