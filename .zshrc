safe_source() {
	if [ -f "$1" ]; then
		source $1
	fi
}

safe_source_zsh() {
	if [ -z "${BASH:-}" ]; then
		safe_source $1
	else
		echo "Running from bash. Not sourcing '$1'."
	fi
}

safe_source $HOME/.bashrc

unsetopt beep

export LANG=en_AU.UTF-8
export LC_ALL=en_AU.UTF-8
export GPG_TTY=$(tty)

if type "gpg-connect-agent" >/dev/null; then
	gpg-connect-agent updatestartuptty /bye >/dev/null
fi

if [ -z "$SSH_CLIENT" ]; then
	if [ -f "/usr/lib/seahorse/ssh-askpass" ]; then
		export SSH_ASKPASS="/usr/lib/seahorse/ssh-askpass"
		export SSH_ASKPASS_REQUIRE=prefer
	fi
fi

if [ "$(uname -s)" != "Darwin" ]; then
	if type "keychain" >/dev/null; then
		eval "$(keychain --timeout=10 --quick --quiet --eval)"
	elif type "ssh-agent" >/dev/null; then
		eval $(ssh-agent) >/dev/null
	else
		echo "warning: ssh-agent not started"
	fi
fi

USER="bennett"
DEFAULT_USER=$(whoami)

ZSH_CUSTOM="$HOME/.config/zsh-custom"
ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
[[ -d "$ZSH_CACHE_DIR" ]] || mkdir -p "$ZSH_CACHE_DIR"

export EDITOR="nvim"
export VISUAL="nvim"
export SHELL="$(which zsh)"

safe_source_zsh "$ZSH_CUSTOM/defaults.zsh"
safe_source_zsh "$ZSH_CUSTOM/themes/gitster.zsh-theme"

safe_source /opt/miniconda3/etc/profile.d/conda.sh

export WORKON_HOME=~/.virtualenvs
safe_source /usr/bin/virtualenvwrapper_lazy.sh

export PATH="/usr/lib:/usr/bin:/bin:/sbin"

export PATH="/usr/bin/vendor_perl/:/usr/bin/core_perl/:$PATH"

export PATH="$HOME/.yarn/bin:$PATH"
export PATH="$HOME/go/bin:$PATH"

safe_source $HOME/.ghcup/env

export PNPM_HOME="$HOME/.local/share/pnpm"
export PATH="$PNPM_HOME:$PATH"

export N_PREFIX="$HOME/.n/"
export PATH="$N_PREFIX/bin:$PATH"

safe_source $HOME/.cargo/env
# ~/.cargo/env might not exist depending on how rustup
export PATH="$HOME/.cargo/bin:$PATH"

safe_source $HOME/.asdf/asdf.sh

export PATH="$HOME/bin:$PATH"

# Also add nested bin folders
for d in $(find $HOME/.local/bin/ -type d -name bin); do
	export PATH="$d:$PATH"
done

# if [ -d "$HOME/.local/opt/google-cloud-sdk/" ]; then
# 	source "$HOME/.local/opt/google-cloud-sdk/completion.zsh.inc"
# 	source "$HOME/.local/opt/google-cloud-sdk/path.zsh.inc"
# fi

# if [ -d "/opt/google-cloud-cli/bin/" ]; then
# 	export PATH="/opt/google-cloud-cli/bin/:$PATH"
# fi

if [ -f "/opt/homebrew/bin/brew" ]; then
	eval "$(/opt/homebrew/bin/brew shellenv)"
fi

export PATH="$PATH:/Applications/Docker.app/Contents/Resources/bin/"

if [ -n "${XDG_RUNTIME_DIR:-}" ] && [ -S "${XDG_RUNTIME_DIR}/podman/podman.sock" ]; then
	export DOCKER_HOST="unix://${XDG_RUNTIME_DIR}/podman/podman.sock"
fi

# On Mac if LLVM was installed using brew then use that instead of the system
if [ -d "/opt/homebrew/opt/llvm/" ]; then
	export PATH="/opt/homebrew/opt/llvm/bin:$PATH"
	export LDFLAGS="-L/opt/homebrew/opt/llvm/lib"
	export CPPFLAGS="-I/opt/homebrew/opt/llvm/include"
fi

export NPM_TOKEN=${NPM_TOKEN:-""}

stty -ixon

export CHROME_BIN=chromium

export NODE_OPTIONS=--max_old_space_size=16384

ZSH_AUTOSUGGEST_STRATEGY=(match_prev_cmd completion history)

AUTO_SUGGEST=/usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
AUTO_SUGGEST_BREW=/opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

if [ -f "$AUTO_SUGGEST" ]; then
	safe_source_zsh "$AUTO_SUGGEST"
elif [ -f "$AUTO_SUGGEST_BREW" ]; then
	safe_source_zsh "$AUTO_SUGGEST_BREW"
else
	safe_source_zsh "$HOME/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

# Include functions in the `.zfunc` folder
fpath+=~/.zfunc

autoload -Uz compinit
ZSH_COMPDUMP="$ZSH_CACHE_DIR/zcompdump-${ZSH_VERSION}"
if () { (( $# )) } "$ZSH_COMPDUMP"(N.mh-24); then
	compinit -C -d "$ZSH_COMPDUMP"
else
	compinit -i -d "$ZSH_COMPDUMP"
fi
autoload -U +X bashcompinit && bashcompinit

if [[ -o interactive ]] && command -v zoxide >/dev/null 2>&1; then
	eval "$(zoxide init zsh)"
	alias cd="z"
fi

if type "fzf" 2>&1 >/dev/null; then
	source <(fzf --zsh)
fi

if type "fd" 2>&1 >/dev/null; then
	export FZF_DEFAULT_COMMAND="fd --type file --color=always --hidden"
	export FZF_DEFAULT_OPTS="--ansi"
fi

# export GTK_IM_MODULE=fcitx
export QT_IM_MODULE=fcitx
export XMODIFIERS=@im=fcitx
export PIPEWIRE_LATENCY="256/48000"

export GTK_THEME="Gruvbox:dark"
export BROWSER="open-link"

# If this is started from tty1 then start the display server / window manager.
#
# This is a better alternative to having a greeter and means that the window manager
# will be run as the current user instead of root. It also means applications spawned by
# the window manager will have the PATH and other config in this file set.
if [ "$(tty)" = "/dev/tty1" ]; then
	if false; then
		exit 1
	elif type "Hyprland" >/dev/null; then
		# export XDG_CURRENT_DESKTOP=hyprland
		export MOZ_ENABLE_WAYLAND=1
		export ANKI_WAYLAND=1

		if type "uwsm" >/dev/null; then
			export STARTED_WITH_UWSM=1
			exec uwsm start hyprland-uwsm.desktop
		else
			start-hyprland 2>/tmp/hyprland.log
		fi

		exit 0
	elif type "sway" >/dev/null; then
		export XDG_CURRENT_DESKTOP=sway
		export MOZ_ENABLE_WAYLAND=1
		export ANKI_WAYLAND=1

		sway -d 2>/tmp/sway.log
		exit 0
	elif type "sx" >/dev/null; then
		sx
		exit 0
	else
		echo "warning: sx is not installed"
	fi
fi

# Anything following this will only be sourced by shells

# Aliases

alias ..="cd .."
alias ...="cd ../../"
alias ....="cd ../../../"
alias gti=git

uzip() {
	unzip $1 -d ${1%.zip}
}

tzip() {
	directory="$(mktemp --directory)"
	unzip "$1" -d "$directory"
	cd $directory
}

kill_port() {
	kill -9 "$(lsof -i :$1 -sTCP:LISTEN -t)" || true
}

kill_8080() {
	kill_port 8080
}

# Added by Antigravity CLI installer
export PATH="/home/bennett/.local/bin:$PATH"
