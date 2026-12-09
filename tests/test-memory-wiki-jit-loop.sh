#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
TMP=$(mktemp -d "${TEAM_MEMORY_TEST_ROOT:-/tmp}/jit-loop.XXXXXX")
trap 'rm -rf "$TMP"' EXIT

"$ROOT/bin/memory-init" "$TMP/repo" >/dev/null
cd "$TMP/repo"

git init -q
git config user.name "Test User"
git config user.email "test@example.com"
git remote add origin "https://github.com/acme/team-memory.git"

cat > .github/team-memory-members.yml <<'YAML'
members:
  - alice
YAML

mkdir -p context/episodes/projects/team-memory
cat > context/episodes/projects/team-memory/alice.md <<'EP'
# Episodic Preferences: alice

- Prefers concise Korean status updates.
- Default branch target for prototypes: main.
EP

cat > "$TMP/trace.md" <<'TRACE'
Encountered popup blocking submit button in headless checkout flow; dismiss modal before retry.
TRACE

record_path=$(./bin/memory-ingest \
  --project team-memory \
  --member alice \
  --source-type failure-trace \
  --domain booking-ui \
  --rule "Dismiss blocking modal before retrying submit" \
  --title "Modal blocks submit" \
  "$TMP/trace.md")

test -f "$record_path"
grep -q '^source_type: failure-trace$' "$record_path"
grep -q '^domain: booking-ui$' "$record_path"

./bin/memory-wiki --project team-memory >/dev/null

grep -q '## Troubleshooting & Edge Cases' context/wiki/projects/team-memory/current-context.md
grep -q 'Dismiss blocking modal before retrying submit' context/wiki/projects/team-memory/current-context.md
test -f context/wiki/domains/booking-ui.md
grep -q 'Dismiss blocking modal before retrying submit' context/wiki/domains/booking-ui.md

jit_out=$(TEAM_MEMORY_PROJECT=team-memory ./bin/memory-load --domain booking-ui --member alice --jit)
printf '%s\n' "$jit_out" | grep -q 'context/wiki/domains/booking-ui.md'
printf '%s\n' "$jit_out" | grep -q 'context/episodes/projects/team-memory/alice.md'
printf '%s\n' "$jit_out" | grep -q 'JIT Domain Playbook (booking-ui)'
printf '%s\n' "$jit_out" | grep -q 'JIT Episodic Memory (alice)'

./bin/memory-verify >/dev/null
