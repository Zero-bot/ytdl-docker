# syntax=docker/dockerfile:1

# --- Deno binary (pinned by digest) ---
FROM denoland/deno:bin-2.9.10@sha256:dcadea25f8b10026c9242f00d966e51563ef3adaee5d25cc9d2ae416835980c6 AS deno

# --- Final image ---
FROM python:3.15-slim@sha256:65a65fc7b30b06cb6df4930fd4650697cb23f4c2698ab81fc87e4b031bc36928

ARG YTDLP_VERSION=2026.10.26

# hadolint ignore=DL3008
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        ffmpeg \
    && rm -rf /var/lib/apt/lists/*

COPY --from=deno /deno /usr/local/bin/deno

COPY requirements.lock /tmp/requirements.lock
RUN pip install --no-cache-dir --require-hashes -r /tmp/requirements.lock \
    && rm /tmp/requirements.lock

RUN yt-dlp --version && deno --version

RUN groupadd -g 10001 ytdl \
    && useradd -u 10001 -g ytdl -s /sbin/nologin -M ytdl

COPY --chmod=0755 entrypoint.sh /usr/local/bin/ytdl

ENV XDG_CACHE_HOME=/tmp/cache \
    DENO_DIR=/tmp/deno

WORKDIR /downloads
RUN chown 10001:10001 /downloads
USER 10001

ENTRYPOINT ["ytdl"]
