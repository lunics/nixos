{
  flake.aspects = { aspects, ... }:{
    incus = {
      includes = with aspects; [
        nftables
      ];
      nixos = { config, lib, pkgs, ... }:
      let
        network = "incus-vms";                  # also the bridge interface name, 15 chars max
        pool    = "incus-vms";
      in {
        virtualisation.incus = {
          enable            = true;
          package           = pkgs.incus-lts;   # pkgs.incus for the feature release
          lxcPackage        = config.virtualisation.lxc.package;
          clientPackage     = config.virtualisation.incus.package.client;
          softDaemonRestart = true;             # stop incus.service without affecting running instances
          socketActivation  = false;            # start incus.service on demand instead of at boot
          startTimeout      = 600;              # seconds to wait for incusd to be ready
          useACMEHost       = null;             # existing security.acme.certs host used for TLS
          agent.enable      = false;            # guest side only, lets the host drive the vm (incus exec, file push), useless on the host
          storage.truenas.enable = false;       # requires services.openiscsi.enable

          ui = {
            enable  = true;
            package = pkgs.incus-ui-canonical;  # zabbly fork of canonical lxd-ui, gpl3
          };

          # re-applied at each activation, creates or overwrites entities but never removes them
          # network and pool shared by the vms of vm-template.nix and the ones created by opentofu
          preseed = {
            networks = [{
              name   = network;
              type   = "bridge";
              config = {
                "ipv4.address" = "10.0.100.1/24";
                "ipv4.nat"     = "true";
                "ipv6.address" = "none";
              };
            }];

            storage_pools = [{
              name   = pool;
              driver = "dir";                   # btrfs, zfs, lvm for snapshots and copy-on-write
            }];
          };
          # preseed = {
          #   networks = [{
          #     name   = "incusbr0";
          #     type   = "bridge";
          #     config = {
          #       "ipv4.address" = "10.0.100.1/24";
          #       "ipv4.nat"     = "true";
          #     };
          #   }];
          #   profiles = [{
          #     name    = "default";
          #     devices = {
          #       eth0 = { name = "eth0"; network = "incusbr0"; type = "nic"; };
          #       root = { path = "/"; pool = "default"; size = "35GiB"; type = "disk"; };
          #     };
          #   }];
          #   storage_pools = [{
          #     name   = "default";
          #     driver = "dir";
          #     config.source = "/var/lib/incus/storage-pools/default";
          #   }];
          # };
        };

        networking.firewall.trustedInterfaces = [ network ];  # dhcp and dns from incus on the bridge

        users.extraGroups.incus-admin.members = [ "${config._.user}" ];

        _.persistent-system.dirs = [
          "/var/lib/incus"    # instances, storage pools, profiles and the server certificate
        ];
      };
    };
  };
}
