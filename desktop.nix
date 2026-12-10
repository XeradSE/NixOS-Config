{
  config,
  pkgs,
  inputs,
  ...
}:

{

  imports = [ inputs.degoog.nixosModules.default ];

  # boot.kernelPackages = pkgs.linuxPackages_zen;
  boot.kernelPackages = pkgs.linuxPackages_6_12;

  # Connecte l'utilisateur xerad automatiquement sur le TTY1
  services = {
    getty = {
      autologinUser = "xerad";
    };
    xserver = {
      videoDrivers = [ "nvidia" ];
    };
    degoog = {
      enable = true;
      configurePostgres = true;

      environment = {
        # DEGOOG_UNIX_SOCKET = "/var/run/degoog/degoog.sock";
        # Other environment variables can be found at https://degoog-org.github.io/docs/environment-variables.html
        DEGOOG_SETTINGS_PASSWORDS = "2017";
        DEGOOG_PUBLIC_INSTANCE = false; # Désactive le mode public
      };

      # Other option definitions can be found at https://github.com/degoog-org/degoog/blob/main/third-party/nix/module.nix
    };
  };

  networking.hostName = "desktop";

  # On ajoute de la configuration Home Manager exclusive à cette machine
  home-manager.users.xerad = {
    programs.zsh.shellAliases = {
      poweroff = "echo '⚠️  ATTENTION : Tu vas ÉTEINDRE le serveur. Es-tu sûr ? (y/N)' && read -r ans && [ \"\$ans\" = 'y' ] && sudo systemctl poweroff";
      shutdown = "echo '⚠️  ATTENTION : Tu vas ÉTEINDRE le serveur. Es-tu sûr ? (y/N)' && read -r ans && [ \"\$ans\" = 'y' ] && sudo systemctl poweroff";
    };
  };

  # Désactive le Wi-Fi powersave (crée le fichier conf.d avec la valeur 2)
  networking.networkmanager.wifi.powersave = false;

  # Sécurités anti-sommeil pour le streaming Sunshine (équivalent à systemctl mask)

  systemd = {
    targets = {
      sleep.enable = false;
      suspend.enable = false;
      hibernate.enable = false;
      hybrid-sleep.enable = false;
    };
  };

  hardware.nvidia = {
    modesetting.enable = true;
    open = false; # Utilise les pilotes propriétaires fermés
    nvidiaSettings = true;
    # "production" est plus stable, "beta" est parfois nécessaire pour les cartes très récentes
    package = config.boot.kernelPackages.nvidiaPackages.production;
  };

}
