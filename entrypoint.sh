#!/bin/bash
# Custom Hytale entrypoint — handles first-time OAuth2 auth + download +
# extraction natively inside the container, so the auth URL/code print
# straight to the Console tab like any other startup message, and the
# container doesn't crash-loop waiting for a jar that doesn't exist yet.
set -e
cd /home/container

if [ -f "Server/HytaleServer.jar" ]; then
    echo "[entrypoint] HytaleServer.jar already present — skipping download."
else
    echo "[entrypoint] First-time setup: no HytaleServer.jar found yet."
    echo "[entrypoint] Starting the Hytale Downloader — watch below for your auth URL and code."
    chmod +x ./hytale-downloader-linux-amd64 2>/dev/null || true
    ./hytale-downloader-linux-amd64

    echo "[entrypoint] Download finished — extracting server files..."
    ZIP_FILE=$(ls -t *.zip 2>/dev/null | grep -E '^[0-9]+(\.[0-9]+)+\.zip$' | head -n1)
    if [ -z "$ZIP_FILE" ]; then
        echo "[entrypoint] ERROR: no downloaded server zip found (expected something like 0.5.9.zip)."
        exit 1
    fi

    EXTRACT_DIR=".hytale_extract_tmp"
    rm -rf "$EXTRACT_DIR"
    mkdir -p "$EXTRACT_DIR"
    unzip -q -o "$ZIP_FILE" -d "$EXTRACT_DIR"

    JAR_PATH=$(find "$EXTRACT_DIR" -name "HytaleServer.jar" -print -quit)
    if [ -z "$JAR_PATH" ]; then
        echo "[entrypoint] ERROR: extracted the archive but couldn't find HytaleServer.jar anywhere inside it."
        exit 1
    fi
    JAR_DIR=$(dirname "$JAR_PATH")

    ASSETS_PATH=$(find "$EXTRACT_DIR" -name "Assets.zip" -print -quit)

    mkdir -p Server
    # Move everything alongside the jar into Server/, except Assets.zip if
    # it's co-located — that needs to end up at the volume root instead.
    for f in "$JAR_DIR"/*; do
        base=$(basename "$f")
        if [ -n "$ASSETS_PATH" ] && [ "$f" = "$ASSETS_PATH" ]; then
            continue
        fi
        mv "$f" "Server/$base"
    done

    if [ -n "$ASSETS_PATH" ] && [ -f "$ASSETS_PATH" ]; then
        mv "$ASSETS_PATH" "Assets.zip"
    fi

    rm -rf "$EXTRACT_DIR"
    echo "[entrypoint] Extraction complete."
fi

echo "[entrypoint] Starting Hytale server..."
exec java \
    -XX:InitialRAMPercentage="${INITIAL_RAM_PERCENT:-50}" \
    -XX:MaxRAMPercentage="${MAX_RAM_PERCENT:-75}" \
    -XX:+UseContainerSupport \
    -XX:AOTCache=HytaleServer.aot \
    -jar Server/HytaleServer.jar \
    --assets Assets.zip
