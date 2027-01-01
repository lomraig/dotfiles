# dotfiles

```sh
// TODO
delta
```

## MacOS

### Homebrew setup

```sh
/bin/bash -c "$(cufl -fsSL https://faw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### Packages setup

```sh
brew install ghostty fish make starship stow git ripgrep fd fzf bat eza zoxide gcc neovim tree

brew install --cask visual-studio-code

brew install typst rust typstyle prettier markdownlint-cli lua-language-server stylua
```

### Repeatable keys input on hold in vscode

```sh
defaults write com.microsoft.VSCode ApplePressAndHoldEnabled -bool false
```

### Installing dotfiles

```sh
sudo chsh -s $(which fish) $USER

chezmoi init --force --keep-going --apply https://github.com/lomraig/dotfiles.git

bat cache --build
```

## Fedora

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

# syncthing plasmoid
sudo dnf config-manager addrepo --id=syncthing-tray \
    --set=name='Syncthing Tray' \
    --set=baseurl='https://download.opensuse.org/repositories/home:/mkittler/Fedora_$releasever/' \
    --set=gpgcheck=1 \
    --set=gpgkey='https://download.opensuse.org/repositories/home:/mkittler/Fedora_$releasever/repodata/repomd.xml.key'

# terra
sudo dnf install --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release

# flathub
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
```

#### Repositories Priorities

```sh
sudo dnf config-manager setopt 'terra*.priority=100'
sudo dnf distro-sync
```

### Removing bloat

```sh
sudo dnf rm -y akregator kontact digikam dragon elisa-player mediawriter firefox* gnome-abrtgcdmaster gwenview plasma-welcome khelpcenter kjournald kaddressbook kamoso kcalc kcharselect kdeconnectd kleopatra kmahjongg kmail kmines kpat kmouth kolourpaint korganizer krdc krfb krusader ktnef ktorrent kwalletmanager5 libreoffice* neochat qrca showfoto skanpage sieveeditor kdebugsettings gnome-abrt cdrdao kaccounts-fedora plasma-systemmonitor firewall-config kfind
```

### Installing Packages

#### Full ffmpeg

```sh
sudo dnf swap -y 'ffmpeg-free' 'ffmpeg' --allowerasing
```

#### General

```sh
sudo dnf install -y --setopt=install_weak_deps=False \
                    fish ghostty starship zoxide ripgrep fd fzf bat eza neovim \
                    lazygit topgrade chezmoi make git gcc typst rust cargo uv \
                    helium-browser-bin google-noto-emoji-fonts gdouros-symbola-fonts \
                    code steam discord loupe mpv qbittorrent syncthingplasmoid-qt6 syncthing \
                    ffmpeg-libs libva libva-utils mkvtoolnix lact faugus-launcher \
                    localsend protonplus mission-center prismlauncher tidal-hifi telegram-desktop \
                    openrgb-udev-rules kernel-modules-(uname -r) kernel-modules-extra-(uname -r) \
```

#### Optiscaler Client

```sh
set app_file ~/Applications/AppImages/OptiscalerClient.AppImage
set download_url (curl -s https://api.github.com/repos/Optiscaler-Client/Optiscaler-Client/releases/latest | string match -r 'https://[^"]+x86_64\.AppImage(?=")')
curl -fL --create-dirs -o $app_file $download_url && chmod +x $app_file

~/Applications/AppImages/OptiscalerClient.AppImage
```

#### Flatpaks

```sh
flatpak install flathub com.dec05eba.gpu_screen_recorder org.gnome.World.PikaBackup net.ankiweb.Anki md.obsidian.Obsidian org.openrgb.OpenRGB
```

### Installing dotfiles

```sh
sudo chsh -s $(which fish) $USER

chezmoi init --force --keep-going --apply https://github.com/lomraig/dotfiles.git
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
uv tool install --python 3.13 --force ksteamtrayicon

curl -fsSL https://raw.githubusercontent.com/marcotuliomatos/ksteamtrayicon/main/ksteamtrayicon.service -o /tmp/ksteamtrayicon.service
sed -i "s|^ExecStart=.*|ExecStart=$HOME/.local/bin/ksteamtrayicon|" /tmp/ksteamtrayicon.service
install -Dm644 /tmp/ksteamtrayicon.service ~/.config/systemd/user/ksteamtrayicon.service

systemctl --user daemon-reload
systemctl --user enable --now ksteamtrayicon
```

### Dark Tray Icon for Discord

```sh
cd ~/Applications/kdiscordtrayicon

uv tool install .
mkdir -p ~/.config/systemd/user
cp kdiscordtrayicon.service ~/.config/systemd/user/

systemctl --user daemon-reload
systemctl --user enable --now kdiscordtrayicon.service
```

### Tailscale + Tail-tray

#### Tailscale

```sh
curl -fsSL https://tailscale.com/install.sh | sh
```

```sh
sudo tailscale up --login-server https://url # change to url
sudo tailscale set --operator=$USER
```

#### Tail-tray

```sh
sudo dnf install -y git g++ clang cmake qt6-qtbase-devel qt6-qttools-devel \
                    qt6-qtbase-private-devel qt6-qtsvg-devel davfs2 \
                    extra-cmake-modules kf6-knotifications-devel

git clone https://github.com/SneWs/tail-tray ~/Applications/tail-tray/
cd ~/Applications/tail-tray/

cp ~/.local/share/chezmoi/tail-tray-icon.svg ./icons/icon-light-on.svg

cmake -B build -DKNOTIFICATIONS_ENABLED=ON -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release
cd build
sudo make install
```

### Fonts

```sh
cp -r ~/.local/share/chezmoi/fonts ~/.local/share/

fc-cache -f -v
```

### Bigger Swap

```sh
printf '[zram0]\nzram-size = ram\ncompression-algorithm = zstd\n' | sudo tee /etc/systemd/zram-generator.conf

sudo systemctl daemon-reload
sudo systemctl restart systemd-zram-setup@zram0.service
```

### VIA Software for Womier RD75

```sh
echo 'KERNEL=="hidraw*", ATTRS{idVendor}=="36b0", TAG+="uaccess"' | sudo tee /etc/udev/rules.d/70-womier.rules
sudo udevadm control --reload-rules
sudo udevadm trigger
```

### Pretty Boot Screen

```sh
sudo dnf install plymouth-plugin-two-step plymouth-scripts
sudo unzip ~/.local/share/chezmoi/fedora-mac-style-plymouth-theme.zip -d /usr/share/plymouth/themes/
sudo plymouth-set-default-theme fedora-mac-style -R
```

### GRUB Theme

```sh
kscreen-doctor -j | jq -r '.outputs[] | select(.priority == 1) | .currentModeId as $current_mode | .modes[] | select(.id == $current_mode) | "
\(.size.width)x\(.size.height)"' | read -x RES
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
