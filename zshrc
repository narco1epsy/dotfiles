# ~/.zshrc - Amazon Linux 2023
# このマシンだけの設定は ~/.config/zsh/local.zsh に書く。

[[ -o interactive ]] || return 0

zsh_plugins=~/.local/share/zsh/plugins

# --- 環境変数 ---
# AL2023 の標準の ~/.bashrc と同じく、個人用の bin を PATH に入れる
typeset -U path
path=(~/.local/bin ~/bin $path)

if (( $+commands[vim] )); then
  export EDITOR=vim
else
  export EDITOR=vi
fi
export PAGER=less

if [[ -z $LS_COLORS ]] && (( $+commands[dircolors] )); then
  eval "$(dircolors -b)"
fi

# --- 履歴 ---
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt INC_APPEND_HISTORY_TIME EXTENDED_HISTORY HIST_VERIFY
setopt HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS

# --- 基本動作 ---
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS
setopt INTERACTIVE_COMMENTS NO_BEEP
setopt NO_FLOW_CONTROL       # Ctrl+S で画面を止めず、履歴の前方検索に使う
WORDCHARS=${WORDCHARS//\//}  # 単語移動と Ctrl+W をパスの / で区切る

# --- 補完 ---
zmodload zsh/complist
autoload -Uz compinit
compinit -i  # 安全でないディレクトリは、確認で止まらずに無視する
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}

# --- キー ---
# 端末によって送られる列が違うので、よくあるものを並べて割り当てる
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search    '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search  '^[OB' down-line-or-beginning-search
bindkey '^[[1;5C' forward-word                '^[[5C' forward-word
bindkey '^[[1;5D' backward-word               '^[[5D' backward-word
bindkey '^[[H' beginning-of-line              '^[OH' beginning-of-line
bindkey '^[[1~' beginning-of-line             '^[[7~' beginning-of-line
bindkey '^[[F' end-of-line                    '^[OF' end-of-line
bindkey '^[[4~' end-of-line                   '^[[8~' end-of-line
bindkey '^[[3~' delete-char
bindkey -M menuselect '^[[Z' reverse-menu-complete  # Shift+Tab

# --- alias ---
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias ll='ls -lh'
alias la='ls -lAh'

# --- プロンプト (pure) ---
if [[ -r $zsh_plugins/pure/prompt_pure_setup ]]; then
  fpath+=($zsh_plugins/pure)
  autoload -Uz promptinit
  promptinit
  prompt pure
fi

# --- 入力候補 (zsh-autosuggestions) ---
ZSH_AUTOSUGGEST_STRATEGY=(history)
# 誤って実行すると危ないコマンドは候補に出さない。履歴の1件全体と照合される。
# 行頭か ; & | ( { 改行 の後にあるコマンドを対象にし、sudo、パス、オプション付きも含む。
() {
  local sp='[[:space:]]##'
  local head=$'(|*[;&|({\n])[[:space:]]#'
  local sudo="(|sudo$sp(|-*$sp))"
  local dir='(|[^[:space:]]#/)'
  local systemctl="systemctl$sp(|-*$sp)(start|stop|restart|enable|disable)"
  typeset -g ZSH_AUTOSUGGEST_HISTORY_IGNORE="$head$sudo$dir($systemctl|reboot|shutdown|rm)(|[[:space:];&|)]*)"
}
if [[ -r $zsh_plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source $zsh_plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# --- このマシンだけの設定 ---
if [[ -r ~/.config/zsh/local.zsh ]]; then
  source ~/.config/zsh/local.zsh
fi

# --- 色付け (zsh-syntax-highlighting)。必ず最後に読み込む ---
if [[ -r $zsh_plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source $zsh_plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi
unset zsh_plugins
