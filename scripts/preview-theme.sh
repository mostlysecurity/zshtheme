#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
preview_dir="${PWD}"
theme_mode=""
demo_git=0
temp_root=""
temp_zdotdir=""

cleanup() {
  if [[ -n "$temp_root" && -d "$temp_root" ]]; then
    rm -rf "$temp_root"
  fi
  if [[ -n "$temp_zdotdir" && -d "$temp_zdotdir" ]]; then
    rm -rf "$temp_zdotdir"
  fi
}

trap cleanup EXIT

while (($# > 0)); do
  case "$1" in
    --demo-git)
      demo_git=1
      shift
      ;;
    --mode)
      [[ $# -ge 2 ]] || {
        echo "Missing value for --mode" >&2
        exit 1
      }
      theme_mode="$2"
      shift 2
      ;;
    --help|-h)
      cat <<'EOF'
Usage: ./scripts/preview-theme.sh [--demo-git] [--mode default|compact|high-contrast] [directory]

Starts an isolated interactive zsh session that sources the repo theme directly.
EOF
      exit 0
      ;;
    *)
      preview_dir="$1"
      shift
      ;;
  esac
done

if [[ "$demo_git" -eq 1 ]]; then
  temp_root="$(mktemp -d)"
  preview_dir="${temp_root}/mostlysecurity-preview"

  git -c init.defaultBranch=main init "$preview_dir" >/dev/null
  git -C "$preview_dir" config user.name "Mostly Security Preview"
  git -C "$preview_dir" config user.email "preview@mostlysecurity.local"

  printf 'tracked\n' > "${preview_dir}/tracked.txt"
  git -C "$preview_dir" add tracked.txt
  git -C "$preview_dir" commit -m "Initial preview commit" >/dev/null

  printf 'staged change\n' > "${preview_dir}/staged.txt"
  git -C "$preview_dir" add staged.txt
  printf 'unstaged change\n' >> "${preview_dir}/tracked.txt"
  printf 'untracked change\n' > "${preview_dir}/untracked.txt"
fi

[[ -d "$preview_dir" ]] || {
  echo "Preview directory not found: ${preview_dir}" >&2
  exit 1
}

temp_zdotdir="$(mktemp -d)"

cat > "${temp_zdotdir}/.zshrc" <<EOF
export ZDOTDIR="${temp_zdotdir}"
cd "${preview_dir}"
${theme_mode:+export MOSTLYSECURITY_THEME_MODE="${theme_mode}"}
source "${repo_root}/themes/mostlysecurity.zsh-theme"
print -P "%F{green}Mostly Security prompt preview.%f Exit this shell to return."
EOF

ZDOTDIR="${temp_zdotdir}" HOME="${HOME}" zsh -i
