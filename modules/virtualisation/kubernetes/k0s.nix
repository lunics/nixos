{ inputs, ... }:{
  flake-file.inputs.k0s = {
    url = "github:nix-community/k0s-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.aspects = { aspects, ... }:{
    k0s = {
      includes = with aspects; [kube];
      nixos = { config, pkgs, ... }:{
        imports = [ inputs.k0s.nixosModules.default ];

        config = {
          environment.systemPackages = with pkgs; [
            inputs.k0s.packages.${pkgs.stdenv.hostPlatform.system}.k0s
            k0sctl      # bootstrapping and management tool for k0s clusters
          ];

          services.k0s = {
            enable      = true;
            packages    = inputs.k0s.packages.${pkgs.stdenv.hostPlatform.system}.k0s;
            role        = "single";    # controller, controller+worker, worker, single
            dataDir     = "${config._.kubernetes.btrfs-subvol}/k0s";
            tokenFile   = "${config._.kubernetes.btrfs-subvol}/k0s-token";   # outside the data dir, a k0s reset must not take it
            clusterName = "k0s";
            spec        = {};
            configText  = "";      # the configuration file in yaml format
            extraArgs   = "";      # extra arguments to pass to systemd ExecStart
          };

          # merged into the btrfs layout by the disk aspect, the data dir lives there
          _.disk.subvolumes."/kubernetes".mountpoint = config._.kubernetes.btrfs-subvol;

          # nothing to declare for preservation, the data dir sits on the kubernetes btrfs subvolume
        };
      };
    };
  };
}
