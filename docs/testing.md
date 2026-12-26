# Testing

## Automated

```sh
blood check app core probe
blood test app core
blood lint app core probe
```

Last result for 0.5.0: 101 passed on Linux and 99 on Windows, 0 failed, 0 lint findings. Seven tests need Linux and five need Windows; the others run on both.

- **`core/`:** every parser with normal, odd and broken input; CPU, process and network deltas including counter resets and reused PIDs; sorting and search; whole refreshes against an in-memory `/proc`, including permission errors and vanished files; disk, sensor, battery, GPU and connection figures from sample data; signals; alert rules; the notification message; and the settings file, damaged or not.
- **`app/`:** every page drawn without a window at three sizes and in both themes, before the first reading, with data and with every source failing; clicks and typing through the real event path; live, paused and stalled states; bounded histories; warning thresholds; peaks; the process table fitting every width; the pointer readout; what Overview says is slowing the computer down; the heat map with two and 128 logical CPUs; choosing, confirming and cancelling before a process is ended; alerts; restored settings; and the `ui` package's own layout linter on every page.

- **Windows only:** a whole live reading, the process list, ending a program that has a window, stopping one by force, and refusing to end Windows' own.

`tools/check-version.sh` was run in the Linux VM on each version's newest commit: 0.3.0 (78 tests), 0.4.0 (85) and 0.5.0 (101) all passed the build, check, test, lint, probe and window steps.

## On Windows

These run on GitHub's Windows Server 2025 VM after every push to a version branch. It has 4 logical CPUs and no graphics card, battery or temperature sensor.

| Check | Result for 0.5.0 |
|---|---|
| Field positions against the Windows SDK | All match |
| Memory, uptime, drive sizes and process names against Windows' own figures | Agree |
| Every page opened through Windows' accessibility interface | Works |
| Searching for `charmap`, choosing it, End, then yes | It closed by itself with exit code 0 |
| Test notification | Windows accepted it. The pictures don't show it on screen. |
| Light theme, closing, starting again | Saved and restored, exit code 0 both times |
| Processor time on Overview at 2 seconds, in two runs | 11 and 17% of one logical CPU, 6 and 9% when paused, the same as open when minimised |
| Memory | About 70 MB |

**Not tested on Windows:** a Windows 10 or 11 PC, a real graphics card, a battery, temperatures, several monitors, scaling above 100%, and the message box when the window can't open.

### Still to do on a Windows PC

1. Build it as in [Install](install.md#install-on-windows), or download a finished build. Start it. No terminal should open with it.
2. Compare the CPU, Memory, GPU and Storage pages with Task Manager.
3. On a laptop, compare the battery on Sensors with Windows' own, and unplug the charger.
4. Press "Send a test" on Alerts. A notification should appear and its icon should go away after about 10 seconds.
5. Open Notepad, type something, find `notepad.exe` on Processes and press End. Notepad should close or ask about saving.
6. Move the window to a monitor with another scale, snap it to a side, and suspend and resume the computer.

## By hand in the Linux VM

Run again for 0.5.0: all ten pages at 760×480 and 1180×760, the theme after a restart, End and Force stop on programs started for the test, notifications with a stand-in service, a Wayland start, quick closing, and a build from a fresh clone.

These are for 0.4.0 unless a row says otherwise. The redesign left `core/` alone except for the theme setting, so checks of the readings themselves are from 0.3.0.

| Check | Result |
|---|---|
| Real window on X11 (Xvfb), all ten pages by mouse | Works |
| Real window on Wayland (headless Sway), Ctrl+F and typing (keyboard in 0.2.0 or earlier) | Works. Sway sees app ID `syspulse`. |
| Tab, Enter, Ctrl+F and Esc on X11 | Work |
| A settings file edited by hand | Its values were used, and an unknown line ignored |
| Mouse on Wayland | **Not tested**: the headless session has no pointer |
| Sizes 760×480, 1180×760, 1920×1080, and 2× scale | Works |
| Light theme, chosen in Settings | Works. The keyboard ring changes with it. |
| Choosing a program on Overview | Opens it on Processes, still running |
| Its own CPU use at 1-second refresh, software graphics driver | About 9% of one logical CPU; 0.3.0 used about 6.5% |
| Pointing at the heat map on Overview | Works |
| End on a `sleep` started for the test | Asked first; Cancel left it running; End ended it |
| End, then Force stop, on a script that ignores being asked | "Still running", then stopped |
| As an ordinary user, ending root's process and PID 1 (0.3.0) | Refused with the reason. Both kept running. |
| Two programs moving 2.4 MiB/s over TCP (0.3.0) | Both shown at 2.4 MiB/s, one down and one up |
| Notifications on a real D-Bus session with a stand-in service (0.3.0) | A full filesystem, a hot sensor, a low battery and the test message all arrived |
| No notification service, and no session bus (0.3.0) | Each named on the Alerts page |
| Settings after a restart | Restored |
| Settings file damaged, or its folder not writable (0.3.0) | Starts with the usual settings; says it can't save |
| Temperatures, fan, battery and two graphics cards | **Simulated** with files placed over `/sys/class`. The VM has none of them. |
| Search, sort, scroll, pause, change interval | Works |
| Closing 0.1 to 2 s after opening | Exit code 0 every time |
| Closing the moment the window appears, by script | About 1 in 15 requests is ignored and the window stays open and working. A second one closes it. 0.4.0 does the same. |
| Restricted to one CPU | Works |
| Started from another folder and through a symbolic link (0.2.0) | Works, with its font |
| Font file missing (0.2.0) | Falls back to the system sans-serif |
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

## Still to do on the target Linux machine

Nothing below has been done yet.

1. Install the packages and build as in the [README](../README.md).
2. Run `./syspulse` from Kitty under Niri. A window titled SysPulse should open and show live figures within a second.
3. Click through every page, and scroll the process list.
4. Resize and tile the window in Niri. Nothing should overlap or be cut off.
5. Read it from the sofa on the 1920×1080 TV. If the text is too small, raise the output's `scale` in Niri; SysPulse follows it.
6. Compare with `free -b`, `df -B1 /`, `ps aux --sort=-%cpu | head` and `ip -s link`.
7. Download something large and watch the Network page. Unplug or switch the network and check that the page recovers.
8. On the CPU page, "Average clock now" should show a value on real hardware.
9. Pause, wait ten seconds and resume. The graphs should show a gap for the time it was paused.
10. Suspend and resume the laptop. Figures should settle within two refreshes.
11. Close the window, then run `pgrep syspulse`. It should print nothing.
12. Leave it on Overview for a minute and note its own CPU and memory on the Processes page.

13. Compare the Sensors page with `sensors` and `upower -d`. Unplug the charger and check that the battery page follows.
14. Play a video and watch the GPU page. On Intel HD 520 the figure is added up from your own programs, so it can be lower than `intel_gpu_top` shows.
15. On the Alerts page, press "Send a test". If it says no notification service is running, start one such as mako.
16. Start `sleep 500` in Kitty, find it on the Processes page and end it.
17. Change the refresh rate, close SysPulse and open it again. The rate should be the one you chose.

If the window doesn't open, check `vulkaninfo --summary` first.
