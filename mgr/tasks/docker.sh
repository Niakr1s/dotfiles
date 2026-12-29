#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib.sh"

ensure_btrfs_subvolume() {
  local target_dir="$1"

  # 1. Exit early if it is already a Btrfs subvolume
  if sudo btrfs subvolume show "$target_dir" &>/dev/null; then
    log_info "$target_dir is already a Btrfs subvolume, skipping."
    return 0
  fi

  # 2. Stop services and remove existing directory if present
  if [ -e "$target_dir" ]; then
    log_info "Stopping Docker and containerd services..."
    sudo systemctl stop docker.service docker.socket containerd.service 2>/dev/null || true

    log_info "Removing existing $target_dir..."
    # Clean up any nested Btrfs subvolumes first, just in case
    sudo btrfs subvolume list -o "$target_dir" 2>/dev/null | awk '{print $NF}' | while read -r sub; do
      sudo btrfs subvolume delete "/$sub" 2>/dev/null || true
    done
    sudo rm -rf "$target_dir"
  fi

  # 3. Create the new subvolume
  log_info "Creating Btrfs subvolume at $target_dir"
  sudo btrfs subvolume create "$target_dir"
}

start_docker_services() {
  sudo systemctl enable --now docker.service
  sudo systemctl restart containerd.service docker.service
}

PKGS=(
  docker
  docker-compose
  lazydocker
  docker-buildx
)

pkg_install "${PKGS[@]}"

ensure_btrfs_subvolume "/var/lib/docker"
ensure_btrfs_subvolume "/var/lib/containerd"
start_docker_services

log_info "Docker installed!"
