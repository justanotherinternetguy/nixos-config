{ lib, ... }:

{
  swapDevices = lib.mkForce [ ];
  services.scx-loader = {
    enable = true;
    config.default_sched = "scx_lavd";
  };

  programs.gamemode.enable = true;

  zramSwap.memoryPercent = 100;
  boot.kernel.sysctl = {
    "vm.swappiness" = 150;
    "vm.page-cluster" = 0;
  };

  fileSystems."/".options = [ "noatime" "compress=zstd:1" ];
  fileSystems."/home".options = [ "noatime" "compress=zstd:1" ];
  fileSystems."/nix".options = [ "noatime" "compress=zstd:1" ];

  services.gnome.localsearch.enable = false;

  boot.loader.timeout = 1;
  systemd.services.NetworkManager-wait-online.enable = false;

  nix.daemonCPUSchedPolicy = "idle";
  nix.daemonIOSchedClass = "idle";
}
