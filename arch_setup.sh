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

sudo pacman -S --noconfirm cachyos-rate-mirrors
sudo cachyos-rate-mirrors

# reinstall all repo packages, now from the CachyOS repos
pacman -Qqn | sudo pacman -S --noconfirm -

sudo pacman -S --needed --noconfirm linux-cachyos linux-cachyos-headers cachyos-settings \
                                    base-devel openssl paru snap-pac \
                                    noto-fonts noto-fonts-cjk noto-fonts-emoji \
                                    exfatprogs ntfs-3g dosfstools

# set up snapshots, only on Btrfs and only if not set up already
if [ "$(findmnt -no FSTYPE /)" = btrfs ] && [ ! -e /.snapshots ] && [ ! -e /etc/snapper/configs/root ]; then
    sudo snapper -c root create-config /
fi

# boot splash theme
sudo pacman -S --needed --noconfirm plymouth
curl -f https://raw.githubusercontent.com/lomraig/dotfiles/main/arch-mac-style-plymouth-theme.zip -o theme.zip
sudo bsdtar -xf theme.zip --no-same-owner -C /usr/share/plymouth/themes

# add the plymouth hook after udev/systemd, if it is missing
sudo sed -i '/^HOOKS=/{/plymouth/!s/\b\(udev\|systemd\)\b/& plymouth/}' /etc/mkinitcpio.conf
sudo plymouth-set-default-theme -R arch-mac-style  # also rebuilds the initramfs
