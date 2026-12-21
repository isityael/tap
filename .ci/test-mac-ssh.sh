#!/usr/bin/env bash
# Keep simulated failures in this shell. Never connect or touch the real key.
set -euo pipefail
SSH_KEY=unused
source .ci/mac-ssh.sh
sleep() { SECONDS=$((SECONDS + $1)); }
timeout() {
  case "$scenario $*" in
    "wifi "*mba-wifi*|"lan "*mba-lan*|"primary "*tap-mba*) return 0 ;;
    "identity "*) echo "Host key verification failed" >&2; return 255 ;;
    "denied "*) echo "Permission denied" >&2; return 255 ;;
    *) echo "Connection refused" >&2; return 255 ;;
  esac
}
for scenario in primary lan wifi identity denied offline; do
  SECONDS=0
  builder=
  code=0
  select_builder >/dev/null 2>&1 || code=$?
  case $scenario in
    primary) [[ $code == 0 && $builder == *@tap-mba.* ]] ;;
    lan) [[ $code == 0 && $builder == *@mba-lan.* ]] ;;
    wifi) [[ $code == 0 && $builder == *@mba-wifi.* ]] ;;
    identity|denied) [[ $code == 1 && -z $builder && $SECONDS -lt 3 ]] ;;
    offline) [[ $code == 75 && -z $builder && $SECONDS -ge 600 ]] ;;
  esac
done
