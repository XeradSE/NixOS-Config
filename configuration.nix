# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  pkgs,
  inputs,
  ...
}:
let
  antigravity-cli = pkgs.stdenv.mkDerivation {
    pname = "antigravity-cli";
    version = "latest";

    # Remplace par fetchurl + dontUnpack = true si ce n'est pas une archive
    src = pkgs.fetchzip {
      url = "https://antigravity-cli-auto-updater-974169037036.us-central1.run.app";
      hash = pkgs.lib.fakeHash;
    };

    installPhase = ''
      mkdir -p $out/bin
      # Adapte le nom du binaire extrait (souvent 'agy' ou 'antigravity')
      cp agy $out/bin/
      chmod +x $out/bin/agy
    '';
  };
in
{
  imports = [
    inputs.skwd-wall.nixosModules.default
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Et dans ton gestionnaire de fenêtres / autostart de Hyprland, lance-le :
  # exec-once = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1"
  # Use latest kernel.
  # boot.kernelPackages = pkgs.linuxPackages_latest;

  # networking.hostName = "nixos"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.

  networking = {
    wireless = {
      iwd = {
        enable = true;
      };
    };
    networkmanager = {
      enable = true;
      wifi = {
        backend = "iwd";
      };
    };
  };

  # Set your time zone.
  time.timeZone = "Europe/Paris";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  i18n.defaultLocale = "fr_FR.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "fr";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  console.keyMap = "fr";

  # Enable the X11 windowing system.
  # services.xserver.enable = true;

  # Configure keymap in X11

  services = {
    xserver.xkb.layout = "fr";
    udisks2.enable = true;

    # Réseau et Connectivité
    tailscale.enable = true;
    # services.blueman.enable = true; # Interface graphique pour le Bluetooth

    # Impression
    printing = {
      enable = true;
      drivers = with pkgs; [
        hplip
        brlaser
      ]; # brlaser couvre les modèles Brother HL
    };

    # Indispensable pour détecter automatiquement l'imprimante sur le réseau Wi-Fi
    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };

    # Audio (Pipewire remplace PulseAudio et ALSA)
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    # Divers
    flatpak = {
      enable = true;

      # On s'assure que le dépôt officiel Flathub est bien présent
      remotes = [
        {
          name = "flathub";
          location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
        }
      ];

      # Ta liste d'applications déclaratives (utilise l'ID complet)
      packages = [
        "com.github.tchx84.Flatseal"
        "org.jdownloader.JDownloader"
        {
          appId = "ai.storyteller.artcraft-launcher";
          bundle = "${pkgs.fetchurl {
            url = "https://github.com/storytold/craft-launcher/releases/download/v0.20.9/artcraft-launcher-0.20.9-linux-x86_64.flatpak";
            sha256 = "0pxxi84v6s9a39y84y27a6bsvvmng28fkdbdw167lvrqb5cy9p7c";
          }}";
          sha256 = "0pxxi84v6s9a39y84y27a6bsvvmng28fkdbdw167lvrqb5cy9p7c";
        }
        "moe.launcher.an-anime-game-launcher"
      ];

      # Bonus : mettre à jour les Flatpaks automatiquement en tâche de fond
      update.auto = {
        enable = true;
        onCalendar = "weekly";
      };
    };

    gvfs.enable = true; # Pour la corbeille et le montage USB

    sunshine = {
      enable = true;
      autoStart = false; # On laisse ton hyprland.lua s'en charger pour le moment
      capSysAdmin = true; # C'est LA ligne magique qui autorise la capture KMS silencieuse
      openFirewall = true; # Ouvre automatiquement les ports pour Moonlight
    };

    skwd-deck = {
      enable = true;
    };

  };

  security.rtkit.enable = true;
  hardware.bluetooth.enable = true;

  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR
  # services.pipewire = {
  #   enable = true;
  #   pulse.enable = true;
  # };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.xerad = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "vboxusers"
    ]; # Enable ‘sudo’ for the user.
    packages = with pkgs; [
      tree
    ];
    shell = pkgs.zsh;
  };

  # programs.firefox.enable = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  # environment.systemPackages = with pkgs; [
  #   vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  #   wget
  # ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

  nixpkgs.config.allowUnfree = true;

  # ==========================================
  # 1. SERVICES ET MODULES (Remplace les paquets isolés)
  # ==========================================

  programs = {

    # Environnement de bureau et Portails
    hyprland.enable = true;

    # Gaming (Steam installe automatiquement les lib32, Proton, et Gamescope)
    # nixpkgs.overlays = [ inputs.millennium.overlays.default ];
    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      package = pkgs.millennium-steam;
      gamescopeSession.enable = true;
    };
    gamemode.enable = true;

    # Shells
    zsh.enable = true;
    # programs.fish.enable = true; # Si tu utilises fish en alternative

    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        glibc
        libusb1
        libGLX
        harfbuzz
        fribidi
        fontconfig
        freetype
        libx11
        libdrm
        e2fsprogs
        libxcb
        alsa-lib
        stdenv.cc.cc.lib
        zlib
        libusb1
        libglvnd
        vulkan-loader
        libdrm
        alsa-lib
        harfbuzz
        fribidi
        fontconfig
        freetype
        e2fsprogs
        gmp
        libgpg-error
        wayland
        libxkbcommon
        libpulseaudio
      ];
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    ssh.startAgent = true;

  };

  # Virtualisation
  virtualisation.virtualbox.host.enable = true;
  users.extraGroups.vboxusers.members = [ "xerad" ];

  # virtualisation.waydroid.enable = true;
  # Newer kernel versions may need
  # virtualisation.waydroid.package = pkgs.waydroid-nftables;

  # virtualisation.libvirtd.enable = true;
  # programs.virt-manager.enable = true;

  virtualisation.docker.enable = true;

  # ==========================================
  # 2. POLICES D'ÉCRITURE
  # ==========================================
  fonts.packages = with pkgs; [
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
    nerd-fonts.caskaydia-cove
  ];

  # ==========================================
  # 3. PAQUETS SYSTÈME GLOBAUX
  # ==========================================
  environment.systemPackages = with pkgs; [
    # ----------------------------------------
    # Terminal & Utilitaires CLI
    wget
    fd
    fzf
    ripgrep
    jq
    zoxide
    btop
    fastfetch
    p7zip
    unrar
    eza # eza remplace avantageusement ls
    wl-clipboard
    xdotool
    ydotool
    yad
    kitty
    yazi
    nano
    bluetui
    playerctl
    rclone
    psmisc
    zzz
    polkit_gnome
    brightnessctl
    wiremix
    coreutils
    findutils
    ffmpeg

    # ----------------------------------------
    # Environnement Hyprland (Modules)
    mako # Notifications
    wofi # Lanceur d'applications
    grim
    slurp
    swappy # Capture d'écran (remplace xorg-tools)
    quickshell
    oh-my-zsh
    moonlight-qt
    system-config-printer

    # ----------------------------------------
    # Développement & Outils
    neovim
    git
    gh
    glab
    python313
    clang
    cmake
    gnumake
    protege
    antigravity-cli

    # ----------------------------------------
    # Gaming (Steam)
    # En gros ce sont les dependancies pour steamtinkerlaunch d'après ProtonPlus
    # Il existe un paquet mais je ne sais pas le faire fonctionner avec steam seul
    unzip
    xprop
    xrandr
    xxd
    xwininfo
    # En fait je vais utiliser le paquet nix -- Plus si sur ? Tester juste avec ProntonPlus
    steamtinkerlaunch
    cabextract
    protontricks # winetricks for Steam

    # ----------------------------------------
    # Gaming (Hors Steam)
    lutris
    heroic
    prismlauncher # minecraft
    wineWow64Packages.staging # Wine avec support 32/64 bits
    winetricks
    protonplus
    azahar

    # ----------------------------------------
    # Bureautique & Utilitaires GUI
    vivaldi
    localsend
    qbittorrent
    megabasterd
    obs-studio
    numworks-epsilon
    discord
    telegram-desktop
    whatsie
    obsidian

    # ----------------------------------------
    # Multimédia
    mpv
    imagemagick
    cava
    deezer-enhanced
    ruffle
  ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
    ];
  };

  environment.variables = {
    QT_QPA_PLATFORM = "wayland";
    TERMINAL = "kitty";
  };

}
