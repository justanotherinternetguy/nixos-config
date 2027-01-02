# Icon and cursor themes, used by both the user's desktop and the login screen
{ pkgs, lib }:

let
  palette = import ./palette.nix { inherit lib; };
  paletteJson = pkgs.writeText "gruvbox-palette.json" (builtins.toJSON palette.colors);
in
{
  inherit paletteJson;

  icons = {
    name = "Gruvbox-Plus-Dark";
    package = pkgs.gruvbox-plus-icons.override { folder-color = "caramel"; };
  };

  # Hackneyed is a pixel cursor after Windows 3.x; this tints it cream on dark
  cursor = {
    name = "Hackneyed-Gruvbox";
    size = 24;
    package = pkgs.runCommand "hackneyed-gruvbox" { nativeBuildInputs = [ pkgs.python3 ]; } ''
      theme=$out/share/icons/Hackneyed-Gruvbox
      mkdir -p $theme
      cp -r --no-preserve=mode ${pkgs.hackneyed}/share/icons/Hackneyed/cursors $theme/
      python3 ${./cursor.py} ${paletteJson} $theme/cursors
      printf '[Icon Theme]\nName=Hackneyed Gruvbox\n' > $theme/index.theme
    '';
  };
}
