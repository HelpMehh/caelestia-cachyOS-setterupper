# Testing

## Stages

| Stage | What | Status |
|---|---|---|
| 1 | The maintainer's own machine | Done |
| 2 | Private config repo flow (`backup`, `save`, restore at install) | Done |
| 3 | Fresh install for a new user, in a VM | **Not done** |

A full reinstall of the maintainer's machine (Oct 2026, v17) was effectively
the first real fresh-install run, though with an existing private config repo
to restore.

## Waiting on a real-machine test

- v21's fix for black monitors after a Sunshine stream. The plan and what to
  check are in `sunshine.md`.
- v22's MyBudget option on a machine without it: the download and key check
  and the `pacman.conf` lines were tested against the real site, with sudo
  stubbed out. Still to see for real: `pacman -U` adding the key, a later
  `caelestia-setup update` syncing the repo, and Super+B opening the app.
- v23's random lock video from a folder: the pick logic and the folder scan
  were tested headless with Qt (not inside Quickshell). Still to see for
  real: a random video on each lock, the same one on every screen with
  `"videoScreens": "all"`, the first lock after login (lock at boot) showing
  a video, and a new one after waking from sleep.

- v24's animated profile picture: `FaceImage.qml` was tested headless in
  Quickshell with Caelestia's real `CachingImage` (GIF and WebP without a file
  extension, transparency, still photos, missing file), and the patch and
  `--revert` on a copy of the shell. Still to see for real: the lock screen
  and dashboard playing it, the picker offering `.gif`, and memory use.

- v31's animated profile picture for caelestia-shell 2.6 (`Visual`):
  `FaceImage.qml` was tested headless in Quickshell
  (`QT_QPA_PLATFORM=offscreen qs -p <dir>`) with the real 2.6 `Visual`:
  animated GIF and WebP play and fill the shape without being squashed,
  still GIF/PNG/JPEG/WebP and an MP4 go to `Visual`, and a missing file
  leaves `ready` false. The whole shell can't run headless (its services need
  a Wayland panel), so `qs.components` resolving `FaceImage` was checked in a
  small config instead. The patch, running it again and `--revert` were
  tested on a clean 2.6 copy, and a 2.5.0 shell patched by v30 was left
  untouched (reported as skipped). Building a clean copy from
  `/var/lib/caelestia-setup/orig/` needs care: a saved original can be from
  an older shell when its patch hasn't run since the upgrade, so only use
  the ones whose installed file still carries our marks. Still to see for
  real: the lock screen and dashboard playing it after `caelestia-setup
  update`.

- v26's option to hide the lock screen's profile picture: the patch, running
  it again and `--revert` were tested on a copy of the shell, and that a
  hidden item in a `ColumnLayout` gives up its room was checked headless with
  Qt. Still to see for real: the lock screen without the picture, and that
  switching `lock.showFace` in `extras.json` while locked applies at once.

- v28's rebuild for replaced libraries: `shell_missing_libs` was tested with
  `set -Eeuo pipefail` on the real system (nothing missing) and on a fake
  library whose dependency was deleted (reported; a program that only reaches
  it through that library isn't). Still to see for real: an update that
  finds a broken package and rebuilds it, then restarts the shell.

- v29's Tailscale option: the firewall rules for all three modes, the
  `sunshine.conf` UPnP edits, status parsing, the install question, the
  one-time switch offer in `update` (yes and default no) and the `check`
  lines were tested with `sudo`, `systemctl`, `pacman` and `tailscale`
  stubbed out, and every ufw rule form was parsed with ufw's own parser.
  On the real machine (2026-12-14): a phone on mobile data paired and
  streamed at the Tailscale address over a `direct` connection, and
  `tailscale status --json` works as a normal user. Artemis asked for the
  PIN when the PC was added by its Tailscale address. After a phone restart
  the phone's Tailscale app had to be opened again before it could connect.
  Still to see: the open-ports rules and `upnp = enabled` gone after
  switching, and `check` while signed out.

## Bugs found by fresh installs

None recorded yet. Add each one here with its status, and remove it once
it's fixed and released (the CHANGELOG then records it).
