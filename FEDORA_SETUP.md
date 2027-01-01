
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

# syncthing plasmoid
sudo dnf config-manager addrepo --id=syncthing-tray \
    --set=name='Syncthing Tray' \
    --set=baseurl='https://download.opensuse.org/repositories/home:/mkittler/Fedora_$releasever/' \
    --set=gpgcheck=1 \
    --set=gpgkey='https://download.opensuse.org/repositories/home:/mkittler/Fedora_$releasever/repodata/repomd.xml.key'

sudo dnf install --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release
```

### Removing bloat

```sh
sudo dnf rm -y akregator kontact digikam dragon elisa-player mediawriter firefox* gnome-abrtgcdmaster gwenview plasma-welcome khelpcenter kjournald kaddressbook kamoso kcalc kcharselect kdeconnectd kleopatra kmahjongg kmail kmines kpat kmouth kolourpaint korganizer krdc krfb krusader ktnef ktorrent kwalletmanager5 libreoffice* neochat qrca showfoto skanpage sieveeditor kdebugsettings gnome-abrt
```

### Installing Packages
```sh
sudo dnf swap -y 'ffmpeg-free' 'ffmpeg' --allowerasing

sudo dnf install -y fish ghostty starship zoxide stow ripgrep fd fzf bat eza neovim lazygit topgrade chezmoi \
                    make git gcc typst rust cargo uv \
                    helium-bin google-noto-emoji-fonts gdouros-symbola-fonts \
                    code steam discord loupe mpv qbittorrent syncthingplasmoid-qt6 syncthing \
                    ffmpeg-libs libva libva-utils mkvtoolnix lact faugus-launcher \
                    localsend protonplus gpu-screen-recorder-ui mission-center prismlauncher tidal-hifi
```

```sh
set app_file ~/Applications/AppImages/OptiscalerClient.AppImage
set download_url (curl -s https://api.github.com/repos/Optiscaler-Client/Optiscaler-Client/releases/latest | string match -r 'https://[^"]+x86_64\.AppImage(?=")')
curl -fL --create-dirs -o $app_file $download_url && chmod +x $app_file

~/Applications/AppImages/OptiscalerClient.AppImage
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

uv tool install --reinstall .
cp kdiscordtrayicon.service ~/.config/systemd/user/

systemctl --user daemon-reload
systemctl --user enable --now kdiscordtrayicon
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

cp ~/.dotfiles/tail-tray-icon.svg ./icons/icon-light-on.svg

cmake -B build -DKNOTIFICATIONS_ENABLED=ON -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release
cd build
sudo make install
```

### Swap

```sh
printf '[zram0]\nzram-size = ram\ncompression-algorithm = zstd\n' | sudo tee /etc/systemd/zram-generator.conf

sudo systemctl daemon-reload
sudo systemctl restart systemd-zram-setup@zram0.service
```

### VIA

[VIA setup on fedora](https://www.reddit.com/r/Keychron/comments/1e5um1u/a_linux_user_psa/)
