#!/bin/zsh

# 追加ツールのインストール
brew install --cask docker
brew install --cask visual-studio-code
brew install --cask wireshark
xcode-select --install
brew install --cask iterm2
brew install --cask alfred
brew install --cask google-chrome
brew install --cask slack
brew install --cask sublime-text
brew install --cask zoom
brew install --cask firefox
brew install --cask notion
brew install --cask obsidian
brew install --cask evernote
brew install --cask 1password
brew install --cask vmware-fusion
brew install --cask tableplus
brew install --cask http-toolkit
brew install --cask fig
brew install --cask freedly

# brewでインストールできないツールの案内
echo "Claude: Anthropic公式サイトからダウンロードしてください。"
echo "Proton VPN: Proton公式サイトからダウンロードしてください。"
echo "Binary Ninja: Vector35公式サイトからダウンロードしてください。"
echo "Wasabi Wallet: Wasabi公式サイトからダウンロードしてください。"
echo "DevUtils: DevUtils公式サイトからダウンロードしてください。"
echo "Caido: Caido公式サイトからダウンロードしてください。"
echo "Cursor: Cursor公式サイトからダウンロードしてください。"

echo "追加ツールのインストール完了。"
