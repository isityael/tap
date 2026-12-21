#!/usr/bin/env bash
set -euo pipefail
[[ $CI_COMMIT_BRANCH == main && $CI_PIPELINE_EVENT == manual ]]
api=https://git.m0sh1.cc/api/v1/repos/isityael/tap
fetch() { curl --max-time 15 -fsS "$1"; }
validate() {
  if [[ -z ${TAP_PARENT:-} ]]; then
    sha=$CI_COMMIT_SHA
    ref=refs/heads/main
  else
    [[ $TAP_PARENT =~ ^[0-9]+$ ]]
    parent=$(fetch "https://ci.m0sh1.cc/api/repos/358/pipelines/$TAP_PARENT")
    jq -e '.status=="running" and .branch=="main" and any(.workflows[].children[]; .name=="wait-for-mac" and .state=="running")' <<<"$parent" >/dev/null
    sha=$(jq -r .commit <<<"$parent")
    ref=$(jq -r .ref <<<"$parent")
  fi
  [[ $sha =~ ^[0-9a-f]{40}$ ]]
  if [[ $ref =~ ^refs/pull/([0-9]+)/head$ ]]; then
    fetch "$api/pulls/${BASH_REMATCH[1]}" | jq -e --arg sha "$sha" '.state=="open" and .head.repo.full_name=="isityael/tap" and .base.ref=="main" and .head.sha==$sha' >/dev/null
  else
    [[ $ref == refs/heads/main ]]
    fetch "$api/branches/main" | jq -e --arg sha "$sha" '.commit.id==$sha' >/dev/null
  fi
}
validate
source .ci/mac-ssh.sh
if [[ -z ${TAP_PARENT:-} && ${TAP_CHECK_ROUTES:-} == yes ]]; then
  failed=0
  for host in "${routes[@]}"; do
    echo "Checking $host"
    ssh "${ssh_opts[@]}" "yaelmeya@$host" 'hostname; command -v brew' || failed=1
  done
  exit "$failed"
fi
select_builder
validate
# Reserve exit 75 for preflight only.
ssh "${ssh_opts[@]}" "$builder" "bash -s -- $sha $ref" <<'REMOTE' || exit 1
set -euo pipefail
export PATH="/opt/homebrew/bin:$PATH"
lock="$HOME/.tap-ci.lock"
mkdir "$lock" || { echo "Mac builder busy"; exit 1; }
work=$(mktemp -d)
trap 'rm -rf "$work"; rmdir "$lock"' EXIT
cd "$work"
git init -q
git remote add origin https://git.m0sh1.cc/isityael/tap.git
git fetch --depth=1 origin "$2"
[[ $(git rev-parse FETCH_HEAD) == "$1" ]]
git checkout --detach "$1"
bash Scripts/test-macos.sh "$work"
REMOTE
