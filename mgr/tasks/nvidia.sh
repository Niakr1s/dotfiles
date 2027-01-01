#!/usr/bin/env bash
# NVIDIA setup (desktop only — the laptop has an Intel GPU):
#   - nvidia-container-toolkit, nvidia-prime packages
#   - nvidia-pstated daemon to manage GPU performance states

set -e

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

install_gpuoc_service() {
  echo "Installing gpuoc service"

  local bin_path="$HOME/bin/gpuoc"
  local service_file="/etc/systemd/system/gpuoc.service"

  sudo tee "$service_file" >/dev/null <<EOF
[Unit]
Description=Apply CMP tuning profile
After=nvidia-persistenced.service

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=${bin_path} -g "CMP 50HX" -c 225 -m 1250 --max-clock 1950
ExecStart=${bin_path} -g "RTX 4070" -c 150 -m 4000 --max-clock 2750

[Install]
WantedBy=multi-user.target
EOF

  sudo systemctl daemon-reload
}

container_toolkit_install
install_gpuoc_service
