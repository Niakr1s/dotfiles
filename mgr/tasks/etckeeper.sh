#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/helpers.sh"

PKGS=(
  etckeeper
)

pkg_install "${PKGS[@]}"

log_info "Creating symlink for .gitconfig..."
sudo ln -s ~/.gitconfig /root/.gitconfig

GIT_DIR="/etc/.git"
log_info "Initializing and making initial config..."
if [[ -d "$GIT_DIR" ]]; then
  log_info "$GIT_DIR exists, skipping initalizing."
else
  sudo etckeeper init
  sudo etckeeper commit "initial"
fi

log_info "Enabling daily commit..."
sudo systemctl enable --now etckeeper.timer
