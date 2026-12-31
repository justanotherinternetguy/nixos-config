# Lenovo Legion (Intel CPU, RTX 5070 Laptop)
{
  imports = [
    ./hardware-configuration.nix
    # Uncomment if installed on btrfs with separate home and nix subvolumes:
    # ../btrfs.nix
  ];

  networking.hostName = "legion";

  services.xserver.videoDrivers = [ "modesetting" "nvidia" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  hardware.nvidia = {
    open = true; # required for RTX 50-series
    powerManagement.enable = true;
    powerManagement.finegrained = true; # power the GPU down when idle

    # The desktop runs on the integrated GPU; use `nvidia-offload <program>`
    # to run something on the RTX 5070.
    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;
      # Usual Legion addresses. Check with: nix-shell -p pciutils --run 'lspci -D'
      # (lspci prints hex, these are decimal). If the CPU turns out to be AMD,
      # replace intelBusId with amdgpuBusId.
      intelBusId = "PCI:0@0:2:0";
      nvidiaBusId = "PCI:1@0:0:0";
    };
  };
}
