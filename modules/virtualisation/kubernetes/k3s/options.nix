{
  flake.aspects.options.vars = { config, lib, pkgs, ... }: with lib; {
    options._ = {
      k3s = {
        user = mkOption {
          type    = types.str;
          default = "kube";
        };
        master-node-ip = mkOption {
          type    = types.str;
          default = "127.0.0.1";
        };
        kubectl = mkOption {
          type    = types.str;
          default = "${pkgs.kubectl}/bin/kubectl --kubeconfig /etc/rancher/k3s/k3s.yaml";
        };
        data-dir = mkOption {
          type    = types.str;
          default = "${config._.kubernetes.btrfs-subvol}/k3s";
        };
        # holds one folder per microvm on the host, the folder of the vm itself in the guest
        secrets-dir = mkOption {
          type    = types.str;
          default = "/run/k3s-secrets";
        };
        # host side: the microvms running k3s, their secrets are copied and shared to them
        microvms = mkOption {
          type     = types.listOf types.str;
          readOnly = true;
          default  = attrNames (filterAttrs
            (_: vm: vm.config.config.services.k3s.enable or false)
            (config.microvm.vms or {}));
        };
      };

      argo-cd-repo-url = mkOption {
        type    = types.str;
        default = "";
      };
    };
  };
}
