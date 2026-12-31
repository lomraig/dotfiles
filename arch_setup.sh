#!/bin/bash
set -e  # stop if any step fails

# allow up to 10 downloads at once
sudo sed -i 's/^#\?ParallelDownloads.*/ParallelDownloads = 10/' /etc/pacman.conf

# gcc is needen to properly detect Zen4 CPUs
sudo pacman -Syu --needed --noconfirm gcc

cd "$(mktemp -d)"
curl -f https://mirror.cachyos.org/cachyos-repo.tar.xz -o cachyos-repo.tar.xz
tar xf cachyos-repo.tar.xz
cd cachyos-repo
yes | sudo ./cachyos-repo.sh  # answer "y" to every question

# reinstall all repo packages, now from the CachyOS repos
pacman -Qqn | sudo pacman -S --noconfirm -

sudo pacman -S --noconfirm linux-cachyos linux-cachyos-headers cachyos-settings cachyos-rate-mirrors
sudo cachyos-rate-mirrors
