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


## Arch Setup

```sh
curl -fsSL https://raw.githubusercontent.com/lomraig/dotfiles/refs/heads/main/arch_setup.sh | bash
```
