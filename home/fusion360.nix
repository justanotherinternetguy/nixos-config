{ pkgs, ... }:

# Autodesk Fusion through Wine, using the community installer from
# https://codeberg.org/cryinkfly/Autodesk-Fusion-360-on-Linux
#
# After a rebuild, run `fusion360-install` once. Fusion itself is not managed by
# Nix: it lives in ~/.autodesk_fusion and updates itself.
# Running the installer again deletes that Wine prefix and starts over.
#
# The Wine below is private to these commands and never lands on the normal PATH,
# so any other Wine can be installed alongside it.
let
  # Wine 11.11 to at least 11.15 draws a black 3D view (https://bugs.winehq.org/show_bug.cgi?id=60190);
  # 11.23 has the fix.
  # The Full build bundles Mono, so setup doesn't stop at a dialog asking for it.
  # The patches fix Fusion's dialogs, palettes, 3D view and drawings, and mean Wine
  # is compiled locally. They come from
  # https://codeberg.org/Lolig4/Autodesk-Fusion-360-on-Linux
  wine = pkgs.wineWow64Packages.stagingFull.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      ./fusion360-patches/winex11-owned-tool-windows.patch
      ./fusion360-patches/winex11-raise-managed-windows.patch
      ./fusion360-patches/winex11-owned-toolwindow-not-fullscreen.patch
      ./fusion360-patches/server-expose-keep-owned-above-owner.patch
      ./fusion360-patches/win32u-vulkan-wait-for-present.patch
      ./fusion360-patches/dwrite-glyph-cache-rendering-mode.patch
      ./fusion360-patches/kernelbase-hide-wine-exports.patch
    ];
  });

  # To update, change `rev` and set `hash` from: nix store prefetch-file <url>
  rev = "53b02038548f01a6e0a1fa2def0a9b545f1561c1";
  installer = pkgs.fetchurl {
    url = "https://codeberg.org/cryinkfly/Autodesk-Fusion-360-on-Linux/raw/commit/${rev}/files/setup/autodesk_fusion_installer_x86-64.sh";
    hash = "sha256-ECOQI4H/yQj9qZuyEZ84hcuGnlSZ8q4JGa/CyO0omRs=";
  };

  icon = pkgs.fetchurl {
    url = "https://codeberg.org/cryinkfly/Autodesk-Fusion-360-on-Linux/raw/commit/${rev}/files/setup/resource/graphics/autodesk_fusion.svg";
    hash = "sha256-YSz+4mWksZbut/gv4dt7d6MjsKhqNgWU2rbO2KmixOw=";
  };

  # The installer never checks its downloads and reuses whatever was saved, so
  # retry the often overloaded Codeberg and don't leave error pages behind.
  # The launcher fetches build-versions.txt on every start without using it, so
  # don't let that hold Fusion up.
  curl = pkgs.writeShellScriptBin "curl" ''
    case "$*" in
      *build-versions.txt*) exec ${pkgs.curl}/bin/curl --max-time 5 "$@" ;;
    esac
    exec ${pkgs.curl}/bin/curl --fail --remove-on-error --http1.1 \
      --retry 8 --retry-all-errors --connect-timeout 20 \
      --speed-limit 1 --speed-time 20 "$@"
  '';

  # With all of these present the installer skips its nix-env step, which
  # doesn't work on a flake system.
  fusion360-install = pkgs.writeShellApplication {
    name = "fusion360-install";
    runtimeInputs = [ curl wine ] ++ (with pkgs; [
      bc
      cabextract
      desktop-file-utils
      gawk
      gettext
      lsb-release
      mesa-demos
      mokutil
      p7zip
      pciutils
      samba
      unzip
      wget
      xdg-utils
      xrandr
    ]);
    text = ''
      if [ $# -eq 0 ]; then
        set -- --install --default
      fi

      # Stop Wine from generating its own menu entries, and drop the installer's
      # launcher and sign-in handler: they call whatever `wine` is on PATH, and a
      # second handler can win over ours. The entries below replace them.
      export WINEDLLOVERRIDES="winemenubuilder.exe="
      cleanup() {
        dir="$HOME/.local/share/applications/wine/Programs/Autodesk"
        if [ -d "$dir" ]; then
          find "$dir" \( -name "Autodesk Fusion.desktop" -o -name adskidmgr-opener.desktop \) -delete
          update-desktop-database "$HOME/.local/share/applications" || true
        fi
      }
      trap cleanup EXIT

      bash ${installer} "$@"
    '';
  };

  fusion360 = pkgs.writeShellApplication {
    name = "fusion360";
    runtimeInputs = [ curl wine pkgs.gawk pkgs.gnugrep ];
    text = ''
      launcher="$HOME/.autodesk_fusion/bin/autodesk_fusion_launcher.sh"
      if [ ! -f "$launcher" ]; then
        echo "Fusion is not installed yet. Run fusion360-install first." >&2
        exit 1
      fi
      export WINEDLLOVERRIDES="winemenubuilder.exe="
      # Fusion's bundled Node server crashes under Wine ("open EISDIR") when its
      # output is a socket or pipe, as it is from the app menu. A file works.
      if [ ! -t 1 ] || [ ! -t 2 ]; then
        exec >"$HOME/.autodesk_fusion/fusion360.log" 2>&1
      fi
      # Turns on the drawings patch (kernelbase-hide-wine-exports) for the two
      # modules that need it. Only runs when the entries are missing.
      export WINEPREFIX="$HOME/.autodesk_fusion/wineprefixes/default"
      if ! grep -qs 'HideWineExports' "$WINEPREFIX/user.reg"; then
        for module in AcIpc_2_x64.dll AcFusionService.crx; do
          wine reg add 'HKCU\Software\Wine\HideWineExports' /v "$module" /t REG_SZ /d "" /f || true
        done
      fi
      exec bash "$launcher"
    '';
  };

  # Receives the adskidmgr: link the browser opens after signing in
  fusion360-login = pkgs.writeShellApplication {
    name = "fusion360-login";
    runtimeInputs = [ wine pkgs.findutils ];
    text = ''
      export WINEPREFIX="$HOME/.autodesk_fusion/wineprefixes/default"
      # Updates leave old versions behind, so take the newest
      exe=$(find "$WINEPREFIX/drive_c" -name AdskIdentityManager.exe -printf '%T@ %p\n' 2>/dev/null \
        | sort -rn | sed -n '1s/^[^ ]* //p') || true
      if [ -z "$exe" ]; then
        echo "AdskIdentityManager.exe not found. Is Fusion installed?" >&2
        exit 1
      fi
      exec wine "$exe" "$@"
    '';
  };
in
{
  home.packages = [
    fusion360-install
    fusion360
    fusion360-login
  ];

  xdg.desktopEntries = {
    fusion360 = {
      name = "Autodesk Fusion";
      genericName = "CAD Application";
      exec = "fusion360";
      icon = "${icon}";
      categories = [ "Education" "Engineering" "Graphics" "Science" ];
      settings.StartupWMClass = "fusion360.exe";
    };

    # The installer registers this exact name as the default for adskidmgr: links
    adskidmgr-opener = {
      name = "Autodesk sign-in";
      exec = "fusion360-login %u";
      noDisplay = true;
      mimeType = [ "x-scheme-handler/adskidmgr" ];
    };
  };
}
