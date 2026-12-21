{
  pkgs,
  inputs,
  ...
}:

{
  imports = [ inputs.degoog.nixosModules.default ];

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
  system.stateVersion = "26.11"; # Did you read the comment?

  boot.kernelPackages = pkgs.linuxPackages_latest;
  networking.hostName = "laptop";

  services = {

    power-profiles-daemon.enable = false;

    tlp = {
      enable = true;
      settings = {
        CPU_SCALING_GOVERNOR_ON_AC = "performance";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

        CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
        CPU_ENERGY_PERF_POLICY_ON_AC = "performance";

        CPU_MIN_PERF_ON_AC = 0;
        CPU_MAX_PERF_ON_AC = 100;
        CPU_MIN_PERF_ON_BAT = 0;
        CPU_MAX_PERF_ON_BAT = 80;

        # Optional helps save long term battery health
        START_CHARGE_THRESH_BAT0 = 40; # 40 and below it starts to charge
        STOP_CHARGE_THRESH_BAT0 = 80; # 80 and above it stops charging
      };
    };

    degoog = {
      enable = true;
      configurePostgres = true;

      environment = {
        # DEGOOG_UNIX_SOCKET = "/var/run/degoog/degoog.sock";
        # Other environment variables can be found at https://degoog-org.github.io/docs/environment-variables.html
        DEGOOG_SETTINGS_PASSWORDS = "Yurkzerk52?!";
        DEGOOG_PUBLIC_INSTANCE = false; # Désactive le mode public
      };

      # Other option definitions can be found at https://github.com/degoog-org/degoog/blob/main/third-party/nix/module.nix
    };

  };
}
