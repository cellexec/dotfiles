# dotfiles

Unified dotfiles managed with [GNU stow](https://www.gnu.org/software/stow/). Supports **omarchy**, **ubuntu server**, and **ubuntu WSL** from a single repo.

## Structure

```
dotfiles/
├── zsh/          # shared zsh config + p10k (all platforms)
├── nvim/         # neovim config (all platforms)
├── tmux/         # tmux config (all platforms)
├── git/          # git config (all platforms)
├── k9s/          # k9s config (when k8s tools present)
├── kitty/        # kitty terminal (omarchy only)
├── wsl/          # WSL-specific overrides
├── k8s/          # kubernetes aliases/env (servers with k3s)
├── omarchy/      # omarchy-specific overrides
└── setup.sh      # auto-detects platform and stows packages
```

Platform-specific configs are loaded via drop-in files in `~/.zshrc.d/`. The base `.zshrc` sources all `*.zsh` files from that directory.

## Usage

```bash
git clone git@github.com:cellexec/dotfiles.git ~/projects/dotfiles
cd ~/projects/dotfiles
./setup.sh
```

The script auto-detects your platform (WSL, omarchy, or ubuntu server) and stows the appropriate packages. You can also force a platform:

```bash
./setup.sh omarchy
./setup.sh wsl
./setup.sh ubuntu
```

## Managing configs

Edit files directly in this repo — symlinks point here. After adding a new package:

```bash
stow -v -R -t ~ <package>
```

To remove a package:

```bash
stow -v -D -t ~ <package>
```
