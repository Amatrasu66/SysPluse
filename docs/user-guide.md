# User guide

This guide describes SysPulse 0.5.0 on Linux and Windows. Where they differ, it says so. To build and start it, see [Install](install.md).

- [The window](#the-window)
- [Pages](#pages)
- [Ending a process](#ending-a-process)
- [Alerts](#alerts)
- [Settings](#settings)
- [Keyboard](#keyboard)
- [Privacy](#privacy)

## The window

![The Overview page](screenshots/overview.png)

**Sidebar.** Choose a page on the left. Most pages show their main figure beside their name, so you can keep an eye on everything from any page. The number beside Alerts is how many are active.

**Status.** The top right corner says whether the figures are current:

| It says | Meaning |
|---|---|
| Starting | The first reading is on its way |
| Live, every 2 s | Figures are up to date |
| Paused | You pressed Pause. Alerts wait too. |
| Not updating | No reading has arrived for more than three intervals |

**Graphs.** The newest reading is on the right. A graph starts with room for 30 readings, then 60, then 120, which is 4 minutes at the usual 2-second rate. A gap means nothing was recorded, for example while you were paused.

**Exact values.** Point at a graph. A line marks the nearest reading, its age appears underneath, and the figures beside the graph change to that moment. On Overview the line crosses every band, memory and network together, so you can see what happened at the same time.

![Pointing at the heat map to read out an earlier moment](screenshots/pointer.png)

**Missing figures.** "—" means there is no figure, not zero. If a source can't be read, the page says why.

## Pages

### Overview
A sentence at the top says what is slowing the computer down, or that nothing is. SysPulse checks, in this order: a busy CPU, full memory, a disk that is busy most of the time, a hot sensor, and a program that keeps a whole logical CPU to itself. The CPU figure in the sentence is the average of the last four readings, so a single spike doesn't change it.

- **Using the most** lists the programs using the most CPU. Choose one to open it on the Processes page, where you can end it. Nothing ends until you say yes there.
- **The heat map** has one band for each logical CPU. A dark band is idle and a bright one is busy; in the light theme, pale is idle and deep red is busy. One bright band among dark ones is a program that can use only one CPU. With more than 32 logical CPUs, neighbours share a band.
- **Memory and network** run below it on the same clock.
- **The last row** shows storage and, where the computer has them, the hottest sensor, graphics and battery. Choose one to open its page.

### CPU
![The CPU page](screenshots/cpu.png)

Total use with its peak, the past of each logical CPU as a band of heat, the average clock and, on Linux, the load average over 1, 5 and 15 minutes.

### Memory
![The Memory page](screenshots/memory.png)

How memory divides into used, reclaimable cache and free, and swap. Then use over time with its peak, and the six programs holding the most.

### GPU
How busy the graphics card is, its clock, its memory if the driver reports it, and the programs using it. With more than one card, choose between them at the top. The note at the bottom says how the figure was obtained. On Linux, NVIDIA's own driver and Intel's `xe` driver aren't supported.

### Processes
![The Processes page asking whether to end a process](screenshots/processes.png)

- **Search** by name, PID or user. Capital letters don't matter.
- **Sort** by clicking a column heading. Click it again to reverse the order.
- **CPU** can pass 100%, because 100% is one logical CPU fully busy.
- **Download and Upload** count TCP connections of your own programs. They are missing on Windows, which gives those counts only to administrators.

A narrow window leaves out State first, then User, then Download and Upload.

### Storage
![The Storage page](screenshots/storage.png)

Each mounted disk filesystem, or each drive on Windows, with its use and type. Network mounts are listed without a size. Below them, disk activity shows reads above the line and writes below it, then the speed of each disk and how much of the time it was busy.

### Network
![The Network page](screenshots/network.png)

Received data runs above the line and sent data below it, on one scale. The page starts with the interface your internet traffic uses; choose another at the top. On Linux, "By program" lists up to six programs moving the most TCP data.

### Sensors
The hottest sensor over time, then every temperature, fan speeds and the battery. "66 °C of 100" means the sensor's own critical limit is 100 °C. The battery shows its charge, the power going in or out, the time left, and, on Linux, how much of its original charge it still holds. Fan speeds are shown on Linux only.

### Alerts
See [Alerts](#alerts) below.

### Settings
How often to read the system, where your settings are kept, and the version.

## Ending a process

1. On **Processes**, find the process and click its row.
2. Press **End** or **Force stop** below the table.
3. Read the question and press the button again, or **Cancel**.

| Button | On Linux | On Windows |
|---|---|---|
| End | Asks the program to close (SIGTERM). It can save its work first, or ignore the request. | Asks its windows to close, as the X in the corner does. It may ask you about unsaved work. |
| Force stop | Stops it at once (SIGKILL). Anything unsaved is lost. | The same, with TerminateProcess |

On Windows, a program without a window can't be asked. SysPulse says so, and you can use Force stop.

Try End first. If SysPulse says the program "was asked to close and is still running", wait a few seconds before using Force stop.

You can end your own processes. For others, SysPulse says "You don't have permission to end it". It never asks for administrator rights, and it always refuses the processes the whole system depends on: PID 1 on Linux, and Windows' own on Windows.

Press Esc or **Close** to put the choice away.

## Alerts

![The Alerts page](screenshots/alerts.png)

| Alert | Goes off when | At first | You can choose |
|---|---|---|---|
| CPU use | At or above the limit for 30 seconds | 95% | 50 to 100% |
| Memory use | At or above the limit | 90% | 50 to 100% |
| Any filesystem | At or above the limit | 90% | 50 to 100% |
| Hottest sensor | At or above the limit for 10 seconds | 90 °C | 50 to 110 °C |
| Battery | At or below the limit, on battery power | 15% | 5 to 50% |

Change a limit with − and +, and switch an alert with On and Off.

An alert goes off once. It can go off again only after the figure moves more than 3 points back past the limit, so a figure hovering at the limit doesn't nag you.

**Desktop notifications** can be switched off; alerts are then only listed on this page. **Send a test** shows whether notifications work. The line below it says whether the last one was delivered.

The list at the bottom keeps the last 20 alerts until you close the window. Alerts work only while SysPulse is open and not paused.

## Settings

SysPulse saves these as you change them:

- the dark or light theme
- the refresh rate: every 1, 2 or 5 seconds
- how processes are sorted
- the network interface you chose
- alert limits and switches

It doesn't remember the page you were on, the search text, the chosen graphics card or the window size.

### The settings file

The file is `~/.config/syspulse/settings`, or `$XDG_CONFIG_HOME/syspulse/settings` if you set that variable. On Windows it is `%APPDATA%\SysPulse\settings`. You can edit it while SysPulse is closed:

```ini
# SysPulse settings. Changes made here are read the next time it starts.
theme = dark
interval = 2
sort = cpu down
interface = wlan0
notifications = on
alert.cpu = on 95
alert.memory = on 90
alert.storage = on 90
alert.temperature = on 90
alert.battery = on 15
```

| Name | Values |
|---|---|
| `theme` | `dark` or `light` |
| `interval` | `1`, `2` or `5` |
| `sort` | `pid`, `name`, `user`, `state`, `cpu`, `memory`, `download` or `upload`, then `up` or `down` |
| `interface` | An interface name. Remove the line to follow your internet connection. |
| `notifications` | `on` or `off` |
| `alert.…` | `on` or `off`, then the limit |

A line SysPulse doesn't understand is ignored, and its setting starts at the usual value. To start over, delete the file.

## Keyboard

| Key | Does |
|---|---|
| Ctrl+F | Opens Processes and puts the cursor in the search box |
| Tab | Moves to the next button |
| Enter | Presses the chosen button |
| Esc | Puts away the chosen process |

## Privacy

SysPulse never goes online and has no telemetry. It reads process names but never their command lines, which can hold passwords. The settings file is the only file it writes.
