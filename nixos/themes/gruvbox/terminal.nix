{ pkgs, lib, ... }:

# Terminal emulators, the prompt and terminal programs
let
  palette = import ./palette.nix { inherit lib; };
  inherit (palette) colors fonts ansi bare;
in
{
  programs.ghostty = {
    enable = true;
    settings = {
      theme = "gruvbox-hard";
      font-family = fonts.ui;
      font-size = 12; # 16px, on the font's grid
      bold-color = "bright"; # as old terminals did; dim blue is hard to read
      window-padding-x = 12;
      window-padding-y = 12;
      window-padding-balance = true;
      cursor-style = "block";
      cursor-style-blink = false;
    };
    themes.gruvbox-hard = {
      background = bare.bg0_h;
      foreground = bare.fg1;
      cursor-color = bare.fg1;
      cursor-text = bare.bg0_h;
      selection-background = bare.yellow;
      selection-foreground = bare.bg0_h;
      palette = lib.imap0 (i: colour: "${toString i}=${colour}") ansi;
    };
  };

  programs.kitty = {
    enable = true;
    font = {
      name = fonts.ui;
      size = 12;
    };
    settings = {
      background = colors.bg0_h;
      foreground = colors.fg1;
      cursor = colors.fg1;
      cursor_text_color = colors.bg0_h;
      selection_background = colors.yellow;
      selection_foreground = colors.bg0_h;
      window_padding_width = 9;
    }
    // lib.listToAttrs (lib.imap0 (i: colour: lib.nameValuePair "color${toString i}" colour) ansi);
  };

  # Like a Vim statusline: where you are in inverse video, then the git state
  # and tool versions in quieter blocks. The command goes on its own line.
  programs.starship = {
    enable = true;
    settings = {
      format = lib.concatStrings [
        "$username$hostname"
        "$directory"
        "$git_branch$git_status"
        "$nix_shell$python$nodejs$rust$java$c"
        "$fill"
        "$cmd_duration$jobs"
        "$line_break$character"
      ];
      palette = "gruvbox";
      palettes.gruvbox = colors;

      # Only shown over SSH or as root
      username = {
        format = "[ $user ]($style)";
        style_user = "bold bg:aqua fg:bg0_h";
        style_root = "bold bg:red fg:bg0_h";
      };
      hostname = {
        format = "[@ $hostname ]($style)";
        style = "bold bg:aqua fg:bg0_h";
      };

      directory = {
        format = "[ $path ]($style)[$read_only]($read_only_style)";
        style = "bold bg:yellow fg:bg0_h";
        read_only = "  ";
        read_only_style = "bg:yellow fg:red_dim";
        truncation_length = 4;
        truncate_to_repo = false;
        truncation_symbol = "…/";
      };

      git_branch = {
        format = "[ $symbol$branch ]($style)";
        symbol = " ";
        style = "bg:bg2 fg:fg1";
      };
      git_status = {
        format = "([$all_status$ahead_behind ]($style))";
        style = "bg:bg2 fg:orange";
      };

      nix_shell = {
        format = "[  $name ]($style)";
        style = "bg:bg1 fg:blue";
      };
    }
    // lib.mapAttrs
      (_: symbol: {
        format = "[ $symbol$version ]($style)";
        style = "bg:bg1 fg:fg4";
        inherit symbol;
      })
      {
        python = " ";
        nodejs = " ";
        rust = " ";
        java = " ";
        c = " ";
      }
    // {
      fill.symbol = " ";
      cmd_duration = {
        format = "[$duration]($style) ";
        style = "gray";
      };
      jobs = {
        format = "[$number in background]($style) ";
        style = "orange";
      };
      character = {
        success_symbol = "[>](bold green)";
        error_symbol = "[>](bold red)";
        vimcmd_symbol = "[<](bold yellow)";
      };
    };
  };

  programs.bat = {
    enable = true;
    config.theme = "gruvbox-dark";
  };

  programs.btop = {
    enable = true;
    settings = {
      color_theme = "gruvbox_dark_v2";
      theme_background = false; # the terminal's own, which is darker
      rounded_corners = false;
      update_ms = 100;
    };
  };

  programs.fzf.colors = {
    fg = colors.fg4;
    bg = "-1";
    hl = colors.yellow;
    "fg+" = colors.bg0_h;
    "bg+" = colors.yellow;
    "hl+" = colors.red_dim;
    gutter = "-1";
    prompt = colors.yellow;
    pointer = colors.bg0_h;
    marker = colors.orange;
    info = colors.gray;
    border = colors.bg3;
    header = colors.blue;
  };

  programs.fastfetch = {
    enable = true;
    settings = {
      logo = {
        source = "nixos_small";
        color = {
          "1" = "yellow";
          "2" = "light_yellow";
        };
        padding.right = 3;
      };
      display = {
        separator = "  ";
        color.keys = "yellow";
      };
      modules = [
        "title"
        "os"
        "kernel"
        "wm"
        "terminal"
        "terminalfont"
        "cpu"
        "gpu"
        "memory"
        "disk"
        "battery"
        "uptime"
        "break"
        {
          type = "colors";
          symbol = "block";
        }
      ];
    };
  };

  programs.opencode.cli.theme = {
    name = "gruvbox";
    mode = "dark";
  };

  programs.emacs = {
    extraPackages = epkgs: [ epkgs.gruvbox-theme ];
    extraConfig = ''
      (load-theme 'gruvbox-dark-hard t)
      (add-to-list 'default-frame-alist '(font . "${fonts.ui}-12"))
    '';
  };
}
