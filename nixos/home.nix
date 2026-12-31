{ config, pkgs, lib, inputs, ... }:

let
  # Blood toolchain (https://blood-lang.org), prebuilt release. To update, bump
  # `version` and set `hash` from: nix store prefetch-file <url>
  blood = pkgs.callPackage (
    { lib, stdenv, fetchurl, autoPatchelfHook, makeWrapper, clang, lld }:

    stdenv.mkDerivation (finalAttrs: {
      pname = "blood";
      version = "0.0.27";

      src = fetchurl {
        url = "https://github.com/anomalyco/blood/releases/download/v${finalAttrs.version}/blood-${finalAttrs.version}-linux-x86_64.tar.gz";
        hash = "sha256-z47YQkt6a/KEJcNGS6n01MAFvQo8QkoU32Euzg4oh4o=";
      };
      sourceRoot = ".";

      nativeBuildInputs = [ autoPatchelfHook makeWrapper ];
      dontStrip = true;

      # blood finds std-store/ beside its own executable, so keep the layout together
      installPhase = ''
        runHook preInstall
        mkdir -p $out/lib/blood $out/bin
        cp -r blood blood-dev std-store share LICENSE $out/lib/blood/
        for b in blood blood-dev; do
          makeWrapper $out/lib/blood/$b $out/bin/$b \
            --suffix PATH : ${lib.makeBinPath [ clang lld ]}
        done
        runHook postInstall
      '';

      meta = {
        homepage = "https://blood-lang.org";
        license = lib.licenses.mit;
        platforms = [ "x86_64-linux" ];
        mainProgram = "blood";
      };
    })
  ) { };
in
{
  imports = [
    ../home/dev.nix
    ./zed.nix
    ../home/vscodium.nix
    ../home/fusion360.nix
  ];

  home.packages = with pkgs; [
    kitty
    fastfetch
    kdePackages.kate
    dropbox-cli
    blood
    btop
    wl-clipboard
    python3Packages.huggingface-hub # hf cli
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
      theme = "wired-violet";
      font-family = "JetBrainsMono Nerd Font";
      font-size = 12;
      window-padding-x = 12;
      window-padding-y = 12;
      background-opacity = 0.94;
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

      wired-violet = {
        background = "0a090d";
        foreground = "e6dff0";
        cursor-color = "64b5c4";
        selection-background = "8941AD";
        selection-foreground = "fcfbff";
        palette = [
          "0=#141219"  "1=#e06c85"  "2=#7ec99b"  "3=#e5c07b"
          "4=#6b93d6"  "5=#8941AD"  "6=#64b5c4"  "7=#d6cee3"
          "8=#3f3550"  "9=#f07e96"  "10=#95d8ae" "11=#f0d090"
          "12=#84aae8" "13=#a865cc" "14=#7cc8d6" "15=#fcfbff"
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
    shellAliases.rebuild = "nixos-rebuild switch --sudo --flake ~/nixos-config/nixos";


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
  programs.claude-code.enable = true;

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
    extensions = [
      { package = pkgs.gnomeExtensions.appindicator; }
      { package = pkgs.gnomeExtensions.user-themes; }
    ];
  };

  home.file.".local/share/themes/Wired-Lain/gnome-shell/gnome-shell.css".source =
    ./themes/wired-lain/gnome-shell.css;
  home.file.".local/share/backgrounds/wired-lain.jpg".source =
    ./themes/wired-lain/wallpaper.jpg;
  xdg.configFile."gtk-4.0/gtk.css".source =
    ./themes/wired-lain/gtk-4.0.css;
  xdg.configFile."gtk-3.0/gtk.css".source =
    ./themes/wired-lain/gtk-3.0.css;

  gtk = {
    enable = true;
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme.override { color = "violet"; };
    };
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      accent-color = "purple";
      icon-theme = "Papirus-Dark";
      monospace-font-name = "JetBrainsMono Nerd Font 10";
      enable-animations = true;
    };
    "org/gnome/desktop/background" = {
      picture-uri = "file:///home/swiftie/.local/share/backgrounds/wired-lain.jpg";
      picture-uri-dark = "file:///home/swiftie/.local/share/backgrounds/wired-lain.jpg";
      picture-options = "zoom";
    };
    "org/gnome/desktop/screensaver" = {
      picture-uri = "file:///home/swiftie/.local/share/backgrounds/wired-lain.jpg";
    };
    "org/gnome/shell/extensions/user-theme".name = "Wired-Lain";
    "org/gnome/desktop/peripherals/mouse" = {
      accel-profile = "flat";
      speed = -0.5;
    };
    "org/gnome/desktop/peripherals/touchpad" = {
      natural-scroll = false;
      two-finger-scrolling-enabled = true;
    };
    "org/gnome/desktop/notifications".show-banners = false;
    "org/gnome/desktop/wm/preferences".button-layout = "appmenu:minimize,maximize,close";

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
