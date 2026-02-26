#!/bin/zsh

set -e  # エラー時に停止

echo "=========================================="
echo "dotfiles セットアップを開始します"
echo "=========================================="

# スクリプトのディレクトリに移動
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

# dotfilesがホームディレクトリ配下にあることを確認
if [[ "$SCRIPT_DIR" != "$HOME"/* ]]; then
  echo "エラー: dotfilesはホームディレクトリ配下に配置する必要があります。"
  echo "現在の場所: $SCRIPT_DIR"
  echo "ホームディレクトリ: $HOME"
  echo ""
  echo "例: $HOME/dotfiles または $HOME/.dotfiles に配置してください。"
  exit 1
fi

echo "dotfilesのベースパス: $SCRIPT_DIR"
echo ""

# 1. setup.sh を実行
echo ""
echo "ステップ 1/4: 開発ツール・言語環境をインストールします..."
chmod +x setup.sh
./setup.sh
if [ $? -ne 0 ]; then
  echo "エラー: setup.sh の実行に失敗しました。"
  exit 1
fi

# 2. app.sh を実行
echo ""
echo "ステップ 2/4: デスクトップアプリケーションをインストールします..."
chmod +x app.sh
./app.sh
if [ $? -ne 0 ]; then
  echo "エラー: app.sh の実行に失敗しました。"
  exit 1
fi

# 3. zsh_plugins.sh を実行
echo ""
echo "ステップ 3/4: Zsh プラグインをインストールします..."
chmod +x zsh_plugins.sh
./zsh_plugins.sh
if [ $? -ne 0 ]; then
  echo "エラー: zsh_plugins.sh の実行に失敗しました。"
  exit 1
fi

# 4. commonファイルのシンボリックリンクを作成
echo ""
echo "ステップ 4/4: commonファイルのシンボリックリンクを作成します..."
chmod +x link_common.sh
./link_common.sh
if [ $? -ne 0 ]; then
  echo "エラー: link_common.sh の実行に失敗しました。"
  exit 1
fi

# Homebrewの最終更新とクリーンアップ
echo ""
echo "Homebrewの最終更新とクリーンアップを実行します..."
brew update || echo "警告: brew updateに失敗しました。"
brew upgrade || echo "警告: brew upgradeに失敗しました。"
brew cleanup || echo "警告: brew cleanupに失敗しました。"

echo ""
echo "=========================================="
echo "✓ セットアップが完了しました！"
echo "=========================================="
echo ""
cat <<'EOF'
【次のステップ】

1. ターミナルを再起動してください
   新しいシェル設定を反映するため、ターミナルを再起動してください。

2. Xcode Command Line Toolsのインストール（未インストールの場合）
   以下のコマンドを実行してください:
   $ xcode-select --install

3. 手動インストールが必要なアプリケーション
   以下のアプリは手動でインストールしてください:

   • Proton VPN
     公式サイト: https://protonvpn.com/
   
   • Binary Ninja
     公式サイト: https://binary.ninja/
     注意: ライセンス設定もお忘れなく
   
   • Wasabi Wallet
     公式サイト: https://www.wasabiwallet.io/
     注意: リカバリーフレーズの確認と設定もお忘れなく
   
   • DevUtils
     公式サイト: https://devutils.app/
     注意: ライセンス設定もお忘れなく
   
   • Caido
     公式サイト: https://caido.io/
   
   • VM Fusion
     公式サイト: https://www.vmware.com/products/fusion.html
     注意: プロダクトキーの設定もお忘れなく
   
   • Hex Fiend
     公式サイト: https://hexfiend.com/
   
   • Obsidian
     公式サイト: https://obsidian.md/
   
   • Docker Desktop
     公式サイト: https://www.docker.com/products/docker-desktop/

4. その他の設定
   • E-mailの設定
   • ObsidianのVault設定: iCloudのObsidianフォルダを指定
   • SSH鍵の追加: ssh-add ~/.ssh/id_rsa
   • GitHub CLIの認証（gh 利用時）: gh auth login
     ログイン後、シェルで GH_TOKEN が自動で設定されます。

   【SSH鍵の移行方法（例）】
   # 古いMacからSSH鍵をコピー
   cp -R old_mac/.ssh ~/.ssh
   
   # 権限修正
   chmod 700 ~/.ssh
   chmod 600 ~/.ssh/id_*
   chmod 644 ~/.ssh/*.pub
   chmod 600 ~/.ssh/config

==========================================
EOF
