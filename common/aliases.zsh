alias ll='ls -lah'
alias gs='git status'
alias brewup='brew update && brew upgrade && brew cleanup'

# ================================
# uv wrappers (drop into ~/.zshrc)
# ================================
alias uvp='uv python'
alias uvpy='uv python'

# --- pip wrappers (use function, not alias) ---
pip()  { command uv pip "$@"; }
pip3() { command uv pip "$@"; }

# --- python execution via uv ---
python()  { command uv run python "$@"; }
python3() { command uv run python "$@"; }

# --- common python tools ---
pytest()  { command uv run pytest "$@"; }
ruff()    { command uv run ruff "$@"; }
black()   { command uv run black "$@"; }
mypy()    { command uv run mypy "$@"; }
ipython() { command uv run ipython "$@"; }
jupyter() { command uv run jupyter "$@"; }

# --- packaging tools ---
build() { command uv run python -m build "$@"; }
twine() { command uv run twine "$@"; }
