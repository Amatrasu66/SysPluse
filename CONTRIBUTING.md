# Contributing to SysPulse

SysPulse is free to use, change and share under the [MIT License](LICENSE). Changes you send are accepted under the same license.

## Set up

Follow [Install](docs/install.md). [Development](docs/development.md) has the commands and steps for common changes.

## Make a change

1. Create a branch. A version with major changes gets its own, named `version/<number>`; see [Versions and branches](docs/development.md#versions-and-branches).
2. Put parsing and calculations in `core/`, and anything on screen in `app/`. [docs/architecture.md](docs/architecture.md) lists what each file holds.
3. Add a test for the behavior you change. `core/` tests use sample `/proc` text, and `app/` tests draw pages without a window. SysPulse runs on Linux and Windows; [Two systems, one source](docs/development.md#two-systems-one-source) says how to keep both working.
4. Run all three checks. Each must finish without a finding.

   ```sh
   blood check app core probe
   blood test app core
   blood lint app core probe
   ```

5. If you change a page, run `./syspulse` and look at it at 760×480 and at full size. The [design spec](docs/spec/DESIGN_SPEC.md) says what it should look like.
6. Update the documentation the change touches, and `CHANGELOG.md`.
7. Open a pull request that says what changes for the person using SysPulse.

## Rules that don't bend

- Show a figure only if it was read. Name the problem when it wasn't.
- Nothing goes online: no internet connections and no telemetry. The only file written is the settings file.
- Never end a process without asking first, and check it is still the one that was chosen.
- Never read or store process command lines.
- Don't edit `pkg/`. It holds Blood's own sources, unmodified.

## Report a problem

Open an issue with your distribution and desktop or Windows version, your graphics card and the terminal output of `./syspulse`. If no window opens on Linux, include `vulkaninfo --summary`. Remove anything private first, such as your hostname.
