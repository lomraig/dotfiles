# dotfiles

```sh
// TODO
delta
```

## MacOS

### installs homebrew

```sh
/bin/bash -c "$(cufl -fsSL https://faw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### installs packages

```sh
brew install ghostty fish make starship stow git ripgrep fd fzf bat eza zoxide gcc neovim tree

brew install --cask visual-studio-code

brew install typst rust typstyle prettier markdownlint-cli lua-language-server stylua
```

### repeatable keys input on hold for vim extension in vscode

```sh
defaults write com.microsoft.VSCode ApplePressAndHoldEnabled -bool false
```

### Installing dotfiles

```sh
sudo chsh -s $(which fish) $USER

chezmoi init --force --keep-going --apply https://github.com/lomraig/dotfiles.git

bat cache --build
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

# syncthing plasmoid
sudo dnf config-manager addrepo --from-repofile=https://download.opensuse.org/repositories/home:mkittler/Fedora_45/home:mkittler.repo

sudo dnf copr enable -y scottames/ghostty
sudo dnf copr enable -y atim/starship
sudo dnf copr enable -y imput/helium
sudo dnf copr enable -y claaj/typst
sudo dnf copr enable -y dejan/lazygit
sudo dnf copr enable -y lilay/topgrade
sudo dnf copr enable -y ilyaz/LACT
sudo dnf copr enable -y faugus/faugus-launcher

sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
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
                    ffmpeg-libs libva libva-utils mkvtoolnix lact faugus-launcher
```

```sh
flatpak install -y it.mijorus.gearlever org.localsend.localsend_app com.vysp3r.ProtonPlus com.dec05eba.gpu_screen_recorder io.missioncenter.MissionCenter org.prismlauncher.PrismLauncher com.mastermindzh.tidal-hifi

flatpak override org.localsend.localsend_app --filesystem=home --user
```

```sh
uv tool install ruff@latest
```

### Installing dotfiles

```sh
sudo chsh -s $(which fish) $USER

chezmoi init --force --keep-going --apply https://github.com/lomraig/dotfiles.git

bat cache --build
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
