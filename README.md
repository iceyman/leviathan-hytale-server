# leviathan-hytale-server

Custom Docker image for self-hosting Hytale dedicated servers with Leviathan Panel.

## What this does differently

The stock setup requires SSH access to manually run the Hytale Downloader,
authorize via OAuth2, and manually extract the downloaded zip. This image
bakes the downloader in at build time and handles all of that inside the
container's own startup:

- First boot: prints both required OAuth2 authorizations (the downloader's,
  then the server's own) straight to the container's normal output —
  visible in the panel's Console tab like any other startup message.
- Every boot after that: detects the server is already set up and skips
  straight to launching Java.

No SSH needed for first-time setup — just watch the Console tab.

## One-time setup for this repo

Nothing to configure — GitHub Actions authenticates to GitHub's own
Container Registry (GHCR) automatically using a token it generates for
every run. No Docker Hub account, no manual secrets.

1. Push this repo to GitHub as `leviathan-hytale-server`.
2. Push to `main` (or run the workflow manually from the Actions tab) — it
   builds and pushes the image automatically to
   `ghcr.io/<your-github-username>/hytale-server:latest`.
3. **One manual step GitHub requires for safety:** GHCR packages are
   private by default the first time they're created. Go to your GitHub
   profile → Packages → `hytale-server` → Package settings → change
   visibility to Public. Otherwise your server won't be able to pull the
   image without its own separate GHCR login.

## Using it in Leviathan Panel

The blueprint's `image` field should be
`ghcr.io/<your-github-username>/hytale-server:latest`.

## Rebuilding after a Hytale update

If Hytale ships a new server version, just re-run the workflow (or push an
empty commit) — the image always fetches the latest downloader at build
time, and the downloader itself always fetches the latest server release
when it runs.
