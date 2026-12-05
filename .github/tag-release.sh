#!/bin/bash

set -euo pipefail

if [[ $# -ne 0 ]]; then
    echo "usage: tag-release.sh" >&2
    exit 2
fi

if ! git cat-file -e "HEAD^1^{commit}" 2>/dev/null; then
    echo "first parent HEAD^1 is not in this checkout; fetch at least 2 commits" >&2
    exit 1
fi

# shellcheck source=.github/version.sh
source "$(dirname "${BASH_SOURCE[0]}")/version.sh"

parent_version=$(contributor_version_at "HEAD^1")
head_version=$(contributor_version_at HEAD)

# Only tag commits that actually changed PSIBASE_CONTRIBUTOR_VERSION; ordinary
# pushes exit 0 rather than backfilling missing historical tags.
if [[ "$head_version" == "$parent_version" ]]; then
    echo "PSIBASE_CONTRIBUTOR_VERSION unchanged (${head_version}); skipping tag."
    exit 0
fi

tag="v${head_version}"

if ! git check-ref-format "refs/tags/${tag}"; then
    echo "invalid tag name derived from PSIBASE_CONTRIBUTOR_VERSION: ${tag}" >&2
    exit 1
fi

# Existing tags are a no-op so workflow re-runs succeed without mutating tags.
existing=$(git ls-remote --tags origin "refs/tags/${tag}")
if [[ -n "$existing" ]]; then
    echo "Tag ${tag} already exists on origin; skipping."
    exit 0
fi

git tag -a "$tag" -m "psibase-contributor version ${tag}" HEAD
git push origin "refs/tags/${tag}"
echo "Created and pushed tag ${tag} (${parent_version} -> ${head_version})."
