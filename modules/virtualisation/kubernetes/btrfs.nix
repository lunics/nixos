{
  flake.aspects.kube.nixos = { config, lib, ... }:
  let
    root       = config._.kube.btrfs-subvol;
    containerd = config._.kube.containerd;
  in {
    # merged into the btrfs layout by the disk aspect, split to snapshot the data without the images
    _.disk.btrfs-subvol = {
      "/kubernetes/cluster" = {          # data dirs, cluster database (sqlite or etcd)
        mountpoint = root;
        data-cow   = false;
      };
      "/kubernetes/containerd" = lib.mkIf (containerd != "") {   # images and layers, pulled again if lost
        mountpoint = containerd;
      };
      "/kubernetes/storage" = {          # local-path persistent volumes, k3s points there, set it on k0s
        mountpoint = "${root}/storage";
        data-cow   = false;
      };
    };
  };
}
