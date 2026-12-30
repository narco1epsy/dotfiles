#!/usr/bin/env bash
# Amazon Linux 2023 に zsh の設定を入れる。何度実行してもよい。
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
plugin_dir=$HOME/.local/share/zsh/plugins
zsh_bin=/usr/bin/zsh

log() { printf '==> %s\n' "$*"; }
die() { printf 'エラー: %s\n' "$*" >&2; exit 1; }

# 使い方: install_plugin <GitHub の owner/repo> <コミットの完全な SHA>
install_plugin() {
  local url=https://github.com/$1.git sha=$2 dir=$plugin_dir/${1#*/}

  if [[ ! -e $dir ]]; then
    git clone --quiet --no-checkout "$url" "$dir"
  elif [[ ! -e $dir/.git ]]; then
    die "$dir は git のリポジトリではありません。移動してから再実行してください"
  fi

  if ! git -C "$dir" cat-file -e "$sha^{commit}" 2>/dev/null; then
    git -C "$dir" fetch --quiet "$url" "$sha"
  fi
  # --force: 手元で変わったファイルも、固定したコミットの内容に戻す
  git -C "$dir" checkout --quiet --force --detach "$sha"
  log "$1 ${sha:0:7}"
}

link_zshrc() {
  local target=$repo_dir/zshrc link=$HOME/.zshrc backup

  if [[ -L $link && $(readlink -- "$link") == "$target" ]]; then
    log "$link は設定済み"
    return
  fi
  if [[ -e $link || -L $link ]]; then
    backup=$link.backup.$(date +%Y%m%d-%H%M%S)
    [[ ! -e $backup && ! -L $backup ]] || die "$backup が既にあります"
    mv -- "$link" "$backup"
    log "既存の $link を $backup に退避"
  fi
  ln -s -- "$target" "$link"
  log "$link -> $target"
}

# zshrc の途中でエラーが出ても zsh の終了コードは 0 になりうるので、
# エラー出力が空であることと、プラグインが読み込まれたことも確かめる。
check_zsh() {
  local errors
  # shellcheck disable=SC2016  # zsh 側で展開する
  if ! errors=$(timeout --foreground 60 "$zsh_bin" -i -c '
    (( $+functions[prompt_pure_precmd] )) || { print -u2 "pure が読み込まれていません"; exit 1 }
    (( $+functions[_zsh_autosuggest_start] )) || { print -u2 "zsh-autosuggestions が読み込まれていません"; exit 1 }
    (( $+functions[_zsh_highlight] )) || { print -u2 "zsh-syntax-highlighting が読み込まれていません"; exit 1 }
    exit 0
  ' 2>&1 >/dev/null </dev/null) || [[ -n $errors ]]; then
    printf '%s\n' "$errors" >&2
    die "zsh -i が正常に起動しないため、ログインシェルは変更しません"
  fi
  log "zsh -i の起動を確認"
}

set_login_shell() {
  local user current
  user=$(id -un)
  current=$(getent passwd "$user" | cut -d: -f7)
  if [[ $current == "$zsh_bin" ]]; then
    log "ログインシェルは設定済み"
    return
  fi
  sudo usermod --shell "$zsh_bin" "$user"
  log "ログインシェルを $zsh_bin に変更 (次のログインから有効)"
}

(( EUID != 0 )) || die "root ではなく、sudo できる一般ユーザーで実行してください"

sudo dnf install -y zsh git

mkdir -p -- "$plugin_dir"
install_plugin sindresorhus/pure 89c9e30a38d3d35457bcc58b43ea6c28ae56934b
install_plugin zsh-users/zsh-autosuggestions 85919cd1ffa7d2d5412f6d3fe437ebdbeeec4fc5
install_plugin zsh-users/zsh-syntax-highlighting 2fc57d63067c18b1100ecdbf684fa5baf49459d1

link_zshrc
check_zsh
set_login_shell
