#!/usr/bin/env bash

# Core package set shared by both machines (desktop & laptop).
# Desktop-only heavy stuff lives in the other tasks (see profiles/).
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/helpers.sh"

set -o pipefail

PKG_URLS=(
  # "https://github.com/mops1k/plasma-keyboard-custom/releases/download/v6.7.90-custom-r47/kcm-plasma-keyboard-custom-6.7.90-1.fc44.x86_64.rpm|kcm-plasma-keyboard-custom"
  # "https://github.com/mops1k/plasma-keyboard-custom/releases/download/v6.7.90-custom-r47/plasma-keyboard-custom-6.7.90-1.fc44.x86_64.rpm|plasma-keyboard-custom"
)

PKGS=(
  devtools # pkgctl
  base-devel
  bash-completion
  git man-db
  wl-clipboard

  ufw
  eza tree bat fd fzf ripgrep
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
  nvim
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
  topgrade
  ffmpeg
  xorg-xhost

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

  # prog
  asdf-vm
  rust
  go
  npm
  ruby
  uv

  patchelf
  cmake make ninja
  ccache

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
  lutris umu-launcher
  cachyos-proton-slr
  mangohud gamescope
  gamemode lib32-gamemode
  vkbasalt

  # gui
  firefox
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
  clash-verge-rev
  easyeffects
  kolourpaint
  gameconqueror
  xreader
  cosmic-viewer
  gpu-screen-recorder-gtk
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

function post_install() {
  # enable lingering
  # loginctl enable-linger "$USER"

  # enable overcommit memory for virtual machines
  # echo "vm.overcommit_memory = 1" | sudo tee /etc/sysctl.d/99-vm-overcommit_memory.conf
  # sudo sysctl --system &>/dev/null

  systemctl --user enable --now syncthing.service
  systemctl --user enable --now xhost-root.service

  # this fixes obs studio video capture source selection
  systemctl --user restart pipewire wireplumber xdg-desktop-portal

  # enable sshd
  sudo systemctl enable --now sshd.service

  # install python versions
  uv python install 3.13
  uv python install 3.14

  # fix alt+shift switch keyboard layouts in a file
  # /etc/X11/xorg.conf.d/00-keyboard.conf
  sudo localectl set-x11-keymap us pc105 "" ""
}

enable_chaotic_aur

pkg_install "${PKGS[@]}"
pkg_url_install "${PKG_URLS[@]}"

pkg_remove "${PKGS_REMOVE[@]}"
flatpak_install "${FLATPAKS[@]}"
go_install "${GO_PKGS[@]}"
cargo_install "${CARGO_PKGS[@]}"
am_install "${AM_PKGS[@]}"
asdf_install "${ASDF_PLUGINS[@]}"

post_install
