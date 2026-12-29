#!/bin/bash

# One-time setup, run on your development PC: clones the repos you work on into repos/
#
# Usage: ./setup.sh [repo...]
#   ./setup.sh                  # psibase
#   ./setup.sh psibase psinet   # psibase and psinet

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

if [[ $# -eq 0 ]]; then
    set -- psibase
fi

# Use SSH if this repo was cloned with SSH, otherwise HTTPS
case "$(git remote get-url origin 2>/dev/null || true)" in
    git@* | ssh://*) base_url="git@github.com:gofractally" ;;
    *) base_url="https://github.com/gofractally" ;;
esac

for repo in "$@"; do
    if [[ -e "repos/$repo" ]]; then
        echo "repos/$repo already exists, skipping."
        continue
    fi
    # The clones are used from Linux, so don't let git on Windows convert line endings
    git clone -c core.autocrlf=false "$base_url/$repo.git" "repos/$repo"
done

echo "Setup complete. Open this directory in VSCode and reopen it in the container."
