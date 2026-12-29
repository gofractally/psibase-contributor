#!/bin/bash

# Runs in the container after it is created

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Load the .envrc of the repos without asking. This file replaces the image's config.toml, which only allows /root.
mkdir -p ~/.config/direnv
printf '[whitelist]\nprefix = ["/root", "/workspaces"]\n' > ~/.config/direnv/direnv.toml

bash .devcontainer/init-agent-config.sh

# Clone into new volumes. This is how the repos are cloned on a Mac (see setup.sh)
for dir in repos/*/; do
    if mountpoint -q "$dir" && [[ -z "$(ls -A "$dir")" ]]; then
        repo="$(basename "$dir")"
        bash setup.sh "$repo" || echo "warning: could not clone $repo. Run .devcontainer/post-create.sh to try again." >&2
    fi
done

# Clones from before v0.24 link to /root/psibase, where psibase used to be. env-setup.sh recreates the link if it is missing.
if [[ -L repos/psibase/.clangd && ! -e repos/psibase/.clangd ]]; then
    rm repos/psibase/.clangd
fi

if [[ -f repos/psibase/.vscode/scripts/env-setup.sh ]]; then
    bash repos/psibase/.vscode/scripts/env-setup.sh
else
    echo "repos/psibase not found, skipping its setup. If you clone it later, run .devcontainer/post-create.sh again."
fi
