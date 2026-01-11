#!/bin/zsh

# commonディレクトリ内のファイルをホームディレクトリにシンボリックリンクで接続するスクリプト

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
COMMON_DIR="$SCRIPT_DIR/common"

if [ ! -d "$COMMON_DIR" ]; then
  echo "エラー: $COMMON_DIR ディレクトリが見つかりません。"
  exit 1
fi

# ~/.zshrc のファイルが存在しない場合、作成
if [ ! -f ~/.zshrc ]; then
  touch ~/.zshrc
  echo "~/.zshrc を作成しました。"
fi

echo "commonファイルのシンボリックリンクを作成します..."

# 特別な処理が必要なファイルのマッピング（ファイル名: リンク先パス: zshrcに追加する読み込みコマンド）
typeset -A SPECIAL_FILES
SPECIAL_FILES[aliases.zsh]="~/.aliases.zsh:[ -f ~/.aliases.zsh ] && source ~/.aliases.zsh"
SPECIAL_FILES[p10k.zsh]="~/.p10k.zsh:"  # .p10k.zshはzsh_plugins.shで既に読み込まれる

# commonディレクトリ内のすべてのファイルを処理
# 空のディレクトリやマッチしない場合の処理
shopt -s nullglob 2>/dev/null || setopt NULL_GLOB 2>/dev/null || true
file_count=0
for file in "$COMMON_DIR"/*; do
  # ファイルが存在しない場合（nullglobが効かない場合）
  [ -e "$file" ] || break
  file_count=$((file_count + 1))
  
  # ディレクトリはスキップ
  if [ -d "$file" ]; then
    continue
  fi

  filename=$(basename "$file")
  target_path=""
  source_cmd=""

  # 特別な処理が必要なファイルかチェック
  if [[ -n "${SPECIAL_FILES[$filename]:-}" ]]; then
    IFS=':' read -r target_path source_cmd <<< "${SPECIAL_FILES[$filename]}"
    # ~をホームディレクトリに展開
    target_path="${target_path/#\~/$HOME}"
  else
    # デフォルト: ファイル名の先頭に.を付けてホームディレクトリに配置
    if [[ "$filename" == .* ]]; then
      target_path="$HOME/$filename"
    else
      target_path="$HOME/.$filename"
    fi
  fi

  # 既存のファイル/リンクをチェック
  if [ -L "$target_path" ] || [ -f "$target_path" ]; then
    if [ ! -L "$target_path" ] || [ "$(readlink "$target_path")" != "$file" ]; then
      echo "既存の $target_path をバックアップします..."
      mv "$target_path" "${target_path}.bak" 2>/dev/null || true
    fi
  fi

  # シンボリックリンクを作成
  if [ ! -L "$target_path" ]; then
    ln -sf "$file" "$target_path"
    echo "✓ $target_path のシンボリックリンクを作成しました"
  else
    echo "✓ $target_path のシンボリックリンクは既に存在します"
  fi

  # .zshrcに読み込み設定を追加（source_cmdが指定されている場合）
  if [[ -n "$source_cmd" ]] && ! grep -q "### $filename ###" ~/.zshrc; then
    echo "\n### $filename ###" >> ~/.zshrc
    echo "$source_cmd" >> ~/.zshrc
  fi
done

if [ $file_count -eq 0 ]; then
  echo "警告: commonディレクトリにファイルが見つかりませんでした。"
else
  # .zshrcを読み込む（エラーが発生しても続行）
  source ~/.zshrc 2>/dev/null || true
  echo ""
  echo "✓ commonファイルのシンボリックリンク作成が完了しました。"
fi

# 変更を反映
source ~/.zshrc
