# Changelog

What each version of `caelestia-setup` changed, newest first. Install a new
version with `caelestia-setup update`. Versions before v9 aren't listed here;
see the git history.

## v31

- The animated profile picture works again with caelestia-shell 2.6. The
  shell now shows `~/.face` through its new `Visual` component, which still
  shows only the first frame of a GIF or WebP, and our addition no longer
  fit: `caelestia-setup check` reported "animated profile picture no longer
  fits". It now builds on `Visual`. Still pictures and a missing picture look
  exactly as the shell shows them.
- An older shell is left alone. If the system update is held back and the
  shell is still older than 2.6, the previous version of the addition keeps
  working, and `check` reports the new one as skipped until the shell is
  updated.

## v30

- The Tailscale instructions (README and installer) now say that Moonlight
  may ask for the PIN once when the computer is added by its Tailscale
  address, and that the phone's Tailscale app must be connected: after a
  phone restart Android doesn't always reconnect it, and Moonlight then
  says the computer can't be reached.

## v29

- Streaming from outside your home network can now go through Tailscale, a
  private network between your own devices, so Sunshine's ports stay closed
  to the internet. After "Stream from outside your home network too?", a new
  install question asks whether to use Tailscale (default yes). The installer
  installs it, signs this computer in (a link and a QR code to scan), and
  prints the address to add in Moonlight. The open-ports way is still there
  for devices that can't run Tailscale.
- Computers that already stream from outside with open ports are asked once,
  at the next `caelestia-setup update`, whether to switch (default no).
  Switching closes Sunshine's ports to the internet again and takes out the
  `upnp = enabled` line in `sunshine.conf`.
- With Tailscale, the firewall opens Sunshine's ports to Tailscale devices and
  Tailscale's own port (UDP 41641) to every address, so a phone on mobile data
  can connect directly instead of through Tailscale's slower relays.
- `caelestia-setup check` shows whether Tailscale is installed, running and
  connected, and when its sign-in expires.

## v28

- `caelestia-setup update` now also rebuilds the shell's AUR packages when an
  update replaces a library they were built against. A system update moved
  `sndio` to a new version, `libcava` could no longer load, and the shell
  didn't start after the next login, so there was no bar and no lock screen.
  Until now only a new Qt triggered a rebuild.
- `caelestia-setup check` has a new line: "the shell's AUR packages find all
  their libraries". When it fails, it names the package and the missing
  library, and prints the command that fixes it.

## v27

- The lock video's sound can be turned down: set `lock.videoVolume` in
  `extras.json` to a number from `0` to `100`. It works like the system
  volume slider (50 sounds about half as loud) and comes on top of it, so
  the system volume still counts. Without the setting the video plays at full
  volume, as before. Changes apply straight away, even while locked.

## v26

- New install question: show your profile picture on the lock screen? Say
  no and the picture is left out, so a lock video has more room and the
  password box moves up. The dashboard keeps the picture. Default yes, which
  looks as before. You can change it later without reinstalling: set
  `lock.showFace` in `extras.json` to `false` or `true`, and it takes effect
  straight away.

## v25

- Hyprland no longer switches a screen to HDR when an app goes fullscreen
  (`render.cm_auto_hdr = 0`). With Chrome fullscreen, the screen went black
  for about two seconds and came back with washed-out colours and a
  "wide color gamut is enabled but the display is not in 10-bit mode"
  warning. To turn it back on, set it to 1 in `hypr-user.lua`.

## v24

- The profile picture (`~/.face`) on the lock screen and the dashboard can
  be an animated GIF or WebP, transparency included. Pick one with the
  dashboard's picture picker (which now offers GIFs too), or copy it to
  `~/.face`. A still picture shows as before.

## v23

- The lock screen can pick a random video each time it locks, like the
  wallpapers. Set `lock.video` in `extras.json` to a folder (for example
  `"assets/lockvideos"`) instead of a single file. Every screen shows the same
  video, and the same one never plays twice in a row. Waking from sleep
  starts a new one. Sound, screens and transparency still apply to all
  videos. A single file works as before.
- Lock videos with `#` or `?` in their file name now play.
- `check` counts the videos in a lock video folder, and flags a `lock.video`
  file that isn't a video type the lock screen plays.

## v22

- New extra app at the install questions: `mybudget`, a budgeting app. It's
  installed from its own repository, which is added to pacman, so
  `caelestia-setup update` keeps it up to date. Before installing, the
  download is checked against MyBudget's signing key. `qt6-tools` comes with
  it, for the in-app help.
- MyBudget gets its own workspace on Super+B. It opens
  `~/Documents/Budget/mybudget.mbgt` (created the first time). Added only
  where there's no "budget" workspace and no Super+B in your settings yet.
- `check` shows whether MyBudget and its repository are in place, if you
  chose it.

## v21

- Fixed the monitors sometimes staying black after a Sunshine stream, mostly
  after leaving a stream running and reconnecting to it a few times, or
  closing the app before it had finished quitting. A second stream start
  could forget which monitors to switch back on. Now it remembers them, and
  if no monitor comes back when a stream ends, the normal monitor layout is
  reloaded. Sunshine's log notes which monitors each stream turned off.

## v20

- Thunar can zip and unzip files from the right-click menu, and shows USB
  drives and other disks in its side panel, ready to open with a click. This
  installs `thunar-archive-plugin` and `file-roller` (archives), and `gvfs`,
  `udisks2` and `thunar-volman` (drives), only where Thunar is installed.
  `update` adds any that are missing on existing installs, and `check` shows
  whether they're there.

## v19

- Screenshots saved from swappy (the editor that opens after a region
  screenshot) go to `~/Pictures/Screenshots`, next to Caelestia's own
  screenshots, instead of the Desktop. A save folder you've set in swappy
  yourself is kept. `update` sets this up on existing installs too, and
  `check` shows whether it's in place.

## v18

- When `update` installs a new version of `caelestia-setup`, it now carries on
  with the new version straight away. Before, the rest of that update still
  ran the old version, so fixes only arrived with the next update. (This
  starts working with the update *after* the one that installs v18.)
- The PC no longer goes to sleep during a Sunshine stream, even when you
  aren't touching anything (watching a video, a paused game). The block ends
  when the stream does.
- With Sunshine streaming from outside switched on, a desktop no longer goes
  to sleep when idle, so it stays reachable between streams. A laptop still
  does, but only on battery. This is set in `shell.json` (only where you
  haven't set it yourself), and `check` points it out if it's missing.

## v17

- File managers (Thunar and others) can open terminal apps. A small
  `xdg-terminal-exec` helper picks your terminal: `$TERMINAL`, then the one set
  in your Hyprland variables, then foot, kitty and so on.
- "Show in folder" in browsers opens Thunar instead of Dolphin.
- `update` no longer stops when your settings mention an app that isn't in the
  repositories.
- `update` no longer fails when Sunshine isn't installed.
- `update` now also refreshes the terminal helper and the "Show in folder"
  set-up every time.

## v16

- Special workspaces can have fixed window layouts, set with `"grids"` in
  `extras.json`.

## v15

- New question: "Stream from outside your home network?" When you answer yes,
  Sunshine's ports are opened to everyone and UPnP is turned on.

## v14

- The repository was renamed from `caelestia-default-config` to
  `caelestia-cachyOS-setterupper`.

## v13

- Discord is installed from the official package.

## v12

- The colour scheme follows the wallpaper by default.

## v11

- `caelestia-setup monitors` handles screens in several rows, empty places and
  rotated screens.

## v10

- The docs say to update only with `caelestia-setup update`.

## v9

- System updates are held back while a new Qt version is only half-published
  (that once broke the shell).
- Sunshine starts after the shell, because it quits when there's no tray.
