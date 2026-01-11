#!/bin/zsh

# ~/.zshrc のファイルが存在しない場合、作成
if [ ! -f ~/.zshrc ]; then
  touch ~/.zshrc
fi

# Homebrewのインストール（未インストールの場合）
if ! command -v brew &> /dev/null; then
  echo "Homebrewをインストールします..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
else
  echo "Homebrewは既にインストールされています。"
fi

# Homebrewの更新
brew update && brew upgrade

# 基本ツールのインストール
brew install git coreutils vim tmux wget xz gdb zsh tree pstree jq watch nmap openjdk htop

# Go言語のインストール（未インストールの場合）
if ! command -v go &> /dev/null; then
  echo "Go言語をインストールします..."
  brew install go
  if ! grep -q "### Go ###" ~/.zshrc; then
    echo '\n### Go ###' >> ~/.zshrc
    echo 'export GOPATH=$HOME/go-workspace' >> ~/.zshrc
    echo 'export GOROOT=/usr/local/opt/go/libexec' >> ~/.zshrc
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
brew install pyenv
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
pip install --upgrade pip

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

# AWS CLIのインストール
brew install awscli
if ! grep -q "### AWS CLI ###" ~/.zshrc; then
  echo '\n### AWS CLI ###' >> ~/.zshrc
  echo 'export PATH="/usr/local/opt/awscli/bin:$PATH"' >> ~/.zshrc
fi
source ~/.zshrc
rm '/usr/local/bin/aws'
brew link awscli
aws --version

# CLI fzfのインストール（未インストールの場合）
if ! command -v fzf &> /dev/null; then
  echo "fzfをインストールします..."
  yes | brew install fzf
  if ! grep -q "### fzf ###" ~/.zshrc; then
    echo '\n### fzf ###' >> ~/.zshrc
    $(brew --prefix)/opt/fzf/install --no-update-rc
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

# GDBの設定
brew install gdb
if [ ! -f ~/.gdbinit ]; then
  echo "set startup-with-shell off" >> ~/.gdbinit
fi
chmod u+x /usr/local/bin/gdb

# Rustのインストール（未インストールの場合）
if ! command -v rustc &> /dev/null; then
  echo "Rustをインストールします..."
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
  source $HOME/.cargo/env
  if ! grep -q 'export PATH="$HOME/.cargo/bin:$PATH"' ~/.zshrc; then
    echo 'export PATH="$HOME/.cargo/bin:$PATH"' >> ~/.zshrc
  fi
  source ~/.zshrc
  rustup update
else
  echo "Rustは既にインストールされています。"
fi
cargo install c2patool
rustup update

# Node.jsのインストール（未インストールの場合）
if ! command -v node &> /dev/null; then
  echo "Node.jsをインストールします..."
  brew install nodebrew
  nodebrew setup
  if ! grep -q 'export PATH=$HOME/.nodebrew/current/bin:$PATH' ~/.zshrc; then
    echo 'export PATH=$HOME/.nodebrew/current/bin:$PATH' >> ~/.zshrc
  fi
  if ! grep -q 'export NODEBREW_ROOT=/usr/local/var/nodebrew' ~/.zshrc; then
    echo 'export NODEBREW_ROOT=/usr/local/var/nodebrew' >> ~/.zshrc
  fi

  source ~/.zshrc
  nodebrew install stable
  nodebrew use stable
  npm install -g npm @vue/cli
else
  echo "Node.jsは既にインストールされています。"
fi

# CTFツールのインストール
pip3 install pipx
pipx ensurepath
pipx install ghunt
brew install jadx apktool hashcat binwalk
brew cleanup binwalk
sudo gem install zsteg
brew install php@8.2
if ! grep -q 'export PATH="/usr/local/opt/php@8.2/bin:$PATH"' ~/.zshrc; then
  echo 'export PATH="/usr/local/opt/php@8.2/bin:$PATH"' >> ~/.zshrc
  echo 'export PATH="/usr/local/opt/php@8.2/sbin:$PATH"' >> ~/.zshrc
  echo 'export LDFLAGS="-L/usr/local/opt/php@8.2/lib"' >> ~/.zshrc
  echo 'export CPPFLAGS="-I/usr/local/opt/php@8.2/include"' >> ~/.zshrc
fi
source ~/.zshrc

# その他の設定
if ! grep -q 'export PATH="/usr/local/opt/curl/bin:$PATH"' ~/.zshrc; then
  echo 'export PATH="/usr/local/opt/curl/bin:$PATH"' >> ~/.zshrc
  echo 'export PATH="/usr/local/opt/cython/bin:$PATH"' >> ~/.zshrc
  echo 'export PATH="/usr/local/opt/llvm/bin:$PATH"' >> ~/.zshrc
fi
source ~/.zshrc

echo "セットアップ完了。必要なツールがインストールされました。"