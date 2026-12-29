#!/bin/bash

# Installed by psibase-contributor (.devcontainer/setup-psinet.sh) as psinet's post-checkout git hook, which git runs
# after `git worktree add`. It fetches the submodules of the new worktree.
#
# The installed copy also runs on the host, so it can't depend on other files. Changes to it are overwritten.

# git passes the previous commit, which is all zeros only in a new worktree or clone
[[ "$1" =~ ^0+$ ]] || exit 0

# Some submodules are private, and all have HTTPS URLs. Use SSH for them if psinet was cloned with SSH.
ssh=()
case "$(git remote get-url origin 2>/dev/null)" in
    git@* | ssh://*) ssh=(-c "url.git@github.com:gofractally/.insteadOf=https://github.com/gofractally/") ;;
esac

if ! git ${ssh[@]+"${ssh[@]}"} submodule update --init --recursive --jobs 8; then
    echo "ERROR: Could not fetch all of psinet's submodules. To try again, run this in $PWD: git submodule update --init --recursive" >&2
    exit 1
fi
