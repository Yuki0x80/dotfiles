#!/bin/zsh

set -e  # エラー時に停止

echo "=========================================="
echo "dotfiles セットアップを開始します"
echo "=========================================="

# スクリプトのディレクトリに移動
cd "$(dirname "$0")"

# 1. setup.sh を実行
echo ""
echo "ステップ 1/3: 開発ツール・言語環境をインストールします..."
chmod +x setup.sh
./setup.sh
if [ $? -ne 0 ]; then
  echo "エラー: setup.sh の実行に失敗しました。"
  exit 1
fi

# 2. app.sh を実行
echo ""
echo "ステップ 2/3: デスクトップアプリケーションをインストールします..."
chmod +x app.sh
./app.sh
if [ $? -ne 0 ]; then
  echo "エラー: app.sh の実行に失敗しました。"
  exit 1
fi

# 3. zsh_plugins.sh を実行
echo ""
echo "ステップ 3/3: Zsh プラグインをインストールします..."
chmod +x zsh_plugins.sh
./zsh_plugins.sh
if [ $? -ne 0 ]; then
  echo "エラー: zsh_plugins.sh の実行に失敗しました。"
  exit 1
fi

brew update && brew upgrade && brew cleanup

echo ""
echo "=========================================="
echo "✓ セットアップが完了しました！"
echo "=========================================="
echo ""
echo "次のステップ:"
echo "1. ターミナルを再起動してください。"
echo "2. 必要に応じて ~/.zshrc を編集してカスタマイズしてください。"
echo "3. 手動インストールが必要なアプリ:"
echo "Proton VPN: Proton公式サイトからダウンロードしてください。"
echo "Binary Ninja: Vector35公式サイトからダウンロードしてください。ライセンス設定もお忘れなく。"
echo "Wasabi Wallet: Wasabi公式サイトからダウンロードしてください。リカバリーフレーズの確認と設定もお忘れなく。"
echo "DevUtils: DevUtils公式サイトからダウンロードしてください。ライセンス設定もお忘れなく。"
echo "Caido: Caido公式サイトからダウンロードしてください。"
echo "Cursor: Cursor公式サイトからダウンロードしてください。"
echo "VM Fusion: VM Fusion公式サイトからダウンロードしてください。プロダクトキーの設定もお忘れなく。"
echo "Hex Fiend: Hex Fiend公式サイトからダウンロードしてください。"
echo "Obsidian: Obsidian公式サイトからダウンロードしてください。"
echo "Docker Desktop: Docker Desktop公式サイトからダウンロードしてください。"
echo "4. その他の設定やカスタマイズを行ってください。"
echo "=========================================="
echo "E-mailの設定"
echo ".sshs設定"
echo "ObsidianのVault設定:iCloudのObsidianフォルダを指定"
echo "ssh-add ~/.ssh/id_rsa"
echo """
# コピー（例）
cp -R old_mac/.ssh ~/.ssh

# 権限修正
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_*
chmod 644 ~/.ssh/*.pub
chmod 600 ~/.ssh/config
"""
