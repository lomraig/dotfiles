#!/bin/bash
set -e  # stop if any step fails

# allow 10 downloads at once
sudo sed -i 's/^#\?ParallelDownloads.*/ParallelDownloads = 10/' /etc/pacman.conf

# turn on the multilib repo (needed for steam)
sudo sed -i '/^#\[multilib\]/,/^#Include/s/^#//' /etc/pacman.conf

# gcc is needed to properly detect Zen4 CPUs
sudo pacman -Syu --needed --noconfirm gcc

cd "$(mktemp -d)"
curl -f https://mirror.cachyos.org/cachyos-repo.tar.xz -o cachyos-repo.tar.xz
tar xf cachyos-repo.tar.xz
cd cachyos-repo
yes | sudo ./cachyos-repo.sh  # answer "y" to every question

# reinstall all repo packages, now from the CachyOS repos
pacman -Qqn | sudo pacman -S --noconfirm -

sudo pacman -S --noconfirm linux-cachyos linux-cachyos-headers cachyos-settings cachyos-rate-mirrors
# make the CachyOS kernel build a UKI, like the normal Arch kernel does
sudo cp /etc/mkinitcpio.d/linux.preset /etc/mkinitcpio.d/linux-cachyos.preset
sudo sed -i 's/linux/linux-cachyos/g' /etc/mkinitcpio.d/linux-cachyos.preset
sudo cachyos-rate-mirrors

sudo pacman -S --needed --noconfirm base-devel openssl paru snap-pac \
    noto-fonts noto-fonts-cjk noto-fonts-emoji \
    exfatprogs ntfs-3g dosfstools

# set up snapshots, only on Btrfs and only if not set up already
if [ "$(findmnt -no FSTYPE /)" = btrfs ] && [ ! -e /.snapshots ] && [ ! -e /etc/snapper/configs/root ]; then
    sudo snapper -c root create-config /
fi

# boot splash theme
sudo pacman -S --needed --noconfirm plymouth plymouth-kcm cantarell-fonts
curl -f https://raw.githubusercontent.com/lomraig/dotfiles/main/arch-mac-style-plymouth-theme.zip -o theme.zip
sudo bsdtar -xf theme.zip --no-same-owner -C /usr/share/plymouth/themes
# add the plymouth hook after udev/systemd, if it is missing
sudo sed -i '/^HOOKS=/{/plymouth/!s/\b\(udev\|systemd\)\b/& plymouth/}' /etc/mkinitcpio.conf
# remove the built-in Arch image from the UKIs
sudo sed -i 's/^default_options=/#&/' /etc/mkinitcpio.d/linux*.preset
# turn on the splash in the kernel parameters, if it is missing
sudo sed -i '/splash/!s/$/ quiet splash/' /etc/kernel/cmdline
# make Esc work on the splash: show systemd messages and load the keyboard input driver early
sudo sed -i '/show_status/!s/$/ systemd.show_status=true/' /etc/kernel/cmdline
sudo sed -i '/^MODULES=/{/evdev/!s/(/(evdev /}' /etc/mkinitcpio.conf
# unlock AMD GPU overclocking for LACT
sudo sed -i '/ppfeaturemask/!s/$/ amdgpu.ppfeaturemask=0xffffffff/' /etc/kernel/cmdline
sudo plymouth-set-default-theme -R arch-mac-style  # also rebuilds the initramfs

# boot the CachyOS kernel by default and keep the screen resolution
sudo bootctl set-default arch-linux-cachyos.efi
sudo sed -i '/console-mode/d' /boot/loader/loader.conf
sudo sed -i '$a console-mode keep' /boot/loader/loader.conf

# compressed swap in RAM
sudo pacman -S --needed --noconfirm zram-generator
printf '[zram0]\nzram-size = ram\ncompression-algorithm = zstd\n' | sudo tee /etc/systemd/zram-generator.conf

# power profiles
sudo pacman -S --needed --noconfirm power-profiles-daemon python-gobject
sudo systemctl enable --now power-profiles-daemon

# languages
printf '%s UTF-8\n' en_US.UTF-8 pl_PL.UTF-8 en_SE.UTF-8 | sudo tee -a /etc/locale.gen
sudo locale-gen || echo "WARNING: a locale failed, probably en_SE"

# apps
sudo pacman -S --needed --noconfirm \
    fish ghostty starship zoxide ripgrep fd fzf bat eza neovim tree-sitter-cli lazygit chezmoi \
    git typst rustup uv helium-browser-bin \
    steam vulkan-radeon lib32-vulkan-radeon proton-cachyos-slr faugus-launcher prismlauncher \
    discord loupe mpv qbittorrent syncthing syncthingtray-plasma localsend gpu-screen-recorder-ui mission-center \
    ffmpeg libva libva-utils mkvtoolnix-cli lact flatpak
sudo systemctl enable --now lactd
rustup default stable
cargo install --locked topgrade
uv tool install ruff@latest

# fish as default shell and dotfiles
sudo chsh -s /usr/bin/fish "$USER"
chezmoi init --force --keep-going --apply https://github.com/lomraig/dotfiles.git

# neovim plugins: install without asking, build telescope-fzf, then install all treesitter parsers
nvim --headless --cmd 'set eventignore=PackChanged' --cmd 'lua vim.fn.confirm = function() return 1 end' +qa
make -C ~/.local/share/nvim/site/pack/core/opt/telescope-fzf-native.nvim
nvim --headless +"lua require('nvim-treesitter').install('all'):wait()" +qa

# apps without a native package
sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
sudo flatpak install -y --noninteractive flathub it.mijorus.gearlever

# AUR packages
paru -S --needed --noconfirm visual-studio-code-bin tidal-hifi

# let apps configure the Womier keyboard
echo 'KERNEL=="hidraw*", ATTRS{idVendor}=="36b0", TAG+="uaccess"' | sudo tee /etc/udev/rules.d/70-womier.rules
sudo udevadm control --reload-rules

# firewall
sudo pacman -S --needed --noconfirm ufw
sudo ufw allow 22000      # syncthing
sudo ufw allow 21027/udp  # syncthing discovery
sudo ufw allow 53317      # localsend
sudo ufw allow ssh
