# Install

There are no ready-made packages yet. You build SysPulse from source, which takes a minute or two.

- [Install on Linux](#install-on-linux)
- [Install on Windows](#install-on-windows)
- [Update](#update)
- [Remove](#remove)

## Install on Linux

> These steps were run on Ubuntu 24.04 in a cloud VM. The Arch package list comes from Blood's documentation and hasn't been tried yet.

### 1. Check what you need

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

### 2. Install Blood 0.0.23

SysPulse needs exactly this version, because Blood changes between releases. It goes into `~/.blood`.

```sh
curl -fsSLO https://raw.githubusercontent.com/anomalyco/blood/v0.0.23/tools/install/install.sh
sh install.sh --version 0.0.23
export PATH="$HOME/.blood/bin:$PATH"
```

To keep `blood` available in new terminals, add the last line to your `~/.zshrc` or `~/.bashrc`.

### 3. Build

```sh
git clone https://github.com/Amatrasu66/SysPluse.git
cd SysPluse
git switch version/0.5.0   # only until 0.5.0 is merged into main
./tools/build.sh
```

The first build downloads two pinned dependencies into the project folder: Blood's `ui` sources, checked by commit, and `wgpu-native`, checked by SHA-256.

If your default `clang` is older than 19, name a newer one:

```sh
SYSPULSE_CLANG=clang-19 ./tools/build.sh
```

### 4. Start it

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

## Install on Windows

> These steps were run on Windows Server 2025, which has the same programming interfaces as Windows 11. They haven't been tried on a Windows 10 or 11 PC yet.

### 1. Check what you need

- 64-bit Windows 10 or 11
- Visual Studio Build Tools with "Desktop development with C++", which includes the Windows SDK
- Clang 16 or newer with `lld-link`, from the [LLVM installer](https://github.com/llvm/llvm-project/releases). Let it add LLVM to PATH.
- [Git](https://git-scm.com/download/win) and [PowerShell 7](https://github.com/PowerShell/PowerShell/releases)

### 2. Install Blood 0.0.23

In PowerShell 7. It goes into `%LOCALAPPDATA%\Programs\Blood` and needs no administrator rights.

```powershell
curl.exe -fsSLO https://raw.githubusercontent.com/anomalyco/blood/v0.0.23/tools/install/install.ps1
pwsh -ExecutionPolicy Bypass -File install.ps1 -Version 0.0.23
$env:Path = "$env:LOCALAPPDATA\Programs\Blood\bin;$env:Path"
```

### 3. Build and start

Blood checks its sources byte for byte, so Git must not change their line endings. The options on the first line see to that.

```powershell
git clone -c core.autocrlf=false -c core.eol=lf https://github.com/Amatrasu66/SysPluse.git
cd SysPluse
git switch version/0.5.0   # only until 0.5.0 is merged into main
pwsh -ExecutionPolicy Bypass -File tools\build.ps1
.\syspulse.exe
```

The build uses your processor's newest instructions. To make a program for an older PC, run `$env:BLOOD_CPU = 'x86-64'` first.

`syspulse.exe` can be copied elsewhere if the `assets` folder goes with it. The program isn't signed, so Windows may warn about it on another computer.

### Use a finished build

GitHub builds the Windows program after every push to a version branch. Open [Actions](https://github.com/Amatrasu66/SysPluse/actions/workflows/windows.yml), choose the newest run with a green tick, and download `syspulse-windows` at the bottom. You need to be signed in to GitHub, and each build is kept for 7 days.

## Update

```sh
cd SysPluse
git pull
./tools/build.sh
```

On Windows, run `tools\build.ps1` as in step 3 in place of the last line.

Read the [changelog](../CHANGELOG.md) first. If a version needs a different Blood release, it says so there.

## Remove

Delete the project folder. These are the only other files:

- `~/.config/syspulse/`, your settings
- `~/.local/share/applications/syspulse.desktop`, if you added it
- `~/.blood/`, if you use Blood for nothing else

On Windows they are `%APPDATA%\SysPulse` and `%LOCALAPPDATA%\Programs\Blood`.
