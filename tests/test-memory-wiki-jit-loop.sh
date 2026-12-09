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
printf '%s\n' "$jit_out" | grep -q -- '--- Core Principles ---'
printf '%s\n' "$jit_out" | grep -q 'context/wiki/domains/booking-ui.md'
printf '%s\n' "$jit_out" | grep -q 'context/episodes/projects/team-memory/alice.md'
printf '%s\n' "$jit_out" | grep -q 'JIT Domain Playbook (booking-ui)'
printf '%s\n' "$jit_out" | grep -q 'JIT Episodic Memory (alice)'

search_out=$(./bin/memory-search --project team-memory --limit 2 'blocking modal')
printf '%s\n' "$search_out" | grep -q 'context/records/projects/team-memory/'
printf '%s\n' "$search_out" | grep -q 'blocking modal'
[ "$(printf '%s\n' "$search_out" | wc -l | tr -d ' ')" -le 2 ]
./bin/memory-run search --project team-memory --limit 1 'blocking modal' | grep -q 'blocking modal'

cat > context/records/legacy-case.md <<'LEGACY'
Legacy archive: dismiss blocking modal before submit.
LEGACY
./bin/memory-run search --limit 1 'Legacy archive' | grep -q 'context/records/legacy-case.md'

awk 'BEGIN { for (i=0; i<2000; i++) print "oversized playbook content" }' > context/wiki/domains/booking-ui.md
oversized_out=$(TEAM_MEMORY_PROJECT=team-memory ./bin/memory-run load --domain booking-ui --jit)
printf '%s\n' "$oversized_out" | grep -q 'JIT domain omitted (>16 KiB)'
! printf '%s\n' "$oversized_out" | grep -q 'oversized playbook content'
./bin/memory-wiki --project team-memory >/dev/null

for i in $(seq -w 1 21); do
  cat > "context/records/projects/team-memory/2026-01-01-synthetic-$i.md" <<RECORD
---
title: "Synthetic $i"
date: 2026-01-01
project: team-memory
member: alice
source_type: markdown
---
Synthetic archive case $i.
RECORD
done
./bin/memory-wiki --project team-memory >/dev/null
grep -q 'This project has 22 source record(s)' context/wiki/projects/team-memory/current-context.md
recent_count=$(sed -n '/^## Recent Source Records/,/^## Troubleshooting/p' context/wiki/projects/team-memory/current-context.md | grep -c '^- ')
[ "$recent_count" -eq 20 ]

./bin/memory-verify >/dev/null
