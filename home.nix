{ pkgs, ... }:

{
  home = {
    # Remplace par ton nom d'utilisateur et ton dossier personnel
    username = "xerad";
    homeDirectory = "/home/xerad";

    # C'est ici la magie ! On lie tes dossiers locaux vers ~/.config
    file = {
      # Exemple pour Neovim :
      ".config/nvim" = {
        source = ./dotfiles/nvim;
        recursive = true;
      };

      # Exemple pour Hyprland :
      ".config/hypr".source = ./dotfiles/hypr;

      ".config/kitty".source = ./dotfiles/kitty;
      ".config/mako".source = ./dotfiles/mako;
      ".config/wofi".source = ./dotfiles/wofi;
      ".config/quickshell".source = ./dotfiles/quickshell;
      ".config/btop".source = ./dotfiles/btop;
      ".config/yazi".source = ./dotfiles/yazi;
      ".config/nixpkgs".source = ./dotfiles/nixpkgs;
      "Pictures/Wallpapers" = {
        source = ./dotfiles/wallpapers;
        recursive = true; # Le dossier n'est plus en lecteur seul, peut être utilisé pour des tests de fonds d'écrans ou autres
      };
    };

    # Tu pourras aussi installer des paquets spécifiques à ton utilisateur ici plus tard
    packages = with pkgs; [
      # htop
      # ripgrep
      xdg-utils
    ];

    # Ne change pas cette version, elle indique avec quelle version de HM tu as commencé
    stateVersion = "26.05";

    # 2. Configuration du Curseur (Souris)
    pointerCursor = {
      name = "Vimix-cursors"; # Le nom du dossier généré par le thème
      package = pkgs.vimix-cursors;
      size = 24;

      # Home Manager va automatiquement exporter XCURSOR_THEME et XCURSOR_SIZE
      gtk.enable = true;
      x11.enable = true;
    };

  };

  programs = {

    home-manager.enable = true;

    # 1. Le cœur de Zsh
    zsh = {
      enable = true;
      enableCompletion = true;

      # On active les plugins classiques d'un simple clic
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      shellAliases = {
      };

      # On garde juste l'auto-démarrage pour ton fixe
      loginExtra = ''
        if [ -z "$DISPLAY" ] && [ "$XDG_VTNR" = 1 ]; then
          exec start-hyprland
        fi
      '';
    };

    zsh.oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
    };

    # 2. Les outils qui s'intègrent tout seuls à Zsh
    # Plus besoin de rajouter des 'eval "$(zoxide init zsh)"' !
    zoxide.enable = true;
    fzf.enable = true;

    # 3. Un prompt moderne et ultra rapide (au lieu de bricoler ton propre thème)
    starship = {
      enable = true;
      # enableZshIntegration = true; (activé par défaut)
    };

    git = {
      enable = true;
      settings = {
        user = {
          name = "Kylian Betuel";
          email = "betuelkylian17@gmail.com";
        };
        credential."https://github.com" = {
          helper = "!gh auth git-credential";
        };
      };
    };

    neovim = {
      enable = true;
      extraPackages = with pkgs; [
        imagemagick
        ghostscript
        markdownlint-cli2 # Linter
        clang-tools
        luajit
        cmake-language-server
        nixd # LSP
        nixfmt # Formatteur -> Youpi !
        statix # linter -> Un analyseur de code spécifique au langage Nix. Son rôle est de lire tes fichiers .nix et de te signaler si tu utilises des "anti-patterns" (des mauvaises pratiques) pour te suggérer une syntaxe plus propre et plus moderne.
        vscode-langservers-extracted # Un gros paquet générique fourni par Microsoft qui inclut le LSP pour JSON, mais aussi HTML, CSS et ESLint
        marksman # LSP
        pyright # LSP
        ruff # Formatteur python
        vtsls # LSP Type/JavaScript
        nodejs_26
        bash-language-server
        lua-language-server
      ];
      extraLuaPackages =
        luaPkgs: with luaPkgs; [
          magick
        ];
    };

  };

  gtk = {
    enable = true;

    theme = {
      # Le nom exact tel qu'il apparaît dans le système
      name = "Breeze";
      # Le paquet NixOS correspondant
      package = pkgs.kdePackages.breeze-gtk;
    };

    iconTheme = {
      name = "candy-icons";
      package = pkgs.candy-icons;
    };
  };

  xdg = {
    enable = true;

    desktopEntries = {
      mpv-kitty = {
        name = "mpv (kitty)";
        exec = "kitty mpv --keep-open %f";
        terminal = false;
        noDisplay = true;
      };
    };

    mimeApps = {
      enable = true;

      # Définir les applications par défaut
      defaultApplications = {
        "x-scheme-handler/http" = "vivaldi-stable.desktop";
        "x-scheme-handler/https" = "vivaldi-stable.desktop";
        "text/html" = "vivaldi-stable.desktop";
        "image/png" = "mpv-kitty.desktop";
        "image/jpeg" = "mpv-kitty.desktop";
        "image/webp" = "mpv-kitty.desktop";
        "image/gif" = "mpv-kitty.desktop";
        "image/avif" = "mpv-kitty.desktop";
        "video/mp4" = "mpv-kitty.desktop";
      };
    };
  };
}
