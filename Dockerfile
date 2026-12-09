FROM ghcr.io/astral-sh/uv:0.12.17@sha256:10787c682e4184e4f290de1171fd4703dc63de99221f10fe1c99002ce7fa9acc AS uv

FROM alpine:3.24.2@sha256:294b683cb724975bec92580e1e685676bd4b50bda910ddb8c51d4cabeaec77e6

# Upgrade base packages first so OS security fixes land without waiting for a new alpine digest.
RUN apk upgrade --no-cache && \
    apk add --no-cache \
    curl \
    tar \
    gzip \
    git \
    bash \
    libgcc \
    libstdc++ \
    ripgrep

# --- Install uv and latest Python ---
COPY --from=uv /uv /uvx /usr/local/bin/
ENV UV_PYTHON_INSTALL_DIR=/opt/python \
    UV_PYTHON_PREFERENCE=only-managed
RUN uv python install --default && \
    ln -sf "$(uv python find)" /usr/local/bin/python3

# pip ships inside the managed Python and vendors its own certifi; keep it current.
ARG PIP_VERSION="26.3"
RUN uv pip install --no-cache --system --break-system-packages "pip==${PIP_VERSION}"

# --- Install Kube-linter ---
ARG KUBELINTER_VERSION="v0.8.3"
RUN curl --fail -sSL "https://github.com/stackrox/kube-linter/releases/download/${KUBELINTER_VERSION}/kube-linter-linux" -o /usr/local/bin/kube-linter && \
    chmod +x /usr/local/bin/kube-linter

# --- Install Kustomize ---
ARG KUSTOMIZE_VERSION="5.8.3"
RUN curl --fail -sSL "https://github.com/kubernetes-sigs/kustomize/releases/download/kustomize%2Fv${KUSTOMIZE_VERSION}/kustomize_v${KUSTOMIZE_VERSION}_linux_amd64.tar.gz" | tar xz -C /usr/local/bin && \
    chmod +x /usr/local/bin/kustomize

# --- Install yq (mikefarah) ---
ARG YQ_VERSION="v4.54.3"
ARG YQ_SHA256="129534601871538efe0ba4c5e62a34fb1d5f469bcb975c4fddeb467d82974973"
RUN curl --fail -sSL "https://github.com/mikefarah/yq/releases/download/${YQ_VERSION}/yq_linux_amd64" -o /usr/local/bin/yq && \
    echo "${YQ_SHA256}  /usr/local/bin/yq" | sha256sum -c - && \
    chmod +x /usr/local/bin/yq

# --- Install Claude Code (native musl binary) ---
# Version and checksum come from
# https://downloads.claude.ai/claude-code-releases/<version>/manifest.json (platform linux-x64-musl).
# Use Alpine's ripgrep; the bundled one is glibc-only.
ARG CLAUDE_CODE_VERSION="2.1.337"
ARG CLAUDE_CODE_SHA256="cd423eaa2cbb6d52e20439213bb2c8828676bd4caad652f824b8b931f157470e"
ENV USE_BUILTIN_RIPGREP=0 \
    DISABLE_AUTOUPDATER=1
RUN curl --fail -sSL "https://downloads.claude.ai/claude-code-releases/${CLAUDE_CODE_VERSION}/linux-x64-musl/claude" -o /usr/local/bin/claude && \
    echo "${CLAUDE_CODE_SHA256}  /usr/local/bin/claude" | sha256sum -c - && \
    chmod +x /usr/local/bin/claude

ENTRYPOINT ["/bin/bash"]
