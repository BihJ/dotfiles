#!/usr/bin/env bash
# Bash autocomplete setup for Debian/Ubuntu (WSL, desktop or server). Safe to re-run.
# Usage: bash setup_linux.sh
set -euo pipefail
cd "$(dirname "$0")"

log() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }

log "Installing bash-completion"
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y bash-completion curl xz-utils fzf

log "Installing ble.sh (suggestions and syntax highlighting)"
tmp=$(mktemp -d)
curl -fsSL https://github.com/akinomyoga/ble.sh/releases/download/nightly/ble-nightly.tar.xz | tar xJf - -C "$tmp"
bash "$tmp/ble-nightly/ble.sh" --install "$HOME/.local/share" >/dev/null
rm -rf "$tmp"

if ! command -v juliaup >/dev/null && [[ ! -x $HOME/.juliaup/bin/juliaup ]]; then
  log "Installing Julia (juliaup)"
  curl -fsSL https://install.julialang.org | sh -s -- --yes
fi

log "Copying dotfiles"
mkdir -p "$HOME/.config"
cp -f .inputrc .blerc .bash_extras "$HOME/"
cp -f .config/starship.toml "$HOME/.config/starship.toml"

log "Generating completions"
COMP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/bash-completion/completions"
mkdir -p "$COMP_DIR"
export PATH="$HOME/.local/bin:$HOME/.local/share/fnm:$HOME/.juliaup/bin:$PATH"
gen() {  # gen <command> <generator...>: write a completion file if the tool exists
  local name=$1; shift
  command -v "$name" >/dev/null && "$@" > "$COMP_DIR/$name" && echo "  $name"
  return 0
}
gen gh  gh completion -s bash
gen uv  uv generate-shell-completion bash
gen uvx uvx --generate-shell-completion bash
gen fnm fnm completions --shell bash
gen rg  rg --generate complete-bash
gen juliaup juliaup completions bash
# Ubuntu names these fdfind and batcat; skipped unless linked as fd and bat.
gen fd  sh -c 'fdfind --gen-completions bash; echo "complete -F _fdfind -o nosort -o bashdefault -o default fd"'
gen bat printf '. /usr/share/bash-completion/completions/batcat\ncomplete -F _bat bat\n'

MARKER="# >>> dotfiles >>>"
if ! grep -qF "$MARKER" "$HOME/.bashrc"; then
  log "Loading ~/.bash_extras from ~/.bashrc"
  cat >> "$HOME/.bashrc" <<'RC'

# >>> dotfiles >>>
[ -f ~/.bash_extras ] && . ~/.bash_extras
# <<< dotfiles <<<
RC
fi

log "Done. Open a new terminal."
