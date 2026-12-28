# Restore Ollama models on CachyOS

Restore previously downloaded AI models from an external NTFS HDD without downloading them again.

## 1. Prepare the backup

- Install Ollama if necessary: [Install Ollama from archived packages](ollama-install-packages.md).
- Mount the backup HDD in Dolphin.
- Open `ollama-backup/models/`, containing `blobs/` and `manifests/`, then press `F4` to open a terminal in that folder. Run `bash` if your default shell is Fish. Keep this terminal open in `models/` throughout the procedure.

Check the backup and the Ollama service configuration:

```bash
MODEL_DIR=/var/lib/ollama
MODEL_OWNER=ollama:ollama
SUMS="$PWD/../checksums/models-sha256.txt"
ls -ld blobs manifests
systemctl show ollama -p Environment -p User -p Group
```

The following commands assume the standard Arch/CachyOS model directory, `/var/lib/ollama`, and the `ollama:ollama` service account. If your configuration differs, adjust `MODEL_DIR` and `MODEL_OWNER` accordingly. Do not continue if either backup folder is missing.

## 2. Verify the HDD backup

From `ollama-backup/models/`, verify the source-generated checksum list:

```bash
test ! -e ../checksums/models-sha256.pending.txt &&
sha256sum --strict -c "$SUMS"
```

Every listed file must report `OK` and the command must exit successfully. Do not continue if the checksum list is missing, verification fails, or a pending checksum list remains from an interrupted backup. Resolve the problem or use an independent verified snapshot. Do not generate new HDD checksums merely to bypass an error.

The checksum list covers the files present in the original model store at the last successful backup. Extra files retained during incremental backups are not necessarily covered; copying them does not make them verified. Use a separately verified snapshot if you need to restore historical or locally deleted models with full integrity coverage.

## 3. Restore the models

> [!IMPORTANT]
> This merges the backup with the existing model store and may overwrite matching files. Back up any existing models you wish to preserve first. Keep the original HDD backup intact.

Run each command in order. Stop if any command fails. Stop Ollama and keep it stopped until the restored files pass verification:

```bash
sudo systemctl stop ollama &&
sudo mkdir -p "$MODEL_DIR"
```

Copy the files:

```bash
sudo rsync -rth --info=progress2 blobs manifests "$MODEL_DIR/"
```

If `rsync` is unavailable, use this instead of the rsync command:

```bash
sudo cp -r blobs manifests "$MODEL_DIR/"
```

Restore native Linux ownership:

```bash
sudo chown -R "$MODEL_OWNER" "$MODEL_DIR"
```

## 4. Verify the restored files

Before starting Ollama, verify the restored files against the original source-generated checksums. Run from the HDD's `models/` directory:

```bash
sync &&
sudo bash -c 'cd "$1" && sha256sum --strict -c "$2"' _ "$MODEL_DIR" "$SUMS"
```

Every listed file must report `OK`. If verification fails, leave Ollama stopped, repair the affected files and verify again. If rsync skipped a corrupted file because size and timestamp matched, repeat the copy with `-rthc` instead of `-rth`, then repeat ownership restoration and verification.

Only after successful verification, start Ollama:

```bash
sudo systemctl enable --now ollama
```

## 5. Test offline

List the restored models and compare with `../metadata/ollama-model-list.txt` from the backup. Extra models may be present if restoring into an existing store or using an incremental archive:

```bash
ollama list
```

Disconnect from the internet and run a model, replacing `MODEL_NAME:TAG` with an exact local name and tag from the list:

```bash
ollama run MODEL_NAME:TAG
```

Enter a prompt to verify inference. Type `/bye` to exit. Repeat for other models. If Ollama attempts to download a model, cancel and check the restored files.

## Troubleshooting

```bash
sudo journalctl -u ollama -n 50 --no-pager
```

- Confirm that `blobs/` and `manifests/` are directly inside the configured model directory.
- Check ownership and the `OLLAMA_MODELS` service setting.
- Confirm that the installed Ollama version supports the restored models.

## Backup notes

- NTFS (including the Linux `ntfs3` driver) is suitable for storing the backup. Restore to a Linux filesystem to retain native Linux permissions.
- Keep both model directories and preferably a second copy on another physical HDD.
- Save a local copy of this guide for offline recovery.

## References

- [Back up Ollama models](ollama-backup-models.md)

- [ArchWiki: Ollama](https://wiki.archlinux.org/title/Ollama)
- [Ollama Linux documentation](https://docs.ollama.com/linux)
