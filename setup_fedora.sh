# dnf speedup
printf "[main]\nmax_parallel_downloads=15\nfastestmirror=true\ndefaultyes=true\n" | sudo tee /etc/dnf/dnf.conf

# updates firmware
fwupdmgr refresh --force
fwupdmgr get-updates
fwupdmgr update

# installs rpmfusion
sudo dnf install -y https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
sudo dnf install -y rpmfusion-free-appstream-data rpmfusion-nonfree-appstream-data

# installing packages
sudo dnf copr enable -y scottames/ghostty
sudo dnf copr enable -y atim/starship
sudo dnf copr enable -y imput/helium
sudo dnf copr enable -y claaj/typst
sudo dnf copr enable -y dejan/lazygit

# full version of ffmpeg
sudo dnf swap -y 'ffmpeg-free' 'ffmpeg' --allowerasing

# hardware video acceleration packages
sudo dnf install -y ffmpeg-libs libva libva-utils

sudo dnf install -y fish ghostty starship zoxide stow ripgrep fd fzf bat eza neovim lazygit \
                    make git gcc which flatpak fuse-libs firewalld typst rust cargo \
                    helium-bin google-noto-emoji-fonts gdouros-symbola-fonts \
                    ffmpeg-libs libva libva-utils

vendors=$(cat /sys/class/drm/card*/device/vendor)

# intel
if echo "$vendors" | grep -q "0x8086"; then
fi

# amd
if echo "$vendors" | grep -q "0x1002"; then
    sudo dnf install -y mesa-va-drivers-freeworld mesa-va-drivers-freeworld.i686
    echo 'force_drivers+=" amdgpu "' | sudo tee /etc/dracut.conf.d/amdgpu.conf
    sudo dracut -f
fi

# flathub + appimages
sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo 2> /dev/null
sudo flatpak install -y --noninteractive it.mijorus.gearlever org.localsend.localsend_app < /dev/null 2> /dev/null

# installs dotfiles
sudo chsh -s $(which fish) $USER
rm -rf ~/.dotfiles
git clone https://github.com/lomraig/dotfiles ~/.dotfiles
cd ~/.dotfiles
rm -rf ~/.config/* ~/.gitconfig
stow linux
stow shared
bat cache --build
cd ~

# localsend fix
sudo firewall-cmd --add-port=53317/tcp --permanent
sudo firewall-cmd --reload
flatpak override org.localsend.localsend_app --filesystem=home --user
