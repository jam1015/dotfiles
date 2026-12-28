# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"
# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
#ZSH_THEME="duellj"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates


if [ -d "$ZSH" ]; then
    #zstyle ':omz:update' mode auto # update automatically without asking
    zstyle ':omz:update' mode disabled # update automatically without asking
fi

# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
#plugins=( git )


# Completion UI: fzf-tab (Tab opens an fzf picker) or autocomplete
# (zsh-autocomplete's as-you-type menu).  They both take over Tab, so
# only one loads.  Try the other for one shell: MY_COMPLETION_UI=autocomplete zsh
: ${MY_COMPLETION_UI:=fzf-tab}

# zsh-autocomplete must load before oh-my-zsh's compinit; it re-runs
# compinit and binds its keys itself at the first prompt, after
# `bindkey -v', so the bindings land in viins.  fzf-tab loads in
# ~/.zshrc_personal (it needs compinit done first).
if [[ $MY_COMPLETION_UI == autocomplete &&
      -r /usr/share/zsh/plugins/zsh-autocomplete/zsh-autocomplete.plugin.zsh ]]; then
    source /usr/share/zsh/plugins/zsh-autocomplete/zsh-autocomplete.plugin.zsh
fi

if [ -d "$ZSH" ]; then
    source $ZSH/oh-my-zsh.sh
else
    echo "Warning: Oh My Zsh is not installed at $ZSH"
fi

# User configuration

if [ -f ~/.zshrc_personal ]; then
    source ~/.zshrc_personal
else
    print "404: ~/.zshrc_personal not found."
fi


# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"



# === CLAUDE CHANGE: vi mode + cursor shape per mode ===
bindkey -v
export KEYTIMEOUT=1  # 100ms ESC delay (default 400ms feels laggy in vi mode)

# Change cursor shape based on vi mode (DECSCUSR; foot honors these).
# 1 = blink block, 2 = block, 3 = blink underline, 4 = underline,
# 5 = blink beam,  6 = beam
function zle-keymap-select {
    case $KEYMAP in
        vicmd)      printf '\e[2 q' ;;   # normal mode → block
        viins|main) printf '\e[6 q' ;;   # insert mode → beam
    esac
    vim_mode="${${KEYMAP/vicmd/${vim_cmd_mode}}/(main|viins)/${vim_ins_mode}}"
    zle reset-prompt
}
zle -N zle-keymap-select

# Beam on new prompt (insert mode is the default).
function zle-line-init { printf '\e[6 q'; }
zle -N zle-line-init

# Reset to beam after a command finishes (so :clear etc. don't leave a block).
function _claude_reset_cursor { printf '\e[6 q'; }
precmd_functions+=(_claude_reset_cursor)
# === end CLAUDE CHANGE ===


# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"

# GPG / gopass
export GPG_TTY=$(tty)
export PATH=$PATH:$HOME/go/bin
