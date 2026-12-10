# check=skip=InvalidDefaultArgInFrom
# Node and pnpm for building web images and for running node tooling without a local Node install.
# Used as the build stage of the sandclaw-ai site images, and by their tools/node.sh for local work.
# Base image and versions come from compose.yaml's build args, without defaults here.
ARG         NODE_IMAGE
ARG         NODE_DIGEST

FROM        ${NODE_IMAGE}@${NODE_DIGEST}

# Re-declare the ARGs inside the build stage so they resolve in the LABELs below.
ARG         NODE_IMAGE
ARG         NODE_DIGEST
ARG         WEB_BUILDER_IMAGE_VERSION
ARG         PNPM_VERSION
# CI-injected dynamic labels (see tools/build-and-push.sh); empty on local builds.
ARG         CI_CREATED=""
ARG         CI_REVISION=""
LABEL       org.opencontainers.image.authors="Sandclaw Team"
LABEL       org.opencontainers.image.vendor="IT-Beratung Dr. Max Völkel"
LABEL       org.opencontainers.image.licenses="MIT"
LABEL       org.opencontainers.image.title="web-builder"
LABEL       org.opencontainers.image.description="Node and pnpm for building web images and running node tooling in a container"
LABEL       org.opencontainers.image.source="https://github.com/sandclaw-ai/web-builder"
LABEL       org.opencontainers.image.version="${WEB_BUILDER_IMAGE_VERSION}"
LABEL       org.opencontainers.image.created="${CI_CREATED}"
LABEL       org.opencontainers.image.revision="${CI_REVISION}"
LABEL       org.opencontainers.image.base.name="${NODE_IMAGE}"
LABEL       org.opencontainers.image.base.digest="${NODE_DIGEST}"
LABEL       io.backstart.pnpm.version="${PNPM_VERSION}"

# Fail early on a missing build arg, rather than labelling the image with an empty value.
RUN         test -n "${WEB_BUILDER_IMAGE_VERSION}" && test -n "${NODE_IMAGE}" \
            && test -n "${NODE_DIGEST}" && test -n "${PNPM_VERSION}"

RUN         npm install --global "pnpm@${PNPM_VERSION}"
# git: some packages install from git; a user other than root (docker run --user) needs a writable HOME.
RUN         apk add --no-cache git
ENV         HOME=/tmp
WORKDIR     /work
