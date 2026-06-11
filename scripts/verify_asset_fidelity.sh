#!/usr/bin/env bash
#
# Verifies the asset-fidelity guardrails added in response to the observability
# finding "Agent substitutes own UI components for user-provided image assets."
#
# The guardrail is documentation, so verification asserts the document exists
# and carries every rule a session needs to avoid substituting its own UI
# primitives for user-provided assets.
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

echo "Verifying asset-fidelity guardrails..."

# 1. The core artifact exists.
check_file "ASSET_FIDELITY.md"

# 2. The guideline covers each pillar of the fix.
check_contains "ASSET_FIDELITY.md" "Treat user-provided assets as canonical"
check_contains "ASSET_FIDELITY.md" "Record the asset-source constraint in the plan"
check_contains "ASSET_FIDELITY.md" "A correction is a hard constraint"
check_contains "ASSET_FIDELITY.md" "Substitution-drift checklist"

# 3. It names the concrete anti-patterns from the finding so they are
#    recognizable and forbidden by name.
for needle in "emoji" "catalog picker" "placeholder" "512"; do
  check_contains "ASSET_FIDELITY.md" "$needle"
done

echo
if [ "$FAILURES" -eq 0 ]; then
  echo "All asset-fidelity checks passed."
  exit 0
else
  echo "$FAILURES check(s) failed."
  exit 1
fi
