{ pkgs, lib, ... }:

# Declarative VSCodium. Settings and extensions are generated from this file
# and read-only, so change them here rather than in the editor.
#
# Built into VSCodium (no extension needed): HTML, CSS, JS/TS, JSON.
# Find extensions: https://search.nixos.org/packages?query=vscode-extensions
let
  # Same palette as the GNOME, GTK, ghostty and Zed themes
  wired-lain = pkgs.vscode-utils.buildVscodeExtension {
    pname = "wired-lain";
    version = "1.0.0";
    src = ./themes/wired-lain-vscode;
    sourceRoot = "wired-lain-vscode";
    vscodeExtPublisher = "swiftie";
    vscodeExtName = "wired-lain";
    vscodeExtUniqueId = "swiftie.wired-lain";
  };

  prettier = {
    "editor.defaultFormatter" = "esbenp.prettier-vscode";
    "editor.formatOnSave" = true;
  };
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
        wired-lain
      ];

      userSettings = {
        "workbench.colorTheme" = "Wired Lain";
        "editor.fontFamily" = "'JetBrainsMono Nerd Font', monospace";
        "telemetry.telemetryLevel" = "off";
        "redhat.telemetry.enabled" = false;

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

        "[html]" = prettier;
        "[css]" = prettier;
        "[javascript]" = prettier;
        "[javascriptreact]" = prettier;
        "[typescript]" = prettier;
        "[typescriptreact]" = prettier;
        "[json]" = prettier;
        "[jsonc]" = prettier;
        # The Astro extension bundles Prettier with its Astro plugin
        "[astro]" = {
          "editor.defaultFormatter" = "astro-build.astro-vscode";
          "editor.formatOnSave" = true;
        };
      };
    };
  };
}
