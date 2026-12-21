#!/usr/bin/env bash

set -euo pipefail

# Run as your normal user, not as root
if (( EUID == 0 )); then
    echo "Run this script without sudo."
    exit 1
fi

# Check if pacman is available
if ! command -v pacman >/dev/null 2>&1; then
    echo "This script requires an Arch-based Linux distribution."
    exit 1
fi

CURRENT_USER="$(id -un)"

# Authenticate sudo
sudo -v

# Update system and install Docker
echo "[1/5] Installing Docker..."

sudo pacman -Syu --needed \
    docker \
    docker-compose \
    docker-buildx \
    containerd

# Enable Docker service
echo "[2/5] Starting Docker service..."

sudo systemctl enable --now docker.service

# Configure user permissions
echo "[3/5] Configuring permissions..."

echo "The docker group grants root-equivalent privileges."

read -r -p "Add $CURRENT_USER to docker group? [y/N] " answer || answer=''

case "$answer" in
    y|Y|yes|YES)
        sudo usermod -aG docker "$CURRENT_USER"
        ;;
    *)
        echo "Skipping group membership."
        ;;
esac

# Check installed versions
echo "[4/5] Checking versions..."

docker --version
docker compose version
docker buildx version

# Verify Docker service
echo "[5/5] Checking Docker service..."

sudo systemctl is-active docker.service

echo "=================================="
echo "Docker installed successfully!"
echo "=================================="
echo "If you joined the docker group, log out and back in."
echo "If the kernel was updated, reboot."
echo
echo "If your session has docker group access, test Docker with this command."
echo "  docker run --rm hello-world"
echo "If you need sudo to access Docker, use this command."
echo "  sudo docker run --rm hello-world"
