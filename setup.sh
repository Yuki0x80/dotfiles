#!/bin/zsh

set -e  # エラー時に停止

# ~/.zshrc のファイルが存在しない場合、作成
if [ ! -f ~/.zshrc ]; then
  touch ~/.zshrc
fi

# Homebrewのインストール（未インストールの場合）
if ! command -v brew &> /dev/null; then
  echo "Homebrewをインストールします..."
  export NONINTERACTIVE=1
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # Apple Silicon MacとIntel Macの両方に対応
  if [[ $(uname -m) == "arm64" ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  else
    eval "$(/usr/local/bin/brew shellenv)"
  fi
  # PATHを.zshrcに追加（まだ存在しない場合）
  if ! grep -q 'eval "$(/opt/homebrew/bin/brew shellenv)"' ~/.zshrc && ! grep -q 'eval "$(/usr/local/bin/brew shellenv)"' ~/.zshrc; then
    if [[ $(uname -m) == "arm64" ]]; then
      echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zshrc
    else
      echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zshrc
    fi
  fi
else
  echo "Homebrewは既にインストールされています。"
  # 既存のHomebrewのPATHを確実に設定
  if [[ $(uname -m) == "arm64" ]] && [ -f /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -f /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
fi

# Homebrewの更新
brew update || echo "警告: brew updateに失敗しましたが、続行します。"
brew upgrade || echo "警告: brew upgradeに失敗しましたが、続行します。"

# 基本ツールのインストール
brew install git coreutils vim tmux wget xz gdb zsh tree pstree jq watch nmap openjdk htop

# Go言語のインストール（未インストールの場合）
if ! command -v go &> /dev/null; then
  echo "Go言語をインストールします..."
  brew install go
  if ! grep -q "### Go ###" ~/.zshrc; then
    echo '\n### Go ###' >> ~/.zshrc
    echo 'export GOPATH=$HOME/go-workspace' >> ~/.zshrc
    echo "export GOROOT=$(brew --prefix go)/libexec" >> ~/.zshrc
    echo 'export PATH=$PATH:$GOPATH/bin:$GOROOT/bin' >> ~/.zshrc
  fi
  source ~/.zshrc
  mkdir -p $GOPATH $GOPATH/src $GOPATH/pkg $GOPATH/bin
  go env -w GO111MODULE=on
  go env -w GOPROXY=https://proxy.golang.org,direct
else
  echo "Go言語は既にインストールされています。"
fi

# eksctlのインストール（未インストールの場合）
if ! command -v eksctl &> /dev/null; then
  echo "eksctlをインストールします..."
  brew tap weaveworks/tap
  brew install weaveworks/tap/eksctl
  brew upgrade eksctl && brew link --overwrite eksctl
  brew unlink eksctl && brew link eksctl
else
  echo "eksctlは既にインストールされています。"
fi

# kubectlのインストール（未インストールの場合）
if ! command -v kubectl &> /dev/null; then
  echo "kubectlをインストールします..."
  brew install kubectl
else
  echo "kubectlは既にインストールされています。"
fi

# Python3のインストール
if ! command -v pyenv &> /dev/null; then
  echo "pyenvをインストールします..."
  brew install pyenv
else
  echo "pyenvは既にインストールされています。"
fi
if ! grep -q "### Python ###" ~/.zshrc; then
  echo '\n### Python ###' >> ~/.zshrc
  echo 'export PYENV_ROOT=$HOME/.pyenv' >> ~/.zshrc
  echo 'eval "$(pyenv init --path)"' >> ~/.zshrc
fi
source ~/.zshrc
if ! pyenv versions | grep -q "3.10.3"; then
  pyenv install 3.10.3
fi
pyenv global 3.10.3
if command -v pip &> /dev/null; then
  pip install --upgrade pip
else
  echo "警告: pipが見つかりません。"
fi

if command -v pip &> /dev/null; then
  pip install --upgrade pip
else
  echo "警告: pipが見つかりません。"
fi

# uvのインストール（未インストールの場合）
if ! command -v uv &> /dev/null; then
  echo "uvをインストールします..."
  brew install uv
else
  echo "uvは既にインストールされています。"
fi

# OpenSSLのインストール（未インストールの場合）
if ! command -v openssl &> /dev/null; then
  echo "OpenSSLをインストールします..."
  brew install openssl
  if ! grep -q "### OpenSSL ###" ~/.zshrc; then
    echo '\n### OpenSSL ###' >> ~/.zshrc
    echo 'export PATH=$(brew --prefix openssl)/bin:$PATH' >> ~/.zshrc
  fi
  source ~/.zshrc
else
  echo "OpenSSLは既にインストールされています。"
fi

# AWS CLIのインストール（未インストールの場合）
if ! command -v aws &> /dev/null; then
  echo "AWS CLIをインストールします..."
  brew install awscli
  if ! grep -q "### AWS CLI ###" ~/.zshrc; then
    echo '\n### AWS CLI ###' >> ~/.zshrc
    echo "export PATH=\"$(brew --prefix awscli)/bin:\$PATH\"" >> ~/.zshrc
  fi
  source ~/.zshrc
  # 古いシンボリックリンクを削除（存在する場合）
  if [ -L '/usr/local/bin/aws' ] || [ -L '/opt/homebrew/bin/aws' ]; then
    rm -f '/usr/local/bin/aws' '/opt/homebrew/bin/aws' 2>/dev/null || true
  fi
  brew link awscli
  aws --version
else
  echo "AWS CLIは既にインストールされています。"
fi

# GitHub CLI（gh）のインストール（未インストールの場合）
if ! command -v gh &> /dev/null; then
  echo "GitHub CLI（gh）をインストールします..."
  brew install gh
else
  echo "GitHub CLI（gh）は既にインストールされています。"
fi
# gh 認証トークンを GH_TOKEN に設定（ログイン済みの場合のみ .zshrc に追加）
if ! grep -q "### GitHub CLI ###" ~/.zshrc; then
  echo '\n### GitHub CLI ###' >> ~/.zshrc
  cat <<'EOF' >> ~/.zshrc
if command -v gh &> /dev/null; then
  TOKEN=$(gh auth token 2>/dev/null) && export GH_TOKEN=$TOKEN
fi
EOF
  source ~/.zshrc
fi

# CLI fzfのインストール（未インストールの場合）
if ! command -v fzf &> /dev/null; then
  echo "fzfをインストールします..."
  yes | brew install fzf
  if ! grep -q "### fzf ###" ~/.zshrc; then
    echo '\n### fzf ###' >> ~/.zshrc
    yes | $(brew --prefix)/opt/fzf/install --no-update-rc || true
    cat <<'EOF' >> ~/.zshrc
select-history(){
  BUFFER=$(history -n -r 1 | fzf --query "$BUFFER")
  CURSOR=$#BUFFER
}
zle -N select-history
bindkey '^r' select-history
EOF
  fi
  source ~/.zshrc
else
  echo "fzfは既にインストールされています。"
fi

# git-promptのインストール
mkdir -p ~/.zsh
if [ ! -f ~/.zsh/git-completion.zsh ]; then
  curl -o ~/.zsh/git-completion.zsh https://raw.githubusercontent.com/git/git/master/contrib/completion/git-completion.zsh
fi
if [ ! -d ~/.zsh/git-prompt.zsh ]; then
  git clone --depth=1 https://github.com/woefe/git-prompt.zsh ~/.zsh/git-prompt.zsh
fi
if ! grep -q "### git-prompt ###" ~/.zshrc; then
  echo '\n### git-prompt ###' >> ~/.zshrc
  cat <<'EOF' >> ~/.zshrc
# git-completion
fpath=(~/.zsh $fpath)
zstyle ':completion:*:*:git:*' script ~/.zsh/git-completion.zsh

# 補完機能を有効にする
autoload -Uz compinit
compinit -u

# git-prompt
source ~/.zsh/git-prompt.zsh/git-prompt.zsh
source ~/.zsh/git-prompt.zsh/examples/default.zsh

# 単語の入力途中でもTab補完を有効化
setopt complete_in_word

# 補完候補をハイライト
zstyle ':completion:*:default' menu select=1

# キャッシュの利用による補完の高速化
zstyle ':completion::complete:*' use-cache true

# 補完で小文字でも大文字にマッチさせる
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# 補完候補を詰めて表示
setopt list_packed

# 補完候補に色つける
autoload -U colors
colors
zstyle ':completion:*' list-colors "${LS_COLORS}"

# コマンドの打ち間違いを指摘
setopt correct
SPROMPT="correct: %R -> %r ? [Yes/No/Abort/Edit] => "

# 自動アップデート
zstyle ':omz:update' mode auto
EOF
fi
source ~/.zshrc

# GDBの設定（20行目で既にインストール済みだが、設定を追加）
if [ ! -f ~/.gdbinit ]; then
  echo "set startup-with-shell off" >> ~/.gdbinit
fi
# GDBのパスを動的に取得して実行権限を付与
GDB_PATH=$(brew --prefix gdb)/bin/gdb
if [ -f "$GDB_PATH" ]; then
  chmod u+x "$GDB_PATH"
fi

# Rustのインストール（未インストールの場合）
if ! command -v rustc &> /dev/null; then
  echo "Rustをインストールします..."
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
  source $HOME/.cargo/env
  if ! grep -q 'export PATH="$HOME/.cargo/bin:$PATH"' ~/.zshrc; then
    echo '\n### Rust ###' >> ~/.zshrc
    echo 'export PATH="$HOME/.cargo/bin:$PATH"' >> ~/.zshrc
  fi
  source ~/.zshrc
  rustup update
else
  echo "Rustは既にインストールされています。"
fi
# c2patoolのインストール（Rustが利用可能な場合のみ）
if command -v cargo &> /dev/null; then
  if ! command -v c2patool &> /dev/null; then
    echo "c2patoolをインストールします..."
    cargo install c2patool || echo "警告: c2patoolのインストールに失敗しました。"
  else
    echo "c2patoolは既にインストールされています。"
  fi
  rustup update || echo "警告: rustup updateに失敗しました。"
else
  echo "警告: cargoが見つかりません。c2patoolのインストールをスキップします。"
fi

# Node.jsのインストール（未インストールの場合）
if ! command -v node &> /dev/null; then
  echo "Node.jsをインストールします..."
  brew install nodebrew
  nodebrew setup
  if ! grep -q 'export PATH=$HOME/.nodebrew/current/bin:$PATH' ~/.zshrc; then
    echo '\n### Node.js ###' >> ~/.zshrc
    echo 'export PATH=$HOME/.nodebrew/current/bin:$PATH' >> ~/.zshrc
  fi
  # NODEBREW_ROOTはnodebrew setupで設定されるが、念のため確認
  # nodebrew setupの後に実際のパスを確認
  if ! grep -q 'export NODEBREW_ROOT=' ~/.zshrc; then
    echo '\n### NODEBREW ###' >> ~/.zshrc
    # nodebrewの実際のパスを確認（Apple Silicon Macでは通常~/.nodebrew、Intel Macでは/usr/local/var/nodebrew）
    if [ -d ~/.nodebrew ]; then
      echo 'export NODEBREW_ROOT=~/.nodebrew' >> ~/.zshrc
    elif [ -d /usr/local/var/nodebrew ]; then
      echo 'export NODEBREW_ROOT=/usr/local/var/nodebrew' >> ~/.zshrc
    fi
  fi

  source ~/.zshrc
  # nodebrewが正しくセットアップされているか確認
  if command -v nodebrew &> /dev/null; then
    if ! nodebrew list | grep -q "stable"; then
      echo "Node.js stableをインストールします..."
      nodebrew install stable || echo "警告: nodebrew install stableに失敗しました。"
    fi
    nodebrew use stable || echo "警告: nodebrew use stableに失敗しました。"
    if command -v npm &> /dev/null; then
      npm install -g npm @vue/cli || echo "警告: npm installに失敗しました。"
    else
      echo "警告: npmが見つかりません。"
    fi
  else
    echo "警告: nodebrewが見つかりません。"
  fi
else
  echo "Node.jsは既にインストールされています。"
fi

# CTFツールのインストール
if ! command -v pip3 &> /dev/null; then
  echo "警告: pip3が見つかりません。Python3をインストールしてください。"
else
  pip3 install pipx
  pipx ensurepath
  if ! command -v ghunt &> /dev/null; then
    pipx install ghunt
  else
    echo "ghuntは既にインストールされています。"
  fi
fi
brew install jadx apktool hashcat binwalk
brew cleanup binwalk

# Rubyのインストール（未インストールの場合）
if ! command -v ruby &> /dev/null; then
  echo "Rubyをインストールします..."
  brew install ruby
  if ! grep -q 'export PATH=".*ruby.*bin:$PATH"' ~/.zshrc; then
    echo '\n### Ruby ###' >> ~/.zshrc
    echo "export PATH=\"$(brew --prefix ruby)/bin:\$PATH\"" >> ~/.zshrc
  fi
  source ~/.zshrc
else
  echo "Rubyは既にインストールされています。"
fi

# zstegのインストール（未インストールの場合）
if ! gem list -i zsteg &> /dev/null; then
  echo "zstegをインストールします..."
  gem install zsteg
else
  echo "zstegは既にインストールされています。"
fi

# PHPのインストール（未インストールの場合）
if ! command -v php &> /dev/null; then
  echo "PHPをインストールします..."
  brew install php@8.2
  PHP_PREFIX=$(brew --prefix php@8.2)
  if ! grep -q 'export PATH=".*php@8.2.*bin:$PATH"' ~/.zshrc; then
    echo '\n### PHP ###' >> ~/.zshrc
    echo "export PATH=\"$PHP_PREFIX/bin:\$PATH\"" >> ~/.zshrc
    echo "export PATH=\"$PHP_PREFIX/sbin:\$PATH\"" >> ~/.zshrc
    echo "export LDFLAGS=\"-L$PHP_PREFIX/lib\"" >> ~/.zshrc
    echo "export CPPFLAGS=\"-I$PHP_PREFIX/include\"" >> ~/.zshrc
  fi
else
  echo "PHPは既にインストールされています。"
fi
source ~/.zshrc

# その他の設定（必要に応じてパスを追加）
if ! grep -q '### その他 ###' ~/.zshrc; then
  echo '\n### その他 ###' >> ~/.zshrc
  # curl、cython、llvmがインストールされている場合のみパスを追加
  if brew list curl &> /dev/null; then
    echo "export PATH=\"$(brew --prefix curl)/bin:\$PATH\"" >> ~/.zshrc
  fi
  if brew list cython &> /dev/null; then
    echo "export PATH=\"$(brew --prefix cython)/bin:\$PATH\"" >> ~/.zshrc
  fi
  if brew list llvm &> /dev/null; then
    echo "export PATH=\"$(brew --prefix llvm)/bin:\$PATH\"" >> ~/.zshrc
  fi
fi
source ~/.zshrc

echo "セットアップ完了。必要なツールがインストールされました。"