# Mostly Security Oh My Zsh Theme

An Oh My Zsh theme for Mostly Security, styled around the palette and stacked-card feel of https://mostlysecurity.com.

## What is in this repo

- `themes/mostlysecurity.zsh-theme` is the source-of-truth theme file.
- `install.sh` installs the theme into your Oh My Zsh custom themes directory.
- `scripts/check-theme.sh` validates the theme and shell scripts.
- `scripts/preview-theme.sh` starts an isolated preview shell without editing your real dotfiles.

## Install

1. Clone this repository somewhere you want to keep it.
2. Run:

   ```bash
   ./install.sh
   ```

   This installs the theme as a symlink in `${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/mostlysecurity.zsh-theme`, so edits in this repo are reflected immediately.

3. Set your theme in `~/.zshrc`:

   ```zsh
   ZSH_THEME="mostlysecurity"
   ```

4. Reload your shell:

   ```bash
   exec zsh
   ```

### Install options

- `./install.sh --copy` installs a copied file instead of a symlink.
- `./install.sh --force` replaces an existing installed theme file.

## Validate

Run the repo check script:

```bash
./scripts/check-theme.sh
```

Or run the underlying single-file syntax check directly:

```bash
zsh -n themes/mostlysecurity.zsh-theme
```

## Preview

Start an isolated preview shell with the repo theme loaded directly:

```bash
./scripts/preview-theme.sh
```

Preview the enhanced git segment in a disposable demo repository:

```bash
./scripts/preview-theme.sh --demo-git
```

Preview with the brighter palette:

```bash
./scripts/preview-theme.sh --mode high-contrast
```

## Develop

- Edit `themes/mostlysecurity.zsh-theme`.
- Re-run `./scripts/check-theme.sh`.
- Reload your shell with `exec zsh` or `source ~/.zshrc`.

## Configure

Set environment variables before Oh My Zsh loads the theme:

```zsh
export MOSTLYSECURITY_THEME_MODE=high-contrast
export MOSTLYSECURITY_SHOW_HOST=auto
export MOSTLYSECURITY_SHOW_TIME=1
export MOSTLYSECURITY_SHOW_GIT=1
```

### Supported theme modes

- `default` uses the site-inspired palette and full prompt behavior.
- `compact` keeps the same palette but collapses lower-priority segments even on wide terminals.
- `high-contrast` brightens the palette for terminals where the default colors feel too dim.

### Segment toggles

- `MOSTLYSECURITY_SHOW_HOST=auto` shows `user@host` only for SSH and root shells. Set it to `1` to always show or `0` to always hide.
- `MOSTLYSECURITY_SHOW_TIME=0` disables the right-side clock.
- `MOSTLYSECURITY_SHOW_GIT=0` disables the git segment.

## Theme direction

The prompt currently translates the website design into terminal-friendly pieces:

- orange accent marker and prompt arrow for the primary brand accent
- blue path segment with repo-aware path compaction that keeps the current repository visible
- purple host and time metadata, with host hidden automatically on ordinary local shells
- richer git status with clean/dirty state plus staged, unstaged, untracked, ahead, behind, and unmerged indicators
- width-aware segment collapse so narrower terminals keep the most important context first
- stateful prompt markers for success, failure, and root shells
- neutral gray framing plus tuned `LS_COLORS` and `LSCOLORS` to echo the site's restrained glass-panel borders
