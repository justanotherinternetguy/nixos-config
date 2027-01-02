{ pkgs, lib, ... }:

# Declarative VSCodium. Settings and extensions are generated from this file
# and read-only, so change them here rather than in the editor.
#
# Built into VSCodium (no extension needed): HTML, CSS, JS/TS, JSON.
# Find extensions: https://search.nixos.org/packages?query=vscode-extensions
let
  inherit (import ../nixos/themes/gruvbox/palette.nix { inherit lib; }) fonts;
in
{
  programs.vscodium = {
    enable = true;
    mutableExtensionsDir = false;

    profiles.default = {
      enableUpdateCheck = false;
      enableExtensionUpdateCheck = false;

      extensions = with pkgs.vscode-extensions; [
        # Python
        ms-python.python
        ms-python.debugpy
        detachhead.basedpyright
        charliermarsh.ruff

        # Java
        redhat.java
        vscjava.vscode-java-debug
        vscjava.vscode-java-test
        vscjava.vscode-java-dependency
        vscjava.vscode-maven
        vscjava.vscode-gradle

        # Rust, C/C++ (CodeLLDB debugs both)
        rust-lang.rust-analyzer
        tamasfe.even-better-toml
        llvm-vs-code-extensions.vscode-clangd
        vadimcn.vscode-lldb

        # Web
        astro-build.astro-vscode
        esbenp.prettier-vscode

        # Same as in Zed
        jnoortheen.nix-ide
        vscodevim.vim
        jdinhlife.gruvbox
      ];

      userSettings = {
        # The pixel font is only sharp at 12, 14, 16, 18, 20, 22, 24 and 32
        "workbench.colorTheme" = "Gruvbox Dark Hard";
        "editor.fontFamily" = "'${fonts.ui}', monospace";
        "editor.fontSize" = 16;
        "terminal.integrated.fontSize" = 16;
        "telemetry.telemetryLevel" = "off";
        "redhat.telemetry.enabled" = false;

        # Prettier formats everything it supports; languages it can't format
        # set their own formatter below
        "editor.defaultFormatter" = "esbenp.prettier-vscode";
        "editor.formatOnSave" = true;

        # Python: basedpyright for types, ruff for linting and formatting
        "python.languageServer" = "None";
        "ruff.path" = [ (lib.getExe pkgs.ruff) ];
        "[python]"."editor.defaultFormatter" = "charliermarsh.ruff";

        # The Java extension itself needs JDK 25+; projects use the system JDK
        "java.jdt.ls.java.home" = pkgs.jdk25.home;
        "java.configuration.runtimes" = [
          {
            name = "JavaSE-${lib.versions.major pkgs.jdk.version}";
            path = pkgs.jdk.home;
            default = true;
          }
        ];
        "[java]"."editor.defaultFormatter" = "redhat.java";

        "rust-analyzer.check.command" = "clippy";
        "[rust]"."editor.defaultFormatter" = "rust-lang.rust-analyzer";

        "clangd.path" = lib.getExe' pkgs.clang-tools "clangd";
        "[c]"."editor.defaultFormatter" = "llvm-vs-code-extensions.vscode-clangd";
        "[cpp]"."editor.defaultFormatter" = "llvm-vs-code-extensions.vscode-clangd";

        "nix.enableLanguageServer" = true;
        "nix.serverPath" = lib.getExe pkgs.nixd;
        "nix.serverSettings".nixd.formatting.command = [ (lib.getExe pkgs.nixfmt) ];
        "[nix]"."editor.defaultFormatter" = "jnoortheen.nix-ide";

        "[toml]"."editor.defaultFormatter" = "tamasfe.even-better-toml";

        # The Astro extension bundles Prettier with its Astro plugin
        "[astro]"."editor.defaultFormatter" = "astro-build.astro-vscode";
      };
    };
  };
}
