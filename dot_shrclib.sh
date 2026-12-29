confirm() {
  printf "%s [y/N]: " "${1:-Continue?}"
  read -r reply
  case "$reply" in
  [yY]) return 0 ;;
  *) return 1 ;;
  esac
}
