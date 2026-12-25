---
name: show-image
description: Show an image (screenshot, chart, PNG, JPG, GIF, SVG rendered to PNG) to the user right in their kitty terminal. Use when the user asks to see, show, preview or display an image, or when showing a picture you made says more than describing it.
---

# Show an image in kitty

Claude Code's shell has no terminal attached, so `kitten icat` run directly draws nothing.
Open it in a kitty overlay window instead, through kitty remote control:

```sh
socket="unix:$(ls -t /tmp/mykitty* 2>/dev/null | head -1)"
kitten @ --to "$socket" launch --type=overlay --title="$(basename "$IMAGE")" kitten icat --hold "$IMAGE"
```

`--to` names kitty's newest socket (always `/tmp/mykitty-<pid>`, kitty appends its PID to the `listen_on` of `kitty.conf`): a session started before a kitty restart
still carries the old address in `KITTY_LISTEN_ON`.

- `$IMAGE` is an absolute path. The overlay covers the user's active kitty window and closes on any key.
- Several images: one call per image, or `kitten icat --hold a.png b.png` in one overlay.
- SVG: render it to PNG first (`rsvg-convert` or a headless browser screenshot), icat does not draw SVG.
- `kitten @` fails with "remote control is disabled" or "no socket": kitty needs
  `allow_remote_control socket-only` and `listen_on unix:/tmp/mykitty` in `kitty.conf` and a kitty restart.
  Tell the user; never change their kitty config on your own.
- Not in kitty (`KITTY_PID` unset), or the call fails: give the file path instead, and say the preview did not open.
