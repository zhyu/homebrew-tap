#!/usr/bin/env bash
# Rebase the current commit onto origin/main and push it. Fetch and push are
# retried; a rebase conflict needs a person and fails at once.
set -euo pipefail

for delay in ${PUSH_MAIN_DELAYS:-5 15 30} last; do
  if git fetch origin main; then
    if ! git rebase origin/main; then
      git rebase --abort || true
      echo "Formula update conflicts with origin/main." >&2
      exit 1
    fi
    if git push origin HEAD:main; then
      exit 0
    fi
  fi
  if [[ "$delay" != last ]]; then
    echo "Fetch or push failed, retrying in ${delay}s" >&2
    sleep "$delay"
  fi
done
echo "Failed to update the tap." >&2
exit 1
