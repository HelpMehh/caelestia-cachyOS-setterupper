# caelestia-cachyOS-setterupper

Sets up the [Caelestia](https://github.com/caelestia-dots/caelestia) desktop on
**CachyOS**, with a few additions, in one command. It is a personal project
and is not part of Caelestia or CachyOS.

The only requirement is CachyOS installed with its **Hyprland** desktop. It
does not matter what hardware you have or what your user name is.

## Install

Open a terminal and paste:

```sh
curl -fsSL https://raw.githubusercontent.com/HelpMehh/caelestia-cachyOS-setterupper/main/install.sh | bash
```

Running it means trusting this repository's owner: the script installs
software and changes system settings. Read "What it changes on the system"
below first.

It asks a few questions first (each has a safe default: press Enter), shows
what it is about to do, and waits for your go-ahead:

| Question | What it means |
|---|---|
| Saved settings | If you used this before: bring your settings back from your private GitHub repository. |
| Browser | Firefox, Chrome, Brave, Opera or none. Firefox, Chrome and Brave follow the desktop colours. |
| Sunshine | Stream this desktop to a phone, tablet or TV with the Moonlight app. |
| Sunshine from outside | Only with Sunshine: also allow streaming over the internet (mobile data, another house). Default no. |
| Tailscale | Only with streaming from outside: go through [Tailscale](#streaming-from-outside-your-home) and keep Sunshine closed to the internet. Default yes. |
| Lock at boot | Log in automatically and show the lock screen straight away. Say no on a laptop. |
| Profile picture on the lock screen | Show `~/.face` above the password box. Say no to give a lock video more room. Default yes. |
| Extra apps | Apps Caelestia can install and theme (Neovim, Spotify, VS Code...), and MyBudget. |
| Monitor order | Only with more than one screen: which is left, middle, right. |

During the install, `paru` shows the build script of each community (AUR)
package. Press `q` to close it and `y` to continue.

## What it adds to plain Caelestia

- A video behind the lock screen, with adjustable transparency of the lock
  panel. Off until you choose a video.
- Unlocking the lock screen also unlocks your saved passwords (keyring).
- The profile picture (`~/.face`) on the lock screen and the dashboard can
  be an animated GIF or WebP. Transparent parts show the shape behind it.
  WebP gives smooth see-through edges; GIF only hard ones. Keep animated
  pictures small (about 512×512 pixels): they play at their full size.
- Fixes for the bar and screen edges after monitors are switched off and on.
- Every screen at its highest refresh rate, and a saved layout per computer.
- Screens stay out of HDR when an app goes fullscreen. Hyprland would
  otherwise switch to HDR for Chrome's fullscreen video, which blanks the
  screen for a moment and can leave colours washed out. To turn it back on,
  put `hl.config({ render = { cm_auto_hdr = 1 } })` in `hypr-user.lua`.
- Optional: Sunshine with a virtual display sized to the device you stream to.
  Your real monitors switch off during a stream and come back afterwards.
  From outside your home it can go through Tailscale, so nothing is opened
  to the internet.
- Optional: Chrome or Brave follow the wallpaper's colours; Chrome's new tab
  page shows the wallpaper.
- Files open in terminal apps (Neovim and the like) from Thunar, instead of
  "Unable to find terminal required for application".
- "Show in folder" in browsers and other apps opens Thunar, even when
  CachyOS's Dolphin is still installed.
- Thunar can zip and unzip from the right-click menu ("Create archive",
  "Extract here"), and shows USB drives and other disks in its side panel.
- Screenshots you save from swappy (the editor that opens after a region
  screenshot) go to `~/Pictures/Screenshots` with Caelestia's own, instead of
  the Desktop.
- A hook that puts these additions back after every Caelestia update.
- `caelestia-setup update` rebuilds Quickshell when a system update brings a
  newer Qt, which would otherwise leave you without a bar or lock screen. It
  also rebuilds any of the shell's AUR packages (`libcava`,
  `qt6-m3shapes-git`, `quickshell-git`, `caelestia-shell`) whose libraries an
  update replaced with a new version.
- `caelestia-setup update` looks at what a system update would change before
  running it. Qt is published as many packages that only work at one version;
  if the package servers hold a new Qt half-published, the system update is
  skipped that time and you are told to try again later.

## Discord

Choosing `discord` at the apps question installs the official Discord app
from CachyOS's repositories. Caelestia's own "discord" part installs Equibop,
a modified client, which its communication-workspace toggle does not start;
that part is left off. The official app is not recoloured with the wallpaper.

## MyBudget

Choosing `mybudget` at the apps question installs
[MyBudget](https://mbgt.sebs-nest.org/), a budgeting app, as its own
instructions describe: the package from its site, then its repository in
`/etc/pacman.conf`, so later versions come with `caelestia-setup update`.
The package is installed only if it is signed by MyBudget's key (fingerprint
`80E2 62F9 C234 2612 A08E 6643 F8BA 7076 0C6D DCD3`). `qt6-tools` comes
with it, for the in-app help.

It also gets its own workspace: **Super+B** shows and hides it. The first
time, MyBudget creates `~/Documents/Budget/mybudget.mbgt` and helps you set
up a budget; after that the same key opens that file. The workspace is a
`"budget"` toggle in `cli.json` and one line in `hypr-user.lua`, added only
if you have neither yet. If Super+B is already taken, you're told how to
pick another key.

## Streaming from outside your home

Sunshine can be reached from outside your home network in two ways. The
installer asks which, once you've said yes to streaming from outside.

**Through Tailscale (recommended).** [Tailscale](https://tailscale.com) is a
private network between your own devices, on top of whatever connection
each one has. Sunshine stays closed to the internet: only devices signed in
to your Tailscale account can reach it. The installer installs Tailscale and
shows a link and a QR code to sign this computer in; signing in the first
time creates a free account. Then, on each phone or computer you stream to:

1. Install the Tailscale app and sign in with the same account.
2. In Moonlight, add a PC (the **+** button) with this computer's Tailscale
   address (`100.x.y.z`; the installer prints it, and `tailscale ip -4` shows
   it again). It may ask for the PIN once, even if the phone was paired at
   home. Away from home, you can type the PIN into the phone's browser at
   `https://100.x.y.z:47990` (the same address, with Sunshine's login).

Moonlight only reaches this computer while the Tailscale app is connected.
After the phone restarts, open the app and check that it's connected:
Android doesn't always switch it back on by itself. Android's "Always-on
VPN" setting for Tailscale helps on some phones. Android runs one VPN at a
time, so another VPN app switches Tailscale off. If Moonlight says the
computer can't be reached, or that the ports aren't allowed through the
firewall, check this first.

Tailscale signs a computer out after 180 days unless you switch that off. In
[Tailscale's admin page](https://login.tailscale.com/admin/machines), click
the **...** next to this computer and choose **Disable key expiry**.
`caelestia-setup check` reminds you while it's on.

Your Tailscale devices can reach everything on this computer that listens
on the network, not just Sunshine: its settings page (which still asks for
Sunshine's login), and SSH if you've switched that on. Tailscale lets its own
traffic past the firewall by design. To reach this computer directly
rather than through Tailscale's slower relays, Tailscale's own port (UDP
41641 by default) is open to the internet. It answers nothing except
Tailscale's encrypted traffic.

**With open ports.** Sunshine's ports are opened to the whole internet, and
Sunshine asks your router to pass them on (UPnP). Pairing (a PIN, then a
certificate per device) is what keeps strangers out. Use this only for
devices that can't run Tailscale.

**Switching an existing set-up.** If you stream from outside with open
ports, the next `caelestia-setup update` asks once whether to switch to
Tailscale (default no, so nothing changes by surprise). Saying yes installs
Tailscale, signs this computer in, and then closes Sunshine's ports to the
internet again. Your answer is kept in `setup-answers` as `tailscale=yes` or
`tailscale=no`; change it there and run `caelestia-setup update` to switch
later.

If streams from outside stutter or freeze, run `tailscale status` on this
computer while the phone is connected. Its line should say `direct`. `relay`
means Tailscale couldn't connect the two directly, and relays are too slow
for streaming. Whether it can depends on the networks at both ends, so try
another one (Wi-Fi instead of mobile data) to see if that's the cause.

## Updating

Update with `caelestia-setup update`, and only with that. It runs the full
system update (CachyOS's packages, AUR packages and Caelestia), so nothing
else is needed, and it is the only way of updating that first makes sure the
update would not leave the desktop unable to start. `pacman -Syu`, `paru` and
software centres do the same update without that protection.

It does not cover Flatpaks, firmware, or apps that update themselves (Steam,
for one).

What each version changed is listed in [CHANGELOG.md](CHANGELOG.md).

## Afterwards

```sh
caelestia-setup update      # update the system, Caelestia and this set-up
caelestia-setup save        # upload your settings to your private GitHub repository
caelestia-setup backup      # set that repository up (once)
caelestia-setup check       # test that everything is in place
caelestia-setup monitors    # save this computer's monitor layout again
caelestia-setup unpatch     # remove the shell additions ("patch" restores them)
```

Your own settings are the files in `~/.config/caelestia`. Nothing in this
repository is personal, and the installer never overwrites a file you already
have there.

| File | For |
|---|---|
| `extras.json` | Lock video, lock transparency, lock at login, wallpaper change at login, workspace grids |
| `hypr-user.lua` | Your own Hyprland settings. Keep its first line. |
| `hypr-vars.lua` | Caelestia's variables: default apps, keybinds, gaps |
| `shell.json`, `cli.json` | Caelestia's own settings ([shell](https://github.com/caelestia-dots/shell), [CLI](https://github.com/caelestia-dots/cli)) |
| `machines/<computer>.lua` | That computer's monitor layout |
| `setup-answers` | Your answers to the installer's questions |
| `wallpapers/` | Your wallpapers |

## Backing up your settings

Your settings, wallpapers and lock video can live in a **private** GitHub
repository that only you can see. `~/.config/caelestia` is the working copy
of it: you change the live files (or use Caelestia's settings window), and
upload when you like.

```sh
caelestia-setup backup      # once: sign in to GitHub, create the private repository, first upload
caelestia-setup save        # afterwards: show what changed and upload it
```

`backup` offers two ways to reach GitHub. Signing in through the browser is
the simple one. The other makes a key that can reach only that one
repository; it is tighter, and you create the repository and paste the key
into its settings yourself.

On a new computer, or after reinstalling, run the install line and answer
yes to "Bring back saved settings from GitHub?". Your settings are
downloaded first, and your earlier answers become the defaults for the other
questions. With two computers, `caelestia-setup update` on one brings in what
the other saved.

Apps that your settings refer to (the player for recordings, the apps behind
your workspace toggles, your editor) are checked after a restore and on every
update. Missing ones are offered for installation when CachyOS's own
repositories have them under the same name; others are listed for you to
install yourself.

Not included: Sunshine's paired devices and login, Tailscale's sign-in (a
reinstall asks you to sign in again), and your browser profile.
GitHub refuses single files over 100 MB.

To use a lock video, put the file in `~/.config/caelestia/assets/` and set it
in `extras.json`:

```json
{
    "scheme": "dynamic",
    "lock": {
        "atLogin": false,
        "video": "assets/lockscreen.mp4",
        "videoScreens": "largest",
        "videoAudio": "once",
        "videoVolume": 100,
        "panelOpacity": 0.7,
        "showFace": true
    },
    "wallpaperOnLogin": true
}
```

`scheme` is the colour scheme a fresh install starts with (`"dynamic"` follows
the wallpaper). `video` can also be a folder, such as `"assets/lockvideos"`:
each lock then plays a random video from it (never the same one twice in a
row), the same one on every screen. Videos in its subfolders count too, and
new ones are picked up without a restart. `.mp4`, `.mkv`, `.webm`, `.mov`,
`.avi` and `.m4v` files are played. `videoScreens` is `"largest"`, `"all"` or a list
of screen names. `videoAudio` is `"once"`, `"always"` or `"off"`.
`videoVolume` is the video's loudness from `0` to `100` (default `100`); it
scales the same way as the system volume slider, on top of it. Like
`panelOpacity`, both apply to every video. `showFace: false` leaves the
profile picture off the lock screen (the dashboard still shows it); the
installer sets it from your answer. Changes apply immediately, except that a
different video starts at the next lock.

Caelestia's special workspaces (Super+D and the like) can be laid out as a
fixed grid, with the apps always in the same places:

```json
    "grids": {
        "communication": ["gmail", "instagram", "whatsapp", "discord"],
        "anime": ["anilist", "anichart", "anime_nexus"]
    }
```

The names are the apps of that workspace in `cli.json`'s `toggles`; a name
not found there is matched against the window's class. Windows fill the grid
left to right, top to bottom. Run `hyprctl reload` after changing it.

## What it changes on the system

So you know what you are running:

- On a system with no password store yet, creates one locked with your login
  password, so it unlocks at login. For that it asks for your password
  itself, checks it with `sudo`, and does not keep it.
- Installs packages with `pacman` and `paru`, including Caelestia's own
  installer, which installs its package list.
- Replaces `~/.config/hypr` (CachyOS's Hyprland settings) with Caelestia's.
- Uninstalls CachyOS's Noctalia shell and the apps that only came with it.
- Copies itself to `/usr/local/lib/caelestia-setup` (owned by root) and adds
  the `caelestia-setup` command.
- Adds `/usr/local/bin/xdg-terminal-exec` (a link to its own small script),
  which file managers use to open terminal apps in your terminal. Skipped
  when the `xdg-terminal-exec` package is installed.
- With Thunar: links Thunar's file-manager D-Bus entry into
  `~/.local/share/dbus-1/services/`, so apps asking for "the file manager"
  get Thunar rather than Dolphin.
- With Thunar: installs `thunar-archive-plugin`, `file-roller` (archives),
  `gvfs`, `udisks2` and `thunar-volman` (USB drives and other disks), if
  they're missing.
- With MyBudget: installs its package (checked against its key first), adds
  its repository at the end of `/etc/pacman.conf`, and adds its workspace to
  `cli.json` and `hypr-user.lua` (only if missing).
- With swappy: adds a `save_dir` line to `~/.config/swappy/config` (creating
  the file if needed), unless you've set one yourself.
- Replaces Noctalia's Quickshell fork with the real Quickshell from the AUR.
- Edits the Caelestia shell's files in `/etc/xdg/quickshell/caelestia`. The
  originals are kept, and `caelestia-setup unpatch` restores them.
- Adds a pacman hook in `/etc/pacman.d/hooks/`.
- Rewrites `/etc/greetd/config.toml` (the login screen). The original is kept
  next to it.
- With Chrome or Brave: one sudo rule that lets a small helper set the
  browser's theme colour without a password. The helper accepts a colour and
  nothing else.
- With Sunshine: installs it from CachyOS's repositories, and opens its ports
  to home network addresses if the firewall is on. Its settings page stays
  reachable from the computer itself only (and from your Tailscale devices,
  with Tailscale).
- With streaming from outside through Tailscale: installs Tailscale from the
  official repositories, starts its service and signs this computer in to
  your Tailscale account. Opens Sunshine's ports to your Tailscale devices,
  and Tailscale's own port (UDP 41641) to every address. Removes the
  `upnp = enabled` line an open-ports set-up added to `sunshine.conf`.
- With streaming from outside with open ports: Sunshine's ports are opened to
  every address, and Sunshine is set to ask the router to pass them on
  (UPnP). Pairing (a PIN, then a certificate per device) is what keeps
  strangers out.
- Either way, the firewall accepts the router's UPnP answers (from port 1900
  on the home network), and Caelestia's sleep-when-idle is set to
  skip while plugged in, so the computer stays reachable: a desktop no longer
  sleeps when idle, a laptop only on battery. To get it back, remove
  `"inhibitWhenCharging": true` from the sleep entry under
  `general.idle.timeouts` in `shell.json`.
- Adds two "optional" lines to `/etc/pam.d/greetd` so the text login unlocks
  your saved passwords. The original is kept next to it.
- With a backup: installs GitHub's command-line tool and stores your GitHub
  sign-in (or a single-repository key in `~/.ssh`) on this computer.

## Monitor layouts

`caelestia-setup monitors` lists the screens with numbers and asks how they
sit on the desk. The answer is a small picture of the desk:

| Answer | Meaning |
| --- | --- |
| `2 1 3` | one row, left to right |
| `3 / 2 1` | rows from top to bottom: 3 sits above 2 and 1, centred |
| `- 3 / 2 1` | `-` is an empty place: 3 sits above 1 only |
| `1 2r` | 2 is turned on its side (`l` turns it the other way, `u` is upside down, `n` back to normal) |

Each screen keeps its resolution and scale and gets its highest refresh rate.
The result is saved as `machines/<computer>.lua` and can be edited by hand.

## If something goes wrong

- The installer stops at the first error and can be run again; finished steps
  are skipped or repeated safely.
- If the bar is missing after a system update, run `caelestia-setup check`.
  "Qt's packages are at mixed versions" means the update caught a new Qt
  half-published; the check prints the command that puts it right. (To skip
  the look-ahead described above, set `CS_SKIP_QT_CHECK=1`.)
  "The shell's AUR packages miss libraries an update replaced" means one of
  them needs a rebuild; `caelestia-setup update` does it, and the check also
  prints the `paru` command to do it by hand.
- If the lock screen or bar misbehaves after an update, press Ctrl+Alt+F3,
  log in, run `caelestia-setup unpatch`, then `systemctl reboot`.
- If the monitors stay black after a Sunshine stream, your programs are still
  running. Press Ctrl+Alt+F3, log in, run
  `rm -f $XDG_RUNTIME_DIR/sunshine_vd.lua` and then `hyprctl -i 0 reload`,
  and go back with Ctrl+Alt+F1 (or F2).
- If streaming from outside through Tailscale stops working,
  `caelestia-setup check` says whether this computer is still connected to
  Tailscale. `sudo tailscale up` signs it in again.
