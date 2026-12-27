#!/usr/bin/env bash
# NVIDIA setup (desktop only — the laptop has an Intel GPU):
#   - nvidia-container-toolkit, nvidia-prime packages
#   - nvidia-pstated daemon to manage GPU performance states

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib.sh"

PKGS=(
  nvidia-open
  nvidia-utils lib32-nvidia-utils
  nvidia-settings

  cuda
  nccl
)

pkg_install "${PKGS[@]}"

function container_toolkit_install() {
  pkg_install nvidia-container-toolkit
  # podman run --device nvidia.com/gpu=all --rm fedora:latest nvidia-smi
}

install_nvidia_pstated() {
  local url="https://github.com/sasha0552/nvidia-pstated/releases/download/v1.0.9/nvidia-pstated"
  local dest="/usr/local/bin/nvidia-pstated"
  local service_file="/etc/systemd/system/nvidia-pstated@.service"

  log_info "Downloading nvidia-pstated..."
  sudo curl -L "$url" -o "$dest"

  log_info "Setting executable permissions..."
  sudo chmod +x "$dest"

  log_info "Creating systemd service file..."
  sudo tee "$service_file" >/dev/null <<'EOF'
[Unit]
Description=A daemon that automatically manages the performance states of NVIDIA GPUs
After=systemd-udev-settle.service

[Service]
DynamicUser=yes
ExecStart=/usr/local/bin/nvidia-pstated -i %i
Restart=on-failure
RestartSec=1s

[Install]
WantedBy=multi-user.target
EOF

  log_info "Reloading systemd manager configuration..."
  sudo systemctl daemon-reload

  log_info "To enable nvidia-pstated service run: 'sudo systemctl enable --now nvidia-pstated@1.service', where the number after @1 corresponds for needed GPU number from nvidia-smi"
}

install_cmp_tune_service() {
  echo "Installing cmp-tune-profile service"

  local profile="${1:-llm}"
  local config_dir="$HOME/.config/cmp-tune"
  local bin_path="$HOME/bin/cmp-tune"
  local service_file="/etc/systemd/system/cmp-tune-profile.service"
  local service_config="/etc/cmp-tune.conf"

  sudo tee "$service_file" >/dev/null <<EOF
[Unit]
Description=Apply CMP tuning profile
After=nvidia-persistenced.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=${config_dir}
ExecStart=${bin_path} apply ${profile}

[Install]
WantedBy=multi-user.target
EOF

  sudo tee "$service_config" >/dev/null <<EOF
# Card defaults: full power limit, no offsets, no clock lock.
[stock]

# Measured good on CMP 50HX: ~170 W with the curve shifted up and memory
# overclocked, held at 2100 MHz.
[efficient]
power_w = 170
core_offset = 225
mem_offset = 1000
clock_max = 2100

# Same tuning, lower ceiling for a cooler and quieter card.
[quiet]
power_w = 130
core_offset = 225
clock_max = 1500

# Full power limit, no clock lock, curve left alone.
[max]
power_w = 225

# Sweet spot for llm generation
[llm]
power_w = 225
core_offset = 225
mem_offset = 1250
clock_max = 1950
EOF

  sudo systemctl daemon-reload
}

container_toolkit_install
install_cmp_tune_service llm
