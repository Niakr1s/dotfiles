#!/usr/bin/env bash

# Core package set shared by both machines (desktop & laptop).
# Desktop-only heavy stuff lives in the other tasks (see profiles/).
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib.sh"

set -o pipefail

PKG_URLS=(
  # "https://github.com/mops1k/plasma-keyboard-custom/releases/download/v6.7.90-custom-r47/kcm-plasma-keyboard-custom-6.7.90-1.fc44.x86_64.rpm|kcm-plasma-keyboard-custom"
  # "https://github.com/mops1k/plasma-keyboard-custom/releases/download/v6.7.90-custom-r47/plasma-keyboard-custom-6.7.90-1.fc44.x86_64.rpm|plasma-keyboard-custom"
)

PKGS=(
  zsh
  zsh-autosuggestions
  zsh-completions
  zsh-history-substring-search
  zsh-syntax-highlighting

  pacman-contrib
  devtools # pkgctl
  base-devel
  man-pages
  bash-completion
  git man-db
  wl-clipboard
  rsync
  duperemove

  ufw
  eza tree bat fd fzf ripgrep
  chaotic-aur/ripdrag
  compsize
  tmux
  imagemagick
  bottom nvtop
  yazi
  glow
  duf
  gdu
  aria2
  borg
  chezmoi fastfetch
  neovim
  fzf zoxide
  lazygit
  tealdeer
  syncthing
  mediainfo
  direnv
  calc
  trash-cli
  yt-dlp
  pax-utils # lddtree
  hyperfine
  tdf tesseract-data-eng
  caddy mkcert
  scanmem # cheat engine alternative
  weechat
  tmuxp
  wlopm
  renameutils
  sshfs
  kiwix-desktop kiwix-tools
  chaotic-aur/topgrade
  ffmpeg
  xorg-xhost
  libinput-tools
  iio-sensor-proxy
  jp2a
  chaotic-aur/joystickwake
  inotify-tools

  # needed to run this to make android phone appear in nautilus sidebar
  # systemctl --user restart gvfs-daemon gvfs-mtp-volume-monitor
  # nautilus -q
  android-udev gvfs-mtp # android auto mount

  chaotic-aur/apollo # sunshine alternative

  bubblewrap
  opencode

  # archive
  unarchiver zip unzip unrar lz4 7zip

  # doc stuff
  ghostscript poppler poppler-data
  djvulibre libgxps libspectre texlive-basic

  # codecs
  gst-plugins-good gst-plugins-bad gst-plugins-ugly gst-libav
  qt6-multimedia-ffmpeg

  # python libs
  python-pygments
  python-pyfuse3
  python-pyudev
  python-huggingface-hub
  python-mutagen # mid3iconv

  # prog
  chaotic-aur/asdf-vm
  rust
  go
  npm
  ruby
  uv

  patchelf
  cmake make ninja
  cgdb # it works in tmux normally
  ccache

  # c/c++ libs
  stb

  # c/c++ testing libs
  cmocka
  doctest
  tokei # count lines of code

  # fonts
  noto-fonts
  noto-fonts-emoji
  noto-fonts-cjk
  ttf-liberation
  ttf-dejavu
  ttf-cascadia-code

  # gpu
  vulkan-tools
  lib32-vulkan-icd-loader vulkan-icd-loader

  # gaming
  umu-launcher
  wine
  mangohud gamescope
  gamemode lib32-gamemode
  chaotic-aur/vkbasalt

  # gui
  firefox
  chromium
  gnome-disk-utility
  kitty
  mission-center
  nautilus
  strawberry
  keepassxc
  qbittorrent
  sqlitebrowser
  remmina
  handbrake
  kid3
  mpv
  telegram-desktop
  obs-studio
  chaotic-aur/clash-verge-rev
  easyeffects
  kolourpaint
  gameconqueror
  xreader
  nomacs
  geany
  libreoffice-fresh
  remmina
)

PKGBUILDS=(
  ~/aur/exe
)

PKGS_REMOVE=(
  snixembed
  cosmic-viewer
  lutris
  proton-cachyos-slr
)

AM_PKGS=(
  lossless-cut
  crossmacro
  ventoy
)

ASDF_PLUGINS=(
  zig zls
)

FLATPAKS=(
  # "flathub|com.github.tchx84.Flatseal"

  # "flathub|com.valvesoftware.Steam|--filesystem=xdg-config/MangoHud:ro"
  # "flathub|net.lutris.Lutris|--filesystem=xdg-config/MangoHud:ro" # it works better via flatpak, lol

  # "cosmic|com.github.codevardhan.caffeine-applet"
  # "cosmic|dev.DBrox.CosmicSystemMonitor"
  # "cosmic|io.github.marcelogomes90.cosmic-ext-applet-status-hub"
)

GO_PKGS=(
  github.com/jorgerojas26/lazysql@latest
  github.com/nao1215/gup@latest
)

CARGO_PKGS=(
  chezmoi_modify_manager
  cargo-update
)

UV_PKGS=(
  comfy-cli
  "git+https://github.com/Niakr1s/tgdigest"
)

function post_install() {
  # change shell to zsh
  sudo chsh -s /bin/zsh "$USER"
  # install python versions
  uv python install 3.13
  uv python install 3.14
}

pkg_install "${PKGS[@]}"
pkgbuild_install "${PKGBUILDS[@]}"
pkg_remove "${PKGS_REMOVE[@]}"
flatpak_install "${FLATPAKS[@]}"
go_install "${GO_PKGS[@]}"
cargo_install "${CARGO_PKGS[@]}"
am_install "${AM_PKGS[@]}"
asdf_install "${ASDF_PLUGINS[@]}"
uv_install "${UV_PKGS[@]}"

post_install
