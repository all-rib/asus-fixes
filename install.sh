#!/bin/sh
set -eu

REPO_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

install -o root -g root -m 0755 "$REPO_DIR/scripts/asus-kbd-backlight-enable" /usr/local/sbin/asus-kbd-backlight-enable
install -o root -g root -m 0644 "$REPO_DIR/systemd/asus-kbd-backlight-enable.service" /etc/systemd/system/asus-kbd-backlight-enable.service

install -d -o root -g root -m 0755 /etc/systemd/system-sleep
install -o root -g root -m 0755 "$REPO_DIR/systemd/asus-kbd-backlight-enable.sleep" /etc/systemd/system-sleep/asus-kbd-backlight-enable

systemctl daemon-reload
systemctl enable asus-kbd-backlight-enable.service
systemctl start asus-kbd-backlight-enable.service

"$REPO_DIR/scripts/asus-post-animation-enable"

printf '%s\n' 'Installed FA617NT ASUS fixes.'
printf '%s\n' 'Use a full poweroff and cold boot to validate the POST/status LED animation.'

