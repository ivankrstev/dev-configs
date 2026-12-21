# Install the rEFInd Minimal ROG theme

Locate `refind.conf` on your mounted EFI System Partition. The commands below assume it is in `/boot/efi/EFI/refind`. Use the directory from your own system if it differs. [ArchWiki rEFInd guide](https://wiki.archlinux.org/title/REFInd)

Clone the [theme repository](https://github.com/Paradox-AT/rEFInd-minimal-rog) to a scratch directory as your regular user. From there, copy the theme into rEFInd's `themes` directory.

```sh
git clone https://github.com/Paradox-AT/rEFInd-minimal-rog.git
sudo mkdir -p /boot/efi/EFI/refind/themes
sudo cp -R rEFInd-minimal-rog /boot/efi/EFI/refind/themes/
```

On EndeavourOS, optionally add the distribution icon if it is installed.

```sh
sudo cp /usr/share/endeavouros/EndeavourOS-icon.png \
  /boot/efi/EFI/refind/themes/rEFInd-minimal-rog/icons/os_endeavouros.png
```

Use `sudoedit /boot/efi/EFI/refind/refind.conf` to add this line once at the end of the file.

```text
include themes/rEFInd-minimal-rog/theme.conf
```

The theme is loaded the next time rEFInd starts.
