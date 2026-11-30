#!/bin/sh
set -e
# Final setup stage.

# Checking to see if we're running as root.
if [ "$(id -u)" -ne 0 ]; then
	echo "Please run this setup script as root via 'su'! Thanks."
	exit
fi

# Use logname instead of $USER to get the actual invoking user when run as root.
logged_in_user=$(logname)

cd Dotfiles/ || exit

# Export options to system and user profile files.
for profile in /etc/profile /home/$logged_in_user/.profile /usr/share/skel/dot.profile; do
	sed -i '' 's/EDITOR=vim/EDITOR=hx/g' "$profile"
	echo "" >>"$profile"
	echo "QT_QPA_PLATFORMTHEME=qt5ct;  export QT_QPA_PLATFORMTHEME" >>"$profile"
done

# Copy over zsh config.
cp -v .zshrc /home/"$logged_in_user"
cp -v .zshrc /usr/share/skel/dot.zshrc
chmod go+r /usr/share/skel/dot.zshrc
cp -v /usr/share/skel/dot.zshrc /root/.zshrc
chown "$logged_in_user":"$logged_in_user" /home/"$logged_in_user"/.zshrc

# Copy over fastfetch config.
mkdir -p /home/"$logged_in_user"/.config/fastfetch
cp -v config/fastfetch/config.jsonc /home/"$logged_in_user"/.config/fastfetch
mkdir -p /root/.config/fastfetch
cp -v config/fastfetch/config.jsonc /root/.config/fastfetch
mkdir -p /usr/share/skel/dot.config/fastfetch
chmod 755 /usr/share/skel/dot.config/fastfetch
cp -v config/fastfetch/config.jsonc /usr/share/skel/dot.config/fastfetch
chmod go+r /usr/share/skel/dot.config/fastfetch
chown -R "$logged_in_user":"$logged_in_user" /home/"$logged_in_user"/.config/fastfetch

cd /home/"$logged_in_user"/freebsd-stuff || exit

# Change shell to zsh.
chsh -s /usr/local/bin/zsh "$logged_in_user"

# Get "zsh-autosuggestions" Oh My Zsh plugin and "zsh-fast-syntax-highlighting" Zsh plugin.
ZSH_CUSTOM=/usr/local/share/ohmyzsh/custom
git clone https://github.com/zsh-users/zsh-autosuggestions.git ${ZSH_CUSTOM}/plugins/zsh-autosuggestions
chmod 755 ${ZSH_CUSTOM}/plugins/zsh-autosuggestions
chmod 755 ${ZSH_CUSTOM}/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
chmod 755 ${ZSH_CUSTOM}/plugins/zsh-autosuggestions/zsh-autosuggestions.plugin.zsh
unset ZSH_CUSTOM

read -rp "Installing Zsh syntax highlighting plugin... do you want the FreeBSD binary packge or the ports tree port? (pkg/port) " zsh_resp
if [ "$zsh_resp" = pkg ]; then
	pkg install -y zsh-fast-syntax-highlighting
elif [ "$zsh_resp" = port ]; then
	cd /usr/ports/shells/zsh-fast-syntax-highlighting && make install clean
fi
chmod 755 /usr/local/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
echo "source /usr/local/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh" >>/home/"$logged_in_user"/.zshrc
echo "source /usr/local/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh" >>"$HOME"/.zshrc
echo "source /usr/local/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh" >>/usr/share/skel/dot.zshrc

cd /home/"$logged_in_user"/freebsd-stuff || exit

# Copy over lsd config.
mkdir -p /home/"$logged_in_user"/.config/lsd
cp -v /home/"$logged_in_user"/freebsd-stuff/Dotfiles/config/lsd/config.yaml /home/"$logged_in_user"/.config/lsd
mkdir -p /root/.config/lsd
cp -v /home/"$logged_in_user"/freebsd-stuff/Dotfiles/config/lsd/config.yaml /root/.config/lsd
mkdir -p /usr/share/skel/dot.config/lsd && chmod 755 /usr/share/skel/dot.config/lsd
cp -v /home/"$logged_in_user"/freebsd-stuff/Dotfiles/config/lsd/config.yaml /usr/share/skel/dot.config/lsd
chmod go+r /usr/share/skel/dot.config/lsd && chown -R "$logged_in_user":"$logged_in_user" /home/"$logged_in_user"/.config/lsd

# Copy over custom Oh My Zsh theme.
cp -v /home/"$logged_in_user"/freebsd-stuff/jpassarelli.zsh-theme /usr/local/share/ohmyzsh/custom/themes
chmod go+r /usr/local/share/ohmyzsh/custom/themes/jpassarelli.zsh-theme

# Change root shell to use "zsh" instead of "csh."
chsh -s /usr/local/bin/zsh root

# Configure bat, a nicer and prettier cat clone.
mkdir -pv /usr/local/etc/bat && chmod 755 /usr/local/etc/bat
cp -v "$PWD"/Dotfiles/config/bat/config /usr/local/etc/bat/config
chmod go+r /usr/local/etc/bat/config
mkdir -pv /usr/local/etc/bat/themes && chmod 755 /usr/local/etc/bat/themes
wget -P /usr/local/etc/bat/themes https://github.com/catppuccin/bat/raw/main/themes/Catppuccin%20Mocha.tmTheme
chmod go+r /usr/local/etc/bat/themes/Catppuccin\ Mocha.tmTheme
bat cache --build
echo "Bat syntax highlighter has been configured with the 'Catppuccin Mocha' theme for both your user and root."

# Configure Helix text editor.
mkdir -p /usr/share/skel/dot.config/helix && chmood 755 /usr/share/skel/dot.config/helix
cp -rv /home/"$logged_in_user"/freebsd-stuff/Dotfiles/config/helix/*.toml /usr/share/skel/dot.config/helix
chmod go+r /usr/share/skel/dot.config/helix/*.toml
mkdir -p /root/.config/helix
cp -rv /usr/share/skel/dot.config/helix/*.toml /root/.config/helix
mkdir /home/"$logged_in_user"/.config/helix
cp -rv /home/"$logged_in_user"/freebsd-stuff/Dotfiles/config/helix/*.toml /home/"$logged_in_user"/.config/helix
chown -R "$logged_in_user":"$logged_in_user" /home/"$logged_in_user"/.config/helix

# Configure kitty.
mkdir -p /usr/share/skel/dot.config/kitty && chmod 755 /usr/share/skel/dot.config/kitty
cp -rv /home/"$logged_in_user"/freebsd-stuff/Dotfiles/config/kitty/*.conf /usr/share/skel/dot.config/kitty
chmod go+r /usr/share/skel/dot.config/kitty
mkdir -p /root/.config/kitty
cp -rv /usr/share/skel/dot.config/kitty/*.conf /root/.config/kitty
mkdir /home/"$logged_in_user"/.config/kitty
cp -rv /home/"$logged_in_user"/freebsd-stuff/Dotfiles/config/kitty/*.conf /home/"$logged_in_user"/.config/kitty/*.conf
chown -R "$logged_in_user":"$logged_in_user" /home/"$logged_in_user"/.config/kitty
