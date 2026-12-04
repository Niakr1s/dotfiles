SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib/helpers.sh"

systemd_enable_user_unit "cosmic-watchlock@DP-1.service"
systemd_enable_user_unit "llama@1.service"
systemd_enable_user_unit "searxng.service"

echo 'NVIDIA_PSTATED_ARGS="-i 1"' | sudo tee "/etc/conf.d/nvidia-pstated"
systemd_enable_system_unit "nvidia-pstated.service"
