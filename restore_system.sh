#!/bin/bash

echo "--- Pop!_OS Restoration Script ---"

# 1. Restore Repos (Optional/Manual check recommended)
echo "Manual step: Review external_repos.txt and re-add them if needed."
echo "Pop!_OS might have different repository requirements than Debian."

# 2. Install APT Packages
if [ -f "manually_installed_apt.txt" ]; then
    echo "Installing APT packages..."
    sudo apt update
    # Note: Some packages might not exist in Pop!_OS repos, xargs will handle it or fail gracefully
    cat manually_installed_apt.txt | xargs sudo apt install -y
fi

# 3. Restore GNOME Settings
if [ -f "gnome_settings.dconf" ]; then
    echo "Restoring GNOME settings..."
    dconf load / < gnome_settings.dconf
fi

# 4. Restore Fonts
if [ -f "local_fonts.tar.gz" ]; then
    echo "Restoring local fonts..."
    mkdir -p "$HOME/.local/share/fonts"
    tar -xzf local_fonts.tar.gz -C "$HOME/.local/share/fonts"
    fc-cache -f -v
fi

# 5. Restore Config
if [ -f "user_config.tar.gz" ]; then
    echo "Restoring ~/.config..."
    tar -xzf user_config.tar.gz -C "$HOME"
fi

if [ -f "ssh_gnupg.tar.gz" ]; then
    echo "Restoring .ssh and .gnupg..."
    tar -xzf ssh_gnupg.tar.gz -C "$HOME"
    chmod 700 "$HOME/.ssh" "$HOME/.gnupg" 2>/dev/null
    chmod 600 "$HOME/.ssh/*" 2>/dev/null
    chmod 644 "$HOME/.ssh/*.pub" 2>/dev/null
fi

if [ -f "shell_rcs.tar.gz" ]; then
    echo "Restoring shell rc files..."
    tar -xzf shell_rcs.tar.gz -C "$HOME"
fi

# 6. Restore Flatpaks
if [ -f "installed_flatpaks.txt" ]; then
    echo "Restoring Flatpaks..."
    xargs flatpak install -y < installed_flatpaks.txt
fi

echo "Restoration complete! Please restart your session."
