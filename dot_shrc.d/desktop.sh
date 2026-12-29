_borg_compact() {
  echo "Compacting repository to free disk space..."
  sudo borg compact --progress "$repo"
}

backup-etc() {
  local repo="$HOME/drives/hdd1/borg/etc"
  sudo borg create \
    --progress \
    --stats \
    --compression zstd,3 \
    "$repo::{now}" \
    "/etc" ||
    return 1

  _borg_compact "$repo"
}

backup-home() {
  local repo="$HOME/drives/hdd1/borg/home"

  echo "Creating backup..."
  sudo borg create \
    --progress \
    --stats \
    --compression zstd,3 \
    "$repo::{now}" \
    "$HOME" \
    --exclude "$HOME/Videos" \
    --exclude "$HOME/Downloads" \
    --exclude "$HOME/Torrents" \
    --exclude "$HOME/drives" \
    --exclude "$HOME/.config/rpcs3/dev_hdd0/game" \
    --exclude "$HOME/.local/share/libvirt/images" \
    --exclude "$HOME/models" ||
    return 1

  _borg_compact "$repo"
}

backup-docker() {
  local repo="$HOME/drives/hdd1/borg/docker"

  DIRS=(
    "/var/lib/docker/volumes"
  )

  echo "Preparing to backup docker dirs: ${DIRS[*]}"
  echo "The docker service will be stopped NOW!"
  confirm || return 1

  sudo systemctl stop docker.service || true

  echo "Creating backup..."
  sudo borg create \
    --progress \
    --stats \
    --compression zstd,3 \
    "$repo::{now}" \
    "${DIRS[@]}" ||
    return 1

  sudo systemctl start docker.service || true

  _borg_compact "$repo"
}

backup-models() {
  rsync \
    -avP \
    "$HOME/models/" \
    "$HOME/drives/hdd1/models"
}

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
  local -a ASK_CMD=(env OPENCODE_DISABLE_PROJECT_CONFIG=1 opencode run --agent ask --title ask)
  if [ -t 0 ]; then
    "${ASK_CMD[@]}" "$*" | glow -
  else
    "${ASK_CMD[@]}" "$*" <&0 | glow -
  fi
}

alias say='CUDA_VISIBLE_DEVICES=0 $HOME/bin/say'
alias news='TGDIGEST_MODEL=muse-glimmer tgdigest summarize --tts --last-hours 3 | CUDA_VISIBLE_DEVICES=0 say'
