#!/bin/sh

set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
backup_root=${DOTFILES_BACKUP_DIR:-"$HOME/.dotfiles-backup"}
timestamp=$(date +%Y%m%d-%H%M%S)
backup_dir="$backup_root/$timestamp"
dry_run=false
install_brew=false

usage() {
  cat <<'EOF'
Usage: ./install.sh [--dry-run] [--brew]

  --dry-run  Print changes without touching the filesystem.
  --brew     Run `brew bundle` after linking configuration.
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --dry-run) dry_run=true ;;
    --brew) install_brew=true ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

run() {
  if [ "$dry_run" = true ]; then
    printf '  '
    printf '%s ' "$@"
    printf '\n'
  else
    "$@"
  fi
}

link() {
  relative_path=$1
  source_path="$repo_dir/$relative_path"
  home_path=${relative_path#config/*/}
  target_path="$HOME/$home_path"

  if [ ! -f "$source_path" ]; then
    printf 'Missing source: %s\n' "$source_path" >&2
    exit 1
  fi

  if [ -L "$target_path" ] && [ "$(readlink "$target_path")" = "$source_path" ]; then
    printf 'ok      ~/%s\n' "$home_path"
    return
  fi

  if [ -e "$target_path" ] || [ -L "$target_path" ]; then
    printf 'backup  ~/%s\n' "$home_path"
    run mkdir -p "$backup_dir/$(dirname "$home_path")"
    run mv "$target_path" "$backup_dir/$home_path"
  fi

  printf 'link    ~/%s\n' "$home_path"
  run mkdir -p "$(dirname "$target_path")"
  run ln -s "$source_path" "$target_path"
}

link config/fish/.config/fish/config.fish
link config/fish/.config/fish/fish_plugins
link config/fish/.config/fish/conf.d/nvm.fish
link config/fish/.config/fish/conf.d/rustup.fish
link config/fish/.config/fish/conf.d/vite-plus.fish
link config/git/.gitconfig
link config/git/.config/git/ignore
link config/starship/.config/starship.toml
link config/zed/.config/zed/settings.json
link config/zed/.config/zed/keymap.json

if [ "$install_brew" = true ]; then
  if ! command -v brew >/dev/null 2>&1; then
    printf 'Homebrew is required for --brew: https://brew.sh\n' >&2
    exit 1
  fi
  printf 'brew    install packages from Brewfile\n'
  if [ "$dry_run" = true ]; then
    printf '  brew bundle check --file=%s/Brewfile\n' "$repo_dir"
  else
    brew bundle --file="$repo_dir/Brewfile"
  fi
fi

printf '\nDone. Restart Fish or run: exec fish\n'
if [ "$dry_run" = false ] && [ -d "$backup_dir" ]; then
  printf 'Previous files: %s\n' "$backup_dir"
fi
