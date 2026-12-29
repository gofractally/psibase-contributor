#!/bin/bash

# Runs in the container after it is created

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

bash .devcontainer/init-agent-config.sh

if [[ -f repos/psibase/.vscode/scripts/env-setup.sh ]]; then
    bash repos/psibase/.vscode/scripts/env-setup.sh
else
    echo "repos/psibase not found, skipping its setup. If you clone it later, run .devcontainer/post-create.sh again."
fi
