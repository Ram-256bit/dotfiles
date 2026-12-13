zstyle ':completion::complete:*' use-cache on
zstyle ':completion::complete:*' cache-path "$HOME/.zsh/cache"

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
export LANG=en_IN.UTF-8

export EDITOR='nvim'

# # Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

########################################################
# Custom Aliases
########################################################
alias v="nvim"
alias c="clear"
alias q="exit"
alias rm="trash -v"
alias mkdri="mkdir -p"
alias f="find . | grep "

# Replace ls with exa
alias ls='exa -al --color=always --group-directories-first --icons' # preferred listing
alias la='exa -a --color=always --group-directories-first --icons'  # all files and dirs
alias ll='exa -l --color=always --group-directories-first --icons'  # long format
alias lt='exa -aT --color=always --group-directories-first --icons' # tree listing
alias l.='exa -ald --color=always --group-directories-first --icons .*' # show only dotfiles

alias cat='bat --style header --style snip --style changes --style header'

alias grep='ugrep --color=auto'
alias fgrep='ugrep -F --color=auto'
alias egrep='ugrep -E --color=auto'

# Get the error messages from journalctl
alias jctl="journalctl -p 3 -xb"

alias lg='lazygit'

alias t='tmux'

alias d="yy"

# Nix alias
alias fs='sudo nixos-rebuild switch --flake ~/my-flake'
alias fb='sudo nixos-rebuild boot --flake ~/my-flake'
alias fm='nvim ~/my-flake/configuration.nix'
alias fu='cd ~/my-flake ; sudo nix flake update ; cd -'
alias flg='lazygit --path "$HOME/my-flake"'
alias fus='fu;fs;notify-send "System Updated"'
alias fgc='sudo nix-collect-garbage -d ; fs'

# Yazi - stay in current dierctory
# ref: https://yazi-rs.github.io/docs/quick-start#shell-wrapper
function yy() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	/run/current-system/sw/bin/rm -f -- "$tmp"  #--NixOS-specific--#
}

########################################################

# export ANDROID_HOME="$HOME/Android/Sdk"
# export CHROME_EXECUTABLE="/bin/google-chrome-stable"
# export ANDROID_SDK_ROOT="$HOME/Android/Sdk"
# export PATH=$PATH:$ANDROID_HOME/tools
# export PATH=$PATH:$ANDROID_HOME/platform-tools
export CHROME_EXECUTABLE=google-chrome-stable
# export ANDROID_HOME=/etc/profiles/per-user/ram/bin/adb
# export ANDROID_SDK_ROOT=/home/ram/Android/Sdk
# export ANDROID_SDK_ROOT~/Android/Sdk/cmdline-tools/latest/bin

export MANPAGER='nvim +Man!'

export PATH=$PATH:$HOME/Documents/ani-cli/
if [[ -n "$ZSH_DEBUGRC" ]]; then
  zprof
fi

# Created by `pipx` on 2025-03-16 16:12:24
export PATH="$PATH:/home/ram/.local/bin"
