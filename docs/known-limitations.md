# Known limitations

## Not verified
- Arch Linux, Niri, Intel graphics and the TV display. Everything so far ran in a cloud VM with software rendering.
- Mouse input on Wayland. Mouse on X11 and keyboard on both were tested.

## Data
- Network mounts and other remote filesystems are listed without a size, because asking an unreachable server blocks.
- A local FUSE filesystem that stops answering can stall readings. The window stays usable and says "Not updating", but closing it then waits for the filesystem.
- ZFS and other pools show as their mounts report themselves. Several mounts of one device appear once.
- User names come from `/etc/passwd`. Accounts from LDAP and similar show as numbers.
- Average clock needs cpufreq in `/sys`, which VMs usually lack.
- The default route is IPv4 only. Without one, the first interface that is up is shown.
- Process memory is resident size, so adding rows together counts shared memory more than once. The kernel updates it lazily, so it can differ slightly from `ps`.
- Processes that start and end between two readings are never seen.

## Interface
- Settings and the chosen interface last until the window closes.
- Strips have no hover readout.
- Every process row is laid out on each refresh. This was tested with about 90 processes, not thousands.
- In a narrow window the process table leaves out User and State. Search still finds processes by user.
- B612 covers Latin text. Process names in other scripts use a system font.
- The interface is in English with a dark theme only.

## Platform
- x86-64 only, because the build script pins that `wgpu-native` release.
- Without a Vulkan driver, `wgpu-native` ends the program with its own message before SysPulse can show one.
- Blood 0.0.23 is pre-alpha, and its `ui` package has to be built as part of the workspace. See [architecture.md](architecture.md).
