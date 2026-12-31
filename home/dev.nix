{ pkgs, ... }:

# Language toolchains shared by Zed, VSCodium and the terminal.
# python3 and gcc come from security.nix, the JDK from configuration.nix.
{
  home.packages = with pkgs; [
    cargo
    rustc
    clippy
    rustfmt
    nodejs
    prettier
    uv
    maven
    gradle
    cmake
    gnumake
  ];
}
