# The one place colours and fonts are defined. Every app's theme is generated
# from this, by name, so nothing else in the repo should contain a hex code.
#
# Gruvbox dark, hard contrast: https://github.com/morhetz/gruvbox
#
# What the colours mean, everywhere:
#   yellow  selected or focused, drawn as inverse video (yellow with dark text)
#   green   on, success        red   destructive, error
#   blue    links, info        orange  needs attention
{ lib }:

rec {
  colors = {
    # surfaces, from the back of the screen to the front
    bg0_h = "#1d2021"; # panel, terminal, text views
    bg0 = "#282828"; # windows, menus
    bg0_s = "#32302f"; # cards, sidebars
    bg1 = "#3c3836"; # buttons, hover
    bg2 = "#504945"; # borders, pressed
    bg3 = "#665c54"; # strong borders, scrollbars
    bg4 = "#7c6f64"; # disabled

    gray = "#928374";
    fg4 = "#a89984"; # secondary text
    fg3 = "#bdae93";
    fg2 = "#d5c4a1";
    fg1 = "#ebdbb2"; # text
    fg0 = "#fbf1c7"; # emphasis

    red = "#fb4934";
    green = "#b8bb26";
    yellow = "#fabd2f";
    blue = "#83a598";
    purple = "#d3869b";
    aqua = "#8ec07c";
    orange = "#fe8019";

    red_dim = "#cc241d";
    green_dim = "#98971a";
    yellow_dim = "#d79921";
    blue_dim = "#458588";
    purple_dim = "#b16286";
    aqua_dim = "#689d6a";
    orange_dim = "#d65d0e";
  };

  # Both are pixel fonts and only look right at multiples of their own grid:
  #   ui       12, 14, 16, 18, 20, 22, 24 or 32 px (12pt = 16px)
  #   display  11, 22, 33 ... px (8.25pt = 11px, 16.5pt = 22px)
  fonts = {
    ui = "Terminess Nerd Font";
    display = "DepartureMono Nerd Font";
  };

  # ANSI colours 0-15
  ansi = with colors; [
    bg0 red_dim green_dim yellow_dim blue_dim purple_dim aqua_dim fg4
    gray red green yellow blue purple aqua fg1
  ];

  # Without the leading #
  bare = lib.mapAttrs (_: lib.removePrefix "#") colors;

  # Reads a file and fills in @name@ for every colour and font above
  render =
    let
      vars = colors // {
        font_ui = fonts.ui;
        font_display = fonts.display;
      };
    in
    file:
    builtins.replaceStrings (map (n: "@${n}@") (lib.attrNames vars)) (lib.attrValues vars) (
      builtins.readFile file
    );
}
