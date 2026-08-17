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
RUN wget -q "https://downloader.hytale.com/hytale-downloader.zip" -O /tmp/pack.zip \
    && unzip -q -o /tmp/pack.zip -d /home/container \
    && rm -f /tmp/pack.zip \
    && chmod +x /home/container/hytale-downloader-linux-amd64 2>/dev/null || true

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Note: eclipse-temurin runs as root by default (confirmed, not assumed —
# this is a common point of confusion). That's fine here: it avoids the
# exact PUID/PGID mismatch that caused Satisfactory to refuse to start
# earlier tonight, since there's no user-switching expectation with this
# base image at all.

ENTRYPOINT ["/entrypoint.sh"]
