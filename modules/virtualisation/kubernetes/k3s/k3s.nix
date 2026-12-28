{
  flake.aspects = { aspects, ... }:{
    k3s = {
      includes = with aspects; [
        kube
        open-iscsi
      ];

      nixos = { config, lib, pkgs, ... }:
      let
        server = config.services.k3s.role == "server";
        # a microvm reads the token its host shares, see microvm/k3s-secrets.nix
        token  = if config.microvm.guest.enable or false then "${config._.k3s.secrets-dir}/k3s-token/token"
                 else config.clan.core.vars.generators.k3s-token.files.token.path or null;
      in {
        services.k3s = {
          enable       = true;
          package      = pkgs.k3s;
          role         = lib.mkDefault "server"; # server, agent
          disableAgent = false;                  # false = the master node will also also schedules workloads (when rol = server); true = in worker node mode, needs role = agent too
          clusterInit  = false;                  # true = for HA cluster with an embedded etcd
          serverAddr   = lib.mkIf (!server) "https://${config._.k3s.master-node-ip}:6443";
          extraFlags   = toString ([
            "--data-dir=${config._.k3s.data-dir}"
          ] ++ lib.optionals server [
            "--write-kubeconfig-mode \"0600\""  # /etc/rancher/k3s/k3s.yaml
            "--tls-san ${config._.hostname}"    # required to use the API server by its hostname
            "--default-local-storage-path ${config._.kube.btrfs-subvol}/storage"   # the kubernetes/storage subvolume
            "--disable traefik"
            "--cluster-cidr 10.42.0.0/16"       # IPv4/IPv6 network CIDRs to use for pod IPs
            "--service-cidr 10.43.0.0/24"       # IPv4/IPv6 network CIDRs to use for services
            # "--flannel-iface flannel.1"
            # "--flannel-backend=vxlan"
            # "--debug"
            # "--disable servicelb"
            # "--server https://192.168.1.66:6443"
            # "--disable network-policy"
            # "--disable cloud-controller"
            # "--disable metrics-server"
            # "--disable local-storage"
          ]);
          manifests = {
            # NAME = {
            #   enable  = true;
            #   content = {};
            #   source  = ../path/argo-cd.yml;
            #   target  = "manifest.yml";       # defaults to the attribute name
            # };
          };

          gracefulNodeShutdown = {
            enable                          = true;
            shutdownGracePeriod             = "30s";
            shutdownGracePeriodCriticalPods = "10s";
          };

          # extraKubeletConfig = {
          #   containerLogMaxSize = "5Mi";
          #   memoryThrottlingFactor = 0.69;
          #   podsPerCore = 3;
          # };

          # extraKubeProxyConfig = {
          #   clientConnection.kubeconfig = "/var/lib/rancher/k3s/agent/kubeproxy.kubeconfig";
          #   mode = "nftables";
          # };

          tokenFile = lib.mkIf (token != null && token != "/no-such-path") token;
          # token =           # WARNING: exposes your token unencrypted
          # configPath =      # file path containing the k3s YAML config
          # environmentFile = # file path containing environment variables
        };

        _.kube.containerd = "${config._.k3s.data-dir}/agent/containerd";   # fixed by k3s

        # the node password must outlive an ephemeral /etc or the server rejects the node
        systemd.tmpfiles.rules = [
          "d  ${config._.k3s.data-dir}/node 0700 root root -"
          "L+ /etc/rancher/node             -    -    -    - ${config._.k3s.data-dir}/node"
        ];

        ## delete later if we can generate the k3s.yaml
        # systemd.services.k3s.postStart = ''
        #   if [ -f /etc/rancher/k3s/k3s.yaml ]; then
        #     chown ${config._.k3s.user} /etc/rancher/k3s/k3s.yaml
        #   fi
        # '';

        # nothing to declare for preservation, the data dir sits on the kubernetes btrfs subvolume

        # systemd.tmpfiles.rules = [
        #   "C /var/lib/rancher/k3s/server/manifests/argo-cd.yml 0644 root root - ${./argo-cd.yml}"
        # ];
      };
    };
  };
}
