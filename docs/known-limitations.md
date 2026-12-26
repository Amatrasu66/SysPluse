# Known limitations

## Not verified
- Arch Linux, Niri, Intel graphics and the TV display. Everything on Linux so far ran in a cloud VM with software rendering.
- Real temperature sensors, fans, batteries and graphics cards. The VM has none, so these were tested with simulated files. Adding up GPU time per program was tested only with sample text.
- Notifications from a real desktop's service, such as mako.
- Mouse input on Wayland. Mouse on X11 and keyboard on both were tested.

## Data on Linux
- Network mounts and other remote filesystems are listed without a size, because asking an unreachable server blocks.
- A local FUSE filesystem that stops answering can stall readings. The window stays usable and says "Not updating", but closing it then waits for the filesystem.
- ZFS and other pools show as their mounts report themselves. Several mounts of one device appear once.
- User names come from `/etc/passwd`. Accounts from LDAP and similar show as numbers.
- Average clock needs cpufreq in `/sys`, which VMs usually lack.
- The default route is IPv4 only. Without one, the first interface that is up is shown.
- Process memory is resident size, so adding rows together counts shared memory more than once. The kernel updates it lazily, so it can differ slightly from `ps`.
- Download and upload per program count TCP only, because Linux doesn't give ordinary users per-program UDP figures. QUIC is UDP. Data on a connection that opens and closes between two readings is missed.
- Which connections and GPU time belong to a program can be read only for your own programs. Others show "—".
- GPU use comes from the driver on AMD, and from each program's reported time with `i915` and similar drivers. NVIDIA's own driver and Intel's `xe` aren't supported.
- Battery time left assumes the power use of that moment, so it jumps around.
- Processes that start and end between two readings are never seen.

## Windows
- Not tested on a Windows 10 or 11 PC. Everything ran on Windows Server 2025 in a VM without a graphics card, battery or temperature sensors, so those figures were tested only with sample data. The window has only been drawn by Windows' software renderer.
- Download and upload for each program aren't shown. Windows gives those counts only to programs run as administrator.
- Load average doesn't exist on Windows. Fan speeds and most temperatures need a driver, which SysPulse doesn't install. Where the firmware gives Windows a temperature, it is shown.
- The GPU clock and battery wear aren't read.
- On a computer with more than 64 logical CPUs, only the group SysPulse runs in is counted.
- Processes of other users show no user name, because Windows doesn't tell ordinary programs.
- Some processes that belong to Windows are never ended, because the computer would stop with them.
- End asks a program's windows to close. A program without a window can only be stopped by force.
- Network drives are listed but not sized.
- CPU in the process table counts one logical CPU as 100%, where Task Manager counts the whole computer as 100%.
- `syspulse.exe` has no icon of its own and isn't signed.
- Drawing goes on while the window is minimised, so it uses as much processor time then as when it is open.

## Interface
- Alerts work only while SysPulse is open.
- You can end only processes you're allowed to. SysPulse never asks for administrator rights.
- The page you were on, the search text and the window size aren't remembered.
- Every process row is laid out on each refresh. This was tested with about 90 processes, not thousands.
- In a narrow window the process table leaves out State, then User, then Download and Upload. Search still finds processes by user.
- B612 covers Latin text. Process names in other scripts use a system font.
- The interface is in English.
- The theme is the one you choose in Settings. It doesn't follow the desktop's.
- With the keyboard, a chosen process row is shown by its shade, without the ring other controls get.

## Platform
- 64-bit Intel and AMD processors only.
- On Linux, without a Vulkan driver, `wgpu-native` ends the program with its own message before SysPulse can show one.
- On X11, a request to close that arrives while the window is still being created is ignored, and the window has to be closed again. A script can be that fast; a person can't.
- Blood 0.0.23 is pre-alpha, and its `ui` package has to be built as part of the workspace. See [architecture.md](architecture.md).
