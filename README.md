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
