# niri-kbd

A Noctalia bar widget that shows the current keyboard layout under niri.
Display only — switching layouts stays wherever you bind it in your niri
config.

## Why

Noctalia's built-in `keyboard_layout` widget reads the active input method
from fcitx5's StatusNotifierItem tooltip over D-Bus. With fcitx5 running in
its stock "just give me xcompose" configuration — present solely to provide
XCompose support — that tooltip reports a generic, localized "Input Method"
string instead of the active layout, and the widget shows it verbatim. See
[noctalia-dev/noctalia#5464](https://github.com/noctalia-dev/noctalia/issues/5464).

This plugin sidesteps fcitx5 entirely and reads layout state from niri's IPC
event stream, which reports the real XKB layouts.

## How it works

The widget subscribes to niri's IPC event stream via
`noctalia.compositor.subscribe`, which connects straight to `$NIRI_SOCKET`
(the `niri` CLI is not needed). On connect niri sends a snapshot of the
current state — `KeyboardLayoutsChanged` with the layout names and the active
index — and then a `KeyboardLayoutSwitched` for every switch. If the
connection drops, the subscription reconnects on its own and niri re-sends
the snapshot.

## Requirements

- Noctalia with plugin API 54+
- Running under niri

## Install

Install like any local plugin: drop this directory into your Noctalia plugins
data directory (`$XDG_DATA_HOME/noctalia/plugins/`) or add it as a `path`
plugin source for hot-reload development. Then enable the plugin under
Settings → Plugins and add the **Niri Keyboard Layout** widget to your bar
(`lierdakil/noctalia-niri-kbd:kbd`).

## Settings

| Setting | Type       | Default    | Description                                                                                        |
| ------- | ---------- | ---------- | -------------------------------------------------------------------------------------------------- |
| `names` | string map | `{}`       | Exact layout name → display text (whole-string replacement). Names not listed are shown unchanged. |
| `glyph` | glyph      | `keyboard` | Bar glyph shown next to the label.                                                                 |

The full, unmapped layout name is always available in the widget's tooltip.

## LLM usage disclosure

The code in this repository was written with the assistance of an AI coding
agent (a Zed agent running a Qwen4 model), from a human-written
specification, and reviewed by a human. It has been syntax-checked but has
no test suite — standard open-source caveats apply.
