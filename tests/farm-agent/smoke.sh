#!/usr/bin/env bash
# Boots the farm-agent app image against the mock Supervisor and a fake Farm and asserts that the
# options became the agent's environment, that the agent called Farm with the token, that no secret
# reaches the log, that a normal stop ends with 0 and that a missing required option stops the app.
#
# Usage: tests/farm-agent/smoke.sh <image>
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

IMAGE="${1:?image required}"
NET=farm-agent-smoke-net
MOCK=farm-agent-smoke-mock
APP=farm-agent-smoke-app
FARM=farm-agent-smoke-farm
FAIL=0

host_path() { case "${OSTYPE:-}" in msys*|cygwin*) cygpath -w "$1" ;; *) printf '%s' "$1" ;; esac; }
docker() { MSYS_NO_PATHCONV=1 command docker "$@"; }
cleanup() { docker rm -f "${FARM}" "${APP}" "${MOCK}" >/dev/null 2>&1; }
trap 'cleanup; docker network rm "${NET}" >/dev/null 2>&1; rm -rf "${RUNDIR:-}"' EXIT
problem() { echo "  FAIL $1"; FAIL=1; }
good() { echo "  ok   $1"; }

docker build -q -t bambuddy-smoke-mock-image mock-supervisor >/dev/null || { echo "cannot build the Supervisor mock"; exit 1; }
docker network inspect "${NET}" >/dev/null 2>&1 || docker network create "${NET}" >/dev/null

TOKEN="smoke-token-$RANDOM$RANDOM"
APIKEY="bb_smoke-key-$RANDOM$RANDOM"
SECRET="smoke-secret-$RANDOM$RANDOM"
RUNDIR=$(mktemp -d "${TMPDIR:-/tmp}/farm-agent-smoke.XXXXXX")
chmod 755 "${RUNDIR}"

start() { # $1 = options JSON
  cleanup
  printf '%s' "$1" > "${RUNDIR}/options.json"
  docker run -d --name "${MOCK}" --network "${NET}" \
    -v "$(host_path "${RUNDIR}/options.json")":/mock/options.json:ro bambuddy-smoke-mock-image >/dev/null
  for _ in $(seq 1 60); do
    docker exec "${MOCK}" python3 -c 'import urllib.request; urllib.request.urlopen("http://127.0.0.1/addons/self/options/config", timeout=1)' \
      >/dev/null 2>&1 && break
    sleep 0.5
  done
  docker run -d --name "${APP}" --network "${NET}" \
    -e SUPERVISOR_API=http://${MOCK} -e SUPERVISOR_TOKEN=smoke-test "${IMAGE}" >/dev/null
}

agent_env() { # value of one variable in the running farm-agent process, "!" if unset
  docker exec "${APP}" sh -c 'pid=$(pidof farm-agent) || exit 3; tr "\0" "\n" < /proc/$pid/environ' 2>/dev/null \
    | sed -n "s/^$1=//p" | head -1
}

echo "=== scenario: configured"
start "{\"farm_url\":\"http://localhost:8080\",\"agent_token\":\"${TOKEN}\",\"bambuddy_url\":\"http://localhost:8081\",\"bambuddy_api_key\":\"${APIKEY}\",\"bambuddy_connect_client_id\":\"smoke-client\",\"bambuddy_connect_client_secret\":\"${SECRET}\",\"log_level\":\"debug\"}"
# The fake Farm shares the app's network namespace: farm_url can be http://localhost (the agent
# allows plain http only for localhost).
docker run -d --name "${FARM}" --network "container:${APP}" --entrypoint python3 \
  -v "$(host_path "$(pwd)/farm-agent/fake_farm.py")":/fake_farm.py:ro bambuddy-smoke-mock-image /fake_farm.py "${TOKEN}" >/dev/null
seen=""
for _ in $(seq 1 40); do
  sleep 1
  seen=$(docker logs "${FARM}" 2>&1)
  grep -q "^AUTH_OK /agent/connect" <<<"${seen}" && break
done
grep -q "^AUTH_OK /agent/connect" <<<"${seen}" && good "agent called /agent/connect with the token" \
  || problem "fake Farm saw no authorized /agent/connect (got: ${seen:-nothing})"

for pair in "FARM_URL=http://localhost:8080" "BAMBUDDY_URL=http://localhost:8081" "LOG_LEVEL=debug" \
            "BAMBUDDY_CONNECT_CLIENT_ID=smoke-client"; do
  [ "$(agent_env "${pair%%=*}")" = "${pair#*=}" ] && good "env ${pair}" || problem "env ${pair%%=*}: got '$(agent_env "${pair%%=*}")'"
done
[ "$(agent_env FARM_AGENT_TOKEN)" = "${TOKEN}" ] && good "env FARM_AGENT_TOKEN set" || problem "FARM_AGENT_TOKEN not exported"

LOG=$(docker logs "${APP}" 2>&1 | sed 's/\x1b\[[0-9;]*m//g')
grep -q "Starting farm-agent" <<<"${LOG}" && good "log: Starting farm-agent" || problem "log is missing 'Starting farm-agent'"
grep -q '"agent_token_set":true' <<<"${LOG}" && good "log: agent_token_set" || problem "log is missing agent_token_set"
for secret in "${TOKEN}" "${APIKEY}" "${SECRET}"; do
  grep -qF "${secret}" <<<"${LOG}" && problem "a secret appears in the log" || good "secret not in the log"
done

docker stop -t 20 "${APP}" >/dev/null
code=$(docker inspect -f '{{.State.ExitCode}}' "${APP}")
[ "${code}" = 0 ] && good "normal stop exits 0" || problem "normal stop exited ${code}"

echo "=== scenario: missing agent_token"
start '{"farm_url":"https://farm.example","agent_token":"","bambuddy_url":"http://localhost:8081","bambuddy_api_key":"k","bambuddy_connect_client_id":"","bambuddy_connect_client_secret":"","log_level":"info"}'
for _ in $(seq 1 30); do
  [ "$(docker inspect -f '{{.State.Running}}' "${APP}" 2>/dev/null)" = false ] && break
  sleep 1
done
code=$(docker inspect -f '{{.State.ExitCode}}' "${APP}")
LOG=$(docker logs "${APP}" 2>&1)
[ "${code}" != 0 ] && good "app stops (exit ${code})" || problem "app did not stop with an error"
grep -q "Set 'agent_token'" <<<"${LOG}" && good "log names the missing option" || problem "log does not name agent_token"

echo
[ "${FAIL}" = 0 ] && echo "SMOKE PASSED" || echo "SMOKE FAILED"
exit "${FAIL}"
