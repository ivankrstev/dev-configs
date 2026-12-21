# Docker

Run the [Docker setup script](../../scripts/arch/setup-docker.sh) from the repository root as your regular user. It prompts for `sudo` when needed. Use it on an Arch-based system with systemd.

```sh
bash scripts/arch/setup-docker.sh
```

The installer performs a full system upgrade with `pacman -Syu`, installs Docker, Compose, Buildx, and containerd, and enables and starts `docker.service`.

## Docker access

The installer asks whether to add your account to the `docker` group. Press Enter to skip this step and use `sudo docker` when needed. If you opt in, sign out and back in, then run `docker info` to verify access. The `docker` group grants root-equivalent privileges. [Docker post-installation guide](https://docs.docker.com/engine/install/linux-postinstall/)

## Verify the install

The installer checks the Docker, Compose, and Buildx versions and confirms that the daemon is active. It prints the `hello-world` commands so you can run the test when ready. The test pulls the image from Docker Hub if it is missing locally.

If your session has `docker` group access, test Docker with this command.

```sh
docker run --rm hello-world
```

If you need `sudo` to access Docker, use this command.

```sh
sudo docker run --rm hello-world
```

If the image pull fails, check the daemon locally with `docker info` or `sudo docker info`.
