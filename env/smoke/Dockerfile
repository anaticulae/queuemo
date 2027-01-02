# =============================================================================
# C O P Y R I G H T
# -----------------------------------------------------------------------------
# Copyright (c) 2022-2023 by Helmut Konrad Schewe. All rights reserved.
# This file is property of Helmut Konrad Schewe. Any unauthorized copy,
# use or distribution is an offensive act against international law and may
# be prosecuted under federal law. Its content is company confidential.
# =============================================================================

FROM python:3.15.2-slim AS builder

ENV PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1 \
    PYTHONDONTWRITEBYTECODE=1

WORKDIR /build

# Install application metadata first for better build caching.
COPY pyproject.toml README LICENSE ./

# Build/install application dependencies.
RUN python -m pip install --no-cache-dir --prefix=/install .[dev]

# --------------------------------------------------
# Smoke image
# --------------------------------------------------

FROM ghcr.io/anaticulae/queuemo-prod:current AS smoke

# Application configuration.
# qcon:DEV_CACHED_ROOT
ENV VIEWO_HELPDESK=/data/helpdesk \
    HOVERPOWER_STORE=/data/hoverpower/repo \
    DEV_CACHED_ROOT=/tmp/dev/cached \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# Install OS dependencies as root.
USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        curl \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

# Install application.
COPY --from=builder /install /usr/local

# Copy smoke-test entrypoint.
COPY --chmod=0555 \
    env/smoke/entrypoint.sh \
    /usr/local/bin/docker-entrypoint.sh

# Create writable directories.
RUN mkdir -p "$VIEWO_HELPDESK" "$HOVERPOWER_STORE" \
    && mkdir -p "$DEV_CACHED_ROOT" \
    && chown -R 10001:10001 /data "$DEV_CACHED_ROOT"

# Drop privileges.
USER 10001:10001

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
