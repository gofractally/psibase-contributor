#!/bin/bash

contributor_version_at() {
    local rev=$1
    local content
    content=$(git show "${rev}:.devcontainer/docker-compose.yml")
    local -a matches=()
    mapfile -t matches < <(sed -n 's/^[[:space:]]*-[[:space:]]*PSIBASE_CONTRIBUTOR_VERSION=\([^[:space:]]*\).*/\1/p' <<< "$content")
    if [[ ${#matches[@]} -ne 1 ]]; then
        echo "expected exactly one PSIBASE_CONTRIBUTOR_VERSION in .devcontainer/docker-compose.yml at ${rev}, found ${#matches[@]}" >&2
        return 1
    fi
    if [[ -z "${matches[0]}" ]]; then
        echo "PSIBASE_CONTRIBUTOR_VERSION in .devcontainer/docker-compose.yml at ${rev} is empty" >&2
        return 1
    fi
    printf '%s\n' "${matches[0]}"
}
