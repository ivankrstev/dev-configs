# AMD backlight workaround with rEFInd

Use this machine-specific workaround if brightness controls need `amdgpu.backlight=0` on your AMD laptop and rEFInd loads your kernel directly. Confirm where your active `refind_linux.conf` lives and use that path below. The example uses `/boot/refind_linux.conf`. [ArchWiki rEFInd guide](https://wiki.archlinux.org/title/REFInd)

```sh
sudoedit /boot/refind_linux.conf
```

Append `amdgpu.backlight=0` inside the quoted kernel options for your default entry. Leave the existing options in place. Reboot and check brightness controls. To revert, remove that option and reboot again.
