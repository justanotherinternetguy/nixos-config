# Acer Swift SFG16-A71T (AMD Ryzen AI 7 445, Radeon 840M)
{
  imports = [
    ../../nixos/hardware-configuration.nix
    ../btrfs.nix
  ];

  networking.hostName = "nixos";

  services.tlp.settings.AMDGPU_ABM_LEVEL_ON_AC = 0;

  boot.extraModprobeConfig = ''
    options snd-hda-intel model=,alc2xx-fixup-headset-mic
  '';

  services.udev.extraHwdb = ''
    evdev:input:b0018v1025p174B*
     KEYBOARD_KEY_700f1=reserved
  '';
}
