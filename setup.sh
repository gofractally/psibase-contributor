#!/bin/bash

# One-time setup, run on your development PC: clones psibase and psinet into repos/
#
# On a Mac, it configures a docker volume for each repo instead, and post-create.sh clones into them.

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

# Bind mounts are slow on a Mac, because every file access has to leave docker's virtual machine
if [[ "$(uname -s)" == Darwin ]]; then
    local_compose=".devcontainer/docker-compose.local.yml"
    config="services:
  psibase:
    volumes:
      # Keeps the clones in docker volumes, because bind mounts are slow on a Mac
      - psibase-contributor:/root/psibase
      - psinet:/root/psinet
volumes:
  # The name of the volume in earlier versions, so that existing clones are kept
  psibase-contributor:
  psinet:"

    if [[ ! -e "$local_compose" ]]; then
        printf '# Personal overrides of docker-compose.yml (see README.md)\n%s\n' "$config" > "$local_compose"
    elif ! grep -q ':/root/psibase$' "$local_compose" || ! grep -q ':/root/psinet$' "$local_compose"; then
        printf '\nERROR: %s has no volumes for the repos. Add these lines to it, then try again:\n\n%s\n\n' "$local_compose" "$config" >&2
        exit 1
    fi
else
    bash .devcontainer/clone-repos.sh repos
    # Some of psinet's submodules are private. Fetch them here, because git in the container may not have access to them
    bash repos/psinet/.vscode/scripts/env-setup.sh
fi

echo "Setup complete. Open this directory in VSCode and reopen it in the container."
