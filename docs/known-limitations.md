# Known limitations

## Not verified
- Arch Linux, Niri, Intel graphics and the TV display. Everything so far ran in a cloud VM with software rendering.
- Real temperature sensors, fans, batteries and graphics cards. The VM has none, so these were tested with simulated files. Adding up GPU time per program was tested only with sample text.
- Notifications from a real desktop's service, such as mako.
- Mouse input on Wayland. Mouse on X11 and keyboard on both were tested.

## Data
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
- x86-64 only, because the build script pins that `wgpu-native` release.
- Without a Vulkan driver, `wgpu-native` ends the program with its own message before SysPulse can show one.
- Blood 0.0.23 is pre-alpha, and its `ui` package has to be built as part of the workspace. See [architecture.md](architecture.md).
