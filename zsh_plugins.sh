#!/bin/zsh

# ~/.zsh ディレクトリの作成
mkdir -p ~/.zsh

# zsh-completionsのインストールと設定
if ! brew list zsh-completions &>/dev/null; then
  brew install zsh-completions
fi
if ! grep -q "### zsh plugin zsh-completions ###" ~/.zshrc; then
  echo '\n### zsh plugin zsh-completions ###' >> ~/.zshrc
  cat <<'EOF' >> ~/.zshrc
if type brew &>/dev/null; then
  FPATH=$(brew --prefix)/share/zsh-completions:$FPATH
  autoload -Uz compinit
  compinit
fi
EOF
fi

# zsh plugin zsh-autosuggestionsのインストールと設定
if [ ! -d ~/.zsh/zsh-autosuggestions ]; then
  git clone https://github.com/zsh-users/zsh-autosuggestions ~/.zsh/zsh-autosuggestions
fi
if ! grep -q "### zsh plugin zsh-autosuggestions ###" ~/.zshrc; then
  echo '\n### zsh plugin zsh-autosuggestions ###' >> ~/.zshrc
  echo 'source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh' >> ~/.zshrc
fi

# zsh plugin Powerlevel10kのインストールと設定
if ! brew list powerlevel10k &>/dev/null; then
  brew install romkatv/powerlevel10k/powerlevel10k
fi
if ! grep -q "### zsh plugin Powerlevel10k ###" ~/.zshrc; then
  echo '\n### zsh plugin Powerlevel10k ###' >> ~/.zshrc
  echo 'source "$(brew --prefix powerlevel10k)/share/powerlevel10k/powerlevel10k.zsh-theme"' >> ~/.zshrc
  echo 'POWERLEVEL10K_DISABLE_CONFIGURATION_WIZARD=true' >> ~/.zshrc
  echo '# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh' >> ~/.zshrc
  echo '[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh' >> ~/.zshrc                                            
  echo 'zstyle ":omz:update" mode auto' >> ~/.zshrc
fi

# zsh plugin zsh-syntax-highlightingのインストールと設定
if [ ! -d ~/.zsh/zsh-syntax-highlighting ]; then
  git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ~/.zsh/zsh-syntax-highlighting
fi
if ! grep -q "### zsh plugin zsh-syntax-highlighting ###" ~/.zshrc; then
  echo '\n### zsh plugin zsh-syntax-highlighting ###' >> ~/.zshrc
  echo 'source ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh' >> ~/.zshrc
fi

# 権限の修正（Homebrewのshareディレクトリ）
if command -v brew &> /dev/null; then
  BREW_SHARE=$(brew --prefix)/share
  if [ -d "$BREW_SHARE" ]; then
    chmod go-w "$BREW_SHARE"
  fi
fi
autoload -Uz compinit
compinit

# 変更を反映
source ~/.zshrc