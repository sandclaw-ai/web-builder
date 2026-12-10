#!/usr/bin/env bash
# Builds the image of compose.yaml and pushes it to ghcr.io/sandclaw-ai, unless that tag is already
# published. Prints "pushed=true" to $GITHUB_OUTPUT when it pushed something.
#
# Behaviour: dynamic labels (created, revision) from the CI, no rebuild of a published tag (a change ships
# with a version bump), login with the workflow's own token.
#
# Needs: CI_REGISTRY_USER, CI_REGISTRY_TOKEN, CI_COMMIT_ID. Optional: CI_REGISTRY (default ghcr.io/sandclaw-ai).
set -euo pipefail

CI_REGISTRY="${CI_REGISTRY:-ghcr.io/sandclaw-ai}"
REGISTRY_HOST="${CI_REGISTRY%%/*}"
CI_IMAGE="$(docker compose config --images)"          # <name>:<version>, defined in compose.yaml only
CI_CREATED="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
CI_REVISION="${CI_COMMIT_ID:-$(git rev-parse HEAD 2>/dev/null || echo unknown)}"
export CI_CREATED CI_REVISION

echo "${CI_REGISTRY_TOKEN}" | docker login "${REGISTRY_HOST}" -u "${CI_REGISTRY_USER}" --password-stdin

if docker manifest inspect "${CI_REGISTRY}/${CI_IMAGE}" >/dev/null 2>&1; then
    echo ">> '${CI_REGISTRY}/${CI_IMAGE}' is already published; not rebuilt (bump the version in compose.yaml to publish a change)"
    exit 0
fi

docker compose build --build-arg CI_CREATED --build-arg CI_REVISION
echo ">> Pushing image '${CI_IMAGE}' to ${CI_REGISTRY}"
docker tag "${CI_IMAGE}" "${CI_REGISTRY}/${CI_IMAGE}"
docker push "${CI_REGISTRY}/${CI_IMAGE}"
[ -z "${GITHUB_OUTPUT:-}" ] || echo "pushed=true" >>"${GITHUB_OUTPUT}"
