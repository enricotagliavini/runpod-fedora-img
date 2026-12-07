#!/bin/bash

set -euo pipefail

# ensure we are authenticated against GHCR before pushing; log in as the user if not
# `podman login --get-login` prints the registry URL when already authenticated and
# exits non-zero (125) otherwise, so the fallback login only runs when required
if [[ -z "$(podman login ghcr.io --get-login 2>/dev/null || true)" ]]; then
    echo "not logged in to ghcr.io — logging in as enricotagliavini"
    podman login ghcr.io -u enricotagliavini --secret=podman_gh_token
fi

podman tag localhost/fedora-lemonade:latest ghcr.io/enricotagliavini/fedora-lemonade:latest
podman push ghcr.io/enricotagliavini/fedora-lemonade:latest

podman image prune -f

