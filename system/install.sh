#!/bin/bash
set -e
SYSTEM_DIR="$(cd "$(dirname "$0")" && pwd)"

sudo install -m 644 "$SYSTEM_DIR/99-swappiness.conf" "$SYSTEM_DIR/99-inotify.conf" /etc/sysctl.d/
sudo sysctl --system > /dev/null

if [ -f /sys/firmware/acpi/platform_profile ]; then
    sudo install -m 755 "$SYSTEM_DIR/ac-profile" /usr/local/bin/ac-profile
    sudo install -m 644 "$SYSTEM_DIR/85-ac-profile.rules" /etc/udev/rules.d/
    sudo install -m 644 "$SYSTEM_DIR/ac-profile.service" /etc/systemd/system/
    sudo systemctl daemon-reload
    sudo systemctl enable --now ac-profile.service
    sudo udevadm control --reload
fi

sudo systemctl disable --now apport.service apport-autoreport.path apport-autoreport.timer whoopsie.service whoopsie.path 2>/dev/null || true
[ -f /etc/default/apport ] && sudo sed -i 's/^enabled=1/enabled=0/' /etc/default/apport
sudo systemctl disable --now ModemManager.service cups-browsed.service avahi-daemon.service avahi-daemon.socket gnome-remote-desktop.service 2>/dev/null || true
sudo systemctl --global mask dunst.service gnome-remote-desktop.service 2>/dev/null || true
sudo systemctl enable --now fstrim.timer

if grep -qi thinkpad /sys/class/dmi/id/product_family 2>/dev/null; then
    sudo apt install -y thinkfan
    sudo install -m 644 "$SYSTEM_DIR/thinkpad/thinkpad_acpi.conf" /etc/modprobe.d/
    sudo install -m 644 "$SYSTEM_DIR/thinkpad/thinkfan.conf" /etc/thinkfan.conf
    sudo systemctl enable thinkfan.service
    BATTERY_THRESHOLD=/sys/class/power_supply/BAT0/charge_control_end_threshold
    [ -f "$BATTERY_THRESHOLD" ] && echo 80 | sudo tee "$BATTERY_THRESHOLD" > /dev/null
    echo "ThinkPad: thinkfan postavljen (radi posle restarta), punjenje do 80%"
fi
