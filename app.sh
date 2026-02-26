#!/bin/zsh

# 追加ツールのインストール
# 各caskのインストールが失敗しても続行するようにエラーハンドリングを追加
install_cask() {
  local cask_name=$1
  if brew list --cask "$cask_name" &> /dev/null; then
    echo "✓ $cask_name は既にインストールされています。"
  else
    echo "インストール中: $cask_name..."
    brew install --cask "$cask_name" || echo "警告: $cask_name のインストールに失敗しました。"
  fi
}

install_cask docker
install_cask zoom
install_cask wireshark
install_cask slack
install_cask visual-studio-code
install_cask iterm2
install_cask alfred
install_cask google-chrome
install_cask sublime-text
install_cask firefox
install_cask notion
install_cask obsidian
install_cask evernote
install_cask 1password
install_cask tableplus
install_cask http-toolkit
install_cask fig
install_cask freedly
install_cask claude-code
install_cask cursor
