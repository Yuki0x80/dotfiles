#!/bin/zsh

set -e  # エラー時に停止

echo "=========================================="
echo "dotfiles セットアップを開始します"
echo "=========================================="

# スクリプトのディレクトリに移動
cd "$(dirname "$0")"

# 1. link.sh を実行
echo ""
echo "ステップ 1/4: dotfiles をリンクします..."
chmod +x link.sh
./link.sh
if [ $? -ne 0 ]; then
  echo "エラー: link.sh の実行に失敗しました。"
  exit 1
fi

# 2. setup.sh を実行
echo ""
echo "ステップ 2/4: 開発ツール・言語環境をインストールします..."
chmod +x setup.sh
./setup.sh
if [ $? -ne 0 ]; then
  echo "エラー: setup.sh の実行に失敗しました。"
  exit 1
fi

# 3. app.sh を実行
echo ""
echo "ステップ 3/4: デスクトップアプリケーションをインストールします..."
chmod +x app.sh
./app.sh
if [ $? -ne 0 ]; then
  echo "エラー: app.sh の実行に失敗しました。"
  exit 1
fi

# 4. zsh_plugins.sh を実行
echo ""
echo "ステップ 4/4: Zsh プラグインをインストールします..."
chmod +x zsh_plugins.sh
./zsh_plugins.sh
if [ $? -ne 0 ]; then
  echo "エラー: zsh_plugins.sh の実行に失敗しました。"
  exit 1
fi

echo ""
echo "=========================================="
echo "✓ セットアップが完了しました！"
echo "=========================================="
echo ""
echo "次のステップ:"
echo "1. ターミナルを再起動してください。"
echo "2. 必要に応じて ~/.zshrc を編集してカスタマイズしてください。"
echo "3. 手動インストールが必要なアプリ:"
echo "   - Claude"
echo "   - Proton VPN"
echo "   - Binary Ninja"
echo "   - Wasabi Wallet"
echo "   - DevUtils"
echo "   - Caido"
echo "   - Cursor"
echo ""