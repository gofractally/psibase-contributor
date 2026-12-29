#!/bin/bash

# Runs in the container after it is created

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

bash .devcontainer/init-agent-config.sh

# On a Mac, the repos are in docker volumes, which start out empty. Elsewhere, setup.sh has already cloned them.
if ! bash .devcontainer/clone-repos.sh /root; then
    echo "ERROR: Could not clone the repos. Check your access to GitHub, reload the window, then run .devcontainer/post-create.sh again." >&2
    exit 1
fi

bash /root/psibase/.vscode/scripts/env-setup.sh

if ! bash /root/psinet/.vscode/scripts/env-setup.sh; then
    echo "ERROR: Could not set up psinet. Check your access to GitHub, reload the window, then run .devcontainer/post-create.sh again." >&2
    exit 1
fi
