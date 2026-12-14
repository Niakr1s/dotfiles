alias backup-etc="sudo borg create --progress $HOME/drives/hdd1/borg/etc::{now} /etc"
alias backup-home="sudo borg create --progress $HOME/drives/hdd1/borg/home::{now} $HOME --exclude '$HOME/.config/rpcs3/dev_hdd0/game/*' --exclude '$HOME/drives' --exclude '$HOME/.local/share/libvirt/images' --exclude '$HOME/Videos' --exclude '$HOME/Downloads' --exclude '$HOME/Torrents' --exclude '$HOME/models'"
alias backup-models="rsync -avP ~/models/ ~/drives/hdd1/models"

# Mount
luksMountUmount() {
  local uuid="$1"
  local label="$2"
  local mountDir="$HOME/drives/$label"

  eval "$(
    cat <<EOF
${label}() {
  sudo mkdir -p "${mountDir}"
  sudo cryptsetup luksOpen /dev/disk/by-uuid/${uuid} "${label}"
  sudo mount /dev/mapper/"${label}" "${mountDir}"
}

${label}u() {
  sudo umount "${mountDir}"
  sudo cryptsetup luksClose "${label}"
}
EOF
  )"
}

luksMountUmount "5985a2f1-a9ab-4e9f-ae19-280685145e02" "hdd4"
luksMountUmount "3b5448d2-3780-4cee-8529-caec12d1055e" "hdd20"
luksMountUmount "fabfb454-6de2-412d-8bc7-b56a849c77c7" "hdd24"

ask() {
  if [ -t 0 ]; then
    opencode run --agent ask "$*" | glow -
  else
    opencode run --agent ask "$*" <&0 | glow -
  fi
}
