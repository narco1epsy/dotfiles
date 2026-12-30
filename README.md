# dotfiles

Amazon Linux 2023 (x86_64) のサーバーで使う zsh の設定です。

## インストール

sudo できる一般ユーザーで実行します。何度実行しても同じ結果になります。

```bash
sudo dnf install -y git
git clone https://github.com/narco1epsy/dotfiles.git ~/.dotfiles
~/.dotfiles/install.sh
```

`install.sh` は次のことをします。

1. `dnf` で zsh と git を入れる
2. プラグインを `~/.local/share/zsh/plugins/` に入れ、決まったコミットに固定する(中のファイルを変更していても元に戻す)
   - [pure](https://github.com/sindresorhus/pure)
   - [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)
   - [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting)
3. `~/.zshrc` をこのリポジトリの `zshrc` へのシンボリックリンクにする。既存のファイルは `~/.zshrc.backup.日時` に退避する
4. `zsh -i` が正常に起動したときだけ、ログインシェルを zsh に変える(次のログインから有効)

自動更新はしません。プラグインを更新するときは、`install.sh` の SHA を書き換えて再実行します。

## キー操作

| キー | 動作 |
| --- | --- |
| ↑ / ↓ | 入力済みの文字列で始まる履歴を検索 |
| → / End | 灰色の候補をすべて確定(行末にいるとき) |
| Ctrl+→ / Ctrl+← | 単語移動。行末での Ctrl+→ は候補を1単語だけ確定 |
| Home / End / Delete | 行頭 / 行末 / 1文字削除 |
| Ctrl+R / Ctrl+S | 履歴を後方 / 前方に検索 |
| Tab / Shift+Tab | 補完メニューを進む / 戻る |

そのほかは emacs 式です。行頭に空白を付けたコマンドは履歴に残りません。

`systemctl` の start / stop / restart / enable / disable、`reboot`、`shutdown`、`rm` は候補に出ません。↑ や Ctrl+R では呼び出せます。

## このマシンだけの設定

`~/.config/zsh/local.zsh` があれば読み込みます。このリポジトリは公開なので、秘密やホスト名はここに書きます。

## 元に戻す

```bash
sudo usermod --shell /bin/bash "$(id -un)"
```

`~/.zshrc` を消し、必要なら `~/.zshrc.backup.日時` を元の名前に戻します。
