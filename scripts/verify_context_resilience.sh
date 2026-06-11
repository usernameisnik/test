#!/usr/bin/env bash
#
# Verifies the context-resilience guardrails added in response to the
# observability finding "Context overflow interrupts mid-implementation
# component integration."
#
# The guardrails are documentation + a checkpoint template, so verification
# asserts they exist and that the template carries every section a resuming
# session needs to recover mid-implementation state after compaction.
#
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FAILURES=0

pass() { printf '  ok   - %s\n' "$1"; }
fail() { printf '  FAIL - %s\n' "$1"; FAILURES=$((FAILURES + 1)); }

check_file() {
  if [ -f "$ROOT/$1" ]; then pass "$1 exists"; else fail "$1 is missing"; fi
}

# A required section is present if the file contains the given literal string.
check_contains() {
  local file="$1" needle="$2"
  if [ -f "$ROOT/$file" ] && grep -qF -- "$needle" "$ROOT/$file"; then
    pass "$file contains '$needle'"
  else
    fail "$file is missing required content '$needle'"
  fi
}

echo "Verifying context-resilience guardrails..."

# 1. The core artifacts exist.
check_file "CONTEXT_RESILIENCE.md"
check_file ".checkpoint.template.md"

# 2. The guidelines cover the durable-state rule and the resume protocol.
check_contains "CONTEXT_RESILIENCE.md" "never hold in-flight work only in context"
check_contains "CONTEXT_RESILIENCE.md" "Commit incrementally"
check_contains "CONTEXT_RESILIENCE.md" "Checkpoint before the budget runs out"
check_contains "CONTEXT_RESILIENCE.md" "Resume protocol"

# 3. The checkpoint template carries every section needed to resume
#    deterministically after compaction.
for section in "Unit in progress" "## Done" "## Remaining" "## Next step"; do
  check_contains ".checkpoint.template.md" "$section"
done

echo
if [ "$FAILURES" -eq 0 ]; then
  echo "All context-resilience checks passed."
  exit 0
else
  echo "$FAILURES check(s) failed."
  exit 1
fi
