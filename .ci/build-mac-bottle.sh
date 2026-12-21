#!/usr/bin/env bash
set -euo pipefail
[[ $CI_COMMIT_BRANCH == main && $CI_COMMIT_SHA =~ ^[0-9a-f]{40}$ ]]
source .ci/mac-ssh.sh
select_builder
remote=$(ssh "${ssh_opts[@]}" "$builder" 'mktemp -d /tmp/tap-bottle.XXXXXXXX')
[[ $remote =~ ^/tmp/tap-bottle\.[a-zA-Z0-9]+$ ]]
ssh "${ssh_opts[@]}" "$builder" "bash -s -- $CI_COMMIT_SHA $remote" <<'REMOTE'
set -euo pipefail
export PATH="/opt/homebrew/bin:$PATH"
lock="$HOME/.tap-ci.lock"
mkdir "$lock" || { echo "Mac builder busy"; exit 1; }
trap 'rmdir "$lock"' EXIT
cd "$2"
git clone --depth=1 --branch main https://git.m0sh1.cc/isityael/tap.git repo
[[ $(git -C repo rev-parse HEAD) == "$1" ]]
bash repo/Scripts/bottle-arm.sh "$2/repo" "$2/output"
REMOTE
mkdir -p bottle-output
scp "${ssh_opts[@]}" "$builder:$remote/output/*" bottle-output/
ssh "${ssh_opts[@]}" "$builder" "rm -rf '$remote'"
