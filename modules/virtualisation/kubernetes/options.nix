{
  flake.aspects.options.vars = { lib, ... }: with lib; {
    # mounted by disko as its own btrfs subvolume, every k8s distribution keeps its state here
    options._.kube.btrfs-subvol = mkOption {
      type    = types.str;
      default = "/var/lib/kubernetes";
    };
    # longhorn storage, needs the iscsi initiator on every node
    options._.longhorn = mkOption {
      type    = types.bool;
      default = false;
    };
  };
}
