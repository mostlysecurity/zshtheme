# Mostly Security Oh My Zsh theme

setopt prompt_subst

: "${MOSTLYSECURITY_THEME_MODE:=default}"
: "${MOSTLYSECURITY_SHOW_HOST:=auto}"
: "${MOSTLYSECURITY_SHOW_TIME:=1}"
: "${MOSTLYSECURITY_SHOW_GIT:=1}"
: "${MOSTLYSECURITY_COMPACT_WIDTH:=96}"
: "${MOSTLYSECURITY_MINIMAL_WIDTH:=72}"

mostlysecurity_is_truthy() {
  case "${1:l}" in
    1|on|true|yes) return 0 ;;
    *) return 1 ;;
  esac
}

mostlysecurity_is_compact_prompt() {
  [[ "${MOSTLYSECURITY_THEME_MODE:l}" == 'compact' ]] && return 0
  (( ${COLUMNS:-80} < MOSTLYSECURITY_COMPACT_WIDTH ))
}

mostlysecurity_is_minimal_prompt() {
  (( ${COLUMNS:-80} < MOSTLYSECURITY_MINIMAL_WIDTH ))
}

mostlysecurity_init_palette() {
  case "${MOSTLYSECURITY_THEME_MODE:l}" in
    high-contrast|contrast)
      typeset -g MOSTLYSECURITY_COLOR_WHITE='#ffffff'
      typeset -g MOSTLYSECURITY_COLOR_NEUTRAL='#d4d4d8'
      typeset -g MOSTLYSECURITY_COLOR_RED='#fb7185'
      typeset -g MOSTLYSECURITY_COLOR_ORANGE='#fb923c'
      typeset -g MOSTLYSECURITY_COLOR_GREEN='#34d399'
      typeset -g MOSTLYSECURITY_COLOR_PURPLE='#c084fc'
      typeset -g MOSTLYSECURITY_COLOR_BLUE='#60a5fa'
      ;;
    *)
      typeset -g MOSTLYSECURITY_COLOR_WHITE='#f1f1f1'
      typeset -g MOSTLYSECURITY_COLOR_NEUTRAL='#a3a3a3'
      typeset -g MOSTLYSECURITY_COLOR_RED='#ef4444'
      typeset -g MOSTLYSECURITY_COLOR_ORANGE='#f97316'
      typeset -g MOSTLYSECURITY_COLOR_GREEN='#10b981'
      typeset -g MOSTLYSECURITY_COLOR_PURPLE='#8b5cf6'
      typeset -g MOSTLYSECURITY_COLOR_BLUE='#3b82f6'
      ;;
  esac
}

mostlysecurity_should_show_host() {
  case "${MOSTLYSECURITY_SHOW_HOST:l}" in
    1|always|on|true|yes) return 0 ;;
    0|false|never|no|off) return 1 ;;
  esac

  (( EUID == 0 )) && return 0
  [[ -n "${SSH_CONNECTION:-}" || -n "${SSH_CLIENT:-}" || -n "${SSH_TTY:-}" ]]
}

mostlysecurity_should_show_time() {
  mostlysecurity_is_truthy "$MOSTLYSECURITY_SHOW_TIME" || return 1
  mostlysecurity_is_compact_prompt && return 1
  return 0
}

mostlysecurity_should_show_git() {
  mostlysecurity_is_truthy "$MOSTLYSECURITY_SHOW_GIT"
}

mostlysecurity_compact_path_string() {
  local path="$1"
  local keep_tail="$2"
  local prefix='' remainder="$path"
  local -a components output
  local index total

  if [[ "$remainder" == '~' ]]; then
    print -nr -- '~'
    return 0
  fi

  if [[ "$remainder" == '~/'* ]]; then
    prefix='~'
    remainder="${remainder#\~/}"
  elif [[ "$remainder" == '/'* ]]; then
    prefix='/'
    remainder="${remainder#/}"
  fi

  if [[ -n "$remainder" ]]; then
    components=("${(s:/:)remainder}")
  else
    components=()
  fi

  total=${#components[@]}

  if (( keep_tail < 0 )); then
    keep_tail=0
  fi

  if (( total <= keep_tail )); then
    output=("${components[@]}")
  else
    for (( index = 1; index <= total; index++ )); do
      if (( index <= total - keep_tail )); then
        output+=("${components[index][1,1]}")
      else
        output+=("${components[index]}")
      fi
    done
  fi

  if [[ -n "$prefix" && ${#output[@]} -eq 0 ]]; then
    print -nr -- "$prefix"
    return 0
  fi

  case "$prefix" in
    '~') print -nr -- "~/${(j:/:)output}" ;;
    '/') print -nr -- "/${(j:/:)output}" ;;
    *) print -nr -- "${(j:/:)output}" ;;
  esac
}

mostlysecurity_path_display() {
  local repo_root repo_parent repo_prefix repo_display_root relative_path path_display parent_display parent_compact relative_compact
  local keep_tail=2

  mostlysecurity_is_compact_prompt && keep_tail=1

  repo_root=$(command git rev-parse --show-toplevel 2>/dev/null) || repo_root=''
  repo_prefix=$(command git rev-parse --show-prefix 2>/dev/null) || repo_prefix=''

  if [[ -n "$repo_root" ]]; then
    if [[ -n "$repo_prefix" ]]; then
      repo_display_root="${PWD%/${repo_prefix%/}}"
    else
      repo_display_root="$PWD"
    fi

    repo_parent="${repo_display_root:h}"
    parent_display="${repo_parent/#$HOME/~}"
    parent_compact=$(mostlysecurity_compact_path_string "$parent_display" 0)

    path_display="${repo_root:t}"
    if [[ -n "$parent_compact" && "$parent_compact" != '/' ]]; then
      path_display="${parent_compact}/${path_display}"
    elif [[ "$parent_compact" == '/' ]]; then
      path_display="/${path_display}"
    fi

    relative_path="${repo_prefix%/}"
    if [[ -n "$relative_path" ]]; then
      relative_compact=$(mostlysecurity_compact_path_string "$relative_path" "$keep_tail")
      path_display="${path_display}/${relative_compact}"
    fi
  else
    path_display=$(mostlysecurity_compact_path_string "${PWD/#$HOME/~}" "$keep_tail")
  fi

  print -nr -- "$path_display"
}

mostlysecurity_git_segment() {
  local status_output line branch branch_oid ahead behind staged unstaged untracked unmerged
  local branch_color state_label xy x y
  local -a details

  mostlysecurity_should_show_git || return 0

  status_output=$(command git status --porcelain=2 --branch 2>/dev/null) || return 0

  branch=''
  branch_oid=''
  ahead=0
  behind=0
  staged=0
  unstaged=0
  untracked=0
  unmerged=0

  while IFS= read -r line; do
    case "$line" in
      '# branch.head '*)
        branch="${line#\# branch.head }"
        ;;
      '# branch.oid '*)
        branch_oid="${line#\# branch.oid }"
        ;;
      '# branch.ab '*)
        local ab_data="${line#\# branch.ab }"
        local -a ab_fields
        ab_fields=(${=ab_data})
        ahead="${ab_fields[1]#+}"
        behind="${ab_fields[2]#-}"
        ;;
      '1 '*|'2 '*)
        local -a fields
        fields=(${=line})
        xy="${fields[2]}"
        x="${xy[1,1]}"
        y="${xy[2,2]}"
        [[ "$x" != '.' ]] && (( staged++ ))
        [[ "$y" != '.' ]] && (( unstaged++ ))
        ;;
      'u '*)
        (( unmerged++ ))
        (( staged++ ))
        (( unstaged++ ))
        ;;
      '? '*)
        (( untracked++ ))
        ;;
    esac
  done <<< "$status_output"

  if [[ "$branch" == '(detached)' && -n "$branch_oid" ]]; then
    branch="${branch_oid[1,7]}"
  fi

  [[ -n "$branch" ]] || return 0

  if (( staged + unstaged + untracked + unmerged > 0 )); then
    branch_color="$MOSTLYSECURITY_COLOR_RED"
    state_label='dirty'
  else
    branch_color="$MOSTLYSECURITY_COLOR_GREEN"
    state_label='clean'
  fi

  details=("%F{$branch_color}${branch}%f")

  if mostlysecurity_is_compact_prompt; then
    details+=("%F{$branch_color}${state_label}%f")
  else
    (( staged > 0 )) && details+=("%F{$MOSTLYSECURITY_COLOR_ORANGE}+${staged}%f")
    (( unstaged > 0 )) && details+=("%F{$MOSTLYSECURITY_COLOR_RED}~${unstaged}%f")
    (( untracked > 0 )) && details+=("%F{$MOSTLYSECURITY_COLOR_BLUE}?${untracked}%f")
    (( unmerged > 0 )) && details+=("%F{$MOSTLYSECURITY_COLOR_RED}!${unmerged}%f")
    (( ahead > 0 )) && details+=("%F{$MOSTLYSECURITY_COLOR_PURPLE}↑${ahead}%f")
    (( behind > 0 )) && details+=("%F{$MOSTLYSECURITY_COLOR_NEUTRAL}↓${behind}%f")
    if (( staged + unstaged + untracked + unmerged + ahead + behind == 0 )); then
      details+=("%F{$MOSTLYSECURITY_COLOR_GREEN}clean%f")
    fi
  fi

  print -nr -- "%F{$MOSTLYSECURITY_COLOR_NEUTRAL}[git ${(j: :)details}%F{$MOSTLYSECURITY_COLOR_NEUTRAL}]%f"
}

mostlysecurity_context_segment() {
  mostlysecurity_should_show_host || return 0
  print -nr -- "%F{$MOSTLYSECURITY_COLOR_NEUTRAL}[%F{$MOSTLYSECURITY_COLOR_PURPLE}%n@%m%F{$MOSTLYSECURITY_COLOR_NEUTRAL}]%f"
}

mostlysecurity_path_segment() {
  print -nr -- "%F{$MOSTLYSECURITY_COLOR_NEUTRAL}[%F{$MOSTLYSECURITY_COLOR_BLUE}$(mostlysecurity_path_display)%F{$MOSTLYSECURITY_COLOR_NEUTRAL}]%f"
}

mostlysecurity_prompt_header() {
  local context_segment git_segment
  local -a segments

  segments+=("%F{$MOSTLYSECURITY_COLOR_ORANGE}▌%f")

  context_segment=$(mostlysecurity_context_segment)
  [[ -n "$context_segment" ]] && segments+=("$context_segment")

  segments+=("$(mostlysecurity_path_segment)")

  git_segment=$(mostlysecurity_git_segment)
  [[ -n "$git_segment" ]] && segments+=("$git_segment")

  print -nr -- "${(j: :)segments}"
}

mostlysecurity_prompt_footer() {
  local last_status=$?
  local error_segment='' marker

  if (( last_status != 0 )); then
    error_segment="%F{$MOSTLYSECURITY_COLOR_RED}[%F{$MOSTLYSECURITY_COLOR_WHITE}exit%F{$MOSTLYSECURITY_COLOR_NEUTRAL}:%F{$MOSTLYSECURITY_COLOR_RED}${last_status}%F{$MOSTLYSECURITY_COLOR_RED}]%f "
  fi

  if (( EUID == 0 )); then
    marker="%F{$MOSTLYSECURITY_COLOR_RED}└%F{$MOSTLYSECURITY_COLOR_ORANGE}─#%f"
  elif (( last_status != 0 )); then
    marker="%F{$MOSTLYSECURITY_COLOR_RED}└%F{$MOSTLYSECURITY_COLOR_ORANGE}─✖%f"
  else
    marker="%F{$MOSTLYSECURITY_COLOR_PURPLE}└%F{$MOSTLYSECURITY_COLOR_ORANGE}─➜%f"
  fi

  print -nr -- "${error_segment}${marker} "
}

mostlysecurity_prompt_right() {
  mostlysecurity_should_show_time || return 0
  print -nr -- "%F{$MOSTLYSECURITY_COLOR_NEUTRAL}[%F{$MOSTLYSECURITY_COLOR_PURPLE}%*%F{$MOSTLYSECURITY_COLOR_NEUTRAL}]%f"
}

mostlysecurity_init_palette

PROMPT='$(mostlysecurity_prompt_header)
$(mostlysecurity_prompt_footer)'

RPROMPT='$(mostlysecurity_prompt_right)'

# Terminal-safe directory and file colors aligned to the Mostly Security palette.
export LSCOLORS='ExFxGxDxCxDxDxBxCxExCx'
export LS_COLORS='no=00:fi=00:di=01;34:ln=01;35:so=01;36:pi=00;33:ex=01;32:bd=33;01:cd=33;01:su=37;41:sg=30;43:tw=30;44:ow=34;42:st=37;44:or=37;41:mi=37;41:*.log=31:*.err=31:*.out=31:*.zip=31:*.tar=31:*.gz=31:*.tgz=31:*.bz2=31:*.xz=31:*.7z=31:*.png=35:*.jpg=35:*.jpeg=35:*.gif=35:*.svg=35:*.mp4=35:*.mov=35:*.wav=36:*.flac=36:*.mp3=36'
