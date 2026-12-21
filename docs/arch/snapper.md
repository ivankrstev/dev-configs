# Set up Btrfs snapshots with Snapper

Check that `/` is on Btrfs and inspect the subvolume layout. Common subvolume names include `@`, `@home`, `@cache`, and `@log`. A config for `/` snapshots only its subvolume.

```sh
findmnt -no FSTYPE,OPTIONS /
sudo btrfs subvolume list /
```

## Set up the root config

Install Snapper if needed, then check for an existing root config and snapshot location. CachyOS may already have Snapper and `snap-pac` configured. [CachyOS Btrfs snapshot guide](https://wiki.cachyos.org/configuration/btrfs_snapshots/)

```sh
sudo pacman -S --needed snapper
sudo snapper list-configs
sudo ls -ld /.snapshots
```

If a root config already exists, use it. If `/.snapshots` exists without a root config, identify the directory or mounted subvolume and follow the procedure for your layout. [ArchWiki Snapper guide](https://wiki.archlinux.org/title/Snapper)

If both the root config and `/.snapshots` are absent, let Snapper create them.

```sh
sudo snapper -c root create-config /
sudo snapper -c root list
```

## Choose timeline and cleanup settings

Open `/etc/snapper/configs/root` with `sudoedit` and adjust the existing settings. The values below come from the original setup notes. Changing the retention limits affects which snapshots the cleanup timer can remove. [Snapper config manual](https://man.archlinux.org/man/snapper-configs.5.en)

```ini
TIMELINE_CREATE="yes"
TIMELINE_CLEANUP="yes"
TIMELINE_MIN_AGE="3600"
TIMELINE_LIMIT_HOURLY="6"
TIMELINE_LIMIT_DAILY="7"
TIMELINE_LIMIT_WEEKLY="4"
TIMELINE_LIMIT_MONTHLY="3"
TIMELINE_LIMIT_QUARTERLY="2"
TIMELINE_LIMIT_YEARLY="1"
```

Enable and check the timers.

```sh
sudo systemctl enable --now snapper-timeline.timer snapper-cleanup.timer
systemctl list-timers 'snapper-*'
```

## Optional package snapshots and indexing

Install `snap-pac` for snapshots before and after `pacman` transactions if it is not already installed.

```sh
sudo pacman -S --needed snap-pac
```

If you use `updatedb`, add `.snapshots` to the existing `PRUNENAMES` list in `/etc/updatedb.conf` so indexing skips snapshot directories. [ArchWiki Snapper guide](https://wiki.archlinux.org/title/Snapper)

Create and list a test snapshot if you want to verify the setup.

```sh
sudo snapper -c root create --description 'first snapshot test'
sudo snapper -c root list
```
