# Team Memory Agent Notes (Constitution & Routing Index)

Keep this root file slim. Store durable source records in `context/records/`,
synthesized domain playbooks in `context/wiki/domains/`, project summaries in
`context/wiki/projects/`, and user/session episodic preferences in
`context/episodes/projects/`.

## Constitutional Sensors (Enforced in Code)

- Secret/PII scan, allowlist checks, citation checks, and `misc` project block
  are enforced by `bin/memory-verify` and `bin/memory-secret-scan`.
- Never write to external messengers (`bin/memory-share-plan`) before explicit
  human approval.
- Do not store secrets, tokens, passwords, `.env` values, private keys, or
  customer PII.
- If project resolution fails, ask which project applies; never default to `misc`.

## Just-in-Time Routing Workflow

1. Load scoped context before work: `bin/memory-load [--domain <domain>] [--member <github>] [--jit]`.
   The optional `context/policies/agent-core.md` is the short always-loaded layer.
   Use `bin/memory-search [--project <project>] "keyword"` to find cases without loading the archive.
2. Record work or failure traces: `bin/memory-ingest --source-type <type> [--domain <domain>] [--rule <rule>]`.
3. Compile rules & domain playbooks: `bin/memory-wiki`.
4. Run code sensors before sync/share: `bin/memory-verify`.
5. Inspect or sync: `bin/memory-status`, `bin/memory-sync --project <project> --member <github>`.
