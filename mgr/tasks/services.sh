SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib.sh"

systemd_enable_system_unit "sshd.service"

# clean pacman and makepkg cache
# see ~/.config/pacman/makepkg.conf
echo 'PACCACHE_ARGS="-k2 -c /var/cache/pacman/pkg -c /home/user/.cache/pkg"' | sudo tee /etc/conf.d/pacman-contrib
systemd_enable_system_unit "paccache.timer"

systemd_enable_user_unit "syncthing.service"
systemd_enable_user_unit "xhost-root.service"
systemd_enable_user_unit "kiwix.service"
systemd_enable_user_unit "dedup.timer"
systemd_enable_user_unit "fix-desktop-exes.service"
