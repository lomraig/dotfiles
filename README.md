# dotfiles

```sh
// TODO
tmux
zoxide
delta
lazygit
lazydocker
tldr
```

## MacOS

```sh
curl https://raw.githubusercontent.com/lomraig/dotfiles/refs/heads/main/setup_mac.sh | bash
```

## Fedora KDE

### Faster dnf
```sh
printf "[main]\nmax_parallel_downloads=15\nfastestmirror=true\ndefaultyes=true\n" | sudo tee /etc/dnf/dnf.conf
```

### Third Party Repos
```sh
# rpm fusion
sudo dnf install -y https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
sudo dnf install -y rpmfusion-free-appstream-data rpmfusion-nonfree-appstream-data

# vscode
sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc &&
echo -e "[code]\nname=Visual Studio Code\nbaseurl=https://packages.microsoft.com/yumrepos/vscode\nenabled=1\nautorefresh=1\ntype=rpm-md\ngpgcheck=1\ngpgkey=https://packages.microsoft.com/keys/microsoft.asc" | sudo tee /etc/yum.repos.d/vscode.repo > /dev/null

sudo dnf copr enable -y scottames/ghostty
sudo dnf copr enable -y atim/starship
sudo dnf copr enable -y imput/helium
sudo dnf copr enable -y claaj/typst
sudo dnf copr enable -y dejan/lazygit
sudo dnf copr enable -y lilay/topgrade

sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
```

### Installing Packages
```sh
sudo dnf swap -y 'ffmpeg-free' 'ffmpeg' --allowerasing

sudo dnf install -y fish ghostty starship zoxide stow ripgrep fd fzf bat eza neovim lazygit topgrade \
                    make git gcc typst rust cargo uv \
                    helium-bin google-noto-emoji-fonts gdouros-symbola-fonts \
                    code steam discord loupe mpv qbittorrent \
                    ffmpeg-libs libva libva-utils
```

```sh
flatpak install -y it.mijorus.gearlever org.localsend.localsend_app io.github.Faugus.faugus-launcher com.vysp3r.ProtonPlus com.dec05eba.gpu_screen_recorder io.github.ilya_zlobintsev.LACT io.missioncenter.MissionCenter org.prismlauncher.PrismLauncher com.mastermindzh.tidal-hifi

flatpak override org.localsend.localsend_app --filesystem=home --user
```

```sh
uv tool install ruff@latest
```

### Installing dotfiles

```sh
sudo chsh -s $(which fish) $USER

rm -rf ~/.dotfiles ~/.config/bat ~/.config/fish ~/.config/ghostty ~/.config/nvim ~/.config/starship.toml ~/.config/topgrade.toml ~/.config/OpenRGB ~/.config/gamemode.ini ~/.ssh/config ~/.gitconfig ~/.local/share/fonts

git clone https://github.com/lomraig/dotfiles ~/.dotfiles
cd ~/.dotfiles

stow linux
stow shared

bat cache --build
fc-cache -f
```

### LACT

```sh
sudo systemctl enable --now lactd
sudo grubby --update-kernel=ALL --args="amdgpu.ppfeaturemask=0xffffffff"
```

### Fix for Localsend

```sh
sudo firewall-cmd --add-port=53317/tcp --permanent
sudo firewall-cmd --reload
```

### Dark Tray Icon for Steam
```sh
uv python install 3.13
uv tool install ksteamtrayicon

curl -fsSL https://raw.githubusercontent.com/marcotuliomatos/ksteamtrayicon/main/ksteamtrayicon.service \
  -o /tmp/ksteamtrayicon.service

sed -i "s|^ExecStart=.*|ExecStart=$HOME/.local/bin/ksteamtrayicon|" /tmp/ksteamtrayicon.service

install -Dm644 /tmp/ksteamtrayicon.service ~/.config/systemd/user/ksteamtrayicon.service

systemctl --user daemon-reload
systemctl --user enable --now ksteamtrayicon
```

### Dark Tray Icon for Discord

```sh
cd ~/Applications/kdiscordtrayicon

uv tool install --reinstall .
cp kdiscordtrayicon.service ~/.config/systemd/user/

systemctl --user daemon-reload
systemctl --user enable --now kdiscordtrayicon
```

### VIA

[VIA setup on fedora](https://www.reddit.com/r/Keychron/comments/1e5um1u/a_linux_user_psa/)

### Minimalistic GRUB Theme
```sh
saet -x RES $(cat /sys/class/drm/card*-*/modes 2>/dev/null | head -n1)  # gets resolution of main screen
git clone https://github.com/tomdewildt/minimal-grub-theme ~/.grub-theme
sudo mkdir -p /boot/grub2/themes
sudo cp -r ~/.grub-theme/minimal /boot/grub2/themes/
sudo chown -R root:root /boot/grub2/themes/minimal
sudo sed -i '/^GRUB_TERMINAL_OUTPUT/d;/^GRUB_GFXPAYLOAD_LINUX/d;/^GRUB_THEME/d;/^GRUB_GFXMODE/d' /etc/default/grub
printf '\nGRUB_TERMINAL_OUTPUT="gfxterm"\nGRUB_GFXPAYLOAD_LINUX=keep\nGRUB_THEME="/boot/grub2/themes/minimal/theme.txt"\nGRUB_GFXMODE="%s,auto"\n' "$RES" | sudo tee -a /etc/default/grub
sudo grub2-mkconfig -o /etc/grub2-efi.cfg
sudo grubby --update-kernel=ALL --args="rhgb quiet"
rm -rf ~/.grub-theme
```
