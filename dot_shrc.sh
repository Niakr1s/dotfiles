#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

. "$HOME/.shrclib.sh"

HOST_SHRC="$HOME/.shrc.d/$(uname -n).sh"
if [[ -f "$HOST_SHRC" ]]; then
  . "$HOST_SHRC"
fi

alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias vim='nvim'
alias yay='paru'

PATHS=(
  "$HOME/.asdf/shims"
  "/usr/local/bin"
  "/usr/bin"
  "/bin"
  "$HOME/.local/bin"
  "$HOME/bin"
  "$HOME/node_modules/.bin"
  "$HOME/go/bin"
  "$HOME/.cargo/bin"
  "$HOME/.local/share/chezmoi/mgr"
  "$HOME/.local/share/chezmoi/mgr/tools"
  "$HOME/.config/emacs/bin"
  "/usr/local/cuda/bin"
)
export PATH="$(
  IFS=:
  echo "${PATHS[*]}"
)"

export EDITOR="nvim"
export VISUAL="nvim"

# Ignore commands that start with spaces and duplicates.
export HISTCONTROL=ignoreboth

# Don't add certain commands to the history file.
export HISTORY_IGNORE="(\&|[bf]g|c|clear|history|exit|q|pwd|* --help)"

# TMUX sessions preload
TMUX_SESSIONS=(
  cz
)

if [ -z "$TMUX" ] && command -v tmuxp &>/dev/null; then
  for SESSION in "${TMUX_SESSIONS[@]}"; do
    tmuxp load "$SESSION" -d &>/dev/null
  done
fi

function txl() {
  echo "=== Active Tmux Sessions ==="
  if ! tmux ls 2>/dev/null; then
    echo "(none)"
  fi

  echo ""
  echo "=== Tmuxp Profiles ==="
  if ! tmuxp ls 2>/dev/null; then
    echo "(none)"
  fi
}

function tx() {
  local session="${1:-main}"

  _tmux_connect() {
    if [ -n "$TMUX" ]; then
      tmux switch-client -t "=$1"
    else
      tmux attach -t "=$1"
    fi
  }

  _tmux_new_session() {
    if [ -n "$TMUX" ]; then
      tmux new-session -d -s "$1" && tmux switch-client -t "=$1"
    else
      tmux new-session -s "$1"
    fi
  }

  # 2. Check for exact running session, then tmuxp, then create new
  if tmux has-session -t "=$session" 2>/dev/null; then
    _tmux_connect "$session"
    return 0
  elif ! tmuxp load --yes "$session" &>/dev/null; then
    _tmux_new_session "$session"
    return $?
  fi

  return 0
}

function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  command yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd <"$tmp"
  [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
  command rm -f -- "$tmp"
}

function myip() {
  echo "$(curl -s 2ip.io) (2ip.io)"
  echo "$(curl -s ifconfig.me) (ifconfig.me)"
}

# ALIASES
alias make="make -j$(nproc)"
alias ninja="ninja -j$(nproc)"
alias c="clear"

# Get the error messages from journalctl
alias jctl="journalctl -p 3 -xb"

alias ff="fastfetch"
alias se="sudoedit"

# Chezmoi
alias cz="chezmoi"
alias cze="chezmoi edit"
alias czd="chezmoi diff"
alias czm="chezmoi merge-all"
alias czmm="chezmoi_modify_manager"

# Git
alias gst="git status"
alias gd="git diff"
alias gds="git diff --staged"
alias gp="git push"
alias gl="git pull"
alias gf="git fetch"
alias ga="git add"
alias gc="git commit"

# Eza
ezaCmd() {
  eza --group-directories-first --icons --follow-symlinks "$@"
}
ezaCmdTotal() {
  ezaCmd --total-size "$@"
}
alias l="ezaCmd -a"
alias ll="ezaCmd -l"
alias la="ezaCmd -la"
alias llt="ezaCmdTotal -l"
alias lat="ezaCmdTotal -la"

# Fixes for pagers
export LESS='-R'
export PAGER='less -R'
export GIT_PAGER='less -R'
export MANPAGER="less -R --use-color -Dd+r -Du+b"
export MANROFFOPT="-c"
# export PAGER="vimpager"
# export GIT_PAGER="vimpager"

# FZF config
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git --exclude dosdevices --exclude drive_c --exclude .venv'
export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always {}' --walker-skip .git,node_modules,target,dosdevices,drive_c,.venv"
export FZF_ALT_C_OPTS="--preview 'tree -C {}' --walker-skip .git,node_modules,target,dosdevices,drive_c,.venv"

proxy-shell() {
  local p="http://127.0.0.1:7897"
  echo "On: $p"
  http_proxy="$p" https_proxy="$p" HTTP_PROXY="$p" HTTPS_PROXY="$p" $SHELL
  echo "Off: $p"
}

alias comfy-snap='comfy node save-snapshot --output ~/.config/comfy-cli/snapshot.json'

pachist() {
  expac --timefmt='%Y-%m-%d %T' '%l\t%n' $(pacman -Qeq) | sort
}

alias infinix="sshfs infinix:/storage/emulated/0 ~/drives/infinix"
alias iphone4="sshfs iphone4:/var/mobile ~/drives/iphone4"


fixtags() {
    local encoding="CP1251"
    local apply=0
    local is_dir=0
    local targets=()

    # Parse arguments in any order
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -h|--help)
                cat << 'EOF'
Usage: fixtags [OPTIONS] [FILE(S) | DIR]

Preview or convert MP3 ID3 tags to UTF-8 using mid3iconv.

Options:
  -h, --help              Show this help message and exit
  -e, --encoding <ENC>    Source encoding (Default: CP1251)
  -a, --apply             Apply changes (Default is safe dry-run preview)
  -d, --dir               Target a directory recursively instead of individual files

Common Encodings:
  CP1251          Windows Cyrillic (Default - most common for Russian MP3s)
  KOI8-R          Unix/Linux Russian Cyrillic
  CP866           DOS / OEM Russian Cyrillic (box-drawing characters)
  ISO-8859-5      ISO Cyrillic
  MacCyrillic     Classic Mac OS Cyrillic
  CP1252          Western European (Windows Latin-1)

Examples:
  fixtags "01 Song.mp3"                  # Preview single file (CP1251)
  fixtags *.mp3                          # Preview first file of wildcard match
  fixtags -a *.mp3                       # Convert all matched MP3s in current dir
  fixtags -e KOI8-R -a "01 Song.mp3"     # Convert single file with KOI8-R
  fixtags --dir                          # Preview first MP3 recursively in current dir
  fixtags --dir -a ~/Music/Album         # Convert all MP3s recursively in specific dir
EOF
                return 0
                ;;
            -a|--apply)
                apply=1
                shift
                ;;
            -d|--dir)
                is_dir=1
                shift
                ;;
            -e|--encoding)
                if [[ -z "$2" ]]; then
                    echo "Error: --encoding requires a value." >&2
                    return 1
                fi
                encoding="$2"
                shift 2
                ;;
            -*)
                echo "Unknown option: $1 (use --help for usage)" >&2
                return 1
                ;;
            *)
                targets+=("$1")
                shift
                ;;
        esac
    done

    # Validate targets based on directory mode vs file(s) mode
    local sample=""
    if [[ $is_dir -eq 1 ]]; then
        local dir="${targets[0]:-.}"
        if [[ ! -d "$dir" ]]; then
            echo "Error: Directory '$dir' not found." >&2
            return 1
        fi
        sample=$(find "$dir" -iname "*.mp3" -print -quit)
        if [[ -z "$sample" ]]; then
            echo "No MP3 files found in directory '$dir'." >&2
            return 1
        fi
    else
        if [[ ${#targets[@]} -eq 0 ]]; then
            echo "Error: Specify one or more MP3 files, or use --dir for directory mode." >&2
            return 1
        fi
        for f in "${targets[@]}"; do
            if [[ ! -f "$f" ]]; then
                echo "Error: File '$f' not found." >&2
                return 1
            fi
        done
        # Works in both Bash (0-indexed) and Zsh (1-indexed via first element expansion)
        sample="${targets[@]:0:1}"
    fi

    # Execute apply or dry-run preview
    if [[ $apply -eq 1 ]]; then
        if [[ $is_dir -eq 1 ]]; then
            local dir="${targets[0]:-.}"
            echo "Converting all MP3 tags recursively in '$dir' using encoding: $encoding..."
            find "$dir" -iname "*.mp3" -exec mid3iconv -e "$encoding" {} +
        else
            echo "Converting ${#targets[@]} file(s) using encoding: $encoding..."
            mid3iconv -e "$encoding" "${targets[@]}"
        fi
        echo "Done! Remember to update your collection in Strawberry."
    else
        echo "=== DRY RUN (Previewing: $sample with $encoding) ==="
        local tmpfile
        tmpfile=$(mktemp /tmp/tagtest.XXXXXX.mp3)

        cp "$sample" "$tmpfile" && \
        mid3iconv -e "$encoding" "$tmpfile" >/dev/null && \
        mid3v2 -l "$tmpfile"

        rm -f "$tmpfile"
        echo "======================================================"
        if [[ $is_dir -eq 1 ]]; then
            local dir="${targets[0]:-.}"
            echo "To apply recursively to '$dir', run: fixtags --dir -e $encoding -a \"$dir\""
        elif [[ ${#targets[@]} -gt 1 ]]; then
            echo "Matched ${#targets[@]} files. Re-run with -a to apply to all of them."
        else
            echo "To apply to this file, run: fixtags -e $encoding -a \"$sample\""
        fi
    fi
}

ki() {
  if [[ "$1" == "-h" || "$1" == "--help" ]]; then
    cat <<'EOF'
Usage: ki <file_or_dir>...

Options:
  -h, --help    Show this help message and exit

Hotkeys (multi-image mode):
  j / l / Space / Enter   Next image
  k / h                   Previous image
  g / G                   First / last image
  c                       Copy image to clipboard
  p                       Copy full image path to clipboard
  ?                       Toggle hotkey list
  q / Esc                 Quit
EOF
    return 0
  fi

  if [[ $# -eq 0 ]]; then
    echo "Usage: ki [-h|--help] <file_or_dir>..." >&2
    return 1
  fi

  local target key full_path status_msg
  local show_keys=0
  local -a files all_files

  for target in "$@"; do
    if [[ -d "$target" ]]; then
      files=( "${target%/}"/*.{png,PNG,jpg,JPG,jpeg,JPEG,webp,WEBP,gif,GIF,bmp,BMP,avif,AVIF}(N) )
      if (( ${#files} == 0 )); then
        echo "No images found in: $target" >&2
        continue
      fi
      all_files+=( "${files[@]}" )
    elif [[ -f "$target" ]]; then
      all_files+=( "$target" )
    else
      echo "Not found: $target" >&2
    fi
  done

  local total=${#all_files}
  (( total == 0 )) && return 1

  # Single image: render inline and print path below it
  if (( total == 1 )); then
    full_path="${all_files[1]:A}"
    kitten icat --fit both --align left "$full_path"
    print -P "%F{cyan}[1/1] ${full_path}%f"
    return 0
  fi

  local idx=1
  while true; do
    clear
    full_path="${all_files[$idx]:A}"
    kitten icat --fit both --align left "$full_path"

    status_msg=""
    while true; do
      printf "\r\033[K\033[36m[%d/%d] %s\033[0m" "$idx" "$total" "$full_path"
      (( show_keys )) && printf "  \033[90m[j/k/g/G/c/p/?/q]\033[0m"
      [[ -n "$status_msg" ]] && printf "  \033[32m(%s)\033[0m" "$status_msg"
      printf " "

      read -k 1 -s key
      case "$key" in
        j|J|l|L|" "|$'\n'|$'\r')
          (( idx < total )) && { (( idx++ )); break; }
          ;;
        k|K|h|H)
          (( idx > 1 )) && { (( idx-- )); break; }
          ;;
        g)
          (( idx != 1 )) && { idx=1; break; }
          ;;
        G)
          (( idx != total )) && { idx=$total; break; }
          ;;
        c|C)
          if command -v wl-copy >/dev/null 2>&1; then
            if [[ "${full_path:l}" != *.png ]] && command -v magick >/dev/null 2>&1; then
              magick "$full_path" png:- | wl-copy --type image/png
            else
              wl-copy < "$full_path"
            fi
          else
            kitten clipboard "$full_path"
          fi
          status_msg="Image copied"
          ;;
        p|P)
          if command -v wl-copy >/dev/null 2>&1; then
            printf '%s' "$full_path" | wl-copy
          else
            printf '%s' "$full_path" | kitten clipboard
          fi
          status_msg="Path copied"
          ;;
        "?")
          (( show_keys = 1 - show_keys ))
          ;;
        q|Q|$'\e')
          printf "\n"
          return 0
          ;;
      esac
    done
  done
}
