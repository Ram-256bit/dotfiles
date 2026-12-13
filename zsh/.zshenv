# NixOS loads Oh My Zsh from /etc/zshrc after this file.
if [[ -o interactive ]]; then
  if [[ -n "$ZSH_DEBUGRC" ]]; then
    zmodload zsh/zprof
  fi

  ZSH_THEME="gnzh"
  plugins=(safe-paste starship zoxide zsh-interactive-cd fzf)
  ZOXIDE_CMD_OVERRIDE="cd"
  ENABLE_CORRECTION="true"
  HIST_STAMPS="dd/mm/yyyy"
  zstyle ':omz:update' mode reminder
fi
