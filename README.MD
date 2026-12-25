# **Bloody Palette** ✨

A Blood **CLI** tool for applying a set of themes and wallpapers to your system and apps via a configuration file.

![Demo](assets/demo.png)

## **Overview** 🌟

**Bloody Palette** applies visual customizations from embedded configs, including:

1. Setting wallpapers.
2. Changing the following app themes
   - FreeTube
   - Vesktop
   - Neovim
   - Alacritty
   - Btop
   - Blood-btop
   - Serein
   - Gosuto
   - Winc
   - Rofi
   - Vscodium
   - OpenCode
3. Customizing Papirus Folder colors.

---

## **Pre-Requisites** 🔧

1. **Blood**: Install `blood` to build from source. [Install Blood](https://github.com/anomalyco/blood/releases). Prebuilt releases do not need Blood installed.

2. **Papirus icons**: Install the [Papirus icon theme](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme) into `~/.local/share/icons/`. `Papirus-Dark` and `Papirus-Light` are symlinked into `Papirus`, so the base theme is installed along with them:

   ```bash
   git clone --depth 1 https://github.com/PapirusDevelopmentTeam/papirus-icon-theme.git /tmp/papirus-icon-theme
   mkdir -p ~/.local/share/icons
   cp -r /tmp/papirus-icon-theme/Papirus /tmp/papirus-icon-theme/Papirus-Dark /tmp/papirus-icon-theme/Papirus-Light ~/.local/share/icons/
   rm -rf /tmp/papirus-icon-theme
   ```

3. **Feh**: Install `feh` for setting wallpapers.

On an Arch-based system:

   ```bash
   yay -S feh --noconfirm
   ```

---

## **How to Use** 🚀

1. **Install** (installs `bloody_palette` to `~/.local/bin`):

   ```bash
   curl -fsSL https://raw.githubusercontent.com/O-ELMA/bloody_palette/master/scripts/install.sh | bash
   ```

   Or from a clone:

   ```bash
   git clone https://github.com/O-ELMA/bloody_palette.git && cd bloody_palette && bash ./scripts/install.sh
   ```

2. **Run the Program**:

   ```bash
   bloody_palette
   bloody_palette Tokyo Night # mention the name of the theme to set it for you
   ```

3. **Uninstall**:

   ```bash
   bash ./scripts/uninstall.sh
   ```

---

## **Configuration** ⚙️

The tool uses two Blood source files containing embedded TOML constants:

1. **`config/apps.blood`**: `APPS_TOML` specifies apps to customize and how to customize them. Do not touch it unless you know what you're doing.
2. **`config/themes.blood`**: `THEMES_TOML` contains theme names with wallpapers. Set the wallpaper paths for each theme there.

The constants are compiled into the binary, so reinstall after editing them.

---

## **Building from Source** 🔨

```bash
blood build --release --target linux-x64 -o bloody_palette bloody_palette.main
```

Or use the release helper:

```bash
bash ./scripts/release.sh
```
