# Troubleshooting

## Building

### Linux

| Message or problem | What to do |
|---|---|
| "Blood 0.0.23 isn't on PATH" | Run `export PATH="$HOME/.blood/bin:$PATH"`, then build again |
| "SysPulse needs 19 or newer" | Install Clang 19 and run `SYSPULSE_CLANG=clang-19 ./tools/build.sh` |
| A header such as `xkbcommon.h` isn't found | Install the packages listed in [Install](install.md) |
| "Resource temporarily unavailable", even after fixing the cause | Blood kept a bad cache. Run `./tools/build.sh --db .deps/cache`. |
| "pkg exists but isn't at …" | `pkg/` is from another Blood version. Move it away and build again. |
| "checksum mismatch" | The download was damaged or changed. Try again later; don't skip the check. |

### Windows

| Message or problem | What to do |
|---|---|
| "Blood 0.0.23 isn't on PATH" | Run `$env:Path = "$env:LOCALAPPDATA\Programs\Blood\bin;$env:Path"`, then build again |
| "running scripts is disabled on this system" | Start the script with `pwsh -ExecutionPolicy Bypass -File tools\build.ps1` |
| `clang` or `lld-link` isn't found | Install LLVM and let its installer add it to PATH, then open a new terminal |
| `windows.h` or a `.lib` file isn't found | Add "Desktop development with C++" in the Visual Studio Installer |
| The sources in `pkg` don't match | Git changed the line endings. Clone again with the options in [Install](install.md#3-build-and-start). |

## Starting

| Message or problem | What to do |
|---|---|
| "couldn't open a window" | Start it inside a Wayland or X11 session, not from a plain console or SSH |
| "Failed to create surface" | No Vulkan driver was found. Check with `vulkaninfo --summary` and install the one for your card. |
| `libwgpu_native.so` can't be loaded | The project folder was moved or `.deps/` was deleted. Build again. |
| The typeface looks different | `assets/fonts/` isn't beside the program, so the system's font is used |

On Windows, a message box says what went wrong. If text looks different from the pictures here, `assets` isn't beside `syspulse.exe`. If the program ends at once on an older PC, build it with `BLOOD_CPU` set to `x86-64`; see [Install](install.md#3-build-and-start).

## Figures

| Problem | Why |
|---|---|
| Rates show "—" for a moment after starting | A rate needs two readings |
| Download, Upload or GPU use shows "—" for a process | It belongs to another user |
| A program is downloading but shows little or nothing | It may be using QUIC, which is UDP. Only TCP can be counted per program. |
| The GPU page has no percentage | Your driver doesn't report one, or no program is using the card. The note on the page says which. |
| "This computer reports no temperatures" | Virtual machines have none. Some desktop boards need a driver module; `sensors-detect` from `lm_sensors` can find it. |
| "Average clock now" isn't reported | The kernel has no cpufreq driver for this computer, as in most virtual machines |
| A network drive has no size | Asking an unreachable server would block SysPulse, so it doesn't ask |
| On Windows, a process has no user name | It belongs to another user or to Windows |
| On Windows, a program's CPU figure is higher than in Task Manager | SysPulse counts one logical CPU as 100%, Task Manager the whole computer |
| "Not updating" | A reading is stuck, most often on a local FUSE filesystem that stopped answering |

## Alerts and settings

| Message or problem | What to do |
|---|---|
| "No notification service is running" | Start one, such as `mako` or `dunst`, then press "Send a test" |
| "No desktop session bus was found" | Start SysPulse from inside your desktop session, so that `DBUS_SESSION_BUS_ADDRESS` or `XDG_RUNTIME_DIR` is set |
| "The last change couldn't be saved" | Check that you can write to the folder shown on the Settings page |
| A setting you typed into the file is ignored | Compare it with [the settings file](user-guide.md#the-settings-file). Limits outside the allowed range are ignored. |

## Report a problem

[Open an issue](https://github.com/Amatrasu66/SysPluse/issues) with:

- your distribution and desktop, or your Windows version, and your graphics card
- the SysPulse version, from the Settings page
- what you did, what you expected and what happened
- anything `./syspulse` printed in the terminal

Look over screenshots and output first and remove anything private, such as your hostname.
