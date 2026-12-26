# Install

There are no ready-made packages yet. You build SysPulse from source, which takes a minute or two.

> These steps were run on Ubuntu 24.04 in a cloud VM. The Arch package list comes from Blood's documentation and hasn't been tried yet.

## 1. Check what you need

- Linux on x86-64
- A Wayland or X11 session
- A Vulkan driver for your graphics card
- Clang 19 or newer, and LLD
- Development headers for Wayland, xkbcommon, XCB, FreeType, HarfBuzz and Fontconfig
- `git`, `curl`, and `unzip` or `bsdtar`

On Arch Linux with Intel graphics:

```sh
sudo pacman -S --needed clang lld wayland libxkbcommon libxcb freetype2 harfbuzz fontconfig vulkan-intel git curl unzip
```

With an AMD card, use `vulkan-radeon` in place of `vulkan-intel`.

## 2. Install Blood 0.0.23

SysPulse needs exactly this version, because Blood changes between releases. It goes into `~/.blood`.

```sh
curl -fsSLO https://raw.githubusercontent.com/anomalyco/blood/v0.0.23/tools/install/install.sh
sh install.sh --version 0.0.23
export PATH="$HOME/.blood/bin:$PATH"
```

To keep `blood` available in new terminals, add the last line to your `~/.zshrc` or `~/.bashrc`.

## 3. Build

```sh
git clone https://github.com/Amatrasu66/SysPluse.git
cd SysPluse
git switch claude/syspulse-native-mvp   # only until 0.3.0 is merged into main
./tools/build.sh
```

The first build downloads two pinned dependencies into the project folder: Blood's `ui` sources, checked by commit, and `wgpu-native`, checked by SHA-256.

If your default `clang` is older than 19, name a newer one:

```sh
SYSPULSE_CLANG=clang-19 ./tools/build.sh
```

## 4. Start it

```sh
./syspulse
```

You can start it from any folder, or through a symbolic link such as `~/.local/bin/syspulse`. Keep the project folder where you built it, because the program uses the graphics library in `.deps/` and the font in `assets/`. If you move the folder, build again.

### Add it to your application menu

Run this inside the project folder. It creates one file in your home folder. This step hasn't been tested on a desktop yet.

```sh
mkdir -p ~/.local/share/applications
cat > ~/.local/share/applications/syspulse.desktop <<EOF
[Desktop Entry]
Type=Application
Name=SysPulse
Comment=System monitor
Exec="$PWD/syspulse"
Icon=utilities-system-monitor
Categories=System;Monitor;
EOF
```

### Notifications

Alerts can appear as desktop notifications if a notification service is running. GNOME and KDE include one. On Niri or Sway, install and start one such as `mako` or `dunst`. SysPulse works without it and still lists alerts in its own window.

## Update

```sh
cd SysPluse
git pull
./tools/build.sh
```

Read the [changelog](../CHANGELOG.md) first. If a version needs a different Blood release, it says so there.

## Remove

Delete the project folder. These are the only other files:

- `~/.config/syspulse/`, your settings
- `~/.local/share/applications/syspulse.desktop`, if you added it
- `~/.blood/`, if you use Blood for nothing else
