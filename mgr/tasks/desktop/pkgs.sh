SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib.sh"

set -o pipefail

PKGS=(
  aur/nvidia-pstated
  llama-cpp ggml-cuda
  # chaotic-aur/apollo # sunshine alternative
  aur/llama-swap-bin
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

AM_PKGS=(
  sunshine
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
