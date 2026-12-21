#!/bin/bash
set -e

# Colored messages
error() { echo -e "\033[0;31m❯ $*\033[0m"; }
message() { echo -e "\033[0;36m──────────\033[0m\n\033[0;32m❯ $*\033[0m"; }
warning() { echo -e "\033[0;33m❯ $*\033[0m\n\033[0;36m──────────\033[0m"; }

# Detect OS/distribution
if [[ "$OSTYPE" == darwin* ]]; then
  ID="macos"
else
  # shellcheck disable=1091
  if ! . /etc/os-release 2>/dev/null; then
    error "File /etc/os-release not found, unable to detect the distribution!"
    exit 1
  fi
fi
dir=$(dirname "$(realpath "$0")")

# Try ID first, then each ID_LIKE entry
list="$dir/config/$ID.cfg"
for id in $ID $ID_LIKE; do
  if [[ -f "$dir/config/$id.cfg" ]]; then
    list="$dir/config/$id.cfg"
    break
  fi
done

# Check user
if [[ "$EUID" -eq 0 ]]; then
  error "Do not run as root!"
  exit 1
fi

# Check list file
if [[ ! -f "$list" ]]; then
  error "File $list not found!"
  exit 1
fi

# Backup / Restore
copy() {
  local src="$1" dest="$2" missing="$3"
  if [[ ! -e "$src" ]]; then
    [[ "$missing" == 1 ]] && error "File $src not found"
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  cp -Rpv "$src" "$dest"
}

# Check argument
case "$1" in
  r) mode="restore" ;;
  "") mode="backup" ;;
  *)
    error "Usage: $0 [r]"
    exit 1
    ;;
esac

# Execution
echo
warning "Syncing files"
while read -r line || [[ -n "$line" ]]; do
  [[ -z "$line" || "$line" == "#"* ]] && continue
  dotfile="$dir/dotfiles/$line"
  home="$HOME/$line"
  if [[ "$mode" == "restore" ]]; then
    copy "$dotfile" "$home" 0
  else
    copy "$home" "$dotfile" 1
  fi
done <"$list"
message "Operation complete"
echo
