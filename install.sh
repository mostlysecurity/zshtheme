#!/usr/bin/env bash
set -euo pipefail

theme_name="mostlysecurity"
mode="symlink"
force=0

for arg in "$@"; do
  case "$arg" in
    --copy)
      mode="copy"
      ;;
    --symlink)
      mode="symlink"
      ;;
    --force)
      force=1
      ;;
    *)
      echo "Usage: ./install.sh [--symlink|--copy] [--force]" >&2
      exit 1
      ;;
  esac
done

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source_theme="${repo_root}/themes/${theme_name}.zsh-theme"
oh_my_zsh_root="${OH_MY_ZSH_ROOT:-$HOME/.oh-my-zsh}"
custom_root="${ZSH_CUSTOM:-$oh_my_zsh_root/custom}"
target_dir="${custom_root}/themes"
target_theme="${target_dir}/${theme_name}.zsh-theme"

if [[ ! -d "$oh_my_zsh_root" ]]; then
  echo "Oh My Zsh was not found at ${oh_my_zsh_root}." >&2
  exit 1
fi

if [[ ! -f "$source_theme" ]]; then
  echo "Theme source not found: ${source_theme}" >&2
  exit 1
fi

mkdir -p "$target_dir"

if [[ -e "$target_theme" || -L "$target_theme" ]]; then
  if [[ "$mode" == "symlink" && -L "$target_theme" && "$(readlink "$target_theme")" == "$source_theme" ]]; then
    echo "Theme already installed at ${target_theme}."
    exit 0
  fi

  if [[ "$force" -ne 1 ]]; then
    echo "Target already exists: ${target_theme}" >&2
    echo "Re-run with --force to replace it." >&2
    exit 1
  fi

  rm -f "$target_theme"
fi

if [[ "$mode" == "copy" ]]; then
  cp "$source_theme" "$target_theme"
else
  ln -s "$source_theme" "$target_theme"
fi

echo "Installed ${theme_name} to ${target_theme} using ${mode} mode."
echo 'Set ZSH_THEME="mostlysecurity"' 'in ~/.zshrc, then reload with: exec zsh'
