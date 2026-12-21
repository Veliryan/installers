#!/usr/bin/env bash

is_available(){
    if command -v $1 >/dev/null 2>&1; then
        return 0
    else
        return 1
    fi
}

do_countdown(){
    for i in $(seq $1 -1 1); do
        printf "%d " $i
        sleep 1
    done
    echo "comencing..."
}

# --- --- --- ---
echo "Updating System..."
sudo pacman -Syu --noconfirm

echo "This installer is meant for an archlinux System with an Nvidia GPU."
read -p "Are you on an archlinux System with a Nvidia GPU. [Y/n]" answer

case "$answer" in
    y|Y)
        echo "Proceeding with the installation..."
        ;;
    *)
        echo "Exiting..."
        exit
        ;;
esac


echo "HINT: If you want to setup Secure Boot, make sure it's disabled, you are in setup Mode and Key preservation is disabled."
read -p "Would you like to setup Secure Boot?. [Y/n]" sb_answer

case "$sb_answer" in
    y|Y)
        sudo pacman -S --needed --noconfirm sbctl
        sudo sbctl create-keys
        sudo sbctl verify | while read -r prefix current postfix; do
            if [[ $current == /boot/* ]]; then
                sudo sbctl sign -s $current
            fi
        done
        sudo sbctl verify
        echo "If there is something wrong with the signed paths, use ctrl+c to stop them from enrolling."
        do_countdown 5
        sudo sbctl enroll-keys -m
        ;;

    *)
        echo ""
        ;;
esac

if ! is_available pacman; then
    echo "pacman is not available. Plese make sure your archlinux System is setup correctly."
    echo "Exiting..."
    exit
else
    echo "✅ pacman"
fi

if ! is_available paru; then
    echo "paru not available, installing now..."
    sudo pacman -S --needed --noconfirm base base-devel git rust
    git clone https://aur.archlinux.org/paru.git
    cd paru
    makepkg -si
    cd ..
    rm -rf paru
fi

if ! is_available paru; then
    echo "paru still not available, something must have happend."
    echo "Exiting..."
    exit
else
    echo "✅ paru"
fi

echo "All package managers are found."

# --- --- --- ---

nvidia_drivers=("nvidia-open" "nvidia-utils")
gaming_packages=("vesktop-bin" "steam" "lib32-nvidia-utils" "vulkan-icd-loader" "lib32-vulkan-icd-loader" "gamemode" "lib32-gamemode" "gamescope" "mangohud" "lib32-mangohud" "goverlay" "protonup-qt-bin")

packages=("sbctl" "pacman-contrib" "wl-clipboard" "hyprland" "noctalia" "greetd-tuigreet" "xdg-user-dirs" "xdg-utils" "git" "github-cli" "openssh" "fd" "fzf" "ripgrep" "zip" "unzip" "7zip" "brightnessctl" "ddcutil" "playerctl" "yt-dlp" "mpv" "mpv-mpris" "jq" "curl" "netcat" "go" "npm" "neovim" "tmux" "ghostty" "firefox" "thunar" "thunar-archive-plugin" "thunar-media-tags-plugin" "zed" "xdg-desktop-portal" "xdg-desktop-portal-hyprland" "gnome-disk-utility")

echo ""
echo "The Following Packages will be installed: "
echo "Nvidia Drivers: ${nvidia_drivers[*]}"
echo "Base Packages: ${packages[*]}"
echo "Gaming Packages: ${gaming_packages[*]}"
echo "--- --- --- ---"

echo "If you do not wish to commence, please exit using: ctrl+c"
do_countdown 10
paru -S --needed --noconfirm ${nvidia_drivers[*]} ${packages[*]} ${gaming_packages[@]}
echo ""

# --- --- --- ---

mkdir -p $HOME/.config

echo ""
echo "Cloning some Configurations"
if [[ ! -d $HOME/.config/hypr ]]; then
    git clone https://github.com/Veliryan/hypr $HOME/.config/hypr
fi
if [[ ! -d $HOME/.config/nvim ]]; then
    git clone https://github.com/Veliryan/nvim $HOME/.config/nvim
fi
if [[ ! -d $HOME/.config/tmux ]]; then
    git clone https://github.com/Veliryan/tmux $HOME/.config/tmux
fi

# --- --- --- ---

clear
echo "############################################################################################"
echo "NOTICE: Installation is finished but there are still steps left for your full configuration:"
echo "  - Configure your greeter. By Default it is tuigreet (/etc/greetd/config.toml)"
echo "    - Once configured do enable it via 'sudo systemctl enable greetd'"
echo "  - Configure Noctalia."
echo "  - Start neovim a few times and let it install all the plugins."
echo "  - Configure Goverlay"
