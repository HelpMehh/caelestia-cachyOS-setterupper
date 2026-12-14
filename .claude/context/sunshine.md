# Sunshine (game streaming) and remote access

Everything about streaming the desktop with Sunshine to Moonlight-style
clients, about reaching it from outside the home (Tailscale or open ports),
and about reaching the PC over SSH. Facts marked *untested* are general Linux
behaviour that hasn't been checked on a real install yet.

## Where everything lives

| Piece | Path | What it does |
|---|---|---|
| Install / firewall / config | `install.sh`: `step_sunshine`, `sunshine_firewall`, `sunshine_remote_conf`, `sunshine_remote_adopt`, `step_idle_sleep`, `sunshine_unit`, `ensure_sunshine` | Installs the package, writes `sunshine.conf` lines, opens ufw, enables the user unit. |
| Tailscale (v29) | `install.sh`: `remote_by_tailscale` / `remote_by_ports`, `step_tailscale`, `tailscale_signin`, `tailscale_howto`, `tailscale_offer`, `tailscale_status`, `tailscale_port` | Installs and signs in Tailscale, the one-time switch offer in `update`, status for `check`. |
| Stream start | `bin/sunshine-vd-start` | Virtual display on, real monitors off, sleep blocked. |
| Stream end | `bin/sunshine-vd-stop` | Real monitors back, virtual display gone, sleep allowed, shell tidied up. |
| Start at login | `bin/session-start` (run by `hypr/base.lua` via `hl.exec_cmd`) | Starts Sunshine once the shell's tray exists. |
| Hyprland | `hypr/base.lua` | Re-applies the stream layout after a config reload; key repeat for Sunshine's virtual keyboard. |
| Shell patches | `patches/patch_shell.py`: `reload_shell`, `shell_env`, "reactive monitor lookup" | Keeps the bar, screen edges and lock video working across a stream. |
| Lock video | `qml/LockVideo.qml`, `qml/LockExtras.qml` | Audio follows Sunshine's sink; video screen choice during a stream. |
| Sunshine's own state | `~/.config/sunshine/` | `sunshine.conf`, web UI login, paired-client certificates. **Not** in the private config repo, so pairing and the login are lost on a home-folder wipe (README says so). |
| Runtime state | `$XDG_RUNTIME_DIR/sunshine_vd.{lua,outputs,inhibit}` | Exists only during a stream. tmpfs, so gone after logout or reboot. |

Scripts are installed to `/usr/local/lib/caelestia-setup/bin` (`$LIB`).
`sunshine.conf` points at that fixed path, so a new script version reaches
users with `update` (which replaces `$LIB`) without touching `sunshine.conf`.

## Install and update

Question order: "Set up Sunshine?" (default no, saved as `sunshine` in
`setup-answers`), then, only with yes, "Stream from outside your home network
too?" (default no, saved as `sunshine_remote`), then, only with yes, "Use
Tailscale for streaming from outside? (recommended)" (default yes, saved as
`tailscale`; only saved when asked, so a later yes to remote still defaults
to Tailscale). Non-interactive: `CS_SUNSHINE=yes CS_SUNSHINE_REMOTE=yes
CS_TAILSCALE=yes`.

Three modes follow from the answers: home network only; remote through
Tailscale (`remote_by_tailscale`); remote with open ports
(`remote_by_ports`, also when `tailscale` is unset, i.e. answers from before
v29).

`step_sunshine` (install only, not `update`):

1. Removes the old third-party `[lizardbyte]` block from `/etc/pacman.conf`
   and its sync db, left by early versions. CachyOS ships `sunshine` itself.
2. Skips with a warning if `pacman -Si sunshine` finds nothing.
3. `pacman -S --needed sunshine`.
4. In `~/.config/sunshine/sunshine.conf`: deletes any `capture =` and
   `global_prep_cmd =` lines and appends
   `capture = wlr` and
   `global_prep_cmd = [{"do":"$LIB/bin/sunshine-vd-start","undo":"$LIB/bin/sunshine-vd-stop"}]`.
   These two keys are owned by the installer. Every other key is left alone.
   `wlr` captures straight from Hyprland through the wlroots screencopy
   protocol, so there's no portal screen picker on each start.
5. `sunshine_remote_conf`, then `sunshine_firewall` (before Sunshine starts,
   so its first UPnP request gets an answer). `sunshine_remote_conf` appends
   `upnp = enabled` (open ports, only if there's no `upnp =` line) or deletes
   exactly the line `upnp = enabled` (Tailscale); a hand-written variant
   such as `upnp=enabled` is left alone.
6. Finds the unit name with `sunshine_unit` (`pacman -Qlq sunshine`, the
   first `systemd/user/*.service`; the name has changed between releases),
   then `systemctl --user enable`, and `restart` if run inside Hyprland.
7. Prints how to finish: `https://localhost:47990`, create the login, pair
   each device with its PIN. With open ports, also the ports to forward by
   hand if UPnP fails.

Then `step_tailscale` (Tailscale mode only): installs `tailscale` (official
`extra`, also in CachyOS's repos), `systemctl enable --now tailscaled`, and
`tailscale_signin`. That waits up to 10 s for tailscaled to answer, then:
`Running` → nothing; `Stopped` → `sudo tailscale up --timeout=1m`; anything
else → explains, then `sudo tailscale up --qr --timeout=10m` (link + QR
code; skipped with `--yes` or no tty). Then `tailscale_howto` prints the
Tailscale IPv4 address, the phone steps and, if key expiry is on, its date
and how to turn it off.

`update`:

- `sunshine_remote_adopt`: for installs older than v15, if ufw has a rule
  commented `Sunshine from anywhere`, records `sunshine_remote=yes`.
- With Sunshine and remote both yes (the answer may have just arrived from a
  pulled private repo): `tailscale_offer`, `step_tailscale --quiet`, then
  `sunshine_firewall`, `sunshine_remote_conf` and `step_idle_sleep`. All are
  safe to repeat. Tailscale comes before the firewall so a switch is working
  before the open ports close.
- `tailscale_offer` (v29): when remote is yes and there's no `tailscale`
  answer, asks once "Switch streaming from outside to Tailscale?" with
  default **no**, so pressing Enter never closes ports that work. The answer
  is saved either way. With `--yes` and no `CS_TAILSCALE` it asks nothing and
  saves nothing (asked at the next interactive update).
- `step_tailscale --quiet` prints nothing when Tailscale is installed,
  enabled and `Running`. A deliberate `tailscale down` is undone by the next
  update while the answer is yes.
- `sunshine.conf` changes (UPnP off) take effect at Sunshine's next start.
  `update` doesn't restart Sunshine, because a restart mid-stream skips the
  `undo` command and leaves the monitors off.
- `restart_shell` calls `ensure_sunshine`, because killing the shell kills
  Sunshine's tray and Sunshine with it.
- Over SSH (no `HYPRLAND_INSTANCE_SIGNATURE`), `in_session` is false, so the
  shell restart, `ensure_sunshine` and the unit restart are all skipped.

`check` (Sunshine section): package present, `sunshine-vd-start` in
`sunshine.conf`, unit active, a NOTE when remote uses open ports, "a stream
is running now" if `sunshine_vd` exists, otherwise no leftover
`sunshine_vd.lua`, and a NOTE if remote is on but idle sleep would still fire
on mains power. In Tailscale mode: package, `tailscaled` active, state
`Running` (FAIL otherwise, with `sudo tailscale up`), and a NOTE with the
sign-in's expiry date while key expiry is on.

## Start-up order (the tray problem)

Sunshine **quits when it can't create its tray icon**, and the tray belongs to
the Caelestia shell. The unit is `WantedBy` the graphical session, which can
start it before a slow shell is up (first login after an update, say).

`bin/session-start`:

1. If `graphical-session.target` isn't active (plain Hyprland session, not
   uwsm), runs `dbus-update-activation-environment --systemd WAYLAND_DISPLAY
   XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE` and
   starts `hyprland-session.target`. This import is also what lets the
   prep scripts, which Sunshine runs as children of its user unit, call
   `hyprctl`. Without `HYPRLAND_INSTANCE_SIGNATURE` in the user manager,
   every `hyprctl` in them fails.
2. Waits up to 60 s for the shell (`qs -c caelestia ipc call lock isLocked`).
3. In the background, 2 s, 12 s and 32 s later, starts every enabled but
   inactive `sunshine*.service`. Several tries, in case one lands mid-start.
4. Only then locks the screen (`lock.atLogin`). Sunshine is started first, so
   a locked PC can still be streamed to.

## The virtual display

A Moonlight client sends its resolution and frame rate. Sunshine passes them
to the `do` command as `SUNSHINE_CLIENT_WIDTH`, `SUNSHINE_CLIENT_HEIGHT` and
`SUNSHINE_CLIENT_FPS`. The stream then shows a headless Hyprland output at
exactly that mode. Games and the desktop fit the phone or TV, and the real
monitors are off, so nobody at the desk sees the session.

### `sunshine-vd-start`

1. Validates width, height and fps as plain digits. They come from the
   client and end up in Lua that Hyprland runs, so this is an injection
   guard. A bad value exits 1 and Sunshine aborts the stream.
2. Builds `sunshine_vd.outputs`: the names already in the file **plus** every
   monitor in `hyprctl monitors -j`, minus `sunshine_vd` and `HEADLESS-*`,
   de-duplicated, each checked against `[A-Za-z0-9_-]+`. Written via `.tmp`
   and `mv`.
3. Writes `sunshine_vd.lua`:
   `hl.monitor({ output = "sunshine_vd", mode = "WxH@F", position = "auto", scale = 1 })`
   plus `hl.monitor({ output = "<name>", disabled = true })` per real monitor.
4. `hyprctl output create headless sunshine_vd`, then
   `hyprctl eval "dofile('<state>')"`.
5. Kills a sleep block left over from a stream whose stop never ran (see
   "Idle, lock and suspend"), then starts a new one.
6. Always exits 0 after the display is set up, even if the sleep block is
   refused.

### Surviving a Hyprland reload mid-stream

A config reload (every wallpaper change causes one) throws away monitor
rules set at run time with `hyprctl eval`, which would turn the real monitors
back on mid-stream. `hypr/base.lua` re-runs `dofile` on the state file on
every reload, but only while it exists **and** `hl.get_monitor("sunshine_vd")`
returns the output. If that call errors (an API change), it applies the file
anyway. If it returns nil (the stream ended without a stop), it doesn't, so a
stale file can't black out the monitors.

### `sunshine-vd-stop`

1. Ends the sleep block first, so a later failure can't leave it behind.
2. Deletes `sunshine_vd.lua` before anything else, so any reload from here on
   gives the normal layout.
3. Re-enables each name in `sunshine_vd.outputs` (name-checked again) with
   `hl.monitor({ output = '<name>', disabled = false })`, then deletes the
   file.
4. After 0.5 s, if no real monitor is on, logs the fallback and runs
   `hyprctl reload`. The state file is already gone, so the saved layout
   (`machines/<hostname>.lua`) comes back, and monitors it disables on
   purpose stay off.
5. `hyprctl output remove sunshine_vd`.
6. In the background, 3 s later:
   - For any monitor whose `solitaryBlockedBy` lists `OFFSET` (a workspace
     left with a half-finished slide animation after moving back from the
     virtual display, drawn shifted sideways): focus it, switch to
     `name:vd-reset` and back, then re-focus the original monitor.
   - `qs -c caelestia ipc call hypr reloadShell` (a patched-in IPC command
     that runs `Quickshell.reload(false)`), but **only** when
     `lock isLocked` answers exactly `false`. Reloading the shell while it
     holds the lock kills the lock, and Hyprland shows "lockscreen app died".

### Black monitors after a stream (fix in v21, waiting on a real test)

- Symptom: after a stream was quit, every real monitor stayed black and only
  a TTY worked. It kept happening when a stream was left running for hours
  and reconnected to from a phone a few times, or when the client was closed
  before it confirmed the quit. Programs kept running.
- Cause (worked out from the code, not seen in a log): before v21, start
  overwrote `sunshine_vd.outputs` with what `hyprctl monitors -j` listed. If
  start ran again before a stop, the real monitors were already off and
  unlisted, so the list came out empty and stop had nothing to switch back
  on. It wasn't confirmed whether Sunshine re-runs `do` when a client
  resumes, or whether a stop was skipped. A web search found nothing on
  resume behaviour.
- Fix: the merge in start step 2 and the reload fallback in stop step 4.
- Logging: both scripts write to stderr, which lands in Sunshine's journal.
  Each start writes `sunshine-vd-start: turning off <names>`, and the
  fallback writes `sunshine-vd-stop: no monitor came back, reloading
  Hyprland's config`.
- Planned test: use it as before (stream left running while away,
  reconnecting from a phone, quit at the end), then check the monitors come
  back. In the journal, see whether start ran more than once per quit (that
  answers the resume question) and whether the fallback fired. If every
  start lists all monitors and no fallback fired, the merge did the work. If
  the monitors still stay black, the cause is something else. Note what the
  journal shows and whether the PC was locked or the screens were off at the
  time.
- Still open: if Sunshine crashes or is restarted mid-stream, `undo` never
  runs, and the monitors stay off until a later stream ends. A systemd
  drop-in with `ExecStopPost=` running `sunshine-vd-stop` would cover it.
  Only worth doing if it's ever seen.
- Recovery: from a TTY (README, "If something goes wrong") or over SSH
  (below).

## Input and audio

- **Keyboard repeat:** Sunshine's virtual keyboard shows up in Hyprland as
  `libvirtualhid-keyboard`. `hypr/base.lua` gives it `repeat_delay = 1000`,
  so a key held across a network stutter doesn't auto-repeat.
- **Super key from Android:** Android Moonlight clients swallow the Super
  key (Moonlight issue 975), so Super shortcuts don't work from a phone
  keyboard.
- **Audio:** during a stream Sunshine creates its own PipeWire sink and makes
  it the default output, then removes it at the end.
  - Qt picks an audio device once, when a player is created. Sunshine creates
    the virtual display (and so a new lock-video player) a moment *before* it
    switches the default sink. `LockVideo.qml` binds `AudioOutput.device` to
    `MediaDevices.defaultAudioOutput` so the sound follows the switch.
  - Qt 6.10+'s own PipeWire backend crashes the whole shell when its output
    device disappears, which is exactly what happens when the stream ends.
    `shell_env` adds `//@ pragma Env QT_AUDIO_BACKEND=pulseaudio` to
    `shell.qml` (PipeWire still serves it through pipewire-pulse).
- **Lock video screen:** with `videoScreens: "largest"`, the virtual display
  is the only screen during a stream, so it gets the video.
- **Earlier lesson:** the bar going blurry and the screen edges dying after a
  stream was a race in the shell's monitor lookup. Fixed by the "reactive
  monitor lookup" patch, `reloadShell` and the OFFSET reset above.

## Network

### Ports and firewall (ufw)

Sunshine's standard ports: TCP 47984, 47989, 48010 and UDP 47998–48000,
48002, 48010 (`SUNSHINE_TCP` / `SUNSHINE_UDP` in `install.sh`). The web UI on
**47990 is never opened** in ufw, so on the LAN it's only reachable from the
PC itself (or through an SSH tunnel, below). Over Tailscale it *is*
reachable (see "Tailscale").

`sunshine_firewall` does nothing unless `ufw` is active. Otherwise:

- Always: allow both port sets from `HOME_NETS` (`192.168.0.0/16`,
  `10.0.0.0/8`, `172.16.0.0/12`), commented `Sunshine`.
- Remote yes (either mode): UDP **from** port 1900 on the private ranges for
  UPnP replies. UPnP doesn't work without that rule: the router's SSDP
  answer comes from port 1900 and ufw drops it otherwise. Tailscale needs it
  too, because tailscaled maps its own port on the router with UPnP (or
  NAT-PMP/PCP, whose replies conntrack lets through anyway).
- Open ports: also allow both sets from anywhere, commented
  `Sunshine from anywhere` (that comment is what `sunshine_remote_adopt`
  looks for). Any other mode deletes those rules, so a change closes them.
- Tailscale: allow both sets `in on tailscale0` (`TAILSCALE_IF`), commented
  `Sunshine over Tailscale`, plus Tailscale's own UDP port from anywhere
  (`tailscale_port`: `PORT=` in `/etc/default/tailscaled`, which Arch's
  `tailscaled.service` reads; default 41641; 0 means random and is skipped),
  commented `Tailscale direct connections`. Any other mode deletes the
  `tailscale0` rules but leaves the port rule and Tailscale itself, which
  may be in use for other things.
- All rule forms, add and delete, were checked with ufw's own parser
  (`ufw.frontend.parse_command`, no root needed): each delete builds the same
  iptables rule as its add, so it matches. ufw's `--dry-run` needs root.
- The rules are IPv4 ranges only. Remote over IPv6 would need ufw's
  `IPV6=yes` and v6 rules, and fails anyway if the PC has only a link-local
  v6 address.

`sunshine_remote_conf` appends `upnp = enabled` to `sunshine.conf` only if
there's no `upnp =` line, so a user's own `upnp = disabled` stays.

Security model for remote with open ports: pairing (PIN in the web UI,
then a client certificate per device) is the only thing keeping strangers
out. With Tailscale, only devices signed in to the user's tailnet get to
Sunshine at all, and pairing still applies on top.

### Tailscale (v29)

Researched 2026-12 against Tailscale's docs (netfilter modes, firewall mode,
`tailscale up`, key expiry, firewall ports) and Sunshine's `network.cpp`
docs. Not yet run on a real install: see `testing.md`.

- **Tailscale's traffic bypasses ufw.** In the default netfilter mode `on`,
  tailscaled puts a `ts-input` jump at the **start** of iptables' INPUT chain,
  and it accepts everything arriving on `tailscale0`. On CachyOS `iptables`
  is iptables-nft, the same `filter` table ufw uses, so that accept wins.
  So every port that listens on all interfaces (Sunshine's web UI 47990,
  sshd) is reachable from tailnet devices whatever ufw says. Restricting that
  would need Tailscale ACLs or `--netfilter-mode`, not ufw.
- **Why the `tailscale0` ufw rules anyway:** tailscaled's default firewall
  mode is iptables, but `TS_DEBUG_FIREWALL_MODE=nftables` (or `auto` picking
  nftables) registers its own high-priority nftables chains. In nftables an
  accept in one base chain doesn't stop another base chain (ufw's) from
  dropping, so the explicit rules keep Sunshine working then.
- **Sunshine counts Tailscale as LAN:** `net::lan_ips_v4` includes
  `100.64.0.0/10`, so with `origin_web_ui_allowed = lan` (the default) the web
  UI accepts tailnet devices. Useful for pairing a new device from away; it
  still needs Sunshine's login. Set `origin_web_ui_allowed = pc` to stop it.
- **Use the IPv4 address in Moonlight.** Sunshine listens on IPv4 only by
  default (`address_family = ipv4`), and a MagicDNS name may resolve to the
  IPv6 address first. `tailscale_status ip` picks the IPv4 one.
- **`tailscale up` with no extra flags.** Flags given to `up` must all be
  repeated on every later `up`, or the CLI refuses ("requires mentioning all
  non-default flags"). A beginner following Tailscale's docs types plain
  `sudo tailscale up`, so the installer sets no non-default flags (`--qr` and
  `--timeout` aren't settings, so they're fine). No `--operator`: it would let
  any program running as the user change Tailscale (e.g. `tailscale funnel`)
  without sudo. No `--accept-dns=false`: CachyOS uses systemd-resolved, so
  MagicDNS only adds per-link DNS for the tailnet.
- **Status as a normal user:** `tailscale status --json` works without root
  on Linux (confirmed 2026-12); `tailscale_status` still falls back to
  `sudo -n`. With `--json` it prints JSON and exits 0 even when logged out;
  it fails with no output only when tailscaled isn't running. Fields used:
  `BackendState` (`Running`, `NeedsLogin`, `Stopped`, `NoState` at start-up),
  `Self.TailscaleIPs`, `Self.KeyExpiry` (absent when expiry is disabled).
  These names come from Tailscale's source (`ipnstate.Status`), not from its
  docs, which call the format "subject to change".
- **Key expiry:** 180 days by default; then the PC drops off the tailnet
  until someone signs it in again. Only the admin console turns it off
  (Machines → ... → Disable key expiry); there's no CLI way.
- **Direct vs relay matters for streaming.** When tailscaled can't connect
  two devices directly it relays through DERP servers, which are TCP and
  throughput-limited: too slow for a stream. One side with "easy" NAT is
  enough for a direct path. Mobile carriers' NAT is often "hard", so the PC
  must be the easy side: the router maps tailscaled's port (UPnP, hence the
  1900 rule) and ufw must let unsolicited UDP to it in. Without the port rule,
  conntrack only allows replies to the exact address and port the PC sent
  to, which a hard NAT on the phone's side changes. `tailscale status` shows
  `direct` or `relay` per peer; `tailscale ping <device>` shows the path.
  Confirmed 2026-12: with the port rule in place, a phone on mobile data
  connected `direct` to a public address.
- **Exposure of the port rule:** WireGuard doesn't answer packets that
  aren't from a known key, so the open UDP port doesn't show up in scans.
- **Not in the private config repo:** Tailscale's sign-in lives in
  `/var/lib/tailscale`, so a reinstall signs in again (the installer asks).
- **Pairing:** Artemis asked for the PIN when the PC was added by its
  Tailscale address (2026-12), so don't promise a paired phone stays
  paired. The PIN can be entered from the phone itself at
  `https://<tailscale address>:47990`.
- **The phone must be on the tailnet** (seen 2026-12-14, confirmed). After
  a phone restart, Android doesn't reliably switch the Tailscale VPN back on
  (Always-on VPN helps on some phones; forum reports are mixed), and only
  one VPN runs at a time.
  Moonlight then says the PC can't be reached, or that the ports aren't
  allowed through the firewall, exactly as if the PC side were broken.
  Check it from the PC first: `tailscale status` shows each device as
  online or `offline`, and
  `curl -s http://(tailscale ip -4):47989/serverinfo` (fish) shows whether
  Sunshine answers on the Tailscale address. Both work from the sandbox
  user too.
- *Untested:* whether Sunshine removes its UPnP mappings when it
  stops (harmless either way, ufw drops the traffic once the anywhere rules
  are gone); Moonlight's packet size against Tailscale's 1280-byte MTU (if
  video breaks up over Tailscale only, look here first).

### Pairing protocol

How Moonlight-style clients (Moonlight, Artemis) talk to Sunshine:

1. `serverinfo` over HTTP **47989**. The PC shows up (locked).
2. `pair?…getservercert` over HTTP 47989. This request stays open until the
   PIN is entered in the web UI (`https://localhost:47990`).
3. The rest of the challenge exchange, still over HTTP 47989.
4. `pairchallenge` over HTTPS **47984**. This is the first use of 47984.
5. After that, the app list and launching use HTTPS 47984. The stream itself
   uses UDP 47998 (video), 47999 (control), 48000 (audio), and 48002, plus
   RTSP setup on TCP 48010.

So "PC visible but locked" only proves 47989 works. Pairing is once per
device, and the client keeps it if the PC's address later changes.

### Hung HTTPS port (seen once, 2026-10, Sunshine `2026.1008`)

Sunshine's HTTPS server on 47984 stopped serving about a minute after start,
during a pairing attempt from outside. 47989 kept working, so the PC showed
up locked. The PIN seemed to be accepted, then the client failed with "read
error". LAN clients were affected too. A port-forward or UPnP problem looks
the same from the client, so check this first:

- `ss -tln | grep 47984`: a **Recv-Q above 0 that stays there** means
  Sunshine has stopped accepting connections. Many CLOSE-WAIT sockets on
  47984 with unread bytes (`ss -tn`) confirm it.
- Fix: `systemctl --user restart <sunshine unit>`.
- Cause unknown. Start-up and config were normal and the UPnP mappings
  completed. A home-folder restore after a drive wipe was suspected but
  nothing supported it. If it happens again, read the journal for the
  minutes *after* start-up, where the hang began, and note what the client
  was doing.

## Idle, lock and suspend

- **Remote streams dropping were caused by Caelestia suspending the PC.**
  logind logs `suspend requested from client … ('qs')`. It happened even
  mid-stream with "Keep awake" switched on.
- **Caelestia's defaults** (`plugin/src/Caelestia/Config/generalconfig.hpp`
  in its source): `general.idle.timeouts` = lock at 180 s, `dpms off` /
  `dpms on` at 300 s, `["suspendThenHibernate"]` at 600 s. `lockBeforeSleep`
  true, `inhibitWhenAudio` true, each timeout's `respectInhibitors` true. A
  `shell.json` without an idle section gets these defaults.
- **Why "Keep awake" fails during streams** (best explanation, not proven):
  `services/IdleInhibitor.qml` attaches a Wayland idle inhibitor to an
  invisible 0×0 `PanelWindow`. Hyprland only honours inhibitors on visible
  surfaces, and `sunshine-vd-start` turns the real monitors off.
- **Sleep is blocked during streams (v18):** `sunshine-vd-start` runs
  `systemd-inhibit --what=sleep --mode=block --who=Sunshine --why=Streaming
  sleep infinity` in the background with plain `&`, and saves its PID in
  `sunshine_vd.inhibit`. Plain `&` keeps it in Sunshine's cgroup, so a
  Sunshine crash or restart ends it too. Its stdio goes to `/dev/null` so
  Sunshine doesn't wait on it. After 0.2 s, `kill -0` checks it's alive;
  if not, the log shows `sunshine-vd-start: could not block sleep`.
  `sunshine-vd-stop` kills it first thing (`pkill -P` the `sleep`, then the
  PID), and only when `/proc/<pid>/comm` is `systemd-inhibit`, so a reused
  PID can't hit another process. Input through a stream already counts as
  activity (tested: no lock or screen-off over 6 minutes), so only suspend
  needed handling.
- **polkit:** `inhibit-block-sleep` is `yes` for active/inactive sessions but
  `auth_admin_keep` for "any". A process outside a login session (tested: a
  user with no session) is refused. Sunshine runs as a user service, but
  polkit maps it to the user's graphical session, so the block is allowed
  (tested on a real desktop, v18).
- **Test results (v18):** the block shows in `systemd-inhibit --list` during
  a stream and is gone after it. With the suspend timeout set to 60 s and no
  input, the stream stayed up.
- Caelestia's power menu has no plain suspend button. Its buttons are log
  out, shut down, hibernate and reboot. On a PC without hibernation set up,
  "hibernate" only shows "Hibernation has not been enabled".
- **No idle sleep between streams (v18, `step_idle_sleep`):** runs at install
  and update when Sunshine and "stream from outside" are both yes. It sets
  `inhibitWhenCharging: true` on each sleep entry in `general.idle.timeouts`
  of `$CFG/shell.json`, only where the key is missing (a user's `false`
  stays). Without a timeouts list it writes Caelestia's defaults with the key
  added. That pins those defaults on the machine if Caelestia changes them
  later. A "no" never undoes it.
  - Why this and not an "Allow sleep when idle?" question: `shell.json` is in
    the private config repo, so it's shared by all of a user's computers. A
    "no" on the desktop would also stop the laptop sleeping on battery. The
    shell reads `inhibitWhenCharging` as "not while `!UPower.onBattery`", so
    one shared file gives per-machine behaviour. A desktop is never on
    battery, and without UPower `onBattery` is false too, so the entry is
    skipped.
  - Use the **per-entry** key. `general.idle.inhibitWhenCharging` also exists
    and would pause *every* timer, lock and screen-off included.
  - Sleep entries are recognised the way `SessionManager.exec` reads an
    action (`IDLE_SLEEP_PY`): an optional `systemctl`/`loginctl` in front,
    `-`/`_` ignored, any case (`suspend`, `suspendThenHibernate`,
    `hibernate`, `hybridSleep`). A string action goes to Hyprland's
    dispatcher instead, so `exec systemctl suspend` is caught by scanning
    every word.
  - Key names and defaults checked against caelestia-shell 2.5.0
    (`generalconfig.hpp`: `enabled`, `timeout`, `idleAction`, `returnAction`,
    `inhibitWhenAudio`, `inhibitWhenCharging`, `respectInhibitors`).
  - **Not yet verified on a real machine:** that the shell picks up the
    edited `shell.json` by itself and the suspend monitor stops on a desktop
    (test with a short timeout and `journalctl -b -u systemd-logind`), and
    that a laptop still sleeps when idle on battery.
- **Gap for home-network-only setups:** `step_idle_sleep` only runs with
  remote on. With Sunshine on the LAN only, the PC still suspends after
  Caelestia's idle timeout, and then neither Moonlight nor SSH can reach it
  until it's woken (see "Waking the PC").

## Remote access over SSH

The installer sets up **nothing** for incoming SSH. (Its only SSH use is the
outgoing deploy key `~/.ssh/caelestia-config_ed25519` for the private config
repo.) What follows is the generic pattern for the way this project is
used: logging in from a phone or tablet on the home network, often the same
device that runs Moonlight, with public-key login only. Addresses, host
names, user names and key fingerprints belong in the SSH app or the private
config repo, never here.

### Server side

- **`sshd` isn't enabled by default on CachyOS.** `sudo pacman -S --needed
  openssh`, then `sudo systemctl enable --now sshd`.
- **Key-only login:** the phone app generates an ed25519 key pair. Its public
  key goes on its own line in `~/.ssh/authorized_keys` (`~/.ssh` mode 700,
  the file 600). Then turn passwords off in a drop-in, e.g.
  `/etc/ssh/sshd_config.d/10-keys-only.conf` with
  `PasswordAuthentication no` and `KbdInteractiveAuthentication no`, and
  `sudo systemctl reload sshd`. sshd takes the **first** value it reads for a
  key, so a drop-in only wins if `sshd_config` includes
  `sshd_config.d/*.conf` near its top (`grep Include /etc/ssh/sshd_config`).
  Confirm the result with
  `sudo sshd -T | grep -Ei 'passwordauth|kbdinteractive'`, and test a key
  login from a second connection before closing the first.
- **Firewall:** if ufw is active, allow SSH from the private ranges only,
  mirroring the Sunshine rules, e.g.
  `sudo ufw allow from 192.168.0.0/16 to any port 22 proto tcp comment SSH`.
  `sudo ufw status verbose` shows what's there. Don't open SSH to the
  internet. With Tailscale running, sshd is already reachable from tailnet
  devices (Tailscale's own accept rule, see "Tailscale"), from anywhere,
  with no ufw rule needed.
- **A key on the phone doesn't mean passwords are off.** Arch's
  `sshd_config.d/99-archlinux.conf` only sets
  `KbdInteractiveAuthentication no`; `PasswordAuthentication` stays at
  OpenSSH's default, yes, until a drop-in turns it off. Check with
  `sudo sshd -T | grep -i passwordauth` (needs root for the host keys).
  OpenSSH 10 prints these names in mixed case (`PasswordAuthentication no`),
  older versions in lower case, so match case-insensitively.
- Don't use `AllowUsers` to narrow SSH to one account: other local accounts
  may log in over SSH with their own keys.
- **Stable address:** the phone needs a PC address that doesn't change. A
  DHCP reservation in the router is the simple way. A `<hostname>.local`
  name needs Avahi and `nss-mdns` on the PC (*untested* on CachyOS).
- Key-only applies to SSH only. `sudo` inside the session still asks for the
  user's password.

### What an SSH session can and can't reach

An SSH login is a separate logind session (remote, no seat) for the same
user. The login shell is fish, so commands must be in fish syntax.

- **Works as normal:** `systemctl --user …` and `journalctl --user …`. pam_systemd
  sets `XDG_RUNTIME_DIR` and the session bus, and it's the same user manager
  that runs Sunshine. `ss`, `pacman` and `sudo` work too.
- **`hyprctl`:** the SSH shell has no `HYPRLAND_INSTANCE_SIGNATURE`. Use
  `hyprctl -i 0 …`, or for scripts that call plain `hyprctl` (both
  `sunshine-vd-*` scripts), set it first:
  `set -x HYPRLAND_INSTANCE_SIGNATURE (hyprctl instances -j | jq -r '.[0].instance')`
  (*untested*).
- **`qs -c caelestia ipc call …`** should find the shell through the runtime
  dir (*untested* over SSH).
- **`caelestia-setup update` over SSH** works, but `in_session` is false, so
  it doesn't restart the shell or Sunshine. If the update changed the shell,
  restart it from the desk or by logging out and in.
- **polkit treats a seatless SSH session as "any"**, not "active". Actions
  that are `yes` for the desktop session are `auth_admin_keep` there, and
  with no polkit agent in the terminal they fail with "Interactive
  authentication required". So over SSH use `sudo systemctl reboot`,
  `sudo systemctl poweroff`, `sudo systemctl suspend`, and the same applies
  to `systemd-inhibit` (*expected from the polkit defaults, untested*).
- **An open SSH session doesn't keep the PC awake.** Caelestia's idle timer
  counts Wayland input only. For longer SSH work on a LAN-only setup, hold a
  block for as long as needed:
  `sudo systemd-inhibit --what=sleep --why=ssh sleep 1h`.
- **Suspending during a stream:** the stream's sleep block makes a plain
  suspend fail with an inhibitor message. Root can override it with
  `sudo systemctl suspend --check-inhibitors=no`, but end the stream first,
  so `undo` restores the monitors.

### Waking the PC

A suspended PC answers neither SSH nor Moonlight, and sshd can't wake it.

- **Wake-on-LAN** needs a magic packet from another device on the same LAN.
  Moonlight can send one for a paired PC, and phone WoL apps can too. It
  also needs WoL switched on in the firmware (often "Power On By PCI-E") and
  on the network card: `sudo ethtool <iface>` shows `Wake-on: g` when it's
  on. Wired Ethernet only, in practice. A NetworkManager connection can keep
  it on across reboots: `nmcli connection modify <connection>
  802-3-ethernet.wake-on-lan magic`. The installer sets none of this
  (hardware-specific). *Untested on this project.*
- From outside the home network WoL generally doesn't work, which is why
  remote-on desktops don't idle-sleep at all.
- After a wake, Caelestia locks (`lockBeforeSleep`). Sunshine keeps running,
  so streaming to the locked desktop works.

### SSH as a recovery tool for Sunshine

Faster than the TTY route when sitting on the couch with the phone:

- **Monitors black after a stream:**
  `rm -f $XDG_RUNTIME_DIR/sunshine_vd.lua`, then `hyprctl -i 0 reload`.
  The same fix as the README's TTY steps. `sunshine-vd-stop` with the
  instance signature set (above) also works, and ends a stray sleep block.
- **PC listed but locked, or pairing fails with "read error":** check the
  hung-HTTPS symptom with `ss -tln | grep 47984`, then restart the unit.
- **Pairing a new device while away from the desk:** the web UI only listens
  for local use (47990 isn't opened in ufw). An SSH local forward,
  `ssh -L 47990:localhost:47990 <pc>` (most phone apps have a
  "port forwarding" setting for this), makes
  `https://localhost:47990` on the phone reach it, where the PIN can be
  entered. *Untested.*

## Useful commands (fish)

```fish
# Sunshine's unit name, its state and today's log
set -l unit (pacman -Qlq sunshine | string match '*/systemd/user/*.service' | path basename | head -n1)
systemctl --user status $unit
journalctl --user -u $unit --since today | grep sunshine-vd

# Restart Sunshine (hung 47984, or after the shell was restarted)
systemctl --user restart $unit

# Is a stream running, and is sleep blocked?
hyprctl -i 0 monitors all | grep -A2 '^Monitor'
systemd-inhibit --list
ls $XDG_RUNTIME_DIR/sunshine_vd.*

# Ports and firewall
ss -tlnup | grep -E '479(84|89|90)|48010'
sudo ufw status numbered

# Did the PC suspend, and who asked?
journalctl -b -u systemd-logind | grep -i suspend
```

## Open questions

- Does Sunshine re-run `do` when a client resumes a running stream? (The v21
  journal lines will tell.)
- `ExecStopPost=` drop-in for a Sunshine crash mid-stream: only if seen.
- Dropped from the backlog on purpose (2026-10): a Sunshine diagnostics mode,
  Caps Lock as Super for the virtual keyboard, README/UPnP/IPv6 pairing
  advice. Don't bring them back without the maintainer asking.
