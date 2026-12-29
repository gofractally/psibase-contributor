#!/bin/bash

# Clones psibase and psinet into a directory, unless they are already there, and sets up psinet's submodules
#
# Usage: clone-repos.sh <directory>

set -euo pipefail

parent="$1"

# Use SSH if this repo was cloned with SSH, otherwise HTTPS
case "$(git -C "$(dirname "${BASH_SOURCE[0]}")" remote get-url origin 2>/dev/null || true)" in
    git@* | ssh://*) base_url="git@github.com:gofractally" ;;
    *) base_url="https://github.com/gofractally" ;;
esac

for repo in psibase psinet; do
    # A new volume is an empty directory
    if [[ -n "$(ls -A "$parent/$repo" 2>/dev/null)" ]]; then
        echo "$parent/$repo already exists, skipping."
        continue
    fi
    # The clones are used from Linux, so don't let git on Windows convert line endings
    git clone -c core.autocrlf=false "$base_url/$repo.git" "$parent/$repo"
done

bash "$(dirname "${BASH_SOURCE[0]}")/setup-psinet.sh" "$parent/psinet"
