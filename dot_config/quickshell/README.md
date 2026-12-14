# Personal shell — 0.1 / 0.2

A monochrome Niri shell built with Quickshell. The panel, ASCII wallpaper and
application launcher share one instance. System icons are bundled SVGs; app
icons use the installed theme, with a bundled fallback.

## Requirements

- Quickshell 0.3.2 (target API; earlier releases may lack the networking module)
  with PipeWire, UPower and NetworkManager support.
- Niri with JSON event stream support; a running `niri-session`.
- UPower, PipeWire and NetworkManager; Foot for terminal-mode applications.
- A Qt icon theme is optional; missing application icons have a fallback.

## First run and migration

The committed Niri configuration is deliberately unchanged, so Chezmoi won't
replace a working desktop before you've tested this shell.

After applying this directory with Chezmoi, test from your Niri session:

```sh
qs -p "$HOME/.config/quickshell"
```

Stop the test instance with Ctrl+C. If another shell is running you may see two
bars; don't keep both active permanently.

To activate the shell, edit your Niri source configuration in Chezmoi:
replace `spawn-at-startup "noctalia"` with:

```kdl
spawn-sh-at-startup "qs -p \"$HOME/.config/quickshell\""
```

Replace your existing Mod+Space binding with:

```kdl
Mod+Space { spawn-sh "qs -p \"$HOME/.config/quickshell\" ipc call launcher toggle || fuzzel"; }
```

Apply the Niri changes and log out/in (startup commands are run when the
session starts). In a running shell the launcher is also available with:

```sh
qs -p "$HOME/.config/quickshell" ipc call launcher toggle
```

Keep Fuzzel and Swaylock installed for fallback and locking. Noctalia may
currently provide notifications and other services; before disabling it,
configure an external notification daemon such as Mako, and ensure your
existing authentication agent and idle/lock handling are available. These
services are not replaced by versions 0.1 and 0.2.

## Features

- Per-output panel and static ASCII wallpaper.
- Niri workspace dots: bright pill = active, gray dot = occupied,
  dark dot = empty; click to switch. Niri state is event-driven.
- Network, audio and battery information; audio click toggles mute, wheel
  changes volume. The clock uses minute precision.
- Application launcher with fuzzy matching of name, desktop ID, generic name
  and keywords. Up/down or Ctrl+P/N, Enter to launch, Escape or outside
  click to dismiss. Terminal entries launch with Foot.
- On-demand launcher; no blur, shadows, or continuous animation.
- Edit Theme.qml to change the entire palette, type, dimensions & animation
  policy. Set animations to false to disable transitions.

## Tests

Run `node tests/logic.test.cjs` to test the workspace event reducer and fuzzy
search independently. The graphical shell requires a real Niri session.
