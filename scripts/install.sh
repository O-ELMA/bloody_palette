#!/bin/bash

ROOT=$(cd "$(dirname "$0")/.." && pwd)

log() {
    echo -e "\033[1;36m💡 [INFO]\033[0m $1"
}
success() {
    echo -e "\033[1;32m✅ [SUCCESS]\033[0m $1"
}
warning() {
    echo -e "\033[1;33m⚠️  [WARNING]\033[0m $1"
}
line() {
    echo "────────────────────────────────────────────────────────────────────────"
}

if [ ! -f "$ROOT/package.blood" ]; then
    line
    log "Fetching the repository"
    tmp_dir=$(mktemp -d)
    git clone --depth 1 https://github.com/O-ELMA/bloody_palette.git "$tmp_dir/bloody_palette" || {
        warning "Could not clone the repository"
        exit 1
    }
    bash "$tmp_dir/bloody_palette/scripts/install.sh"
    status=$?
    rm -rf "$tmp_dir"
    exit $status
fi

line
log "Installing Bloody Palette"
line

APP=bloody_palette
REPO=O-ELMA/bloody_palette
PREFIX="$HOME/.local/bin"

case "$(uname -m)" in
    x86_64|amd64)  target=x86_64-unknown-linux-gnu; short=linux-x64 ;;
    aarch64|arm64) target=aarch64-unknown-linux-gnu; short=linux-arm64 ;;
    *)             warning "Unsupported architecture: $(uname -m)"; exit 1 ;;
esac

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

installed=0
if curl -fsL "https://github.com/$REPO/releases/latest/download/$APP-$target.tar.gz" -o "$tmp_dir/$APP.tar.gz" 2>/dev/null; then
    if tar -xzf "$tmp_dir/$APP.tar.gz" -C "$tmp_dir" && [ -x "$tmp_dir/$APP-$target/$APP" ]; then
        mkdir -p "$PREFIX"
        install -m 755 "$tmp_dir/$APP-$target/$APP" "$PREFIX/.$APP.new"
        mv -f "$PREFIX/.$APP.new" "$PREFIX/$APP"
        installed=1
    fi
fi

if [ "$installed" = 0 ]; then
    for candidate in \
        "$ROOT/target/blood/$short/release/$APP" \
        "$ROOT/target/blood/$short/release/rusty_palette"
    do
        if [ -x "$candidate" ]; then
            mkdir -p "$PREFIX"
            install -m 755 "$candidate" "$PREFIX/.$APP.new"
            mv -f "$PREFIX/.$APP.new" "$PREFIX/$APP"
            installed=1
            break
        fi
    done
fi

if [ "$installed" = 0 ]; then
    if command -v blood >/dev/null 2>&1; then
        log "No prebuilt binary, compiling from source"
        (cd "$ROOT" && blood build --release --target "$short" -o "$tmp_dir/$APP" bloody_palette.main)
        if [ -x "$tmp_dir/$APP" ]; then
            mkdir -p "$PREFIX"
            install -m 755 "$tmp_dir/$APP" "$PREFIX/.$APP.new"
            mv -f "$PREFIX/.$APP.new" "$PREFIX/$APP"
            installed=1
        fi
    fi
fi

if [ "$installed" = 0 ]; then
    warning "No prebuilt binary and Blood is missing. Install Blood: https://github.com/anomalyco/blood/releases"
    exit 1
fi

line
log "Extracting themes"
line
ARCHIVE="$ROOT/themes.tar.xz"
tar -xf "$ARCHIVE" -C "$tmp_dir"
THEMES="$tmp_dir/themes"
if [ ! -d "$THEMES" ]; then
    warning "Could not extract $ARCHIVE"
    exit 1
fi

log "Copying themes to the packages .config folder"
line
mkdir -p ~/.config/alacritty/themes
cp -af "$THEMES"/alacritty/* ~/.config/alacritty/themes/

mkdir -p ~/.config/btop/themes
cp -af "$THEMES"/btop/* ~/.config/btop/themes/

mkdir -p ~/.config/blood-btop/themes ~/.config/btop-blood/themes
cp -af "$THEMES"/blood-btop/* ~/.config/blood-btop/themes/
cp -af "$THEMES"/blood-btop/* ~/.config/btop-blood/themes/
[ -f ~/.config/blood-btop/btop.conf ] || printf 'color_theme = "gruvbox"\n' > ~/.config/blood-btop/btop.conf
[ -f ~/.config/btop-blood/btop.conf ] || printf 'color_theme = "gruvbox"\n' > ~/.config/btop-blood/btop.conf

mkdir -p ~/.local/share/serein/extensions/themes
cp -af "$THEMES"/serein/* ~/.local/share/serein/extensions/themes/

mkdir -p ~/.config/gosuto/themes
cp -af "$THEMES"/gosuto/* ~/.config/gosuto/themes/

mkdir -p ~/.config/winc/themes
cp -af "$THEMES"/winc/* ~/.config/winc/themes/

mkdir -p ~/.config/rofi/themes
cp -af "$THEMES"/rofi/themes/* ~/.config/rofi/themes/

mkdir -p ~/.config/vesktop/themes
cp -af "$THEMES"/vesktop/* ~/.config/vesktop/themes/

log "Copying wallpapers to ~/wallpapers"
line
mkdir -p ~/wallpapers
cp -af "$THEMES"/wallpapers/* ~/wallpapers/

missing_gtk=0
for dir in "$THEMES"/gtk/*; do
    [ -d "/usr/share/themes/$(basename "$dir")" ] || missing_gtk=1
done
if [ "$missing_gtk" = 1 ]; then
    log "Copying gtk themes to /usr/share/themes"
    warning "might require root access"
    sudo cp -a "$THEMES"/gtk/* /usr/share/themes/
fi

if [ -f ~/.config/alacritty/alacritty.toml ]; then
    grep -qF '~/.config/alacritty/themes/' ~/.config/alacritty/alacritty.toml || sed -i '1igeneral.import = ["~/.config/alacritty/themes/gruvbox.toml"]' ~/.config/alacritty/alacritty.toml
fi

if command -v codium >/dev/null 2>&1; then
    log "Installing Vscodium themes"
    xargs -a "$THEMES/vscodium/extensions" -n1 codium --install-extension
fi
line

success "Done!"
line
