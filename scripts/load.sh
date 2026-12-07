#!/usr/bin/env bash
set -euo pipefail
kubectl --context sentiment-lab -n sentiment delete job sentiment-load --ignore-not-found
kubectl --context sentiment-lab -n sentiment create job sentiment-load --image=busybox:1.37 -- /bin/sh -c '
for i in $(seq 1 16); do
  (while true; do wget -q -O /dev/null "http://sentiment:8080/api/sentiment?text=hello%20great%20excellent%20wonderful%20love"; done) &
done
sleep 180
kill $(jobs -p) 2>/dev/null || true
wait || true'
kubectl --context sentiment-lab -n sentiment get hpa -w
