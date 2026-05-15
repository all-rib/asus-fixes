# Investigation notes

Machine:

- Model: ASUS TUF Gaming A16 FA617NT
- DMI product: `ASUS TUF Gaming A16 FA617NT_FA617NT`
- Board: `FA617NT`
- BIOS observed during investigation: `FA617NT.422`

## Keyboard backlight

Symptoms:

- `/sys/class/leds/asus::kbd_backlight/brightness` reported `3`.
- `asusctl leds get` reported `High`.
- The physical keyboard stayed dark.
- `asusd` logged `kbd_rgb_state No such file or directory`.

Useful facts:

- The normal LED node exists at `/sys/class/leds/asus::kbd_backlight`.
- The RGB mode node exists at `/sys/class/leds/asus::kbd_backlight/kbd_rgb_mode`.
- The RGB state node does not exist.
- Kernel debugfs exposes ASUS WMI calls at `/sys/kernel/debug/asus-nb-wmi`.

Working hidden WMI call:

```sh
echo 0x00100057 | sudo tee /sys/kernel/debug/asus-nb-wmi/dev_id
echo 0x00aa04bd | sudo tee /sys/kernel/debug/asus-nb-wmi/ctrl_param
sudo cat /sys/kernel/debug/asus-nb-wmi/devs
```

Then:

```sh
echo 3 | sudo tee /sys/class/leds/asus::kbd_backlight/brightness
echo '1 0 255 255 255 0' | sudo tee /sys/class/leds/asus::kbd_backlight/kbd_rgb_mode
```

Interpretation:

- `0x00100057` is the hidden TUF RGB state device.
- `0x00aa04bd` enables the keyboard LED state for boot/awake/sleep.
- `asusd` could not do this because the kernel did not expose `kbd_rgb_state`, but debugfs `DEVS` accepted the call.

## Chassis/status LED POST animation

Symptoms:

- Four status LEDs used to run a fade/check sequence during power-on.
- They later lit instantly with no visible sequence.
- Linux exposed no status LED devices for power, battery, airplane mode, or disk activity.

Useful facts:

- The status LEDs are not in `/sys/class/leds`.
- This points to firmware/EC POST behavior, not an OS LED trigger.
- EFI variable `AsusAnimationSetupConfig` exists:

```text
/sys/firmware/efi/efivars/AsusAnimationSetupConfig-607005d5-3f75-4b2e-98f0-85ba66797a3e
```

Observed variable states:

```text
disabled-looking: 00 00 00
enabled-looking:  01 00 01
```

Working hidden WMI call:

```sh
echo 0x00130022 | sudo tee /sys/kernel/debug/asus-nb-wmi/dev_id
echo 0x1 | sudo tee /sys/kernel/debug/asus-nb-wmi/ctrl_param
sudo cat /sys/kernel/debug/asus-nb-wmi/devs
```

Interpretation:

- Linux kernel headers name `0x00130022` as `ASUS_WMI_DEVID_BOOT_SOUND`.
- On this FA617NT, `DSTS(0x00130022)` reports absent, but `DEVS(0x00130022, 1)` succeeds.
- After probing this path, `AsusAnimationSetupConfig` changed to `01 00 01`.
- A full poweroff and cold boot confirmed the status LED animation returned.

Backups from the original investigation are stored at:

```text
/home/allan/asus-led-investigation
```

