{
  flake.aspects.options.vars = { lib, ... }: with lib; {
    # mounted by disko as its own btrfs subvolume, every k8s distribution keeps its state here
    options._.kube.btrfs-subvol = mkOption {
      type    = types.str;
      default = "/var/lib/kubernetes";
    };
    # containerd root of the distribution, the kubernetes/containerd subvolume is mounted there, empty: none
    options._.kube.containerd = mkOption {
      type    = types.str;
      default = "";
    };
    # longhorn storage, needs the iscsi initiator on every node
    ## /var/lib/longhorn sits on the ephemeral root, give it a btrfs subvolume with data-cow = false
    options._.longhorn = mkOption {
      type    = types.bool;
      default = false;
    };
  };
}
