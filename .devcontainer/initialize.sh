#!/bin/bash

# Runs on the host before the container is created. If it fails, the container is not created.

set -euo pipefail

if ! compgen -G "repos/*/.git" > /dev/null; then
    cat >&2 <<'MSG'

ERROR: There are no repos in repos/, so there is nothing to work on in the container.

  First time here?                  Run ./setup.sh on your development PC, then try again.
  Upgrading from v0.23 or earlier?  See "Upgrading" in README.md to keep your existing psibase clone.

MSG
    exit 1
fi

# devcontainer.json lists this file, so it has to exist
LOCAL_COMPOSE=".devcontainer/docker-compose.local.yml"
if [[ ! -e "$LOCAL_COMPOSE" ]]; then
    printf '# Personal overrides of docker-compose.yml (see README.md)\nservices: {}\n' > "$LOCAL_COMPOSE"
fi

bash .devcontainer/custom-env.sh
