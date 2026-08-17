# Custom Hytale server image — bakes in the downloader binary and a smart
# entrypoint that handles first-time OAuth2 auth, download, and extraction
# natively inside the container. The download command below mirrors the
# exact wget+unzip approach already proven working in Leviathan Panel's own
# Phase 1 pre_install_url logic against this same URL.
FROM eclipse-temurin:25-jre

RUN apt-get update -qq \
    && apt-get install -y -q --no-install-recommends wget unzip ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /home/container

# Bake the downloader binaries into the image at build time, so a fresh
# container never needs its own separate Phase 1 install step for this.
# IMPORTANT: /home/container is Leviathan Panel's universal volume mount
# point for every server (confirmed in local_docker.py) — anything baked
# into the image at that path gets completely hidden the moment the panel
# mounts the actual server volume there at runtime. Baking the downloader
# there directly was a real bug caught on a live deploy: after Reinstall
# (fresh, empty volume), /home/container showed completely empty even
# though this RUN step had genuinely put files there at build time. Fixed
# by baking into /opt instead — outside any mount point — and having
# entrypoint.sh copy it into /home/container itself if missing there.
RUN mkdir -p /opt/hytale-downloader \
    && wget -q "https://downloader.hytale.com/hytale-downloader.zip" -O /tmp/pack.zip \
    && unzip -q -o /tmp/pack.zip -d /opt/hytale-downloader \
    && rm -f /tmp/pack.zip \
    && chmod +x /opt/hytale-downloader/hytale-downloader-linux-amd64 2>/dev/null || true

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Note: eclipse-temurin runs as root by default (confirmed, not assumed —
# this is a common point of confusion). That's fine here: it avoids the
# exact PUID/PGID mismatch that caused Satisfactory to refuse to start
# earlier tonight, since there's no user-switching expectation with this
# base image at all.

ENTRYPOINT ["/entrypoint.sh"]
