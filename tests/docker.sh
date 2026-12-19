#!/bin/bash
set -eu
cd "$(dirname "$0")/.."

image=${1:-debian:bookworm-slim}
docker run --rm -i "$image" bash -ec '
    cat > /tmp/install_zsh.sh
    bash /tmp/install_zsh.sh
    for cmd in zsh git curl starship batcat pdftotext eza hexyl mediainfo exiftool chafa glow fzf tldr zoxide; do
        command -v "$cmd" || { echo "Missing $cmd" >&2; exit 1; }
    done
    eza --version
    glow --version
    zsh -ic "whence -w _zsh_autosuggest_start && whence -w _zsh_highlight && whence -w prompt_starship_precmd"
    grep -q catppuccin ~/.config/starship.toml
    grep -Fqx "[mgr]" ~/.config/yazi/yazi.toml
    for file in ~/.zshrc ~/.config/starship.toml ~/.config/yazi/yazi.toml; do
        echo "# local settings" >> "$file"
        sha256sum "$file" >> /tmp/before
    done
    bash < /tmp/install_zsh.sh
    sha256sum -c /tmp/before
' < install_zsh.sh

docker run --rm -i --network none "$image" bash -c '
    bash -s > /tmp/offline.log 2>&1
    test "$?" -eq 100 && ! grep -q "completed successfully" /tmp/offline.log
' < install_zsh.sh
