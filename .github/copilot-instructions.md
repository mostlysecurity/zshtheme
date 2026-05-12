# Copilot instructions for this repository

## Build, test, and lint

- `./scripts/check-theme.sh` validates the theme with `zsh -n themes/mostlysecurity.zsh-theme` and runs `bash -n` on the repo shell scripts.
- `zsh -n themes/mostlysecurity.zsh-theme` is the direct single-file validation command.
- `./install.sh` installs the theme into `${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/mostlysecurity.zsh-theme`.
- `./install.sh --copy` installs a copied file instead of a symlink; `--force` replaces an existing target.
- `./scripts/preview-theme.sh` starts an isolated interactive preview shell; `./scripts/preview-theme.sh --demo-git` previews the prompt inside a disposable demo repo.

## High-level architecture

- `themes/mostlysecurity.zsh-theme` is the source-of-truth theme entrypoint for Oh My Zsh.
- The theme file is structured as environment-driven defaults, palette setup, prompt/git/path helper functions, then final `PROMPT` and `RPROMPT` assignments.
- Prompt rendering depends on `setopt prompt_subst`; helper functions emit prompt escape sequences rather than building everything inline in `PROMPT`.
- The prompt is intentionally two-line: the first line is the “panel” row for context/path/git, and the second line is the action row for exit state and the prompt marker.
- Theme behavior is configured through environment variables such as `MOSTLYSECURITY_THEME_MODE`, `MOSTLYSECURITY_SHOW_HOST`, `MOSTLYSECURITY_SHOW_TIME`, and `MOSTLYSECURITY_SHOW_GIT`.
- `install.sh` is the repository-level install flow and is intended to keep the user’s `~/.oh-my-zsh/custom/themes/mostlysecurity.zsh-theme` as an install artifact, ideally a symlink back to this repo.

## Key conventions

- Keep the visual language aligned with mostlysecurity.com: charcoal/neutral framing with orange, blue, purple, green, and red accents.
- Prefer terminal-safe prompt escapes and broadly available Unicode characters; do not require Nerd Font-only glyphs.
- Keep prompt segments in helper functions when adding behavior instead of embedding more shell logic directly in the prompt strings.
- Preserve repo visibility in path rendering: compact intermediate directories first, but keep the current repository name readable when inside a git worktree.
- Local shells should stay quiet by default: show `user@host` automatically only for SSH/root unless the user overrides it with theme env vars.
- Validate changes with shell-native checks (`zsh -n`) instead of introducing heavier tooling unless the repository grows to need it.
