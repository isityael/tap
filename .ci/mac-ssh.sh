#!/usr/bin/env bash
# Sourced by the two main-only workflows. Select once before remote work.
set -euo pipefail
umask 077
: "${SSH_KEY:?Mac builder credential unavailable}"
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
printf '%s\n' "$SSH_KEY" > "$dir/key"
unset SSH_KEY
echo 'mba ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINNol6z4Sfk/zPyeph8YuLdoeHuxN3kwRMJ5t+ay8Kag' > "$dir/hosts"
ssh_opts=(-F /dev/null -o BatchMode=yes -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes
  -o HostKeyAlias=mba -o "UserKnownHostsFile=$dir/hosts" -o GlobalKnownHostsFile=/dev/null
  -o ConnectTimeout=5 -o ServerAliveInterval=15 -o ServerAliveCountMax=3 -i "$dir/key")
routes=(tap-mba.woodpecker.svc.cluster.local mba-lan.m0sh1.cc mba-wifi.m0sh1.cc)
select_builder() {
  local host remaining deadline=$((SECONDS + 600))
  while (( SECONDS < deadline )); do
    for host in "${routes[@]}"; do
      remaining=$((deadline - SECONDS))
      (( remaining > 0 )) || break
      if timeout "$((remaining < 10 ? remaining : 10))" ssh "${ssh_opts[@]}" "yaelmeya@$host" true 2>"$dir/error"; then
        builder=yaelmeya@$host
        echo "Verified MBA via $host"
        return 0
      else
        rc=$?
      fi
      cat "$dir/error" >&2
      if [[ $rc != 124 && $rc != 143 ]] && ! grep -Eqi 'timed out|connection refused|no route|network is unreachable|could not resolve|connection (closed|reset)|kex_exchange_identification: read' "$dir/error"; then
        return 1
      fi
    done
    remaining=$((deadline - SECONDS))
    (( remaining <= 0 )) || sleep "$((remaining < 15 ? remaining : 15))"
  done
  echo MBA_OFFLINE >&2
  return 75
}
