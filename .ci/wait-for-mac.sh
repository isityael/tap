#!/usr/bin/env bash
set -euo pipefail
api=https://ci.m0sh1.cc/api/repos/358/pipelines
if [[ $CI_PIPELINE_EVENT == pull_request ]]; then
  info=$(curl -fsS --max-time 12 "https://git.m0sh1.cc/api/v1/repos/isityael/tap/pulls/$CI_COMMIT_PULL_REQUEST")
  if ! jq -e '.head.repo.full_name=="isityael/tap"' <<<"$info" >/dev/null; then
    echo "External PR. Only isolated checks are eligible."
    exit 0
  fi
fi
message="MANUAL: tap-mac-$CI_PIPELINE_NUMBER-$CI_COMMIT_SHA @ main"
until (( SECONDS >= 1680 )); do
  run=$(curl -fsS --retry 2 --max-time 15 "$api?perPage=100" |
    jq -r --arg m "$message" '[.[]|select(.message==$m and .event=="manual" and .branch=="main")][0].number // empty')
  if [[ -n $run ]]; then
    detail=$(curl -fsS --retry 2 --max-time 15 "$api/$run")
    echo "Mac execution https://ci.m0sh1.cc/repos/358/pipeline/$run"
    case $(jq -r '.status' <<<"$detail") in
      success) jq -e 'any(.workflows[].children[]; .name=="mac-execute" and .state=="success")' <<<"$detail" >/dev/null; exit 0 ;;
      failure)
        if jq -e 'any(.workflows[].children[]; .name=="mac-execute" and .exit_code==75)' <<<"$detail" >/dev/null; then
          echo MBA_OFFLINE
          exit 75
        fi
        exit 1 ;;
      pending|running) ;;
      *) exit 1 ;;
    esac
  elif (( SECONDS > 360 )); then
    echo "Trusted Mac dispatcher did not start a run" >&2
    exit 1
  fi
  sleep 15
done
exit 1
