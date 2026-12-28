# Install Ollama from archived packages on CachyOS

Reinstall Ollama and NVIDIA CUDA support using previously saved Pacman packages.

## 1. Prepare the packages

Requirements:

- A compatible CachyOS installation and an `x86_64_v3`-capable CPU.
- Compatible system libraries, NVIDIA drivers and trusted package signing keys.
- The archived `ollama` and `ollama-cuda` packages with their matching `.sig` files.

Archived versions: `0.40.26-1.1` and `0.40.24-1.1`.

Mount the backup HDD in Dolphin, open the `ollama-backup/packages/0.40.26/` or `ollama-backup/packages/0.40.24/` directory for the version you want to install and press `F4` to open a terminal there. Run `bash` if your default shell is Fish. Run the commands in order and stop if any command fails.

## 2. Verify package integrity

Run only the command for the version you are installing, from its package directory.

### Version 0.40.26

```bash
test ! -e ../../checksums/packages-0.40.26-sha256.pending.txt &&
sha256sum --strict -c ../../checksums/packages-0.40.26-sha256.txt
```

### Version 0.40.24

```bash
test ! -e ../../checksums/packages-0.40.24-sha256.pending.txt &&
sha256sum --strict -c ../../checksums/packages-0.40.24-sha256.txt
```

All four files (the two packages and their signatures) must report `OK` and the command must exit successfully. Do not install if checksums are missing, verification fails, or a pending checksum list exists for that version. Resolve the issue or use another independently verified copy.

SHA-256 verifies file integrity, not package authenticity. Keep the matching signatures and trusted signing keys. Confirm that the effective `LocalFileSigLevel` in Pacman requires trusted signatures for local packages before installation. Do not weaken signature policy to install an old package.

## 3. Install Ollama and CUDA

If Ollama is already running, stop it first:

```bash
sudo systemctl stop ollama
```

### Version 0.40.26 (preferred)

```bash
sudo pacman -U \
  ollama-0.40.26-1.1-x86_64_v3.pkg.tar.zst \
  ollama-cuda-0.40.26-1.1-x86_64_v3.pkg.tar.zst
```

### Version 0.40.24 (alternative)

Use the folder containing the older package pair:

```bash
sudo pacman -U \
  ollama-0.40.24-1.1-x86_64_v3.pkg.tar.zst \
  ollama-cuda-0.40.24-1.1-x86_64_v3.pkg.tar.zst
```

> [!IMPORTANT]
> Install only one matching pair in a single transaction. Do not mix versions. If Pacman reports missing dependencies, signature errors or architecture incompatibility, resolve those issues before proceeding. Do not disable signature verification.

## 4. Start and verify Ollama

```bash
sudo systemctl enable --now ollama
pacman -Q ollama ollama-cuda
ollama --version
nvidia-smi
```

If the service fails to start:

```bash
sudo journalctl -u ollama -n 50 --no-pager
```

## 5. Restore the models

Follow [Restore Ollama models](ollama-restore-models.md) to copy the saved model files and test offline inference.

While a model is loaded, check whether GPU acceleration is being used:

```bash
ollama ps
```

## Backup notes

- Keep both package versions and all four matching signature files.
- The default Pacman package cache is `/var/cache/pacman/pkg/`.
- Fully offline installation may also require archived dependency packages and a compatible trusted keyring.
- Old packages may not work on newer operating systems or GPU drivers. An archived working OS image is a useful fallback.
- Save a local copy of this guide for offline recovery.

## References

- [Back up Ollama packages](ollama-backup-packages.md)
- [Pacman configuration manual](https://man.archlinux.org/man/pacman.conf.5)

- [ArchWiki: Ollama](https://wiki.archlinux.org/title/Ollama)
- [Pacman manual](https://man.archlinux.org/man/pacman.8)
- [Ollama releases](https://github.com/ollama/ollama/releases)
