# Enable Secure Boot with rEFInd

These are notes for a UEFI system with rEFInd and `sbctl`. Confirm the EFI System Partition is mounted and locate the actual rEFInd, driver, and kernel files before using these example paths. Back up the EFI files and check which firmware certificates your machine needs before enrolling keys. [ArchWiki Secure Boot guide](https://wiki.archlinux.org/title/Unified_Extensible_Firmware_Interface/Secure_Boot) and [sbctl documentation](https://github.com/Foxboron/sbctl#key-creation-and-enrollment).

## Install the tools

On an up-to-date system, install `refind` and `sbctl`. Run `refind-install` only if you still need to install rEFInd. Confirm the location of `refind_x64.efi` on the mounted EFI System Partition.

```sh
sudo pacman -S --needed refind sbctl
sudo refind-install
```

## Create and enroll keys

Use the firmware's controls to enter Secure Boot Setup Mode. The controls and required certificates vary by machine. Check the `sbctl status` output before enrollment. Create keys only for an initial `sbctl` setup.

```sh
sudo sbctl status
sudo sbctl create-keys
```

For the Windows dual-boot setup in these notes, include Microsoft certificates when enrolling. Check the firmware requirements for any additional OEM certificates first. [sbctl manual](https://man.archlinux.org/man/sbctl.8)

```sh
sudo sbctl enroll-keys --microsoft
```

## Sign the boot files

### Check what needs signing

Run `verify` with the EFI System Partition mounted. It checks the EFI binaries it finds there and any paths already saved in `sbctl`’s database against your signing key. Use the results to find the Linux boot files you need to sign. A Windows Boot Manager signed by Microsoft may still appear as unsigned by your key, so leave it under its existing signature. [sbctl manual](https://man.archlinux.org/man/sbctl.8.en)

```sh
sudo sbctl verify
```

If you’re unsure which EFI loader the firmware started, run `sudo efibootmgr -v` and match `BootCurrent` to the corresponding boot entry. Check the rEFInd entry for the kernel or unified kernel image (UKI) it launches. [efibootmgr manual](https://man.archlinux.org/man/efibootmgr.8), [ArchWiki rEFInd guide](https://wiki.archlinux.org/title/REFInd)

### Sign and save the paths

Use `sign --save` on the rEFInd loader, the kernel or UKI you boot, and any EFI drivers rEFInd loads. `--save` adds each path to the signing database for later updates. Use the paths from your system in place of these examples. [sbctl manual](https://man.archlinux.org/man/sbctl.8.en)

This CachyOS example includes both the standard and LTS kernels.

```sh
sudo sbctl sign --save /boot/efi/refind/refind_x64.efi
sudo sbctl sign --save /boot/vmlinuz-linux-cachyos
sudo sbctl sign --save /boot/vmlinuz-linux-cachyos-lts
```

For example, if rEFInd loads the ext4 EFI driver, sign it too.

```sh
sudo sbctl sign --save /boot/efi/refind/drivers_x64/ext4_x64.efi
```

### Optional fallback loader

If the machine boots through `EFI/BOOT/BOOTX64.EFI`, check what already occupies that path and back it up before replacing it. The example copies the signed rEFInd binary, so the fallback copy carries its signature. Refresh this copy when you update the rEFInd loader it came from.

The destination below assumes the EFI System Partition is mounted at `/boot/efi`.

```sh
sudo cp /boot/efi/refind/refind_x64.efi /boot/efi/EFI/BOOT/BOOTX64.EFI
```

### Verify before enabling Secure Boot

Run `verify` again and check the files in your boot path. Enable Secure Boot in the firmware once those files are signed, then run `sudo sbctl status` after booting back into Linux. [ArchWiki Secure Boot signing guide](https://wiki.archlinux.org/title/Unified_Extensible_Firmware_Interface/Secure_Boot#Signing)

```sh
sudo sbctl verify
```

## Re-sign files after updates

Use `sudo sbctl list-files` to review the saved paths. `sign-all` re-signs files from that list. When you add a kernel, loader, or driver at a new path, register it first with `sign --save`. [sbctl manual](https://man.archlinux.org/man/sbctl.8.en)

```sh
sudo sbctl sign-all
sudo sbctl verify
```

## Optional manual EndeavourOS entry

If rEFInd does not discover EndeavourOS, adjust this example for your kernel and initramfs paths. Paths are relative to the root of the filesystem rEFInd reads for that entry. Set `volume` if the kernel lives on a different partition from rEFInd. Reuse the root UUID and kernel options from your working boot entry, including options for Btrfs or encryption if applicable. [ArchWiki rEFInd manual boot stanzas](https://wiki.archlinux.org/title/REFInd#Manual_boot_stanzas)

```text
menuentry "EndeavourOS" {
    loader /boot/vmlinuz-linux
    initrd /boot/initramfs-linux.img
    options "root=UUID=<your-root-uuid> rw quiet"
}
```
