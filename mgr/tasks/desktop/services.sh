SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib/helpers.sh"

systemd_enable_user_unit "cosmic-watchlock@DP-1.service"
systemd_enable_user_unit "llama@1.service"
systemd_enable_user_unit "searxng.service"
systemd_enable_system_unit "nvidia-pstated@1.service"
