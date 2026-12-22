# Standalone zsh defaults extracted from Oh My Zsh (lib/{git,history,completion,key-bindings,directories,theme-and-appearance}.zsh)
# Eliminates the oh-my-zsh-git dependency while keeping identical prompt, history, completion, and keybindings.

# --- Colors & Prompt Support ---
autoload -U colors && colors
setopt prompt_subst
setopt interactivecomments
setopt multios
setopt long_list_jobs

# --- Git Prompt Helpers (used by gitster.zsh-theme) ---
function __git_prompt_git() {
	GIT_OPTIONAL_LOCKS=0 command git "$@"
}

function parse_git_dirty() {
	local STATUS
	local -a FLAGS
	FLAGS=('--porcelain')
	if [[ "$(__git_prompt_git config --get oh-my-zsh.hide-dirty 2>/dev/null)" != "1" ]]; then
		if [[ "${DISABLE_UNTRACKED_FILES_DIRTY:-}" == "true" ]]; then
			FLAGS+='--untracked-files=no'
		fi
		case "${GIT_STATUS_IGNORE_SUBMODULES:-}" in
			git) ;;
			*) FLAGS+="--ignore-submodules=${GIT_STATUS_IGNORE_SUBMODULES:-dirty}" ;;
		esac
		STATUS=$(__git_prompt_git status ${FLAGS} 2>/dev/null | tail -n 1)
	fi
	if [[ -n $STATUS ]]; then
		echo "$ZSH_THEME_GIT_PROMPT_DIRTY"
	else
		echo "$ZSH_THEME_GIT_PROMPT_CLEAN"
	fi
}

function git_prompt_info() {
	if ! __git_prompt_git rev-parse --git-dir &>/dev/null \
		|| [[ "$(__git_prompt_git config --get oh-my-zsh.hide-info 2>/dev/null)" == 1 ]]; then
		return 0
	fi

	local ref
	ref=$(__git_prompt_git symbolic-ref --short HEAD 2>/dev/null) \
		|| ref=$(__git_prompt_git describe --tags --exact-match HEAD 2>/dev/null) \
		|| ref=$(__git_prompt_git rev-parse --short HEAD 2>/dev/null) \
		|| return 0

	echo "${ZSH_THEME_GIT_PROMPT_PREFIX}${ref:gs/%/%%}$(parse_git_dirty)${ZSH_THEME_GIT_PROMPT_SUFFIX}"
}

# --- History ---
: "${HISTFILE:=$HOME/.zsh_history}"
(( HISTSIZE < 50000 )) && HISTSIZE=50000
(( SAVEHIST < 10000 )) && SAVEHIST=10000

setopt extended_history
setopt hist_expire_dups_first
setopt hist_ignore_dups
setopt hist_ignore_space
setopt hist_verify
setopt share_history

# --- Directories, Colors & Common Aliases ---
setopt auto_cd
setopt auto_pushd
setopt pushd_ignore_dups
setopt pushdminus

alias -- -='cd -'
alias md='mkdir -p'
alias rd='rmdir'
alias lsa='ls -lah'
alias l='ls -lah'
alias ll='ls -lh'
alias la='ls -lAh'

export LSCOLORS="Gxfxcxdxbxegedabagacad"
if [[ -z "${LS_COLORS:-}" ]]; then
	if (( $+commands[dircolors] )); then
		[[ -f "$HOME/.dircolors" ]] \
			&& source <(dircolors -b "$HOME/.dircolors") \
			|| source <(dircolors -b)
	else
		export LS_COLORS="di=1;36:ln=35:so=32:pi=33:ex=31:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43"
	fi
fi

case "$OSTYPE" in
	darwin*|freebsd*)
		command ls -G /dev/null &>/dev/null && alias ls='ls -G'
		;;
	*)
		command ls --color=tty /dev/null &>/dev/null && alias ls='ls --color=tty'
		;;
esac

if command diff --color /dev/null /dev/null &>/dev/null; then
	function diff() {
		command diff --color "$@"
	}
fi

# --- Completion Styles ---
zmodload -i zsh/complist
WORDCHARS=''

unsetopt menu_complete
unsetopt flowcontrol
setopt auto_menu
setopt complete_in_word
setopt always_to_end

bindkey -M menuselect '^o' accept-and-infer-next-history
zstyle ':completion:*:*:*:*:*' menu select
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#) ([0-9a-z-]#)*=01;34=0=01'
zstyle ':completion:*:*:*:*:processes' command "ps -u $USERNAME -o pid,user,comm -w -w"
zstyle ':completion:*:cd:*' tag-order local-directories directory-stack path-directories
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "${ZSH_CACHE_DIR:-$HOME/.cache/zsh}"

# --- Key Bindings (Emacs mode + terminfo) ---
if (( ${+terminfo[smkx]} )) && (( ${+terminfo[rmkx]} )); then
	function zle-line-init() { echoti smkx }
	function zle-line-finish() { echoti rmkx }
	zle -N zle-line-init
	zle -N zle-line-finish
fi

bindkey -e

autoload -U up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line

[[ -n "${terminfo[kpp]}" ]]   && bindkey "${terminfo[kpp]}"   up-line-or-history
[[ -n "${terminfo[knp]}" ]]   && bindkey "${terminfo[knp]}"   down-line-or-history
[[ -n "${terminfo[khome]}" ]] && bindkey "${terminfo[khome]}" beginning-of-line
[[ -n "${terminfo[kend]}" ]]  && bindkey "${terminfo[kend]}"  end-of-line
[[ -n "${terminfo[kcbt]}" ]]  && bindkey "${terminfo[kcbt]}"  reverse-menu-complete
[[ -n "${terminfo[kcuu1]}" ]] && bindkey "${terminfo[kcuu1]}" up-line-or-beginning-search
[[ -n "${terminfo[kcud1]}" ]] && bindkey "${terminfo[kcud1]}" down-line-or-beginning-search

bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^?'   backward-delete-char

if [[ -n "${terminfo[kdch1]}" ]]; then
	bindkey "${terminfo[kdch1]}" delete-char
else
	bindkey '^[[3~' delete-char
fi

bindkey '^[[3;5~' kill-word
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '\ew'     kill-region
bindkey '^r'      history-incremental-search-backward
bindkey ' '       magic-space
bindkey '\C-x\C-e' edit-command-line
bindkey '^[m'     copy-prev-shell-word
