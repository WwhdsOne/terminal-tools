#!/bin/bash
set -eo pipefail

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

download() {
    curl -fsSL --retry 3 --connect-timeout 15 "$1" -o "$2"
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

apt_run() {
    $sudo_prefix env DEBIAN_FRONTEND=noninteractive apt-get \
        -o Acquire::Retries=3 -o APT::Update::Error-Mode=any "$@"
}

has_package() {
    apt-cache show "$1" 2>/dev/null | grep '^Package:' >/dev/null
}

add_repo() {
    local name=$1 key=$2 repo=$3
    download "$key" "$tmp/$name.asc"
    gpg --batch --dearmor -o "$tmp/$name.gpg" "$tmp/$name.asc"
    $sudo_prefix install -Dm644 "$tmp/$name.gpg" "/etc/apt/keyrings/$name.gpg"
    echo "deb [signed-by=/etc/apt/keyrings/$name.gpg] $repo" > "$tmp/$name.list"
    $sudo_prefix install -m644 "$tmp/$name.list" "/etc/apt/sources.list.d/$name.list"
}

echo "Installing Zsh and command-line tools..."
case $(uname -s) in
    Darwin)
        if ! command_exists brew; then
            download https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh "$tmp/brew.sh"
            /bin/bash "$tmp/brew.sh"
            for brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
                if [[ -x "$brew" ]]; then
                    eval "$("$brew" shellenv)"
                    break
                fi
            done
        fi
        brew install zsh gpg git starship font-hack-nerd-font bat glow poppler \
            eza hexyl mediainfo exiftool chafa fzf tldr zoxide
        ;;
    Linux)
        command_exists apt-get || { echo "Ubuntu/Debian with apt-get required." >&2; exit 1; }
        sudo_prefix=""
        if (( EUID != 0 )); then
            command_exists sudo || { echo "Please install sudo or run as root." >&2; exit 1; }
            sudo_prefix=sudo
        fi

        # Older runs without curl left an empty key that blocks every apt update.
        charm_list=/etc/apt/sources.list.d/charm.list
        if [[ ! -s /etc/apt/keyrings/charm.gpg && -f "$charm_list" ]] &&
            [[ $(cat "$charm_list") == 'deb [signed-by=/etc/apt/keyrings/charm.gpg] https://repo.charm.sh/apt/ * *' ]]; then
            $sudo_prefix mv --backup=numbered "$charm_list" "$charm_list.disabled"
        fi

        apt_run update
        tldr_pkg=""
        if ! command_exists tldr; then
            tldr_pkg=tldr
            has_package tldr || tldr_pkg=tealdeer
        fi
        apt_run install -y --no-install-recommends zsh git curl ca-certificates gpg \
            bat poppler-utils hexyl mediainfo exiftool chafa fzf $tldr_pkg zoxide

        if ! command_exists eza && ! has_package eza; then
            add_repo gierens https://raw.githubusercontent.com/eza-community/eza/main/deb.asc \
                'https://deb.gierens.de stable main'
        fi
        if ! command_exists glow && ! has_package glow; then
            add_repo charm https://repo.charm.sh/apt/gpg.key 'https://repo.charm.sh/apt/ * *'
        fi
        if [[ -f "$tmp/gierens.list" || -f "$tmp/charm.list" ]]; then
            apt_run update
        fi
        for tool in eza glow; do
            command_exists "$tool" || apt_run install -y --no-install-recommends "$tool"
        done
        echo "Please install a Nerd Font on your terminal host."
        ;;
    *)
        echo "Unsupported OS. Use macOS, Ubuntu or Debian." >&2
        exit 1
        ;;
esac

if ! command_exists starship; then
    download https://starship.rs/install.sh "$tmp/starship.sh"
    sh "$tmp/starship.sh" --yes
fi

echo "Installing Oh My Zsh and plugins..."
omz="$HOME/.oh-my-zsh"
if [[ ! -s "$omz/oh-my-zsh.sh" ]]; then
    git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$tmp/oh-my-zsh"
    if [[ -d "$omz" ]]; then
        # Preserve custom plugins left by an interrupted installation.
        cp -Rn "$tmp/oh-my-zsh/." "$omz/"
    else
        mv "$tmp/oh-my-zsh" "$omz"
    fi
fi
custom=${ZSH_CUSTOM:-$omz/custom}
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
    dest="$custom/plugins/$plugin"
    if [[ ! -s "$dest/$plugin.plugin.zsh" ]]; then
        git clone --depth 1 "https://github.com/zsh-users/$plugin.git" "$dest"
    fi
done

echo "Configuring Zsh, Starship and Yazi..."
mkdir -p "$HOME/.config/yazi"
if [[ ! -s "$HOME/.config/starship.toml" ]]; then
    starship preset catppuccin-powerline -o "$tmp/starship.toml"
    cp "$tmp/starship.toml" "$HOME/.config/starship.toml"
fi

rc="$HOME/.zshrc"
touch "$rc"
if ! grep -Eq '^[[:space:]]*(source|\.)[[:space:]].*oh-my-zsh\.sh' "$rc"; then
    cat >> "$rc" <<'EOF'

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)
source "$ZSH/oh-my-zsh.sh"
EOF
elif ! grep -Eq '^[[:space:]]*plugins\+?=\(.*zsh-autosuggestions.*zsh-syntax-highlighting' "$rc"; then
    awk '/^[[:space:]]*(source|\.)[[:space:]].*oh-my-zsh\.sh/ && !added {
        print "typeset -aU plugins"
        print "plugins+=(zsh-autosuggestions zsh-syntax-highlighting)"
        added=1
    } {print}' "$rc" > "$tmp/zshrc"
    cp "$rc" "$(mktemp "$rc.bak.XXXXXX")"
    cat "$tmp/zshrc" > "$rc"
fi
starship_init="eval \"\$(starship init zsh)\""
if ! grep -Fqx "$starship_init" "$rc"; then
    printf '\n%s\n' "$starship_init" >> "$rc"
fi

if [[ ! -s "$HOME/.config/yazi/yazi.toml" ]]; then
    cat > "$HOME/.config/yazi/yazi.toml" <<'EOL'
[mgr]
ratio = [1, 2, 8]
sort_by = "alphabetical"
sort_dir_first = true
show_hidden = false

[preview]
image = true
max_width = 900
max_height = 1350
image_quality = 80
image_filter = "lanczos3"
EOL
fi

echo "✅ Installation completed successfully! Run 'exec zsh' to start Zsh."
