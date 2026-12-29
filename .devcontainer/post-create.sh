#!/bin/bash

# Runs in the container after it is created

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

# On Linux, files in this directory belong to the host user, and git refuses to use repos owned by another user.
# Uses the system config, because VSCode only copies your .gitconfig into the container if there isn't one yet.
for dir in "$PWD" "$PWD/*"; do
    if ! git config --system --get-all safe.directory 2>/dev/null | grep -qxF "$dir"; then
        git config --system --add safe.directory "$dir"
    fi
done

bash .devcontainer/init-agent-config.sh

if [[ -f repos/psibase/.vscode/scripts/env-setup.sh ]]; then
    bash repos/psibase/.vscode/scripts/env-setup.sh
else
    echo "repos/psibase not found, skipping its setup. If you clone it later, run .devcontainer/post-create.sh again."
fi
