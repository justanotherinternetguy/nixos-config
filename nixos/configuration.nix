{ config, pkgs, inputs, ... }:

{
  imports =
    [
      ./security.nix
      ./performance.nix
      ./firefox.nix
      ./themes/gruvbox/system.nix
    ];

  boot.loader.systemd-boot.enable = true;
  zramSwap.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  services.logind.settings.Login.HandleLidSwitch = "ignore";
  services.fwupd.enable = true;
  nix.settings.warn-dirty = false;

  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.networkmanager.enable = true;
  networking.networkmanager.dispatcherScripts = [
    {
      type = "pre-up";
      source = pkgs.writeShellScript "wifi-powersave-off"
        ''
          IW=${pkgs.iw}/bin/iw
          for iface in $($IW dev 2>/dev/null | ${pkgs.gawk}/bin/awk '/Interface/ {print $2}'); do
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

  programs.git.enable = true;

  # Never credit Claude in commits or PRs (managed settings override user/project settings)
  environment.etc."claude-code/managed-settings.json".text = builtins.toJSON {
    attribution = {
      commit = "";
      pr = "";
      sessionUrl = false;
    };
  };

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
    gnome-disk-utility
    poppler-utils
    wireguard-tools
    ffmpeg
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
    # Files already in the way of a managed one are renamed to <name>.hm-backup
    backupFileExtension = "hm-backup";

    users.swiftie = import ./home.nix;
  };

  services.openssh.enable = false;
  services.udisks2.enable = true;
  services.locate.enable = true; # plocate, with its group, setgid wrapper and daily updatedb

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
    "com.google.Chrome"
    "com.github.tchx84.Flatseal"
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
    "com.orcaslicer.OrcaSlicer"
    "org.gtk.Gtk3theme.adw-gtk3-dark" # GTK 3 theme for the apps above
    { appId = "net.supercellwx.app"; origin = "supercell-wx"; }
  ];

  # Permissions on top of each app's own; these files are owned by Nix. Anything
  # changed in Flatseal is stored per user and wins over these.
  services.flatpak.overrides = {
    writeMode = "replace";
    pruneUnmanagedOverrides = true;
    # Let GTK apps read the gruvbox theme, which links into the Nix store
    # (GIMP and Inkscape already can)
    settings = {
      "com.github.flxzt.rnote".Context.filesystems = [ "xdg-config/gtk-4.0:ro" "/nix/store:ro" ];
      "com.github.tchx84.Flatseal".Context.filesystems = [ "xdg-config/gtk-4.0:ro" "/nix/store:ro" ];
      "com.github.xournalpp.xournalpp".Context.filesystems = [ "xdg-config/gtk-3.0:ro" ];
    };
  };

  # nix-flatpak uninstalls apps removed from the list above but keeps their data.
  # Once it succeeds, delete ~/.var/app/<id> for every app that is neither
  # declared above nor installed (system-wide or per-user). This is permanent.
  systemd.services.flatpak-managed-install.serviceConfig.ExecStartPost =
    let
      declared = pkgs.writeText "flatpak-declared-apps" (
        pkgs.lib.concatMapStrings (p: "${toString p.appId}\n") config.services.flatpak.packages
      );
      cleanup = pkgs.writeShellScript "flatpak-delete-orphaned-data" ''
        home=/home/swiftie
        [ -d /var/lib/flatpak/app ] || exit 0
        for dir in "$home"/.var/app/*; do
          [ -d "$dir" ] || continue
          id=''${dir##*/}
          [ -e "/var/lib/flatpak/app/$id" ] && continue
          [ -e "$home/.local/share/flatpak/app/$id" ] && continue
          ${pkgs.gnugrep}/bin/grep -qxF -- "$id" ${declared} && continue
          echo "Deleting data of uninstalled flatpak $id"
          ${pkgs.coreutils}/bin/rm -rf -- "$dir" || echo "WARNING: could not fully delete $dir"
        done
      '';
    in
    "${pkgs.util-linux}/bin/runuser -u swiftie -- ${cleanup}";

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

  # No channels: everything, <nixpkgs> included, uses the nixos-unstable revision
  # in flake.lock. Update with: nix flake update --flake ~/nixos-config/nixos
  nix.channel.enable = false;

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
