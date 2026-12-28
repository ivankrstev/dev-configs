# Back up Ollama models on CachyOS

Preserve downloaded models on an external NTFS HDD and verify that the copies match the original files using SHA-256 checksums.

## 1. Prepare the backup

Mount the HDD in Dolphin, create or open `ollama-backup/`, and press `F4` to open a terminal there. Run `bash` if your default shell is Fish. Run the commands in order and stop if any command fails.

```bash
BACKUP="$PWD"
MODEL_DIR=/var/lib/ollama
mkdir -p "$BACKUP"/{models,metadata,checksums}
systemctl show ollama -p Environment -p User -p Group
sudo ls -ld "$MODEL_DIR"/{blobs,manifests}
```

`/var/lib/ollama` is the default Arch/CachyOS model directory. If `OLLAMA_MODELS` points elsewhere, change `MODEL_DIR` before continuing. Confirm the terminal is on the mounted HDD and both source directories exist. For an incremental backup, reuse the existing directory (see section 6). If a pending checksum file remains from a previous attempt, resolve the interrupted backup by repeating the full procedure while the original files are still available; do not treat the HDD as verified in the meantime. Use a fresh backup directory if you want an independent historical snapshot.

## 2. Save model and service information

Run while Ollama is still running:

```bash
ollama list > "$BACKUP/metadata/ollama-model-list.txt"
ollama --version > "$BACKUP/metadata/ollama-version.txt" 2>&1
systemctl cat ollama.service > "$BACKUP/metadata/ollama-service-config.txt"
```

Keep service configuration private if it contains credentials or sensitive settings. Save original model licenses and custom Modelfiles separately if available.

## 3. Generate checksums from the original models

Stop Ollama and avoid changing the model store until copying is finished:

```bash
sudo systemctl stop ollama
```

```bash
sudo bash -c 'cd "$1" && find blobs manifests -type f -exec sha256sum {} +' _ "$MODEL_DIR" > "$BACKUP/checksums/models-sha256.pending.txt" &&
test -s "$BACKUP/checksums/models-sha256.pending.txt"
```

The checksum file records relative paths (`blobs/...` and `manifests/...`), so it works on the HDD and on future Linux installations. Do not proceed if checksum generation fails or the file is empty. Generate a pending checksum list so the previous verified `models-sha256.txt` is not replaced before the new transfer passes verification.

## 4. Copy the model files

```bash
sudo rsync -rth --info=progress2 "$MODEL_DIR/blobs" "$MODEL_DIR/manifests" "$BACKUP/models/"
```

The same command works for both initial and incremental backups:

- New files are copied.
- Changed files are replaced (rsync compares size and modification time by default).
- Unchanged files are skipped.
- Files no longer present in the source are retained because `--delete` is not used.

The `-t` option preserves modification times for efficient subsequent backups.

If `rsync` is unavailable, use this for an initial backup instead (it does not provide the same incremental behavior):

```bash
sudo cp -r "$MODEL_DIR/blobs" "$MODEL_DIR/manifests" "$BACKUP/models/"
```

Both folders are required. NTFS/ntfs3 is suitable for storage; native Linux ownership is restored during recovery.

## 5. Verify the HDD copy

Flush pending writes, verify the HDD against the source-generated checksums, and promote the pending list only if verification succeeds:

```bash
sync &&
(cd "$BACKUP/models" && sha256sum --strict -c ../checksums/models-sha256.pending.txt) &&
mv -- "$BACKUP/checksums/models-sha256.pending.txt" "$BACKUP/checksums/models-sha256.txt" &&
sync
```

Every listed file must report `OK` and the entire command must exit successfully. If verification fails, keep the original files and the pending checksum list. Recopy affected files before verifying again. If rsync skipped a corrupted file because its size and timestamp matched, rerun the copy command with `-rthc` instead of `-rth` to compare file contents. Extra unlisted files are not detected by this check.

For additional assurance, safely unmount and remount the HDD before running the verification block above (after running `sync` separately). Leave the HDD directory in the terminal before unmounting, reset `BACKUP` if the mount path changes, and confirm the HDD is mounted again before continuing.

For later integrity checks, use the verified list only if there is no pending backup:

```bash
test ! -e "$BACKUP/checksums/models-sha256.pending.txt" &&
(cd "$BACKUP/models" && sha256sum --strict -c ../checksums/models-sha256.txt)
```

Restart Ollama after copying (also restart it if the backup is interrupted):

```bash
sudo systemctl start ollama
ollama list
```

## 6. Update an existing backup (incremental backup)

Whenever new models are downloaded or existing models are updated:

1. Open the existing `ollama-backup/` directory on the HDD and repeat section 1.
2. Refresh model and service metadata (section 2).
3. Stop Ollama and generate fresh SHA-256 checksums from the original model store (section 3).
4. Run the same `rsync -rth` command (section 4). No separate overwrite command is required.
5. Verify the HDD files against the new pending checksum list (section 5).
6. Only after verification succeeds, promote the pending list to `models-sha256.txt`, then restart Ollama.

Do not generate replacement checksums from the HDD itself to validate a transfer.

> [!IMPORTANT]
> This is an incremental update, not a versioned snapshot. Ollama can overwrite a model's manifest when the same tag is updated. Older blobs may remain on the HDD, but the old model version may no longer be accessible by its original tag. The new checksum list covers the current source files only, not extra files retained on the HDD. A model removed locally may still be present in the archive but no longer be fully covered by the latest checksums. Keep an independent verified snapshot before removing it locally if you want to preserve and verify it in the future.
>
> If you want to preserve previous model versions or be able to roll back a failed update, keep an independent verified snapshot (including manifests, blobs, metadata and checksums) before updating. Keeping the previous checksum list alone does not preserve the previous files.

## 7. Maintain the backup

- Keep the verified source-generated checksum list until a new source-generated list passes verification. Do not regenerate it from the HDD merely to clear a verification error.
- Verify after each transfer, periodically, and before restoration.
- Keep a second copy on a separate physical drive and test offline inference.
- Save this guide on the HDD as well as in GitHub.

## Related guides

- [Back up Ollama packages](ollama-backup-packages.md)
- [Restore Ollama models](ollama-restore-models.md)
- [ArchWiki: Ollama](https://wiki.archlinux.org/title/Ollama)
