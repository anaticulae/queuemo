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

# Copy source before installing the project.
COPY queuemo/ ./queuemo/

# Build/install application dependencies.
RUN python -m pip install --no-cache-dir --prefix=/install .


# --------------------------------------------------
# Production image
# --------------------------------------------------

FROM python:3.15.2-slim AS production

ENV PYTHONOPTIMIZE=2 \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONFAULTHANDLER=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# Runtime dependencies only.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        libgl1 \
        libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

# Dedicated unprivileged user.
RUN groupadd --system --gid 10001 app \
    && useradd --system \
        --uid 10001 \
        --gid app \
        --home-dir /app \
        --no-create-home \
        --shell /usr/sbin/nologin \
        app

WORKDIR /app

# Install application.
COPY --from=builder /install /usr/local

# Entrypoint.
COPY --chmod=0555 \
    env/prod/entrypoint.sh \
    /usr/local/bin/docker-entrypoint.sh

# Persistent data directory.
RUN mkdir -p /data/shared/todo \
             /data/shared/ready \
    && chown -R app:app /data

# Application defaults.
ENV SHARED_TODO=/data/shared/todo \
    SHARED_READY=/data/shared/ready \
    SHARED_SPACE=/data/shared/ \
    SHARED_TMP=/tmp \
    JOBS=1200 \
    RUNTIME=1000000 \
    WORKER=16

VOLUME ["/data"]

# Run without root privileges.
USER 10001:10001

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
