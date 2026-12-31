# Mount options for btrfs installs with separate `home` and `nix` subvolumes.
# Do not import on other layouts: "compress" makes ext4 mounts fail.
{
  fileSystems."/".options = [ "noatime" "compress=zstd:1" ];
  fileSystems."/home".options = [ "noatime" "compress=zstd:1" ];
  fileSystems."/nix".options = [ "noatime" "compress=zstd:1" ];
}
