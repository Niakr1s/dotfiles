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
