#!/bin/bash

# Fetches psinet's submodules, and installs a git hook that does the same in every new worktree
#
# Usage: setup-psinet.sh <psinet directory>

set -euo pipefail

source_hook="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/psinet-post-checkout.sh"
cd "$1"

hook="$(git rev-parse --git-path hooks)/post-checkout"
if [[ -e "$hook" ]] && ! grep -q "Installed by psibase-contributor" "$hook"; then
    echo "WARNING: psinet already has a post-checkout hook, so new worktrees won't get their submodules automatically." >&2
else
    mkdir -p "$(dirname "$hook")"
    cp "$source_hook" "$hook"
    chmod +x "$hook"
fi

# Only when some are missing, so that submodules you are working in stay on their commit
submodules="$(git submodule status --recursive)"
if [[ $'\n'"$submodules" == *$'\n-'* ]]; then
    bash "$source_hook" 0
fi
