SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib.sh"

set -o pipefail

PKGS=(
  aur/nvidia-pstated
  llama-cpp ggml-cuda
  aur/llama-swap-bin
  aur/sunshine-bin
)

PKGBUILDS=(
)

PKGS_REMOVE=(
)

FLATPAKS=(
)

GO_PKGS=(
)

CARGO_PKGS=(
)

UV_PKGS=(
  comfy-cli
)

AM_PKGS=(
)

ASDF_PLUGINS=(
)

pkg_install "${PKGS[@]}"
pkgbuild_install "${PKGBUILDS[@]}"
pkg_remove "${PKGS_REMOVE[@]}"
flatpak_install "${FLATPAKS[@]}"
go_install "${GO_PKGS[@]}"
cargo_install "${CARGO_PKGS[@]}"
am_install "${AM_PKGS[@]}"
asdf_install "${ASDF_PLUGINS[@]}"
uv_install "${UV_PKGS[@]}"
