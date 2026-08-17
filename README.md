# hytale-server

Custom Docker image for self-hosting Hytale dedicated servers with Leviathan Panel.

## What this does differently

The stock setup requires SSH access to manually run the Hytale Downloader,
authorize via OAuth2, and — until a recent panel fix — manually extract the
downloaded zip. This image bakes the downloader in at build time and handles
all of that inside the container's own startup:

- First boot: prints the OAuth2 URL and device code straight to the
  container's normal output (visible in the panel's Console tab like any
  other startup message), waits for you to authorize, downloads the server
  files, and extracts them automatically.
- Every boot after that: detects the server is already set up and skips
  straight to launching Java.

No SSH needed for first-time setup — just watch the Console tab.

## One-time setup for this repo

1. Push this repo to GitHub.
2. On Docker Hub, create an access token: Account Settings → Security →
   New Access Token.
3. In this GitHub repo: Settings → Secrets and variables → Actions, add two
   repository secrets:
   - `DOCKERHUB_USERNAME` — your Docker Hub username (`iceymidgit`)
   - `DOCKERHUB_TOKEN` — the access token from step 2
4. Push to `main` (or run the workflow manually from the Actions tab) — it
   builds and pushes `iceymidgit/hytale-server:latest` automatically.

## Using it in Leviathan Panel

Once the image is on Docker Hub, update the Hytale blueprint's `image`
field to `iceymidgit/hytale-server:latest` and remove the
`pre_install_url` / `pre_install_paths` fields, since the image now
handles the downloader itself — Phase 1 has nothing left to do.

## Rebuilding after a Hytale update

If Hytale ships a new server version, just re-run the workflow (or push an
empty commit) — the image always fetches the latest downloader at build
time, and the downloader itself always fetches the latest server release
when it runs.
