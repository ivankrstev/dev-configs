# Arch setup tasks

Open the task you need and run its commands from your regular user account. Run any repository-relative commands from the repository root. Scripts call `sudo` for system changes.

## Developer tools

- [Zsh setup for CachyOS](../../scripts/setup-zsh-cachyos.sh)

### NVM

Install NVM on an up-to-date system.

```sh
sudo pacman -S --needed nvm
```

The repo’s Zsh config loads NVM automatically when it’s installed. Open a new Zsh shell and run `nvm --version` to verify.

## Services

- [Docker](docker.md)
- [PostgreSQL](postgresql.md)

## Desktop and laptop

- [AMD backlight workaround with rEFInd](amd-backlight.md)
- [Battery charge threshold](battery-threshold.md)

## Boot and snapshots

- [rEFInd theme](refind-theme.md)
- [Secure Boot with rEFInd](refind-secure-boot.md)
- [Btrfs snapshots with Snapper](snapper.md)
