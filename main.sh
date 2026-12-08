#!/usr/bin/env bash
set -euo pipefail

HELIX_VERSION="25.07.1"

echo "Setting up machine"
echo ""

echo "date:"
date
echo ""

echo "pwd:"
pwd
echo ""

if [ "$(id -u)" -eq 0 ]; then
    echo "Error: this script must run as a normal user, not root (nvm will misbehave)." >&2
    exit 1
fi

echo "Updating Ubuntu"
sudo apt update
sudo apt upgrade -y

echo "Creating default directories"
mkdir -p "$HOME/Apps"
mkdir -p "$HOME/Apps/Helix"
mkdir -p "$HOME/.local/bin"
mkdir -p "$HOME/.config/helix"

echo "Installing applications"

echo "--- dev tools"
sudo apt install -y build-essential cmake make pkg-config gdb git curl wget

echo "--- fortran"
sudo apt install -y gfortran

echo "--- netcdf"
sudo apt install -y libnetcdf-dev libnetcdff-dev netcdf-bin nco cdo hdf5-tools

echo "--- nvm"
curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
export NVM_DIR="$HOME/.nvm"
\. "$NVM_DIR/nvm.sh"

echo "--- node"
nvm install --lts

echo "--- copilot"
npm install -g @github/copilot

echo "--- helix"
HX_DIR="$HOME/Apps/Helix/helix-$HELIX_VERSION-x86_64-linux"
TARBALL="helix-$HELIX_VERSION-x86_64-linux.tar.xz"
wget -q "https://github.com/helix-editor/helix/releases/download/$HELIX_VERSION/$TARBALL" -O "$HOME/Apps/Helix/$TARBALL"
tar -xf "$HOME/Apps/Helix/$TARBALL" -C "$HOME/Apps/Helix"
rm "$HOME/Apps/Helix/$TARBALL"
ln -sf "$HX_DIR/hx" "$HOME/.local/bin/hx"
ln -sfn "$HX_DIR/runtime" "$HOME/.config/helix/runtime"
echo "theme = 'dark_plus'" > "$HOME/.config/helix/config.toml"

export PATH="$HOME/.local/bin:$PATH"

echo "Setting up dotfiles"
DOTFILES="$HOME/agent-based-development/dotfiles"
mv "$HOME/.bashrc" "$HOME/.bashrc.orig"
ln -s "$DOTFILES/bashrc" "$HOME/.bashrc"
ln -s "$DOTFILES/bash_aliases" "$HOME/.bash_aliases"
ln -s "$DOTFILES/inputrc" "$HOME/.inputrc"

echo ""
echo "Setup complete."
command -v hx && hx --version
command -v npm && npm --version
