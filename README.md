# dev-configs
Development environment configs, dotfiles and setup guides for Linux, Zsh, Git, and Arch-based systems.

[Arch setup tasks](docs/arch/README.md)

## EasyEffects

Audio preset for enhanced bass and improved music playback.

```bash
sudo pacman -S easyeffects
mkdir -p ~/.local/share/easyeffects/output
cp easyeffects/output/*.json ~/.local/share/easyeffects/output/
```

Select the preset in EasyEffects and enable autostart.

## Ollama

Backup, installation, and offline restoration guides for Ollama
on CachyOS, including NVIDIA CUDA support.

### Backup

- [Back up Ollama models](docs/ollama/ollama-backup-models.md)
- [Back up Ollama packages](docs/ollama/ollama-backup-packages.md)

### Restoration
- [Install Ollama from archived packages](docs/ollama/ollama-install-packages.md)
- [Restore backed-up AI models](docs/ollama/ollama-restore-models.md)
