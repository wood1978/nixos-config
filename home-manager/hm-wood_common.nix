{ config, pkgs, ... } : {
	imports = [
		./develop/neovim
		./develop/stm32cubeide
	];

	# home.file.".config/i3/wallpaper.jpg".source = ./wallpaper.jpg;

	# home.file.".config/i3/scripts" = {
	#	 source = ./scripts;
	#	 recursive = true;	 # 递归整个文件夹
	#	 executable = true;	# 将其中所有文件添加「执行」权限
	# };

	# home.file.".xxx".text = ''
	#	xxx
	# '';

	xresources.properties = {
		"Xcursor.size" = 48;
		"Xft.dpi" = 96;
	};

	home.packages = with pkgs; [
		#neofetch
		#nnn # terminal file manager
		screen
		terminator
		#notepadqq
		qalculate-qt
		keepassxc
		google-chrome
		libreoffice-qt
		#citrix_workspace
		appimage-run
		rclone
		fastfetch
		synergy

		# Social
		wechat
		telegram-desktop

		# 3D printer
		prusa-slicer

		# multimedia
		#vdhcoapp
		# * User-wide install:
		#     Need run "path/of/vdhcoapp install --user" for each user setup environment
		# * System-wide install:
		#     Need run "path/of/vdhcoapp install --system" setup environment
		mpv
		smplayer
		shotcut
		kdePackages.kdenlive

		# Editer
		obsidian
		notepad-next

		# driver
		nextcloud-client

		# graphics
		drawio
		freecad
		gimp
		kdePackages.kolourpaint
		imagemagick

		# EDA-tools
		kicad

		# AI
		codex

		# develop
		gnumake
		meld
		arduino-ide
		vscodium
		git-credential-manager

		# Rust
		cargo
		rustc

		# Python
		python313
		python313Packages.pip
		python313Packages.gitpython

		# archives
		zip
		xz
		unzip
		p7zip

		# utils
		ripgrep # recursively searches directories for a regex pattern
		#jq # A lightweight and flexible command-line JSON processor
		#yq-go # yaml processor https://github.com/mikefarah/yq
		eza # A modern replacement for ‘ls’
		fzf # A command-line fuzzy finder
		kdePackages.filelight

		# networking tools
		net-tools
		mtr # A network diagnostic tool
		iperf3
		dnsutils # `dig` + `nslookup`
		ldns # replacement of `dig`, it provide the command `drill`
		aria2 # A lightweight multi-protocol & multi-source command-line download utility
		socat # replacement of openbsd-netcat
		nmap # A utility for network discovery and security auditing
		ipcalc	# it is a calculator for the IPv4/v6 addresses
		persepolis # A download manager written in Python
		remmina
		filezilla
		wget
		wireshark
		rustdesk

		# game
		steam

		# misc
		file
		which
		tree
		gnused
		gnutar
		gawk
		zstd
		gnupg

		# nix related
		#
		# it provides the command `nom` works just like `nix`
		# with more details log output
		nix-output-monitor

		# productivity
		#hugo # static site generator
		#glow # markdown previewer in terminal

		btop	# replacement of htop/nmon
		htop
		iotop # io monitoring
		iftop # network monitoring

		# system call monitoring
		strace # system call monitoring
		ltrace # library call monitoring
		lsof # list open files

		# system tools
		sysstat
		lm_sensors # for `sensors` command
		ethtool
		pciutils # lspci
		usbutils # lsusb
		kdePackages.filelight
		deskflow
	];

	programs.git = {
		enable = true;
		settings.aliases = {
			s = "status";
			co = "checkout";
			cob = "checkout -b";
			del = "branch -D";
			br = "branch --format='%(HEAD) %(color:yellow)%(refname:short)%(color:reset) - %(contents:subject) %(color:green)(%(committerdate:relative)) [%(authorname)]' --sort=-committerdate";
			save = "!git add -A && git commit -m 'chore: commit save point";
			undo = "reset HEAD~1 --mixed";
			res = "!git reset --hard";
			done = "!git push origin HEAD";
			l = "!git log --pretty=format:\"%C(magenta)%h%Creset -%C(red)%d%Creset %s %C(dim green)(%cr) [%an]\" --abbrev-commit -30";
			ls = "log --graph --pretty=format:\"%h <%an> %ar %s\"";
		};
	};

	programs.bash = {
		enable = true;
		enableCompletion = true;
		bashrcExtra = ''
			export PATH="$PATH:$HOME/bin:$HOME/.local/bin:$HOME/go/bin:$HOME/Nextcloud/WoodHome/Script"
		'';

		shellAliases = {
			k = "kubectl";
			urldecode = "python3 -c 'import sys, urllib.parse as ul; print(ul.unquote_plus(sys.stdin.read()))'";
			urlencode = "python3 -c 'import sys, urllib.parse as ul; print(ul.quote_plus(sys.stdin.read()))'";
		};
	};

	# each time switch chaek
	home.activation = {
		lxqtScreensaverFix = config.lib.dag.entryAfter [ "writeBoundary" ] ''
		LXQT_CONF="$HOME/.config/lxqt/lxqt.conf"
	
		mkdir -p "$(dirname "$LXQT_CONF")"

		if [ ! -f "$LXQT_CONF" ]; then
			echo -e "[Screensaver]\nlock_command=xscreensaver-command -lock" > "$LXQT_CONF"
		else
			if grep -q "\[Screensaver\]" "$LXQT_CONF"; then
				if ! grep -q "lock_command=xscreensaver-command -lock" "$LXQT_CONF"; then
					sed -i '/lock_command=/d' "$LXQT_CONF"
					sed -i '/\[Screensaver\]/a lock_command=xscreensaver-command -lock' "$LXQT_CONF"
				fi
			else
				echo -e "\n[Screensaver]\nlock_command=xscreensaver-command -lock" >> "$LXQT_CONF"
			fi
		fi
		'';
	};

	# This value determines the Home Manager release that your
	# configuration is compatible with. This helps avoid breakage
	# when a new Home Manager release introduces backwards
	# incompatible changes.
	#
	# You can update Home Manager without changing this value. See
	# the Home Manager release notes for a list of state version
	# changes in each release.
	home.stateVersion = "26.05";

	# Let Home Manager install and manage itself.
	programs.home-manager.enable = true;
}
