#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
theme_file="${repo_root}/themes/mostlysecurity.zsh-theme"
shell_scripts=(
  "${repo_root}/install.sh"
  "${repo_root}/scripts/check-theme.sh"
  "${repo_root}/scripts/preview-theme.sh"
)

zsh -n "$theme_file"
for script in "${shell_scripts[@]}"; do
  bash -n "$script"
done

echo "Theme syntax OK: ${theme_file}"
