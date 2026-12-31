#!/usr/bin/env bash
# Recreate .venv using the wheels saved by backup-wheels.sh (see docs/NFS.md)
# Stop the daemon first, and run postreceive.sh afterwards.
set -euo pipefail
shopt -s nullglob

cd "$(dirname "${BASH_SOURCE[0]}")"

wheels=(~/wheels/*.whl)
if ((${#wheels[@]} == 0)); then
  echo "No wheels in ~/wheels, nothing to restore" >&2
  exit 1
fi
if [[ -e .venv.old ]]; then
  echo ".venv.old already exists, delete it first" >&2
  exit 1
fi

# The package name is everything before the first dash
mapfile -t packages < <(printf '%s\n' "${wheels[@]##*/}" | cut -d- -f1 | sort -u)

if [[ -e .venv ]]; then
  mv .venv .venv.old
fi
uv venv
uv pip install --no-deps --no-index --find-links ~/wheels "${packages[@]}"
