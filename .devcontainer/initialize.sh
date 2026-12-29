#!/bin/bash

# Runs on the host before the container is created

set -euo pipefail

# devcontainer.json lists this file, so it has to exist
LOCAL_COMPOSE=".devcontainer/docker-compose.local.yml"
if [[ ! -e "$LOCAL_COMPOSE" ]]; then
    printf '# Personal overrides of docker-compose.yml (see README.md)\nservices: {}\n' > "$LOCAL_COMPOSE"
fi

bash .devcontainer/custom-env.sh
