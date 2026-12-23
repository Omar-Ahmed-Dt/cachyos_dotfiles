# ===============================
# Enable command substitution
# ===============================
setopt PROMPT_SUBST

# ===============================
# Fish-style collapsed path
# ===============================
_fishy_collapsed_wd() {
  local i pwd
  pwd=("${(s:/:)PWD/#$HOME/~}")

  if (( $#pwd > 1 )); then
    for i in {1..$(($#pwd-1))}; do
      if [[ "$pwd[$i]" = .* ]]; then
        pwd[$i]="${${pwd[$i]}[1,2]}"
      else
        pwd[$i]="${${pwd[$i]}[1]}"
      fi
    done
  fi

  echo "${(j:/:)pwd}"
}

# ===============================
# Git repo depth (.N)
# ===============================
_git_repo_depth() {
  local root cwd relpath parts

  root=$(git rev-parse --show-toplevel 2>/dev/null) || return
  cwd=$PWD
  relpath=${cwd#$root/}

  [[ "$relpath" = "$cwd" ]] && return

  parts=("${(s:/:)relpath}")
  echo ".${#parts}"
}

# ===============================
# Everforest colors (dark)
# ===============================
local ef_fg="#d3c6aa"
local ef_gray="#859289"
local ef_red="#e67e80"
local ef_green="#a7c080"
local ef_yellow="#dbbc7f"
local ef_blue="#7fbbb3"
local ef_purple="#d699b6"
local ef_aqua="#83c092"
local ef_orange="#e69875"

local user_color="$ef_green"
[[ $UID -eq 0 ]] && user_color="$ef_red"

# ===============================
# Git prompt config oh-my-zsh
# ===============================
ZSH_THEME_GIT_PROMPT_PREFIX=" %F{$ef_orange} %F{$ef_yellow}"
ZSH_THEME_GIT_PROMPT_SUFFIX="%f "
ZSH_THEME_GIT_PROMPT_DIRTY=""
ZSH_THEME_GIT_PROMPT_CLEAN=""

# ===============================
# LEFT PROMPT
# path + depth + branch + symbol
# ===============================
PROMPT='%F{$user_color}$(_fishy_collapsed_wd)%f \
%F{$ef_aqua}$(_git_repo_depth)%f\
%F{$ef_yellow}$(git_prompt_info)%f\
%F{$ef_fg}%(!.#. )%f '

# ===============================
# CONTINUATION PROMPT
# ===============================
PROMPT2='%F{$ef_red}\ %f'

# ===============================
# RIGHT PROMPT
# exit status only
# ===============================
local return_status="%F{$ef_red}%(?..%?)%f"
RPROMPT='${return_status}'

