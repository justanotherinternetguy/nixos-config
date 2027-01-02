{ pkgs, lib, ... }:

# Declarative Zed. settings.json is generated from this file and read-only,
# so change settings here rather than in Zed.
#
# Built into Zed (no extension needed): Python, Rust, C/C++, CSS, JS/TS, JSON.
# Extension ids: https://zed.dev/extensions
let
  codelldb = pkgs.vscode-extensions.vadimcn.vscode-lldb;
  inherit (import ./themes/gruvbox/palette.nix { inherit lib; }) fonts;
in
{
  programs.zed-editor = {
    enable = true;
    mutableUserSettings = false;

    # Installed by Zed itself on launch
    extensions = [
      "astro"
      "emmet"
      "html"
      "java"
      "nix"
      "toml"
    ];

    # Added to the end of Zed's PATH, so a project's own dev shell wins
    extraPackages = with pkgs; [
      basedpyright
      ruff
      rust-analyzer
      clang-tools # clangd, clang-format
      vtsls # JS/TS
      vscode-langservers-extracted # CSS, HTML, JSON
      package-version-server # versions in package.json
      nixd
      nixfmt
    ];

    userSettings = {
      vim_mode = true;

      # The pixel font is only sharp at 12, 14, 16, 18, 20, 22, 24 and 32
      theme = "Gruvbox Dark Hard";
      icon_theme = "Zed (Default)";
      ui_font_family = fonts.ui;
      ui_font_size = 16;
      buffer_font_family = fonts.ui;
      buffer_font_size = 16;

      telemetry = {
        diagnostics = false;
        metrics = false;
        anthropic_retention = false;
      };
      edit_predictions.allow_data_collection = "no";

      # These would otherwise be downloaded, and prebuilt Linux binaries
      # generally don't run on NixOS
      node = {
        path = lib.getExe pkgs.nodejs;
        npm_path = lib.getExe' pkgs.nodejs "npm";
      };
      dap.CodeLLDB.binary =
        "${codelldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter/codelldb";

      # "auto" is Prettier for every language Zed allows it on (web, JSON, YAML,
      # Markdown, Astro), otherwise the language server. Prettier is the
      # project's own if it has one, otherwise a copy Zed downloads.
      formatter = "auto";
      format_on_save = "on";

      languages = {
        Java.formatter.language_server.name = "jdtls";
        Nix = {
          language_servers = [ "nixd" "!nil" ];
          formatter.external = {
            command = lib.getExe pkgs.nixfmt;
            arguments = [ ];
          };
        };
      };

      lsp = {
        rust-analyzer.initialization_options.check.command = "clippy";

        jdtls = {
          settings = {
            jdtls_launcher = lib.getExe pkgs.jdt-language-server;
            jdtls_home = "${pkgs.jdt-language-server}/share/java/jdtls";
            lombok_jar = "${pkgs.lombok}/share/java/lombok.jar";
          };
          # jdtls runs on its own JDK 25; projects use the system JDK
          initialization_options.settings.java.configuration.runtimes = [
            {
              name = "JavaSE-${lib.versions.major pkgs.jdk.version}";
              path = pkgs.jdk.home;
              default = true;
            }
          ];
        };
        gradle-language-server.settings.java_home = pkgs.jdk.home;
      };
    };
  };
}
