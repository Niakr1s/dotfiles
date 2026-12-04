SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/helpers.sh"

log_info "Enabling syncthing..."
systemctl --user enable --now syncthing.service

log_info "Enabling xhost-root..."
systemctl --user enable --now xhost-root.service

log_info "Enabling sshd..."
sudo systemctl enable --now sshd.service
