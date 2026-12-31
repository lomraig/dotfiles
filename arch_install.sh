#!/bin/bash
# run on the Arch live USB
set -e  # stop if any step fails

grep -q avx512_bf16 /proc/cpuinfo || { echo "This CPU is not Zen 4 or newer"; exit 1; }

# CachyOS Zen 4 repos, archinstall copies them to the new system
if ! grep -q '^\[cachyos\]' /etc/pacman.conf; then
    pacman-key --recv-keys F3B607488DB35A47 --keyserver keyserver.ubuntu.com
    pacman-key --lsign-key F3B607488DB35A47
    mirror=https://mirror.cachyos.org/repo/x86_64/cachyos
    pacman -U --noconfirm $mirror/cachyos-keyring-20240331-1-any.pkg.tar.zst \
        $mirror/cachyos-mirrorlist-27-1-any.pkg.tar.zst \
        $mirror/cachyos-v4-mirrorlist-27-1-any.pkg.tar.zst

    sed -i 's/^Architecture.*/Architecture = x86_64 x86_64_v3 x86_64_v4/' /etc/pacman.conf
    for repo in cachyos-znver4 cachyos-core-znver4 cachyos-extra-znver4; do
        sed -i "/^\[core\]/i [$repo]\nInclude = /etc/pacman.d/cachyos-v4-mirrorlist\n" /etc/pacman.conf
    done
    sed -i "/^\[core\]/i [cachyos]\nInclude = /etc/pacman.d/cachyos-mirrorlist\n" /etc/pacman.conf
fi

curl -f https://raw.githubusercontent.com/lomraig/dotfiles/main/arch_config.json -o arch_config.json
archinstall --config arch_config.json < /dev/tty
