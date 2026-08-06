#!/usr/bin/env bash
set -euo pipefail

# Publish a root snapshot to the independent GitHub repository. The local
# zh-cn branch is based on a shallow OpenAI checkout, so pushing it directly
# to an empty repository can omit its upstream parent objects.

source_branch="${1:-zh-cn}"
target_branch="${2:-zh-cn}"
snapshot_branch="publish-zh-cn"

tree_id="$(git rev-parse "${source_branch}^{tree}")"
snapshot_id="$(printf 'Publish Chinese Codex snapshot\n' | git commit-tree "$tree_id")"

git update-ref "refs/heads/${snapshot_branch}" "$snapshot_id"
git push github "${snapshot_branch}:${target_branch}"
