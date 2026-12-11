#!/usr/bin/env zsh

0="${${ZERO:-${0:#$ZSH_ARGZERO}}:-${(%):-%N}}"
0="${${(M)0:#/*}:-$PWD/$0}"

: ${PR_PACKAGE_SYMBOL:='󰏗'}

if (( $+functions[zpm] )); then zpm load zpm-zsh/colors; fi

zmodload -F zsh/stat b:zstat

typeset -g pr_package=''
typeset -g _pr_package_key=''
typeset -g _pr_package_text=''

function _pr_package() {
  pr_package=''
  setopt local_options extended_glob
  local MATCH MBEGIN MEND
  local -a match mbegin mend

  # Nearest package.json up the tree.
  local dir=$PWD file=''
  while true; do
    [[ -f $dir/package.json ]] && { file=$dir/package.json; break }
    [[ $dir == / ]] && break
    dir=${dir:h}
  done
  [[ -n $file ]] || return 0

  # The file is parsed again only when its path or modification time changes.
  local -a mt
  zstat -A mt +mtime -- $file 2>/dev/null || return 0
  local key="$file|$mt[1]"
  if [[ $key != "$_pr_package_key" ]]; then
    _pr_package_key=$key
    _pr_package_text=''
    local json
    json=$(<$file) 2>/dev/null
    # Drop nested objects so only top-level keys remain.
    json=${json#*\{}
    json=${json%\}*}
    local prev=''
    while [[ $json != "$prev" ]]; do
      prev=$json
      json=${json//\{[^\{\}]#\}/}
    done
    local name='' version=''
    [[ $json =~ '"name"[[:space:]]*:[[:space:]]*"([^"]*)"' ]] && name=$match[1]
    [[ $json =~ '"version"[[:space:]]*:[[:space:]]*"([^"]+)"' ]] && version=$match[1]
    if [[ -n $version ]]; then
      _pr_package_text=${name:+$name@}$version
    fi
  fi

  [[ -n $_pr_package_text ]] || return 0

  pr_package=" %{${c[yellow]}${c[bold]}%}${PR_PACKAGE_SYMBOL//\%/%%}%{${c[reset]}%} %{${c[yellow]}${c[bold]}%}${_pr_package_text//\%/%%}%{${c[reset]}%}"
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _pr_package
_pr_package
