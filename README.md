# dotfiles

Mac の開発環境セットアップを自動化する dotfiles リポジトリです。

## クイックスタート

```bash
git clone git@github.com:Yuki0x80/dotfiles.git ~/dotfiles && cd ~/dotfiles && chmod +x install.sh && ./install.sh
```

### または、ステップごとに実行

```bash
# リポジトリをクローン
git clone git@github.com:Yuki0x80/dotfiles.git ~/dotfiles

# ディレクトリに移動
cd ~/dotfiles

# インストールスクリプトを実行
./install.sh
```

## 注意事項

- このスクリプトはホームディレクトリ配下（`~/`）に配置する必要があります
- 実行には管理者権限が必要な場合があります（Homebrewのインストールなど）
- 初回実行には時間がかかる場合があります

## 含まれるもの

- 開発ツール・言語環境（Go, Python, Node.js, Rust, Ruby, PHP など）
- デスクトップアプリケーション（Docker, VS Code, iTerm2 など）
- Zsh プラグイン（Powerlevel10k, zsh-autosuggestions など）
- 設定ファイルのシンボリックリンク（`common/` ディレクトリ内のファイル）

## 対応環境

- Apple Silicon Mac (M1/M2/M3)
- Intel Mac