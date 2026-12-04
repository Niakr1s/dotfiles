SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/helpers.sh"

systemd_enable_system_unit "sshd.service"
systemd_enable_system_unit "paccache.timer"
systemd_enable_user_unit "syncthing.service"
systemd_enable_user_unit "xhost-root.service"
systemd_enable_user_unit "kiwix.service"
