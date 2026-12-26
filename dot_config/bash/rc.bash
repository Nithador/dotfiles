# ~/.config/bash/rc.bash: interactive bash on clusters (dotfiles repo, managed by chezmoi).
# Loaded from one line at the end of ~/.bashrc, so the cluster's own defaults and `module` stay intact.

# Only for interactive shells: batch jobs, scp and rsync must not be affected
case $- in *i*) ;; *) return ;; esac

[ -r ~/.config/dotfiles/env.sh ] && . ~/.config/dotfiles/env.sh   # DOTFILES_GROUP=hpc

case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac

# --- History: large, no duplicates, written after every command (so parallel shells keep everything)
HISTSIZE=100000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups
HISTTIMEFORMAT='%F %T  '
shopt -s histappend checkwinsize
PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# --- Aliases
command -v nvim >/dev/null && { alias vim=nvim; export EDITOR=nvim; }
command -v eza  >/dev/null && alias ls='eza -lhg'
command -v bat  >/dev/null && alias bat='bat -pp'
alias t='tmux new -A -s main'   # attach to (or create) the session "main" on this login node

# --- fzf: Ctrl-R history, Ctrl-T files, Alt-C folders
if command -v fzf >/dev/null; then
  if command -v fd >/dev/null; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
  fi
  export FZF_DEFAULT_OPTS='--height 50% --layout reverse --border'
  eval "$(fzf --bash)"
fi

# --- zoxide: `z proj` jumps to the folder you use most matching "proj", `zi` picks interactively
if command -v zoxide >/dev/null; then
  eval "$(zoxide init bash)"
  alias cd=z
fi

# --- Prompt (host in red: you are on a cluster)
command -v starship >/dev/null && eval "$(starship init bash)"
