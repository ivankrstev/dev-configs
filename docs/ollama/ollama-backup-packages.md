# Back up Ollama packages on CachyOS

Archive the original Pacman installation packages and signatures for Ollama and NVIDIA CUDA, with SHA-256 verification before and after copying to an external HDD.

## 1. Prepare the backup

Mount the HDD in Dolphin, open `ollama-backup/`, and press `F4` to open a terminal there. Run `bash` if your default shell is Fish. Stop if any command fails.

```bash
BACKUP="$PWD"
CACHE=/var/cache/pacman/pkg
mkdir -p "$BACKUP"/{packages,metadata,checksums}
pacman -Q ollama ollama-cuda
ls -lh "$CACHE"/ollama*.pkg.tar.zst*
```

Confirm the terminal is on the mounted HDD. This guide assumes the following cached versions, built for `x86_64_v3`:

- `0.40.24-1.1`
- `0.40.26-1.1`

Each version has four files: `ollama`, `ollama-cuda`, and their two matching `.sig` files. Keep the original filenames. If archiving other versions or architectures, adjust the values below.

## 2. Save package information

```bash
pacman -Q ollama ollama-cuda > "$BACKUP/metadata/ollama-package-versions.txt"
pacman -Q > "$BACKUP/metadata/installed-packages.txt"
```

These record the currently installed versions and system dependencies. They are not copies of the dependencies themselves.

## 3. Hash the original packages, copy and verify

Do not clear the Pacman cache or update packages while this runs. For each version, the following Bash block generates the checksums directly from the original cache, copies the four files, then verifies the HDD copy and promotes the pending checksum list only after success. It stops at the first failure without closing your terminal.

```bash
(
  set -e
  cd "$CACHE"
  for version in 0.40.24 0.40.26; do
    release="${version}-1.1-x86_64_v3.pkg.tar.zst"
    files=("ollama-$release" "ollama-$release.sig"
           "ollama-cuda-$release" "ollama-cuda-$release.sig")
    dest="$BACKUP/packages/$version"
    sums="$BACKUP/checksums/packages-$version-sha256.txt"
    pending="${sums%.txt}.pending.txt"

    mkdir -p "$dest"
    for file in "${files[@]}"; do
      test -f "$file" && test -r "$file" || {
        printf 'Missing or unreadable: %s\n' "$file" >&2
        exit 1
      }
    done

    sha256sum "${files[@]}" > "$pending"
    cp -- "${files[@]}" "$dest/"
    sync
    (cd "$dest" && sha256sum --strict -c "$pending")
    mv -- "$pending" "$sums"
    sync
  done
)
```

All eight files must report `OK`. Keep a previous verified backup separately if repeating this procedure. If anything fails, do not treat the affected version as verified; keep the original packages and any pending checksum list, resolve the error and repeat. The previous checksum list is not a rollback copy of the package files. A leftover `.pending.txt` indicates an unfinished backup for that version.

## 4. Verify again in the future

From the `ollama-backup/` root:

```bash
(test ! -e checksums/packages-0.40.24-sha256.pending.txt &&
 cd packages/0.40.24 && sha256sum --strict -c ../../checksums/packages-0.40.24-sha256.txt) &&
(test ! -e checksums/packages-0.40.26-sha256.pending.txt &&
 cd packages/0.40.26 && sha256sum --strict -c ../../checksums/packages-0.40.26-sha256.txt)
```

Keep the original checksum lists. SHA-256 checks transfer integrity, not package authenticity; preserve the signatures and use trusted Pacman signing keys when installing.

## 5. Prepare for offline installation

- Preserve the matching packages and signatures together. Do not mix Ollama and CUDA versions.
- Save required dependency packages, compatible NVIDIA drivers and relevant trusted keyring packages where possible. An installed-package list alone cannot reinstall them offline.
- The archived binaries require a compatible CPU (`x86_64_v3`) and system libraries. A working OS image or compatible official Ollama release archive is a useful fallback.
- Save this guide on the HDD as well as in GitHub.

## Related guides

- [Install Ollama from archived packages](ollama-install-packages.md)
- [Back up Ollama models](ollama-backup-models.md)
- [Pacman documentation](https://man.archlinux.org/man/pacman.8)
- [ArchWiki: Offline installation](https://wiki.archlinux.org/title/Offline_installation)
