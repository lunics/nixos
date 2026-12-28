{
  flake.aspects.disk.nixos = { config, lib, pkgs, ... }: with lib;
  let
    btrfs   = "${pkgs.btrfs-progs}/bin/btrfs";
    chattr  = "${pkgs.e2fsprogs}/bin/chattr";
    util    = "${pkgs.util-linux}/bin";
    mounted = filterAttrs (name: sub: sub.mountpoint != null) config._.disk.btrfs-subvol;  # the others are reached through a parent, created by their aspect
  in {
    # disko only creates subvolumes when formatting, an installed machine gets the new ones here before their mount
    system.activationScripts.btrfs-subvol.text = ''
      top=$(mktemp -d)
      if ${util}/mount -o subvolid=5 /dev/disk/by-label/NIXOS $top; then
        ${concatStrings (mapAttrsToList (name: sub: ''
          if [ ! -e $top${name} ]; then
            mkdir -p $top${dirOf name}
            ${btrfs} subvolume create $top${name}
          fi
          ${optionalString (! sub.data-cow) "${chattr} +C $top${name}"}
        '') mounted)}
        ${util}/umount $top
      fi
      rmdir $top
    '';
  };
}
