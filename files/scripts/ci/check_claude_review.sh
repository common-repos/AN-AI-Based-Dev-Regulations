#!/usr/bin/env bash
# Fails unless Claude posted its review summary on a pull request since a given
# time. A green claude-review must mean that a review happened.
#
# Usage: check_claude_review.sh <owner/repo> <pr> <since, ISO 8601 UTC>
set -euo pipefail

repo="$1"
pr="$2"
since="$3"

count=$(gh api "repos/$repo/issues/$pr/comments?since=$since&per_page=100" |
  jq --arg since "$since" '[.[]
    | select(.user.login == "claude[bot]")
    | select(.created_at >= $since)
    | select(.body | startswith("## Claude review"))] | length')

if [ "$count" -eq 0 ]; then
  # The action runs only the workflow file that is on main, so it skips a pull
  # request that edits it. That is expected, and no reason to fail.
  if gh api "repos/$repo/pulls/$pr/files?per_page=100" |
    jq -e 'any(.[]; .filename == ".github/workflows/claude-review.yml")' >/dev/null; then
    echo "::warning::No Claude review: this pull request edits the review workflow itself."
    exit 0
  fi
  echo "::error::Claude posted no review on this pull request. This says nothing about the code: run /code-review on the branch, or re-run this job."
  exit 1
fi
echo "Claude's review is on the pull request."
