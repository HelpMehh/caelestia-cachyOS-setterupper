# Sunshine issue log

Dated reports of Sunshine problems as the maintainer saw them, newest first.
They're raw observations, kept so patterns show up over several reports.
Nothing here is a confirmed cause. When a cause is found and fixed, move the
lesson into `sunshine.md` and shorten the entry here to one line pointing at
it.

Dates are written `YYYY-MM-DD` so day and month can't be mixed up.

Keep it public-safe: no IP addresses, host names, phone numbers, carrier or
router names. Say "mobile data" or "home Wi-Fi", not which one.

## What to note when something goes wrong

The more of these an entry has, the easier the cause is to find.

- **When:** date and rough time (the journal is searched by time).
- **Network:** home Wi-Fi, mobile data, or both; signal strength if known.
  Through Tailscale or open ports? With Tailscale, whether
  `tailscale status` on the PC showed the phone as `direct` or `relay`
  during the stream (relay is too slow for streaming).
- **PC state:** locked, logged in, screens on or off, how long since boot.
- **Moonlight settings on the phone:** resolution, frame rate, video
  bitrate, codec (H.264 / HEVC / AV1), HDR on or off.
- **Stats overlay:** Moonlight's "performance stats" option shows network
  latency and dropped frames during a stream. A screenshot of it during a
  problem is very useful.
- **Exact error text** on the phone or the PC: a screenshot or photo beats
  remembering it.
- **Afterwards:** did the monitors come back? Did the bar, lock screen and
  sound work? What did a reconnect do?

## Commands to collect afterwards (fish)

Run at the desk or over SSH. Change the times to cover the problem. These
logs can contain IP addresses: paste them into the Claude conversation, not
into a file in this repo.

```fish
# Sunshine's log for that time, filtered to the interesting lines
set -l unit (pacman -Qlq sunshine | string match '*/systemd/user/*.service' | path basename | head -n1)
journalctl --user -u $unit --since "2026-12-06 18:00" --until "2026-12-06 23:59" | grep -iE 'error|warn|fatal|client|session|do cmd|undo cmd|sunshine-vd'

# Did a program crash (Hyprland, the shell "qs", Sunshine)?
coredumpctl list --since "2026-12-06"

# Hyprland writes a crash report when it crashes
ls -lt ~/.cache/hyprland/ | head
```

## Reports

### 2026-12-14: "can't be reached" over Tailscale after a phone restart

Solved: the phone's Tailscale app wasn't connected after the restart.
Opening it fixed it. See "The phone must be on the tailnet" in
`sunshine.md`.

### 2026-12-07: everything worked

New phone in use. With the PC on the lock screen:

- Home Wi-Fi: connected, quit cleanly, about 2–3 ms delay.
- Mobile data: the PC showed as connectable, the stream worked and quit
  cleanly.
- Wi-Fi and mobile data both on: worked.

### 2026-12-06: freeze on mobile data, then failed reconnects

New phone in use. With the PC on the lock screen, over mobile data:

- Connected briefly, then the picture froze and a "slow connection" warning
  appeared. The picture never recovered, but the **sound kept playing**.
- Reconnecting afterwards: once a message saying the ports weren't open or
  configured. Another time the shell or Hyprland crashed, or showed a message
  about a missing config. Exact wording not recorded.

Leads, none confirmed:

- Picture frozen while sound continues usually means the video data isn't
  getting through fast enough (bitrate higher than the connection carries,
  or heavy packet loss). Sound needs far less bandwidth. A new phone means
  new Moonlight defaults, possibly a higher resolution and bitrate than the
  old phone used. Against this: the same phone worked on mobile data on
  2026-12-07, so signal quality on the day may matter as much.
- Moonlight shows the "check your ports" message when a stream fails to
  start, not only when ports are really closed. Mobile data worked the next
  day, so the forwarding itself probably works. A previous session the PC
  hadn't yet given up on, or the hung-HTTPS problem in `sunshine.md`, would
  look the same.
- The crash / missing-config message needs its exact text, `coredumpctl`
  and the journal before anything can be said.
- That day's journal may also answer the open question in `sunshine.md`:
  whether Sunshine runs the `do` command again when a client reconnects.
