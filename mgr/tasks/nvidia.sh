#!/usr/bin/env bash
# NVIDIA setup (desktop only — the laptop has an Intel GPU):
#   - nvidia-container-toolkit, nvidia-prime packages
#   - nvidia-pstated daemon to manage GPU performance states

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/helpers.sh"

PKGS=(
  nvidia-open
  nvidia-utils lib32-nvidia-utils
  nvidia-settings
  cuda
)

pkg_install "${PKGS[@]}"

function container_toolkit_install() {
  pkg_install nvidia-container-toolkit
  podman run --device nvidia.com/gpu=all --rm fedora:latest nvidia-smi
}

container_toolkit_install

flatpak update
