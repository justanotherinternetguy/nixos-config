{ config, pkgs, inputs, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
      ./security.nix
      ./performance.nix
    ];

  boot.loader.systemd-boot.enable = true;
  zramSwap.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  services.logind.settings.Login.HandleLidSwitch = "ignore";
  services.fwupd.enable = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixos";

  networking.networkmanager.enable = true;
  networking.networkmanager.dispatcherScripts = [
    {
      type = "pre-up";
      source = pkgs.writeShellScriptBin "wifi-powersave-off"
        ''
          #!/bin/sh
          IW=/run/current-system/sw/bin/iw
          for iface in $($IW dev 2>/dev/null | awk '/Interface/ {print $2}'); do
            $IW dev "$iface" set power_save off 2>/dev/null
          done
          # Set US regulatory domain for correct channel/power limits
          $IW reg set US 2>/dev/null
        ''
        ;
    }
  ];


  services.power-profiles-daemon.enable = false;


  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_BOOST_ON_AC = 1;
      PLATFORM_PROFILE_ON_AC = "performance";
      PCIE_ASPM_ON_AC = "performance";
      SOUND_POWER_SAVE_ON_AC = 0;
      RUNTIME_PM_ON_AC = "on";
      WIFI_PWR_ON_AC = "off";
      AMDGPU_ABM_LEVEL_ON_AC = 0;
    };
  };

  time.timeZone = "America/New_York";

  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  boot.extraModprobeConfig = ''
    options snd-hda-intel model=,alc2xx-fixup-headset-mic
  '';

  programs.git.enable = true;

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  users.users."swiftie" = {
    isNormalUser = true;
    description = "swiftie";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [];
  };

  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    wget
    nautilus
    ncdu
    iw
    jdk
    lshw
    gnome-tweaks
  ];
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.caskaydia-cove
    nerd-fonts.iosevka
    nerd-fonts.fira-code
  ];

  services.gvfs.enable = true;
  services.gnome.sushi.enable = true;

  programs.ghidra = {
    enable = true;
    package = pkgs.ghidra.withExtensions (p: with p; [
      ret-sync
    ]);
  };

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };


  programs.zsh = {
    enable = true;
    enableGlobalCompInit = false;
  };


  users.users.swiftie.shell = pkgs.zsh;
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };

    users.swiftie = import ./home.nix;
  };

  services.udev.extraHwdb = ''
    evdev:input:b0018v1025p174B*
     KEYBOARD_KEY_700f1=reserved
  '';

  services.openssh.enable = false;
  services.udisks2.enable = true;

  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  services.gnome.core-apps.enable = false;
  services.gnome.core-developer-tools.enable = false;
  services.gnome.games.enable = false;
  environment.gnome.excludePackages = with pkgs; [ gnome-tour gnome-user-docs ];

  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  services.flatpak.enable = true;
  services.flatpak.remotes = [
    {
      name = "flathub";
      location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
    }
    {
      name = "supercell-wx";
      location = "https://dpaulat.github.io/supercell-wx/supercell-wx.flatpakrepo";
    }
  ];
  services.flatpak.packages = [
    "org.inkscape.Inkscape"
    "org.vinegarhq.Sober"
    "us.zoom.Zoom"
    "org.videolan.VLC"
    "org.gimp.GIMP"
    "org.kde.krita"
    "com.valvesoftware.Steam"
    "com.github.wwmm.easyeffects"
    "org.blender.Blender"
    "net.mullvad.MullvadBrowser"
    "io.gitlab.librewolf-community"
    "org.mozilla.firefox"
    "com.bitwarden.desktop"
    "org.keepassxc.KeePassXC"
    "com.obsproject.Studio"
    "com.spotify.Client"
    "com.github.xournalpp.xournalpp"
    "com.github.flxzt.rnote"
    "io.github.ungoogled_software.ungoogled_chromium"
    "org.triliumnotes.Trilium"
    "com.discordapp.Discord"
    "md.obsidian.Obsidian"
    "org.kde.okular"
    { appId = "net.supercellwx.app"; origin = "supercell-wx"; }
  ];

  system.activationScripts.firefoxFlatpakPolicies = let
    firefoxPolicies = pkgs.writeText "firefox-policies.json" (builtins.toJSON {
      policies = {
        ExtensionSettings = {
          "uBlock0@raymondhill.net" = {
            installation_mode = "force_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          };
          "jid1-MnnxcxisBPnSXQ@jetpack" = {
            installation_mode = "force_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/privacy-badger17/latest.xpi";
          };
          "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
            installation_mode = "force_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
          };
          "{3c078156-979c-498b-8990-85f7987dd929}" = {
            installation_mode = "force_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/sidebery/latest.xpi";
          };
          "{c0fd9a39-bb96-4d55-a94e-25841d1d674a}" = {
            installation_mode = "force_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/lain-animated-theme/latest.xpi";
          };
          "sponsorBlock@ajay.app" = {
            installation_mode = "force_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/sponsorblock/latest.xpi";
          };
        };
        FirefoxHome = {
          Search = true;
          TopSites = true;
          SponsoredTopSites = false;
          Highlights = false;
          Pocket = false;
          SponsoredPocket = false;
          Snippets = false;
          Locked = true;
        };
        Preferences = {
          "toolkit.legacyUserProfileCustomizations.stylesheets" = {
            Value = true;
            Status = "locked";
          };
          "browser.newtabpage.activity-stream.showWeather" = {
            Value = false;
            Status = "locked";
          };
          "browser.newtabpage.activity-stream.showSponsored" = {
            Value = false;
            Status = "locked";
          };
          "browser.newtabpage.activity-stream.showSponsoredTopSites" = {
            Value = false;
            Status = "locked";
          };
          "browser.newtabpage.activity-stream.feeds.section.topstories" = {
            Value = false;
            Status = "locked";
          };
          "font.name.monospace.x-western" = {
            Value = "JetBrainsMono Nerd Font";
            Status = "locked";
          };
          "font.name.sans-serif.x-western" = {
            Value = "JetBrainsMono Nerd Font";
            Status = "locked";
          };
          "font.name.serif.x-western" = {
            Value = "JetBrainsMono Nerd Font";
            Status = "locked";
          };
        };
      };
    });
    userChromeCss = ./firefox/userChrome.css;
    userContentCss = ./firefox/userContent.css;
    sideberyCss = ./firefox/sidebery-sidebar.css;
  in ''
    install -Dm644 ${firefoxPolicies} /var/lib/flatpak/extension/org.mozilla.firefox.systemconfig/x86_64/stable/policies/policies.json

    for profileDir in /home/swiftie/.var/app/org.mozilla.firefox/config/mozilla/firefox/*.default*; do
      if [ -d "$profileDir" ]; then
        install -d -o swiftie -g users -m 0755 "$profileDir/chrome"
        install -o swiftie -g users -m 0644 ${userChromeCss} "$profileDir/chrome/userChrome.css"
        install -o swiftie -g users -m 0644 ${userContentCss} "$profileDir/chrome/userContent.css"
      fi
    done

    if [ -d /home/swiftie/.var/app/org.mozilla.firefox/config ]; then
      install -o swiftie -g users -m 0644 ${sideberyCss} /home/swiftie/.var/app/org.mozilla.firefox/config/sidebery-sidebar.css
    fi
  '';

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nix.optimise.automatic = true;
  boot.loader.systemd-boot.configurationLimit = 10;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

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

}
