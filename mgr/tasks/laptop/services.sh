SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib/helpers.sh"

systemd_enable_user_unit "cosmic-watchlock@eDP-1.service"
systemd_enable_user_unit "cosmic-autorotate-laptop.service"
systemd_enable_user_unit "cosmic-gestures-laptop.service"
