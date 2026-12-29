# Colors for logging
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

log_info() {
  echo -e "${GREEN}[INFO]${NC} $*"
}

log_warn() {
  echo -e "${YELLOW}[WARN]${NC} $*"
}

log_error() {
  echo -e "${RED}[ERROR]${NC} $*" >&2
}

confirm() {
  printf "%s [y/N]: " "${1:-Continue?}"
  read -r reply
  case "$reply" in
  [yY]) return 0 ;;
  *) return 1 ;;
  esac
}

# Check if a command exists
command_exists() {
  command -v "$1" &>/dev/null
}

enable_chaotic_aur() {
  local pacman_conf="/etc/pacman.conf"

  # Check if [chaotic-aur] already exists (ignoring commented-out lines)
  if grep -qE '^\s*\[chaotic-aur\]' "$pacman_conf"; then
    # echo "Chaotic-AUR is already configured in $pacman_conf. Skipping setup."
    return 0
  fi

  echo "Setting up Chaotic-AUR..."

  # 1. Import and locally sign the primary key
  sudo pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com &&
    sudo pacman-key --lsign-key 3056513887B78AEB || return 1

  # 2. Install the keyring and mirrorlist packages
  sudo pacman -U --noconfirm \
    'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst' \
    'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst' || return 1

  # 3. Append the repository to /etc/pacman.conf
  printf '\n[chaotic-aur]\nInclude = /etc/pacman.d/chaotic-mirrorlist\n' | sudo tee -a "$pacman_conf" >/dev/null

  # 4. Sync repositories and update the system
  sudo pacman -Syu
}

AUR_HELPER="paru" # user paru, because yay can't create .SRCINFO by itself

ensure_and_configure_aur_helper() {
  which $AUR_HELPER &>/dev/null || sudo pacman -S "${args[@]}" chaotic-aur/$AUR_HELPER

}

# Install one or more APT packages
pkg_install() {
  enable_chaotic_aur

  local args=("--noconfirm" "--needed")
  ensure_and_configure_aur_helper

  local pkgs=("$@")
  log_info "Installing: ${pkgs[*]}"
  $AUR_HELPER -S "${args[@]}" "${pkgs[@]}"
}

pkgbuild_install() {
  local args=("--noconfirm" "--needed")
  ensure_and_configure_aur_helper

  for path in "$@"; do
    log_info "pkgbuild_install: '$path'"
    $AUR_HELPER -Bi "${args[@]}" "$path"
  done
}

# Download and install rpms
pkg_url_install() {
  local tmpdir
  tmpdir=$(mktemp -d)
  cd "$tmpdir" || return 1

  for spec in "$@"; do
    local url="${spec%|*}"      # part before the pipe
    local pkgname="${spec##*|}" # part after the pipe
    if ! rpm -q "$pkgname" >/dev/null 2>&1; then
      wget -O "$pkgname.rpm" "$url" &&
        echo "Downloaded: $url" || echo "Failed: $spec" >&2
    else
      echo "Already installed, skipping: $pkgname"
    fi
  done

  sudo dnf install -y ./*.rpm
}

# Install one or more APT packages
pkg_remove() {
  local pkgs=("$@")
  log_info "Removing: ${pkgs[*]}"

  for pkg in "${pkgs[@]}"; do
    sudo pacman -Rns --noconfirm "$pkg" || true
  done
}

flatpak_install() {
  # flatpak remote-add --if-not-exists --user cosmic https://apt.pop-os.org/cosmic/
  flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo
  flatpak override --user --env=VK_LOADER_DRIVERS_SELECT="*" # needed for correct nvidia GPU work

  local pkgs=("$@")
  log_info "Installing: ${pkgs[*]}"

  for entry in "${pkgs[@]}"; do
    IFS='|' read -r repo id overrides <<<"$entry"
    flatpak install -y "$repo" "$id"
    # shellcheck disable=SC2086
    [[ -n "$overrides" ]] && flatpak override --user $overrides "$id"
  done
}

# Install a AM package
am_install() {
  command_exists am || {
    curl -sSf https://raw.githubusercontent.com/ivan-hc/AM/main/AM-INSTALLER | sh -s -- -i am
  }

  local pkgs=("$@")
  for pkg in "${pkgs[@]}"; do
    if command_exists "$pkg"; then
      log_info "Skipping AM package (exists): $pkg"
    else
      log_info "Installing AM package: $pkg"
      am -i "$pkg"
    fi
  done
}

# Install a Go package via go install
#
# Each entry is "<pkg>". To add flags for a specific package, append
# "| <args>" after it (e.g. "@latest|--tags a,b,c"); those args apply only
# to that one package's `go install`.
go_install() {
  command_exists go || {
    pkg_install go
  }

  local gobin
  gobin="$(go env GOBIN)"
  if [[ -z "$gobin" ]]; then
    gobin="$(go env GOPATH)/bin"
  fi

  local pkgs=("$@")
  local entry pkg bin_name extra=()
  for entry in "${pkgs[@]}"; do
    extra=() # Reset flags for each iteration
    if [[ "$entry" == *"|"* ]]; then
      pkg="${entry%%|*}"
      read -ra extra <<<"${entry#*|}"
    else
      pkg="$entry"
    fi

    # Strip '@version' and extract the last path segment as the binary name
    bin_name="${pkg%%@*}"
    bin_name="${bin_name##*/}"

    # Handle Go major version suffixes (e.g., .../v2 -> parent dir name)
    if [[ "$bin_name" =~ ^v[0-9]+$ ]]; then
      bin_name="${pkg%%@*}"
      bin_name="${bin_name%/*}"
      bin_name="${bin_name##*/}"
    fi

    if [[ -x "$gobin/$bin_name" ]]; then
      log_info "Go package already installed: $bin_name ($gobin/$bin_name)"
      continue
    fi

    if ((${#extra[@]})); then
      log_info "Installing Go package: $pkg (flags: ${extra[*]})"
      go install "${extra[@]}" "$pkg"
    else
      log_info "Installing Go package: $pkg"
      go install "$pkg"
    fi
  done
}

# Install a Cargo package
cargo_install() {
  command_exists cargo || {
    pkg_install rust
  }

  local pkgs=("$@")
  for pkg in "${pkgs[@]}"; do
    log_info "Installing Cargo package: $pkg"
    cargo install "$pkg"
  done
}

uv_install() {
  command_exists uv || pkg_install uv

  local pkgs=("$@")
  for pkg in "${pkgs[@]}"; do
    log_info "Installing uv tool: $pkg"
    uv tool install "$pkg"
  done
}

asdf_install() {
  command_exists asdf || {
    pkg_install asdf
  }

  local plugins=("$@")
  for plugin in "${plugins[@]}"; do
    asdf plugin add "$plugin"
  done

  (cd "$HOME" && asdf install)
}

add_sudoers_systemctl() {
  local service="${1:?Usage: add_sudoers_systemctl <service-name>}"
  local sudoers_file="/etc/sudoers.d/${service//[@.]/_}"
  local cmds=(start stop restart status is-active)
  local rule="${USER} ALL=(ALL) NOPASSWD:"
  local first=1
  for c in "${cmds[@]}"; do
    if [ $first -eq 1 ]; then first=0; else rule+=","; fi
    rule+=" /bin/systemctl ${c} ${service}"
  done

  echo "$rule" | sudo visudo -c -f - >/dev/null || {
    echo "invalid rule" >&2
    return 1
  }
  echo "$rule" | sudo install -m 0440 -o root -g root /dev/stdin "$sudoers_file"
}

systemd_enable_system_unit() {
  local unit="$1"
  log_info "Enabling system unit: $unit"
  sudo systemctl enable --now "$unit"
}

systemd_enable_user_unit() {
  local unit="$1"
  log_info "Enabling user unit: $unit"
  systemctl --user enable --now "$unit"
}
