{ pkgs, lib, ... }:

# Parts of the theme that live outside the user's home: fonts, the login
# screen, the text console and Neovim (installed system-wide)
let
  palette = import ./palette.nix { inherit lib; };
  inherit (palette) fonts ansi;
  inherit (import ./packages.nix { inherit pkgs lib; }) icons cursor;
in
{
  fonts.packages = with pkgs.nerd-fonts; [
    terminess-ttf
    departure-mono
  ];

  # Installed system-wide so that Flatpak apps and the login screen see them
  environment.systemPackages = [
    icons.package
    cursor.package
  ];

  programs.dconf.profiles.gdm.databases = lib.mkBefore [
    {
      settings."org/gnome/desktop/interface" = {
        font-name = "${fonts.ui} 12";
        font-antialiasing = "grayscale";
        cursor-theme = cursor.name;
        cursor-size = lib.gvariant.mkInt32 cursor.size;
        icon-theme = icons.name;
        accent-color = "yellow";
      };
    }
  ];

  # Boot messages, the disk password prompt and Ctrl+Alt+F3
  console = {
    earlySetup = true;
    packages = [ pkgs.terminus_font ];
    font = "ter-v20n";
    colors = map (lib.removePrefix "#") ansi;
  };

  programs.neovim.configure = {
    customLuaRC = ''
      vim.o.termguicolors = true
      vim.o.background = "dark"
      require("gruvbox").setup({ contrast = "hard" })
      vim.cmd.colorscheme("gruvbox")
    '';
    packages.theme.start = [ pkgs.vimPlugins.gruvbox-nvim ];
  };
}
