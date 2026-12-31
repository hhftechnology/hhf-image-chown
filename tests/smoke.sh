#!/bin/sh
set -eu
image=${1:?usage: smoke.sh IMAGE}
test "$(docker image inspect "$image" --format '{{.Config.User}}')" = "1000:1000"
volume=hhf-chown-smoke-$$
trap 'docker volume rm "$volume" >/dev/null 2>&1 || true' EXIT
docker volume create "$volume" >/dev/null
helper='alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e'
docker run --rm --network none --cap-drop ALL -v "$volume:/data" "$helper" sh -ec 'touch /data/marker'
if docker run --rm --read-only --network none --cap-drop ALL --security-opt no-new-privileges -v "$volume:/data" "$image" 1000:1000 /data/marker; then echo 'unexpected unprivileged ownership change' >&2; exit 1; fi
docker run --rm --read-only --network none --user 0:0 --cap-drop ALL --cap-add CHOWN --security-opt no-new-privileges -v "$volume:/data" "$image" 1000:1000 /data/marker
test "$(docker run --rm --read-only --network none --cap-drop ALL -v "$volume:/data:ro" "$helper" stat -c '%u:%g' /data/marker)" = '1000:1000'
echo 'PASS: unprivileged change refused; explicit root+CHOWN changes disposable volume file'
