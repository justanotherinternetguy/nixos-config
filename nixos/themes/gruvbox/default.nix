{ config, pkgs, lib, ... }:

# The desktop's look: GNOME Shell, GTK, icons, cursor, fonts and wallpaper.
# Terminal programs are in ./terminal.nix, system-wide parts in ./system.nix,
# and the colours and fonts they all share in ./palette.nix.
let
  palette = import ./palette.nix { inherit lib; };
  inherit (palette) colors fonts render;
  inherit (import ./packages.nix { inherit pkgs lib; }) icons cursor paletteJson;

  # GNOME Shell's own stylesheet recoloured, then gnome-shell.css on top
  shellTheme =
    pkgs.runCommand "gruvbox-gnome-shell.css"
      { nativeBuildInputs = [ pkgs.python3 pkgs.glib.dev ]; }
      ''
        gresource extract \
          ${pkgs.gnome-shell}/share/gnome-shell/gnome-shell-theme.gresource \
          /org/gnome/shell/theme/gnome-shell-dark.css > base.css
        python3 ${./gnome-shell.py} ${paletteJson} base.css \
          ${pkgs.writeText "overrides.css" (render ./gnome-shell.css)} > $out
      '';

  # Pixel art from https://gruvbox-wallpapers.pages.dev, scaled by whole pixels
  # to 3840x2400 so it stays sharp on a 1920x1200 screen
  wallpaper = name: "${./wallpapers}/${name}.png";

  # One wallpaper per part of the day; `hours` has to add up to 24
  startHour = 5;
  cycle = [
    { name = "dawn"; hours = 5; }
    { name = "day"; hours = 6; }
    { name = "dusk"; hours = 4; }
    { name = "night"; hours = 9; }
  ];
  fadeSeconds = 300;

  dayCycle =
    let
      next = lib.tail cycle ++ [ (lib.head cycle) ];
      part = now: after: ''
        <static>
          <duration>${toString (now.hours * 3600 - fadeSeconds)}.0</duration>
          <file>${wallpaper now.name}</file>
        </static>
        <transition type="overlay">
          <duration>${toString fadeSeconds}.0</duration>
          <from>${wallpaper now.name}</from>
          <to>${wallpaper after.name}</to>
        </transition>
      '';
    in
    pkgs.writeText "gruvbox-day-cycle.xml" ''
      <background>
        <starttime>
          <year>2026</year><month>1</month><day>1</day>
          <hour>${toString startHour}</hour><minute>0</minute><second>0</second>
        </starttime>
        ${lib.concatStrings (lib.zipListsWith part cycle next)}
      </background>
    '';

  background = {
    picture-uri = "file://${dayCycle}";
    picture-uri-dark = "file://${dayCycle}";
    picture-options = "zoom";
    primary-color = colors.bg0_h;
    secondary-color = colors.bg0_h;
  };
in
{
  imports = [ ./terminal.nix ];

  programs.gnome-shell = {
    enable = true;
    extensions = [
      { package = pkgs.gnomeExtensions.appindicator; }
      { package = pkgs.gnomeExtensions.user-themes; }
      { package = pkgs.gnomeExtensions.space-bar; }
    ];
  };

  xdg.dataFile = {
    "themes/Gruvbox/gnome-shell/gnome-shell.css".source = shellTheme;

    # Offers the cycle and each picture in Settings > Appearance
    "gnome-background-properties/gruvbox.xml".text =
      let
        entry = name: file: ''
          <wallpaper deleted="false">
            <name>${name}</name>
            <filename>${file}</filename>
            <filename-dark>${file}</filename-dark>
            <options>zoom</options>
            <shade_type>solid</shade_type>
            <pcolor>${colors.bg0_h}</pcolor>
            <scolor>${colors.bg0_h}</scolor>
          </wallpaper>
        '';
      in
      ''
        <?xml version="1.0"?>
        <!DOCTYPE wallpapers SYSTEM "gnome-wp-list.dtd">
        <wallpapers>
        ${entry "Gruvbox, all day" dayCycle}
        ${lib.concatMapStrings (part: entry "Gruvbox, ${part.name}" (wallpaper part.name)) cycle}
        </wallpapers>
      '';
  };

  gtk = {
    enable = true;
    font = {
      name = fonts.ui;
      size = 12; # 16px
    };
    # Makes GTK 3 apps look like GTK 4 ones, so one set of colours fits both
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    iconTheme = icons;
    gtk3.extraCss = render ./gtk-3.0.css + render ./gtk.css;
    gtk4.extraCss = render ./gtk-4.0.css + render ./gtk.css;
  };

  home.pointerCursor = {
    enable = true;
    inherit (cursor) name package size;
    gtk.enable = true;
  };

  # Kate is the one KDE app installed outside Flatpak
  qt.kde.settings.katerc = {
    "KTextEditor Renderer" = {
      "Color Theme" = "gruvbox Dark"; # KDE ships no hard-contrast variant
      "Auto Color Theme Selection" = false;
      "Text Font" = "${fonts.ui},12,-1,5,400,0,0,0,0,0";
    };
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      accent-color = "yellow";
      document-font-name = "${fonts.ui} 12";
      monospace-font-name = "${fonts.ui} 12";
      font-antialiasing = "grayscale"; # colour fringes smear pixel fonts
      font-hinting = "slight";
      enable-animations = true;
      clock-show-weekday = true;
    };
    "org/gnome/desktop/background" = background;
    "org/gnome/desktop/screensaver" = background;
    "org/gnome/shell/extensions/user-theme".name = "Gruvbox";

    # Workspace numbers on the left of the top bar, in place of Activities.
    # Click or scroll to switch; Super still opens the overview.
    "org/gnome/shell/extensions/space-bar/behavior" = {
      position = "left";
      position-index = 0;
      system-workspace-indicator = false;
      show-empty-workspaces = true;
      always-show-numbers = true;
      toggle-overview = true;
    };
    "org/gnome/shell/extensions/space-bar/appearance" =
      let
        every = name: value: lib.genAttrs (map (state: "${state}-workspace-${name}") [ "active" "inactive" "empty" ]) (_: value);
      in
      {
        workspaces-bar-padding = 0;
        workspace-margin = 0;
        active-workspace-background-color = colors.yellow;
        active-workspace-text-color = colors.bg0_h;
        inactive-workspace-background-color = colors.bg1;
        inactive-workspace-text-color = colors.fg1;
        empty-workspace-background-color = colors.bg0_h;
        empty-workspace-text-color = colors.gray;
      }
      // every "border-radius" 0
      // every "border-width" 0
      // every "font-weight" "700"
      // every "padding-h" 12
      // every "padding-v" 8;
  };
}
