#!/usr/bin/env bash
# Copy the wheels uv compiled on the prod server to ~/wheels (see docs/NFS.md)
set -euo pipefail
shopt -s nullglob

# Exact depth on purpose: searching the whole cache takes forever on NFSN
wheels=("$(uv cache dir)"/sdists-v*/pypi/*/*/*/*freebsd*.whl)
if ((${#wheels[@]} == 0)); then
  echo "No compiled wheels found in the uv cache" >&2
  exit 1
fi

mkdir -p ~/wheels
cp -v "${wheels[@]}" ~/wheels/
