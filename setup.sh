#!/bin/bash

# One-time setup, run on your development PC: clones the repos you work on into repos/
#
# Usage: ./setup.sh [repo...]
#   ./setup.sh                  # psibase
#   ./setup.sh psibase psinet   # psibase and psinet
#
# On a Mac, it configures a docker volume for each repo instead, and post-create.sh clones into them.

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

if [[ $# -eq 0 ]]; then
    set -- psibase
fi

# Bind mounts are slow on a Mac, because every file access has to leave docker's virtual machine
if [[ "$(uname -s)" == Darwin ]]; then
    local_compose=".devcontainer/docker-compose.local.yml"
    mounts=""
    volumes=""
    for repo in "$@"; do
        # Before v0.24, this volume was mounted at /root/psibase. Its name lets existing users keep their clone.
        volume="$repo"
        if [[ "$repo" == psibase ]]; then
            volume="psibase-contributor"
        fi
        if [[ -e "$local_compose" ]] && grep -q "/repos/$repo\$" "$local_compose"; then
            echo "$repo already has a volume, skipping."
            continue
        fi
        mounts+="      - $volume:/workspaces/psibase-contributor/repos/$repo"$'\n'
        volumes+="  $volume:"$'\n'
    done

    if [[ -n "$mounts" && -e "$local_compose" ]]; then
        printf '\n%s already exists. Add these lines to it, then rebuild the container:\n\n' "$local_compose" >&2
        printf 'services:\n  psibase:\n    volumes:\n%svolumes:\n%s\n' "$mounts" "$volumes" >&2
        exit 1
    elif [[ -n "$mounts" ]]; then
        {
            echo "# Personal overrides of docker-compose.yml (see README.md)"
            printf 'services:\n  psibase:\n    volumes:\n'
            echo "      # Keeps the clones in docker volumes, because bind mounts are slow on a Mac"
            printf '%svolumes:\n%s' "$mounts" "$volumes"
        } > "$local_compose"
    fi
    echo "Setup complete. Open this directory in VSCode and reopen it in the container, which clones the repos."
    exit 0
fi

# Use SSH if this repo was cloned with SSH, otherwise HTTPS
case "$(git remote get-url origin 2>/dev/null || true)" in
    git@* | ssh://*) base_url="git@github.com:gofractally" ;;
    *) base_url="https://github.com/gofractally" ;;
esac

for repo in "$@"; do
    # An empty directory is where a new volume is mounted
    if [[ -n "$(ls -A "repos/$repo" 2>/dev/null)" ]]; then
        echo "repos/$repo already exists, skipping."
        continue
    fi
    # The clones are used from Linux, so don't let git on Windows convert line endings
    git clone -c core.autocrlf=false "$base_url/$repo.git" "repos/$repo"
done

echo "Setup complete. Open this directory in VSCode and reopen it in the container."
