# Testing

## Automated

```sh
blood check app core probe
blood test app core
blood lint app core probe
```

Last result, in the cloud VM: 58 passed, 0 failed, 0 lint findings.

- **`core/`, 43 tests:** every parser with normal, odd and broken input; CPU, process and network deltas including counter resets and reused PIDs; sorting and search; whole refreshes against an in-memory `/proc`, including permission errors and vanished files.
- **`app/`, 15 tests:** every page drawn without a window at three sizes, before the first reading, with data and with every source failing; clicks and typing through the real event path; live, paused and stalled states; bounded histories; warning thresholds; peaks; the process table fitting every width; and the `ui` package's own layout linter on every page.

## By hand in the cloud VM

These are for 0.2.0 unless a row says otherwise.

| Check | Result |
|---|---|
| Real window on X11 (Xvfb), all seven pages by mouse | Works |
| Real window on Wayland (headless Sway), Ctrl+F and typing (typing in 0.1.0) | Works. Sway sees app ID `syspulse`. |
| Mouse on Wayland | **Not tested**: the headless session has no pointer |
| Sizes 760×480, 1180×760, 1920×1080, and 2× scale | Works |
| Search, sort, scroll, pause and resume, change interval | Works |
| Closing 0 to 3 s after opening, 18 times on four CPUs and 18 on one | Exit code 0 every time, after a fix this test led to |
| Restricted to one CPU | Works |
| Started from another folder and through a symbolic link | Works, with its font |
| Font file missing | Falls back to the system sans-serif |
| No display | Clear message, exit code 1 |
| No Vulkan driver (0.1.0) | `wgpu-native` aborts with "Failed to create surface" |
| 2 minutes at 1-second refresh, 2× scale (0.1.0) | Memory 182 MB at the start, 189 MB at the end |

Figures compared under a deliberate load, with 0.1.0:

| Figure | SysPulse | Reference |
|---|---|---|
| Memory total | same | `free` |
| Memory used | 726.7 MB | 726.3 MB, `free` moments apart |
| `/` total, used, available | same | `df` |
| eth0 bytes received | same | sysfs |
| One busy core | 100% on that CPU, 25.3% overall | expected on 4 CPUs |
| Processes | 87 | 88, `ps` including itself |

`./tools/build.sh` was also run from a clean copy of the source, with Clang 19 supplied through `SYSPULSE_CLANG`. With Clang 18 it stops at once and says which version it needs.

## Still to do on the target machine

Nothing below has been done yet.

1. Install the packages and build as in the [README](../README.md).
2. Run `./syspulse` from Kitty under Niri. A window titled SysPulse should open and show live figures within a second.
3. Click through every page, and scroll the process list.
4. Resize and tile the window in Niri. Nothing should overlap or be cut off.
5. Read it from the sofa on the 1920×1080 TV. If the text is too small, raise the output's `scale` in Niri; SysPulse follows it.
6. Compare with `free -b`, `df -B1 /`, `ps aux --sort=-%cpu | head` and `ip -s link`.
7. Download something large and watch the Network page. Unplug or switch the network and check that the page recovers.
8. On the CPU page, "Average clock now" should show a value on real hardware.
9. Pause, wait ten seconds and resume. The pens should lift while it's paused, and the strip should show a gap after.
10. Suspend and resume the laptop. Figures should settle within two refreshes.
11. Close the window, then run `pgrep syspulse`. It should print nothing.
12. Leave it on Overview for a minute and note its own CPU and memory on the Processes page.

If the window doesn't open, check `vulkaninfo --summary` first.
