# Set an 80% battery charge threshold

This example uses `BAT0`. Find your battery's threshold file and use its actual path in the commands and service if it differs. This task requires a battery driver that exposes `charge_control_end_threshold`. [ArchWiki battery charge threshold guidance](https://wiki.archlinux.org/title/Laptop/ASUS#Battery_charge_threshold)

```sh
ls /sys/class/power_supply/*/charge_control_end_threshold
```

Test the setting until the next boot.

```sh
printf '%s\n' 80 | sudo tee /sys/class/power_supply/BAT0/charge_control_end_threshold
```

To apply it at boot, install the [systemd unit](../../systemd/battery-threshold.service). Review any service file already at the destination before replacing it.

```sh
sudo install -m 0644 systemd/battery-threshold.service /etc/systemd/system/battery-threshold.service
sudo systemctl daemon-reload
sudo systemctl enable --now battery-threshold.service
```

Check the value after reboot with `cat /sys/class/power_supply/BAT0/charge_control_end_threshold`.
