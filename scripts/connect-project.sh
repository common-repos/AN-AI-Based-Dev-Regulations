#!/usr/bin/env bash
# Gives one project read-only access to this private repository, so that its daily check
# can see new releases. Run it once per project, on your own computer. It needs the
# GitHub CLI (`gh auth login`) and admin access to both repositories.
#
# Usage: scripts/connect-project.sh <owner/project>            connect, or replace the key
#        scripts/connect-project.sh --remove <owner/project>   disconnect
#
# It makes a new SSH key, adds the public half here as a read-only deploy key, stores the
# private half in the project as the secret REGULATIONS_DEPLOY_KEY, and deletes the local
# copy. It also lets GitHub Actions open pull requests in the project.
set -euo pipefail

SECRET="REGULATIONS_DEPLOY_KEY"
regulations="${REGULATIONS_REPO:-common-repos/AN-AI-Based-Dev-Regulations}"

usage() {
  sed -n '2,11s/^# \{0,1\}//p' "$0"
  exit 1
}

key_ids() { # the ids of the project's keys here
  gh api "repos/$regulations/keys?per_page=100" --jq ".[] | select(.title == \"$project\") | .id"
}

delete_keys() { # <ids>
  local id
  for id in $1; do
    gh api --method DELETE "repos/$regulations/keys/$id"
  done
}

allow_pull_requests() {
  local current
  current="$(gh api "repos/$project/actions/permissions/workflow" --jq .default_workflow_permissions)"
  gh api --method PUT "repos/$project/actions/permissions/workflow" \
    -f default_workflow_permissions="$current" -F can_approve_pull_request_reviews=true
}

remove=no
if [ "${1:-}" = "--remove" ]; then
  remove=yes
  shift
fi
[ $# -eq 1 ] || usage
project="$1"
case "$project" in
  *[!A-Za-z0-9._/-]* | */*/* | /* | */) usage ;;
  */*) ;;
  *) usage ;;
esac

old_keys="$(key_ids)"
if [ "$remove" = yes ]; then
  delete_keys "$old_keys"
  gh secret delete "$SECRET" --repo "$project"
  echo "Disconnected: $project"
  exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
ssh-keygen -q -t ed25519 -N "" -C "$project" -f "$tmp/key"
new_key="$(gh api "repos/$regulations/keys" -f title="$project" -f key="$(cat "$tmp/key.pub")" \
  -F read_only=true --jq .id)"
if ! gh secret set "$SECRET" --repo "$project" <"$tmp/key"; then
  delete_keys "$new_key"
  echo "Could not store the secret in $project, so the new key was removed." >&2
  exit 1
fi
delete_keys "$old_keys"
echo "Connected: $project can read $regulations."

if allow_pull_requests; then
  echo "GitHub Actions may open pull requests in $project."
else
  echo "GitHub refused to let Actions open pull requests in $project." >&2
  echo "Turn on \"Allow GitHub Actions to create and approve pull requests\" here, then run this again:" >&2
  echo "  https://github.com/organizations/${project%%/*}/settings/actions" >&2
  exit 1
fi
