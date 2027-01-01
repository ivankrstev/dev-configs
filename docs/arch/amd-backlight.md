# AMD Backlight Fix

Fix display brightness issues on Arch Linux and Arch-based
distributions such as CachyOS.

## Problem

The brightness slider and keyboard shortcuts change the reported
brightness value, but the physical screen brightness remains unchanged.

## Tested Hardware

- Laptop: ASUS ROG Strix G17 G713QM (2021)
- GPU: AMD Cezanne Radeon Vega + NVIDIA RTX 3060 Mobile
- Display: BOE NV173FHM-NX4 (1080p, 144 Hz)
- OS: CachyOS
- Kernel: 7.4.0-3-cachyos
- Desktop: KDE Plasma
- Bootloader: rEFInd

## Solution

Edit the rEFInd boot options:

```bash
sudo nano /boot/refind_linux.conf
```

Append the following kernel parameters to the existing default boot options:

```ini
acpi_backlight=native amdgpu.backlight=0 amdgpu.dcdebugmask=0x40000
```

Preserve all existing kernel parameters.

Save the file and reboot:

```bash
sudo reboot
```

## Kernel Parameters Explained

| Parameter | Description |
| --- | --- |
| `acpi_backlight=native` | Use native GPU backlight control. |
| `amdgpu.backlight=0` | Force PWM backlight control instead of AUX. |
| `amdgpu.dcdebugmask=0x40000` | Disable the custom brightness curve. |

Disabling the custom brightness curve was the final change
required to restore brightness control on the tested laptop.

## Verification

Check the applied kernel parameters:

```bash
cat /proc/cmdline
```

Install `brightnessctl` if necessary:

```bash
sudo pacman -S --needed brightnessctl
```

Check and test the backlight controller:

```bash
brightnessctl -c backlight -l
brightnessctl -c backlight set 50%
```

Verify that the custom brightness curve is disabled:

```bash
sudo journalctl -b -k | grep -i "custom brightness curve"
```

The last command should return no output.

## Troubleshooting

Check available backlight devices:

```bash
ls /sys/class/backlight/
```

Check backlight-related kernel messages:

```bash
sudo journalctl -b -k | grep -Ei 'backlight|brightness|pwm|aux'
```

Alternative kernel parameters to test individually:

| Parameter | Description |
| --- | --- |
| `acpi_backlight=video` | ACPI video backlight control. |
| `acpi_backlight=vendor` | Vendor-specific backlight control. |
| `amdgpu.backlight=-1` | Automatic backlight mode (default). |
| `amdgpu.backlight=1` | Force AUX backlight control. |

## Notes

- This workaround is hardware-specific.
- No initramfs rebuild is required.
- Future kernel updates may make this workaround unnecessary.

## References

- [ArchWiki – Backlight](https://wiki.archlinux.org/title/Backlight)
- [CachyOS – Boot Manager Configuration](https://wiki.cachyos.org/configuration/boot_manager_configuration/)
