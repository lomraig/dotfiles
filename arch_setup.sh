#!/bin/bash
set -e  # stop if any step fails

export TMPDIR=/var/tmp  # build on the disk, not in RAM
cd "$(mktemp -d)"
sudo cachyos-rate-mirrors

# boot splash theme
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

# keep the screen resolution in the boot menu
sudo sed -i '/console-mode/d' /boot/loader/loader.conf
sudo sed -i '$a console-mode keep' /boot/loader/loader.conf

# compressed swap in RAM
printf '[zram0]\nzram-size = ram\ncompression-algorithm = zstd\n' | sudo tee /etc/systemd/zram-generator.conf

# languages
printf '%s UTF-8\n' en_US.UTF-8 pl_PL.UTF-8 en_SE.UTF-8 | sudo tee -a /etc/locale.gen
sudo locale-gen || echo "WARNING: a locale failed, probably en_SE"

# rust and command line tools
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
sudo flatpak install -y --noninteractive flathub it.mijorus.gearlever || echo "WARNING: Gear Lever was not installed"

# AUR packages
paru -S --needed --noconfirm visual-studio-code-bin tidal-hifi
paru -S --needed --noconfirm apple-fonts || echo "WARNING: Apple fonts were not installed"

# let apps configure the Womier keyboard
echo 'KERNEL=="hidraw*", ATTRS{idVendor}=="36b0", TAG+="uaccess"' | sudo tee /etc/udev/rules.d/70-womier.rules

# firewall
sudo ufw allow 22000      # syncthing
sudo ufw allow 21027/udp  # syncthing discovery
sudo ufw allow 53317      # localsend
sudo ufw allow ssh
