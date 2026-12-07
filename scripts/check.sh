#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p evidence
exec > >(tee evidence/check.log) 2>&1
K=(kubectl --context sentiment-lab)
set -x
minikube -p sentiment-lab status
"${K[@]}" get nodes -o wide
docker image ls sentiment:1.0.0
"${K[@]}" -n sentiment get deploy,pods,svc,ingress,hpa -o wide
"${K[@]}" -n sentiment top pods || true
"${K[@]}" -n monitoring get pods
"${K[@]}" -n sentiment port-forward svc/sentiment 18080:8080 >/tmp/sentiment-pf.log 2>&1 &
PF=$!
trap 'kill "$PF" 2>/dev/null || true' EXIT
for i in {1..30}; do curl -fsS http://127.0.0.1:18080/actuator/health && break; sleep 1; done
for text in hello terrible table; do
  echo; curl -fsS --get --data-urlencode "text=$text" http://127.0.0.1:18080/api/sentiment; echo
done
curl -fsS http://127.0.0.1:18080/actuator/prometheus | grep '^http_server_requests_seconds_count' || true
# Requests from inside the cluster go through the Service (not port-forward).
"${K[@]}" -n sentiment run balance-check --rm -i --restart=Never --image=busybox:1.37 -- /bin/sh -c 'for i in $(seq 1 15); do wget -S -O /dev/null "http://sentiment:8080/api/sentiment?text=hello" 2>&1 | grep -i x-pod-name; done'
