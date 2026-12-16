{
  flake.aspects = { aspects, ... }:{
    incus = {
      includes = with aspects; [
        kvm
      ];
      nixos = { config, lib, ... }:
      let
        incus-pkg = config.virtualisation.incus.package;
        vms       = lib.attrValues config._.incus-vms;
        network   = "incus-vms";                        # also the bridge interface name, 15 chars max
        pool      = "incus-vms";
      in lib.mkIf (vms != []) {
        assertions = lib.concatMap (vm: map (opt: {
          assertion = vm.${opt} != null;
          message   = "_.incus-vms.${vm.name}.${opt} must be set";
        }) ["cpu" "memory" "disk"] ++ [{
          assertion = (vm.image != null) != (vm.iso != null);
          message   = "_.incus-vms.${vm.name}: set exactly one of image or iso";
        }]) vms;

        # preseed has no instances, it declares the shared network and pool and one profile per vm
        virtualisation.incus.preseed = {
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
            driver = "dir";                             # btrfs, zfs, lvm for snapshots and copy-on-write
          }];

          profiles = map (vm: {
            name   = vm.name;
            config = {
              "limits.cpu"          = toString vm.cpu;
              "limits.memory"       = vm.memory;
              "security.secureboot" = lib.boolToString vm.secureboot;
            };
            devices = {
              # root before the installer iso, ovmf skips the empty disk on first boot then boots the installed system
              root = { type = "disk"; path = "/"; pool = pool; size = vm.disk; }
                // lib.optionalAttrs (vm.iso != null) { "boot.priority" = "10"; };
              eth0 = { type = "nic"; name = "eth0"; network = network; }
                // lib.optionalAttrs (vm.hwaddr != null) { hwaddr         = vm.hwaddr; }
                // lib.optionalAttrs (vm.ip     != null) { "ipv4.address" = vm.ip; };
            };
          }) vms;
        };

        networking.firewall.trustedInterfaces = [ network ];    # dhcp and dns from incus on the bridge

        # creates each vm once, then only starts it, deleting it is left to incus delete
        systemd.services = lib.listToAttrs (map (vm: lib.nameValuePair "incus-vm-${vm.name}" {
          wantedBy = [ "multi-user.target" ];
          after    = [ "incus-preseed.service" "network-online.target" ];
          requires = [ "incus-preseed.service" ];
          wants    = [ "network-online.target" ];       # the image is downloaded on first launch
          serviceConfig = {
            Type            = "oneshot";
            RemainAfterExit = true;
          };
          # installer attached on the instance, the profile is preseeded before the iso volume exists
          script = (if vm.iso == null then ''
            ${incus-pkg}/bin/incus info ${vm.name} >/dev/null 2>&1 \
              || ${incus-pkg}/bin/incus init ${vm.image} ${vm.name} --vm --profile ${vm.name}
          '' else ''
            ${incus-pkg}/bin/incus storage volume show ${pool} ${vm.name}-installer >/dev/null 2>&1 \
              || ${incus-pkg}/bin/incus storage volume import ${pool} ${lib.escapeShellArg vm.iso} ${vm.name}-installer --type=iso
            if ! ${incus-pkg}/bin/incus info ${vm.name} >/dev/null 2>&1; then
              ${incus-pkg}/bin/incus init ${vm.name} --empty --vm --profile ${vm.name}
              ${incus-pkg}/bin/incus config device add ${vm.name} installer disk \
                pool=${pool} source=${vm.name}-installer boot.priority=1
            fi
          '') + ''
            ${incus-pkg}/bin/incus info ${vm.name} | grep -q '^Status: RUNNING' \
              || ${incus-pkg}/bin/incus start ${vm.name}
          '';
        }) vms);
      };
    };
  };
}
