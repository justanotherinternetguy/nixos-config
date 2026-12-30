{ pkgs, inputs, ... }:

{
  environment.systemPackages = with pkgs; [
    # pwn / debugging
    gdb
    inputs.pwndbg.packages.${pkgs.stdenv.hostPlatform.system}.default
    # pwntools also provides checksec and ROPgadget
    (python3.withPackages (ps: with ps; [ pwntools ropper z3-solver pycryptodome requests ]))
    one_gadget
    pwninit
    patchelf
    strace
    ltrace
    gcc
    binutils
    file

    # reversing (ghidra is already in configuration.nix)
    radare2
    #binwalk

    # network / web
    nmap
    socat
    netcat-openbsd
    burpsuite
    ffuf
    sqlmap

    # passwords / wordlists
    john
    hashcat
    thc-hydra
    seclists

    # forensics / stego
    exiftool
    foremost
    volatility3
    stegseek
    zsteg
  ];

  # installs wireshark with capture permissions for the "wireshark" group
  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };
  users.users.swiftie.extraGroups = [ "wireshark" ];
}
