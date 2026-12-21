#!/usr/bin/env bash
# test-macos.sh — audit and test formulae on macOS
# Called by Woodpecker CI via SSH on the Mac builder.
# Usage: test-macos.sh <repo-dir> [all | Formula/name.rb ...]
set -euo pipefail

REPO_DIR="${1:?Usage: test-macos.sh <repo-dir>}"
cd "${REPO_DIR}"

shift
formulae=()
if [[ ${1:-all} == all ]]; then
  # Zig is shared by cargo-zigbuild and zigmod.
  formulae=(Formula/zig.rb)
  for formula in Formula/*.rb; do
    [[ $formula == Formula/zig.rb ]] || formulae+=("$formula")
  done
else
  for formula in "$@"; do
    if [[ -f $formula ]]; then formulae+=("$formula"); fi
  done
  if (( ${#formulae[@]} == 0 )); then
    echo "Only deleted formulae changed. No Mac installation needed."
    exit 0
  fi
fi

# Point Homebrew tap at our checkout (backup existing)
TAP_DIR="$(brew --repository isityael/tap)"
CELLAR="$(brew --cellar)"
installed=()
mkdir -p "$(dirname "${TAP_DIR}")"
if [[ -e "${TAP_DIR}" ]] || [[ -L "${TAP_DIR}" ]]
then
  mv "${TAP_DIR}" "${TAP_DIR}.ci-backup"
fi
ln -sfn "${REPO_DIR}" "${TAP_DIR}"

cleanup() {
  # Keep Zig available for both consumers, then remove dependents first.
  for ((i=${#installed[@]}-1; i>=0; i--))
  do
    brew uninstall "${installed[i]}" || echo "Failed to uninstall ${installed[i]}" >&2
  done
  rm -f "${TAP_DIR}"
  if [[ -e "${TAP_DIR}.ci-backup" ]]
  then
    mv "${TAP_DIR}.ci-backup" "${TAP_DIR}"
  fi
}
trap cleanup EXIT

export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_ANALYTICS=1

echo "==> Installing and testing formulae"
FAILED=0
for formula in "${formulae[@]}"
do
  [[ -f "${formula}" ]] || continue
  name=$(basename "${formula}" .rb)
  package="isityael/tap/${name}"
  echo "--- ${name} ---"
  brew audit "$package" || echo "Advisory audit failed for $package" >&2
  # Leave existing kegs linked as found. brew test enforces the tap version.
  if [[ -d "${CELLAR}/${name}" ]]
  then
    echo "Testing existing installation of ${name}"
  elif brew install "${package}"
  then
    installed+=("${package}")
  else
    echo "FAIL: install ${name}"
    FAILED=1
    continue
  fi
  if ! brew test "${package}"
  then
    echo "FAIL: test ${name}"
    FAILED=1
  fi
done

if [[ "${FAILED}" -ne 0 ]]
then
  echo "==> Some tests failed"
  exit 1
fi

echo "==> All tests passed"
