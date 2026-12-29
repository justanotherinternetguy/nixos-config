{ config, pkgs, lib, inputs, ... }:

{
  home.packages = with pkgs; [
    kitty
    fastfetch
    kdePackages.kate
    dropbox-cli
    btop
    wl-clipboard
    python3Packages.huggingface-hub # hf cli
    zed-editor
    texliveFull
    texlab
    (inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system}.google-antigravity.override {
      browserPkg = pkgs.ungoogled-chromium;
    })
    inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system}.google-antigravity-cli
  ];

  programs.git = {
    enable = true;
    settings.user = {
      name = "justanotherinternetguy";
      email = "normalizedlinuxusr@proton.me";
    };
  };

  programs.gh = {
    enable = true;
    settings.git_protocol = "https";
  };


  programs.ghostty = {
    enable = true;
    settings = {
      theme = "pastel-pink-dark";
      font-size = 13;
      window-padding-x = 12;
      window-padding-y = 12;
      background-opacity = 0.95;
    };

    themes = {
      pastel-pink = {
        background = "ffeef4";
        foreground = "5b3a4a";
        cursor-color = "e86a9e";
        selection-background = "ffcfe0";
        selection-foreground = "5b3a4a";
        palette = [
          "0=#5b3a4a"  "1=#c9365f"  "2=#4a8562"  "3=#a86a1f"
          "4=#5a72b8"  "5=#c2458f"  "6=#36818c"  "7=#8d6b7b"
          "8=#a98495"  "9=#d94872"  "10=#569a70" "11=#bd7b2c"
          "12=#6b84cc" "13=#d65aa3" "14=#43949f" "15=#6e4a5b"
        ];
      };

      pastel-pink-dark = {
        background = "2a1f2b";
        foreground = "fbe4ee";
        cursor-color = "ffb0d9";
        selection-background = "5a3d55";
        selection-foreground = "fbe4ee";
        palette = [
          "0=#463447"  "1=#ff8fa8"  "2=#b5e3c0"  "3=#fbdba7"
          "4=#b3c7ff"  "5=#ffb0d9"  "6=#a8e3e6"  "7=#ead0dd"
          "8=#8f7289"  "9=#ffa8bc"  "10=#c8edd0" "11=#ffe6bf"
          "12=#c7d6ff" "13=#ffc6e4" "14=#c0eef0" "15=#fff3f8"
        ];
      };
    };
  };


  programs.starship = {
    enable = true;
    presets = [ "catppuccin-powerline" ];
  };

  programs.eza = {
    enable = true;
    icons = "auto";
    git = true;
    extraOptions = [ "--group-directories-first" ];
  };

  programs.bat = {
    enable = true;
    config.theme = "ansi";
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases.cat = "bat --paging=never";


    initContent = lib.mkOrder 600 ''
      source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh

      zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls -1 --color=always $realpath'
    '';
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.opencode.enable = true;
  programs.pi-coding-agent.enable = true;

  # dropbox
  systemd.user.services.dropbox = {
    Unit = {
      Description = "Dropbox";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.dropbox}/bin/dropbox";
      # "always" because dropbox exits when it updates itself
      Restart = "always";
      RestartSec = 5;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  programs.gnome-shell = {
    enable = true;
    extensions = [ { package = pkgs.gnomeExtensions.appindicator; } ];
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      accent-color = "pink";
    };
    "org/gnome/desktop/peripherals/mouse" = {
      accel-profile = "flat";
      speed = -0.5;
    };
    "org/gnome/desktop/peripherals/touchpad" = {
      natural-scroll = false;
      two-finger-scrolling-enabled = true;
    };
    "org/gnome/desktop/notifications".show-banners = false;

    "org/gnome/desktop/session".idle-delay = lib.hm.gvariant.mkUint32 0;
    "org/gnome/settings-daemon/plugins/power" = {
      idle-dim = false;
      sleep-inactive-ac-type = "nothing";
      sleep-inactive-battery-type = "nothing";
      power-saver-profile-on-low-battery = false;
    };

    "org/gnome/nautilus/preferences".default-folder-viewer = "list-view";
    "org/gtk/gtk4/settings/file-chooser".show-hidden = true;
  };

  home.stateVersion = "26.11";
}
