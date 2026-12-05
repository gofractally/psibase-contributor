#!/bin/bash

set -euo pipefail
shopt -s extglob

if [[ $# -ne 1 || -z "$1" ]]; then
    echo "usage: require-version-bump.sh <base-sha>" >&2
    exit 2
fi

base=$1

if ! git cat-file -e "${base}^{commit}" 2>/dev/null; then
    echo "base commit ${base} is not in this checkout; fetch the full history so the merge base is reachable" >&2
    exit 1
fi

# shellcheck source=.github/version.sh
source "$(dirname "${BASH_SOURCE[0]}")/version.sh"

# Three-dot diff is this pull request's changes from the merge base with
# the base branch tip, excluding commits that landed only on the base.
changed=$(git diff --name-only "${base}...HEAD")

reopens_devcontainer=false
changelog_modified=false

while IFS= read -r path; do
    [[ -n "$path" ]] || continue
    case "$path" in
        .devcontainer/CHANGELOG.md)
            changelog_modified=true
            ;;
        .devcontainer/devcontainer.json | .devcontainer/docker-compose.yml)
            reopens_devcontainer=true
            ;;
        .devcontainer/+([^/]).sh)
            # One path segment. A bare * would also match scripts in subdirectories.
            reopens_devcontainer=true
            ;;
    esac
done <<< "$changed"

if [[ "$reopens_devcontainer" == false ]]; then
    echo "No devcontainer surface changes; version bump not required."
    exit 0
fi

base_version=$(contributor_version_at "$base")
head_version=$(contributor_version_at HEAD)

unmet=()
if [[ "$head_version" == "$base_version" ]]; then
    unmet+=("PSIBASE_CONTRIBUTOR_VERSION in .devcontainer/docker-compose.yml was not bumped (still ${head_version})")
fi
if [[ "$changelog_modified" == false ]]; then
    unmet+=(".devcontainer/CHANGELOG.md was not modified")
fi

if [[ ${#unmet[@]} -eq 0 ]]; then
    echo "PSIBASE_CONTRIBUTOR_VERSION bumped (${base_version} -> ${head_version}) and .devcontainer/CHANGELOG.md modified."
    exit 0
fi

echo "Version bump required: this pull request changes the devcontainer users reopen into." >&2
for item in "${unmet[@]}"; do
    echo "Unmet: ${item}" >&2
done
exit 1
