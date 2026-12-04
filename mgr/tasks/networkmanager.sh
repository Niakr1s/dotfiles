#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/helpers.sh"

nm_use_iwd() {
  echo "Configuring NetworkManager to use iwd..."
  sudo mkdir -p /etc/NetworkManager/conf.d
  printf "[device]\nwifi.backend=iwd\n" | sudo tee /etc/NetworkManager/conf.d/wifi_backend.conf >/dev/null

  echo "Disabling standalone wpa_supplicant..."
  sudo systemctl disable --now wpa_supplicant.service 2>/dev/null

  echo "Enabling iwd..."
  sudo systemctl enable --now iwd.service 2>/dev/null

  echo "Restarting NetworkManager..."
  sudo systemctl enable --now NetworkManager.service
  sudo systemctl restart NetworkManager.service
}

nm_use_iwd
