#!/bin/bash
set -euo pipefail

# Resolve the base image straight from the Dockerfile (single source of truth):
# skip comment lines, take the first FROM, strip indentation / stage name
# / "docker://" prefix so we can pull it before building.
base_image=$(awk '
    BEGIN { IGNORECASE = 1 }
    /^[[:space:]]*#/ { next }                                   # ignore comments
    $0 ~ /^[[:space:]]*from[[:space:]]/ {                       # first non-comment FROM
        sub(/^[[:space:]]*from[[:space:]]+/, "")                # drop leading whitespace + FROM keyword
        sub(/[[:space:]]+as[[:space:]].*$/, "")                 # drop any "AS stage" suffix
        sub(/^docker:\/+/, "")                                  # strip docker:// prefix
        print
        exit
    }
' Dockerfile)

if [[ -z "$base_image" ]]; then
    echo "build.sh: no FROM line found in Dockerfile, cannot determine image to pull" >&2
    exit 1
fi

# Ensure the latest version of that base image is present before building.
podman pull "$base_image" --policy newer

podman build "$@" -t fedora-lemonade .
podman image prune -f
