# Sketchybar for Aerospace

"Forked" from <https://github.com/FelixKratz/dotfiles>.

![screenshot](./screenshot.webp)

## Setup

The present config for sketchybar is done entirely in lua (and some C), using
[SbarLua](https://github.com/FelixKratz/SbarLua).

One-line install for sketchybar config (requires brew to be installed):

```console
curl -L https://raw.githubusercontent.com/renerocksai/sketchybar/master/install_sketchybar.sh | sh
```

- installs and builds all requirements
- moves your current sketchybar config to `~/.config/sketchybar_backup`
- installs this sketchybar setup

## Aerospace

Make sure you have this in your `~/.config/aerospace/aerospace.toml`:

```toml
# Run Sketchybar together with AeroSpace
# sketchbar has a built-in detection of already running process,
# so it won't be run twice on AeroSpace restart
after-startup-command = ['exec-and-forget sketchybar']

# Notify Sketchybar about workspace change
exec-on-workspace-change = ['/bin/bash', '-c',
    '/opt/homebrew/bin/sketchybar --trigger aerospace_workspace_change FOCUSED_WORKSPACE=$AEROSPACE_FOCUSED_WORKSPACE'
]

on-focus-changed = [
  'move-mouse window-lazy-center',
  'exec-and-forget /bin/bash -c /opt/homebrew/bin/sketchybar --trigger front_app_switched',
  'exec-and-forget sketchybar --trigger update_windows'
]
```


