#!/bin/bash
# shellcheck disable=SC1090,SC1091
#--- Interactive shells only --------------------------------------------------
# If not running interactively, don't do anything
case $- in
*i*) ;;
*) return ;;
esac
# set variable identifying the chroot you work in (used in the prompt below)
if [ "${debian_chroot:-}" = "" ] && [ -r /etc/debian_chroot ]; then
  debian_chroot=$(cat /etc/debian_chroot)
fi
#--- Prompt -------------------------------------------------------------------
if [[ -f ~/.config/bashrc/.bashrc_colors ]]; then
  source ~/.config/bashrc/.bashrc_colors
fi
if [[ -f ~/.config/bashrc/.bashrc_distro ]]; then
  source ~/.config/bashrc/.bashrc_colors
fi
if [[ -f ~/.config/bashrc/.bashrc_prompt ]]; then
  source ~/.config/bashrc/.bashrc_prompt
fi
#--- History ------------------------------------------------------------------
HISTSIZE=99999
HISTFILESIZE=99999
HISTFILE=~/.config/bashrc/.bash_history
HISTCONTROL=ignoreboth # don't put duplicate lines in the history.
shopt -s histappend    # append to the history file, don't overwrite it
shopt -s checkwinsize  # update the values of LINES and COLUMNS.
#--- Minimal helpers -----------------------------------------------------------
if [[ -f ~/.config/bashrc/.bashrc_aliases_minimal ]]; then
  source ~/.config/bashrc/.bashrc_aliases_minimal
fi
#--- Aliases ------------------------------------------------------------------
ALIASDIR_COMMON="/etc/bash_aliases.d"
if [[ -d "$ALIASDIR_COMMON" ]]; then
  for file in "$ALIASDIR_COMMON"/.bashrc_alias_*; do
    [[ -e "$file" ]] || continue # handle no matches
    source "$file"
  done
fi
ALIASDIR_USER="${HOME}/.config/bash_aliases.d"
if [[ -d "$ALIASDIR_USER" ]]; then
  for file in "$ALIASDIR_USER"/.bashrc_alias_*; do
    [[ -e "$file" ]] || continue # handle no matches
    source "$file"
  done
fi
#--- Bash completion ----------------------------------------------------------
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi

  #--- mps bash completions (sourced AFTER the core, so _comp_* helpers exist)
  COMPLETIONDIR_COMMON="/etc/bash_completions.d"
  if [[ -d "$COMPLETIONDIR_COMMON" ]]; then
    for file in "$COMPLETIONDIR_COMMON"/.bashrc_completion_*; do
      [[ -e "$file" ]] || continue # handle no matches
      source "$file"
    done
  fi
  COMPLETIONDIR_USER="${HOME}/.config/bash_completions.d"
  if [[ -d "$COMPLETIONDIR_USER" ]]; then
    for file in "$COMPLETIONDIR_USER"/.bashrc_completion_*; do
      [[ -e "$file" ]] || continue # handle no matches
      source "$file"
    done
  fi
fi

#--- Bitwarden Helper -----------------------------------------------------
if [[ -n "${KITTY_PASSWORD_MANAGER}" ]]; then
  #trap 'exit' EXIT
  kitty @ set-colors background=#1e1e2e
  if [[ $? -eq 0 ]]; then
    ssh vault bw-fzf
    pw=$(ssh vault bw-getpw)
    [[ -n "${pw}" ]] && echo "${pw}" | kitty @ send-text -m id:"${KITTY_PASSWORD_MANAGER}" --stdin
    [[ -z "${pw}" ]] && echo "Got nothing!" && sleep 2 && exit 1
    exit 0
  fi
fi
#--- Path Variable -----------------------------------------------------
if [[ ! -d "$HOME/.local/bin" ]]; then
  mkdir -p "$HOME/.local/bin"
fi
export PATH=$PATH:~/.local/bin
#--- Environment Variable -----------------------------------------------------
export EDITOR=vim
export LOCALESTR=en_US.UTF-8
export SHELL=/bin/bash
export SYSTEMD_PAGER="cat"
export LC_ALL="$LOCALESTR"
export LC_LANG="$LOCALESTR"
export LANG="$LOCALESTR"
export LANGUAGE="$LOCALESTR"
export XDG_CONFIG_HOME=$HOME/.config
# ssh-askpass lives in /usr/bin on Debian, /usr/libexec/openssh on Fedora;
# a wrong path makes every "sudo -A" call fail. Use the first one present.
for _mps_askpass in /usr/bin/ssh-askpass /usr/libexec/openssh/ssh-askpass /usr/libexec/ssh-askpass; do
  if [[ -x "$_mps_askpass" ]]; then
    export SUDO_ASKPASS="$_mps_askpass"
    export SSH_ASKPASS="$_mps_askpass"
    break
  fi
done
unset _mps_askpass
export GDK_DPI_SCALE=1
export GDK_SCALE=1
export QT_FONT_DPI=144
export QT_SCALE_FACTOR=1
export QT_AUTO_SCREEN_SCALE_FACTOR=1
export QT_ENABLE_HIGHDPI_SCALING=1
# export TERM=xterm-kitty
# export DISPLAY=:0

#--- Zoxide --------------------------------------------------------------------
if [[ "$(which zoxide)" != "" ]]; then
  eval "$(zoxide init bash)"
fi
#--- Cargo ---------------------------------------------------------------------
if [[ -f "$HOME/.cargo/env" ]]; then
  . "$HOME/.cargo/env"
fi
#--- opencode ------------------------------------------------------------------
if [[ -f "$HOME"/.opencode/bin/opencode ]]; then
  export PATH="$HOME"/.opencode/bin:$PATH
fi
#--- fzf -----------------------------------------------------------------------
export FZF_DEFAULT_OPTS="
    --height=80%
    --layout=reverse
    --tmux 70%
    --inline-info
    --prompt='❯ '
    --pointer='▶'
    --marker='✓'
    --preview='batcat --color=always {}'
    --bind 'alt-p:toggle-preview'
"
