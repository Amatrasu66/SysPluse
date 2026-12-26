# Environment audit

Where SysPulse was built and tested. This is **not** the target machine.

| | Build environment | Target |
|---|---|---|
| Machine | Cloud VM, 4 vCPUs, 15.7 GiB | ThinkPad-class laptop, Intel graphics |
| OS | Ubuntu 24.04.5, kernel 6.18 | Arch Linux |
| Session | Headless: Xvfb, and Sway's headless backend | Niri on Wayland |
| Vulkan | Mesa 25.2.8 llvmpipe (software) | Intel (hardware) |
| Tested | Yes | **No** |

## Tools

| Tool | Version |
|---|---|
| Blood | `0.0.23 (#304e45c1, store vintage #ce5d0f30)` |
| Blood `ui`, `abi`, `verify` | tag v0.0.23, commit `f3fc22cb0beab5bef698feaf274a7d472deb61af` |
| wgpu-native | v29.0.1.1, SHA-256 `95a4d90c…b97ec5a` |
| Clang and LLD | 19.1.1 |

Nothing was installed system-wide. Blood is under `~/.blood`, and the libraries the VM lacked were unpacked into a private folder.

## Blood sources read

The official repository's README, agent skill (`skills/blood/`), the guides on UI, FFI, concurrency, testing, packages, effects and ownership, the `ui` package's README and AGENTS.md, and the website's `llms.txt` source. The VM's network rules block blood-lang.org, so the live site itself wasn't opened.

## Design and workflow skills read for 0.2.0

- pstack, from `cursor/plugins` at `3f7f415`
- Taste Skill 2.6, from `Leonxlnx/taste-skill` at `bada7b7`. The tasteskill.dev site was blocked, so its GitHub source was used.
- frontend-design, from `anthropics/claude-plugins-official` at `c9308d8`
- unslop, by Damir Sokolovsky, from `heydamir/unslop` at `7b01aa9` (CC BY 4.0)

Their instructions were followed; none of their code or images are in this repository.

## Problems met

1. `ui` as a downloaded package doesn't compile on Linux in 0.0.23. See [architecture.md](architecture.md).
2. `install.sh` couldn't look up the latest release from the VM. Naming the version works.
