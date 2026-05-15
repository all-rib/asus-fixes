# ASUS FA617NT fixes

Local recovery notes and scripts for the ASUS TUF Gaming A16 FA617NT on Linux.

This repo documents two FA617NT firmware/control issues:

1. Keyboard backlight reports as enabled in Linux but stays physically dark.
2. The four chassis/status LEDs skip the old animated POST/check sequence and light instantly.

Both issues were caused by ASUS firmware state that normal Linux tooling did not fully expose.

## Quick apply

Run:

```sh
sudo ./install.sh
```

The installer:

- installs `/usr/local/sbin/asus-kbd-backlight-enable`
- installs and enables `asus-kbd-backlight-enable.service`
- installs a system-sleep hook to reapply the keyboard fix after resume
- runs `asus-post-animation-enable` once to re-enable the firmware animation state for the next cold boot

## Manual commands

Keyboard backlight:

```sh
sudo systemctl start asus-kbd-backlight-enable.service
```

POST/status LED animation:

```sh
sudo ./scripts/asus-post-animation-enable
sudo systemctl poweroff
```

After shutdown, wait around 10 seconds before powering on.

## Files

- `scripts/asus-kbd-backlight-enable`: sends hidden TUF RGB state WMI call, sets keyboard backlight high, and applies static white.
- `scripts/asus-post-animation-enable`: sends hidden ASUS boot/animation WMI call and prints the current `AsusAnimationSetupConfig` EFI variable.
- `systemd/asus-kbd-backlight-enable.service`: boot-time keyboard backlight fix.
- `systemd/asus-kbd-backlight-enable.sleep`: resume-time keyboard backlight fix.
- `docs/investigation.md`: evidence, commands, and reasoning.

## Safety notes

The scripts use `/sys/kernel/debug/asus-nb-wmi`, so they must run as root and require `debugfs`.

The POST animation script does not write EFI variables directly. It sends the same hidden WMI call that changed `AsusAnimationSetupConfig` from `00 00 00` to `01 00 01` during investigation.

