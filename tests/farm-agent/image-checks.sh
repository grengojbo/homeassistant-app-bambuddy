#!/usr/bin/env bash
# Assertions against a built farm-agent app image, without starting the service.
#
# Usage: tests/farm-agent/image-checks.sh <channel-dir> <image> [expected-version]
set -uo pipefail

CHANNEL="${1:?channel directory required}"
IMAGE="${2:?image required}"
VERSION="${3:-}"
FAIL=0

check() {
  if [ "$2" = "$3" ]; then echo "  ok   $1: $3"; else echo "  FAIL $1: expected '$2', got '$3'"; FAIL=1; fi
}

echo "=== image checks: ${IMAGE} (${CHANNEL})"
if [ -z "${VERSION}" ]; then
  VERSION=$(grep -E '^version:' "${CHANNEL}/config.yaml" | sed -E 's/version:[[:space:]]*"?([^"]+)"?/\1/')
fi
label() { docker inspect "${IMAGE}" --format "{{index .Config.Labels \"$1\"}}"; }

check "io.hass.version" "${VERSION}" "$(label io.hass.version)"
check "io.hass.type" "app" "$(label io.hass.type)"
case "$(label io.hass.arch)" in
  amd64|aarch64) echo "  ok   io.hass.arch: $(label io.hass.arch)" ;;
  *) echo "  FAIL io.hass.arch: '$(label io.hass.arch)'"; FAIL=1 ;;
esac
check "entrypoint" '[/init]' "$(docker inspect "${IMAGE}" --format '{{.Config.Entrypoint}}')"
check "cmd is blank" '[]' "$(docker inspect "${IMAGE}" --format '{{.Config.Cmd}}')"
# The agent binary inside must be the version the app claims (it comes from farm-agent:<version>).
check "farm-agent -version" "${VERSION}" "$(docker run --rm --entrypoint /usr/bin/farm-agent "${IMAGE}" -version 2>&1)"

OUT=$(docker run --rm --entrypoint sh "${IMAGE}" -c '
  stat -c "%a %n" /etc/services.d/farm-agent/run /etc/services.d/farm-agent/finish
  command -v bashio >/dev/null && echo "bashio ok"
  [ -x /init ] && echo "init ok"' 2>&1)
for want in "755 /etc/services.d/farm-agent/run" "755 /etc/services.d/farm-agent/finish" "bashio ok" "init ok"; do
  if grep -qxF "${want}" <<<"${OUT}"; then echo "  ok   ${want}"; else echo "  FAIL missing: ${want}"; FAIL=1; fi
done

if docker inspect "${IMAGE}" --format '{{range .Config.Env}}{{println .}}{{end}}' | grep -qE '^(FARM_AGENT_TOKEN|BAMBUDDY_API_KEY|BAMBUDDY_CONNECT_CLIENT_SECRET)='; then
  echo "  FAIL the image carries a secret variable"; FAIL=1
else
  echo "  ok   no secret variables baked in"
fi

[ "${FAIL}" = 0 ] && echo "IMAGE CHECKS PASSED" || echo "IMAGE CHECKS FAILED"
exit "${FAIL}"
